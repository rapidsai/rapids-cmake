# =============================================================================
# cmake-format: off
# SPDX-FileCopyrightText: Copyright (c) 2021-2026, NVIDIA CORPORATION & AFFILIATES. All rights reserved.
# SPDX-License-Identifier: Apache-2.0
# cmake-format: on
# =============================================================================

function(setup_cpm_cache)
  # The PR and nightly workflows cache build/cache. Keep the CPM bootstrap script and CMake build
  # files outside that directory.
  set(CPM_SOURCE_CACHE "${CMAKE_BINARY_DIR}")
  cmake_path(APPEND_STRING CPM_SOURCE_CACHE "/cache")

  set(src_dir "${CMAKE_CURRENT_FUNCTION_LIST_DIR}/fill_cache/")
  set(build_dir "${CMAKE_BINARY_DIR}/fill_cache")
  set(CPM_DOWNLOAD_LOCATION "${build_dir}/CPM.cmake")

  # download all pre-configured rapids-cmake packages
  execute_process(COMMAND ${CMAKE_COMMAND} -Drapids-cmake-dir=${PROJECT_SOURCE_DIR}/../rapids-cmake
                          -S ${src_dir} -B ${build_dir} -DCPM_SOURCE_CACHE=${CPM_SOURCE_CACHE}
                          -DCPM_DOWNLOAD_LOCATION=${CPM_DOWNLOAD_LOCATION}
                  WORKING_DIRECTORY ${src_dir}
                  OUTPUT_VARIABLE out_var)
  # Find the line in out_var that contains "CPM packages in cache
  set(packages)
  foreach(line IN LISTS out_var)
    if("${line}" MATCHES "CPM packages in cache: {(.*)}")
      string(REPLACE ", " ";" packages "${CMAKE_MATCH_1}")
    endif()
  endforeach()

  foreach(package IN LISTS packages)
    message(STATUS "${package} downloaded and placed in rapids-cmake cache")
  endforeach()

  set(PACKAGES_IN_CPM_CACHE ${packages} PARENT_SCOPE)
  set(CPM_SOURCE_CACHE "${CPM_SOURCE_CACHE}" PARENT_SCOPE)
  set(CPM_DOWNLOAD_LOCATION "${CPM_DOWNLOAD_LOCATION}" PARENT_SCOPE)
endfunction()
