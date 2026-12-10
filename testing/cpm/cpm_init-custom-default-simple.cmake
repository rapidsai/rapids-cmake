# =============================================================================
# cmake-format: off
# SPDX-FileCopyrightText: Copyright (c) 2024-2026, NVIDIA CORPORATION & AFFILIATES. All rights reserved.
# SPDX-License-Identifier: Apache-2.0
# cmake-format: on
# =============================================================================
# Third-party projects (e.g. googletest) trigger author diagnostics that we can't fix
if(COMMAND cmake_diagnostic)
  cmake_diagnostic(DEMOTE CMD_AUTHOR WARN)
endif()
include(${rapids-cmake-dir}/cpm/init.cmake)

# Need to write out a custom default file
file(WRITE ${CMAKE_CURRENT_BINARY_DIR}/defaults.json
     [=[
{
  "packages": {
    "nvbench": {
      "version": "custom_version",
      "git_url": "my_url",
      "git_tag": "my_tag"
    }
  }
}
  ]=])

rapids_cpm_init(CUSTOM_DEFAULT_VERSION_FILE "${CMAKE_CURRENT_BINARY_DIR}/defaults.json")

# Verify that the custom default file is a configure dependency but rapids-cmake versions.json is
# not
get_property(configure_depends DIRECTORY PROPERTY CMAKE_CONFIGURE_DEPENDS)
if(NOT "${CMAKE_CURRENT_BINARY_DIR}/defaults.json" IN_LIST configure_depends)
  message(FATAL_ERROR "custom default versions.json was not registered as a configure dependency")
endif()
set(default_version_file "${rapids-cmake-dir}/cpm/versions.json")
cmake_path(ABSOLUTE_PATH default_version_file NORMALIZE)
if("${default_version_file}" IN_LIST configure_depends)
  message(FATAL_ERROR "default versions.json should not be registered when using a custom default")
endif()

# Verify that the custom defaults works
include("${rapids-cmake-dir}/cpm/detail/package_details.cmake")
rapids_cpm_package_details_internal(nvbench version repository tag src_subdir shallow exclude)

if(NOT version STREQUAL "custom_version")
  message(FATAL_ERROR "custom default version field was ignored. ${version} found instead of custom_version"
  )
endif()
if(NOT repository STREQUAL "my_url")
  message(FATAL_ERROR "custom default git_url field was ignored. ${repository} found instead of my_url"
  )
endif()
if(NOT tag STREQUAL "my_tag")
  message(FATAL_ERROR "custom default git_tag field was ignored. ${tag} found instead of my_tag")
endif()
if(CPM_DOWNLOAD_ALL)
  message(FATAL_ERROR "CPM_DOWNLOAD_ALL shouldn't be set to true when using a custom default")
endif()
