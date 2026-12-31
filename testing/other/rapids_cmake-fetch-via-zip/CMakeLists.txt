# =============================================================================
# cmake-format: off
# SPDX-FileCopyrightText: Copyright (c) 2024-2026, NVIDIA CORPORATION & AFFILIATES. All rights reserved.
# SPDX-License-Identifier: Apache-2.0
# cmake-format: on
# =============================================================================
cmake_minimum_required(VERSION 4.3)
project(rapids-test-project LANGUAGES CXX)

include("${rapids-cmake-dir}/rapids-version.cmake")
cmake_path(GET rapids-cmake-dir PARENT_PATH rapids.cmake-location)
cmake_path(APPEND rapids.cmake-location "RAPIDS.cmake")

include("${rapids.cmake-location}")

if(NOT DEFINED rapids-cmake_SOURCE_DIR)
  message(FATAL_ERROR "expected variable rapids-cmake_SOURCE_DIR to exist")
endif()

# make sure we have fetched rapids-cmake with git
if(EXISTS "${rapids-cmake_SOURCE_DIR}/.git")
  message(FATAL_ERROR "expected rapids-cmake to be downloaded via a zip file")
endif()

if(NOT EXISTS "${rapids-cmake_SOURCE_DIR}/init.cmake")
  message(FATAL_ERROR "expected init.cmake to exist")
endif()

# Including RAPIDS.cmake again must not change the URL
set(first-url "${rapids-cmake-url}")
include("${rapids.cmake-location}")
if(NOT rapids-cmake-url STREQUAL first-url)
  message(FATAL_ERROR "expected rapids-cmake-url to stay `${first-url}`, but it is `${rapids-cmake-url}`"
  )
endif()

# A URL that the user sets must be used as it is
set(rapids-cmake-url "https://example.com/rapids-cmake.zip")
include("${rapids.cmake-location}")
if(NOT rapids-cmake-url STREQUAL "https://example.com/rapids-cmake.zip")
  message(FATAL_ERROR "expected rapids-cmake-url to stay as set, but it is `${rapids-cmake-url}`")
endif()
