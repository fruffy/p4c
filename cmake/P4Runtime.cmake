# SPDX-FileCopyrightText: 2026 The P4 Language Consortium
#
# SPDX-License-Identifier: Apache-2.0

function(p4c_obtain_p4runtime)
  if(ENABLE_TEST_TOOLS AND P4TOOLS_FLAY_WITH_GRPC AND
     (NOT DEFINED ENABLE_TOOLS_MODULE_FLAY OR ENABLE_TOOLS_MODULE_FLAY))
    include(Grpc)
    p4c_obtain_grpc()
    set(component grpc)
    set(build_grpc ON)
  else()
    set(component cpp)
    set(build_grpc OFF)
  endif()
  p4c_find_package(
    NAME p4runtime
    LEGACY_OPTION P4C_USE_PREINSTALLED_P4RUNTIME
    VERSION 1.6.0
    # Use a checkout so --version can identify the selected revision.
    GIT_REPOSITORY https://github.com/p4lang/p4runtime.git
    GIT_TAG 0bea6a3be25d6f852615a8d6b55fd68dfd624350
    FIND_PACKAGE_ARGUMENTS "CONFIG COMPONENTS ${component}"
    EXCLUDE_FROM_ALL YES
    SYSTEM YES
    OPTIONS
      "CMAKE_UNITY_BUILD OFF"
      "P4RUNTIME_BUILD_CPP ON"
      "P4RUNTIME_BUILD_GRPC ${build_grpc}"
      "P4RUNTIME_INSTALL OFF"
  )
  if(p4runtime_SOURCE_DIR)
    get_directory_property(p4runtime_VERSION DIRECTORY "${p4runtime_SOURCE_DIR}" DEFINITION p4runtime_VERSION)
    set(proto_dir "${p4runtime_SOURCE_DIR}/proto")
    if(p4runtime_ADDED)
      # Generated Protobuf code is outside P4C's warning policy.
      foreach(target p4runtime_cpp p4runtime_grpc)
        if(TARGET ${target})
          target_compile_options(${target} PRIVATE -Wno-unused-parameter -Wno-array-bounds -Wno-error)
        endif()
      endforeach()
    endif()
  else()
    # Repeat discovery in this scope to obtain p4runtime_PROTO_DIR.
    find_package(p4runtime 1.6.0 CONFIG REQUIRED COMPONENTS ${component})
    set(proto_dir "${p4runtime_PROTO_DIR}")
  endif()
  if(NOT TARGET p4runtime::${component})
    message(FATAL_ERROR "P4Runtime must provide the p4runtime::${component} target")
  endif()

  # Backend schemas and Python bindings still need the .proto import directory.
  # Refresh the old cache entry when switching dependency providers.
  set(P4RUNTIME_STD_DIR "${proto_dir}" CACHE INTERNAL "Path to P4Runtime schemas")
  set(P4RUNTIME_STD_DIR "${proto_dir}" PARENT_SCOPE)
  p4c_record_dependency(NAME p4runtime VERSION "${p4runtime_VERSION}" SOURCE_DIR "${p4runtime_SOURCE_DIR}")
  message(STATUS "P4Runtime schemas: ${proto_dir}")
endfunction()
