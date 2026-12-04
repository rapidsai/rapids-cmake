# =============================================================================
# cmake-format: off
# SPDX-FileCopyrightText: Copyright (c) 2026, NVIDIA CORPORATION & AFFILIATES. All rights reserved.
# SPDX-License-Identifier: Apache-2.0
# cmake-format: on
# =============================================================================
include(${rapids-cmake-dir}/cmake/write_git_revision_file.cmake)
include(${rapids-cmake-dir}/export/export.cmake)

cmake_minimum_required(VERSION 4.3)

project(DEMO VERSION 2.4 LANGUAGES CXX)
rapids_cmake_write_git_revision_file(demo_version "demo_git_version.hpp")

project(NESTED VERSION 3.14.159 LANGUAGES NONE)
rapids_cmake_write_git_revision_file(nested_version "nested/nested_git_version.h")

add_executable(write_git_version main.cpp)
target_link_libraries(write_git_version PRIVATE demo_version nested_version)
target_compile_features(write_git_version PRIVATE cxx_std_14)

install(TARGETS write_git_version EXPORT write_git)
rapids_export(BUILD DEMO EXPORT_SET write_git)

file(WRITE ${CMAKE_CURRENT_BINARY_DIR}/verify_output.cmake
     [=[
include(${rapids-cmake-testing-dir}/utils/check_copyright_header.cmake)

foreach(rel_path IN ITEMS "demo_git_version.hpp" "nested/nested_git_version.h")
  if(NOT EXISTS "${BINARY_DIR}/${rel_path}")
    message(FATAL_ERROR "Expected generated header at ${BINARY_DIR}/${rel_path}")
  endif()
  if(EXISTS "${SOURCE_DIR}/${rel_path}")
    message(FATAL_ERROR "Unexpected generated header in source tree at ${SOURCE_DIR}/${rel_path}")
  endif()
  check_copyright_header("${BINARY_DIR}/${rel_path}")
endforeach()
]=])

add_custom_target(verify_git_info ALL
                  COMMENT "verify relative git revision files are generated in binary dir"
                  COMMAND ${CMAKE_COMMAND} -DBINARY_DIR=${CMAKE_CURRENT_BINARY_DIR}
                          -DSOURCE_DIR=${CMAKE_CURRENT_SOURCE_DIR}
                          -Drapids-cmake-testing-dir=${rapids-cmake-testing-dir} -P
                          ${CMAKE_CURRENT_BINARY_DIR}/verify_output.cmake
                  WORKING_DIRECTORY ${CMAKE_CURRENT_BINARY_DIR})
add_dependencies(verify_git_info demo_version_compute_git_info)
add_dependencies(verify_git_info nested_version_compute_git_info)
