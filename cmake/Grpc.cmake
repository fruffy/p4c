# SPDX-FileCopyrightText: 2026 The P4 Language Consortium
#
# SPDX-License-Identifier: Apache-2.0

function(p4c_obtain_grpc)
  if(TARGET gRPC::grpc++)
    return()
  endif()

  # CPM redirects gRPC's find_package(Protobuf CONFIG) to the targets P4C built.
  if(Protobuf_SOURCE_DIR AND CMAKE_VERSION VERSION_LESS 3.24)
    message(FATAL_ERROR "Building gRPC with bundled Protobuf requires CMake 3.24 or newer.")
  endif()
  p4c_find_package(
    NAME gRPC
    GIT_REPOSITORY https://github.com/grpc/grpc.git
    GIT_TAG refs/tags/v1.60.0
    GIT_SHALLOW TRUE
    GIT_SUBMODULES third_party/cares/cares third_party/re2 third_party/opencensus-proto
    FIND_PACKAGE_ARGUMENTS "CONFIG"
    EXCLUDE_FROM_ALL YES
    SYSTEM YES
    OPTIONS
      "CMAKE_UNITY_BUILD OFF"
      "gRPC_INSTALL OFF"
      "gRPC_PROTOBUF_PROVIDER package"
      # P4Runtime uses full Protobuf, even if an earlier Flay build cached the lite runtime.
      "gRPC_USE_PROTO_LITE OFF"
      "gRPC_SSL_PROVIDER package"
      "gRPC_ZLIB_PROVIDER package"
  )
  if(gRPC_ADDED)
    get_all_targets(grpc_targets "${gRPC_SOURCE_DIR}")
    foreach(target IN LISTS grpc_targets)
      get_target_property(kind ${target} TYPE)
      if(NOT kind STREQUAL "INTERFACE_LIBRARY" AND NOT kind STREQUAL "UTILITY")
        target_compile_options(${target} PRIVATE -Wno-error -w)
      endif()
    endforeach()
  endif()

  # The source build defines unqualified targets. P4Runtime uses the installed names.
  if(TARGET grpc++ AND NOT TARGET gRPC::grpc++)
    add_library(gRPC::grpc++ ALIAS grpc++)
  endif()
  if(TARGET grpc_cpp_plugin AND NOT TARGET gRPC::grpc_cpp_plugin)
    add_executable(gRPC::grpc_cpp_plugin ALIAS grpc_cpp_plugin)
  endif()
endfunction()
