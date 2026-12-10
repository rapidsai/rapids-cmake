# =============================================================================
# cmake-format: off
# SPDX-FileCopyrightText: Copyright (c) 2026, NVIDIA CORPORATION & AFFILIATES. All rights reserved.
# SPDX-License-Identifier: Apache-2.0
# cmake-format: on
# =============================================================================
cmake_minimum_required(VERSION 4.3)
project(rapids-test-project LANGUAGES CXX)

include(${rapids-cmake-dir}/cpm/init.cmake)
include(${rapids-cmake-dir}/cpm/find.cmake)
include(${rapids-cmake-dir}/cpm/generate_pinned_versions.cmake)

# Make the build tree a git repository with a remote and a commit, so that git queries made from a
# tarball extracted into it would report this repository instead of failing
find_package(Git REQUIRED)
# cmake-format: off
execute_process(COMMAND ${GIT_EXECUTABLE} init -q
                WORKING_DIRECTORY ${CMAKE_BINARY_DIR} COMMAND_ERROR_IS_FATAL ANY)
execute_process(COMMAND ${GIT_EXECUTABLE} config remote.origin.url https://example.com/parent.git
                WORKING_DIRECTORY ${CMAKE_BINARY_DIR} COMMAND_ERROR_IS_FATAL ANY)
execute_process(COMMAND ${GIT_EXECUTABLE}
                        -c user.name=rapids
                        -c user.email=rapids@example.com
                        -c commit.gpgsign=false
                        commit -q --allow-empty -m parent
                WORKING_DIRECTORY ${CMAKE_BINARY_DIR} COMMAND_ERROR_IS_FATAL ANY)
# cmake-format: on

rapids_cpm_init()
rapids_cpm_generate_pinned_versions(OUTPUT "${CMAKE_BINARY_DIR}/output_pinned_versions.json")

set(hnswlib_url https://github.com/nmslib/hnswlib/archive/refs/tags/v0.6.2.tar.gz)
set(hnswlib_url_hash SHA256=19899f233f0361e1203a2b7e5143ed284f57c4e1501c8adc19f3bc341edb4100)

# A hashed tarball is pinned by its url and url_hash
rapids_cpm_find(hnswlib 0.6.2
                CPM_ARGS
                URL ${hnswlib_url}
                URL_HASH ${hnswlib_url_hash}
                DOWNLOAD_ONLY ON)

# A tarball without a hash has nothing to pin, so it must be omitted
rapids_cpm_find(hnswlib_unhashed 0.6.2 CPM_ARGS URL ${hnswlib_url} DOWNLOAD_ONLY ON)

add_custom_target(verify_generated_pins ALL
                  COMMAND ${CMAKE_COMMAND} "-S${CMAKE_SOURCE_DIR}/verify/"
                          "-B${CMAKE_BINARY_DIR}/verify_build"
                          "-Drapids-cmake-dir=${rapids-cmake-dir}"
                          "-DCPM_DOWNLOAD_LOCATION=${CPM_DOWNLOAD_LOCATION}"
                          "-Dpinned_versions_file=${CMAKE_BINARY_DIR}/output_pinned_versions.json"
                          "-Dexpected_url=${hnswlib_url}" "-Dexpected_url_hash=${hnswlib_url_hash}"
                  VERBATIM)
