# =============================================================================
# cmake-format: off
# SPDX-FileCopyrightText: Copyright (c) 2026, NVIDIA CORPORATION & AFFILIATES. All rights reserved.
# SPDX-License-Identifier: Apache-2.0
# cmake-format: on
# =============================================================================
cmake_minimum_required(VERSION 4.3)
project(rapids-test-project LANGUAGES CXX)

include(${rapids-cmake-dir}/cpm/init.cmake)
include(${rapids-cmake-dir}/cpm/package_override.cmake)
include(${rapids-cmake-dir}/cpm/detail/get_override_json.cmake)

rapids_cpm_init()
rapids_cpm_package_override("${pinned_versions_file}")

get_override_json(hnswlib pinned_json)
string(JSON url ERROR_VARIABLE no_url GET "${pinned_json}" url)
string(JSON url_hash ERROR_VARIABLE no_url_hash GET "${pinned_json}" url_hash)
string(JSON git_url ERROR_VARIABLE no_git_url GET "${pinned_json}" git_url)
string(JSON git_tag ERROR_VARIABLE no_git_tag GET "${pinned_json}" git_tag)

if(NOT url STREQUAL expected_url OR NOT url_hash STREQUAL expected_url_hash)
  message(FATAL_ERROR "Pinned hnswlib entry should have url '${expected_url}' and url_hash '${expected_url_hash}'.\nPinned JSON: ${pinned_json}"
  )
endif()
if(NOT (no_git_url AND no_git_tag))
  message(FATAL_ERROR "Pinned hnswlib entry should not have git_url or git_tag.\nPinned JSON: ${pinned_json}"
  )
endif()

get_override_json(hnswlib_unhashed unhashed_json)
if(unhashed_json)
  message(FATAL_ERROR "hnswlib_unhashed should not be pinned.\nPinned JSON: ${unhashed_json}")
endif()
