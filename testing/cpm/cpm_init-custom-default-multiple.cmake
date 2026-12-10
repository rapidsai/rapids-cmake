# =============================================================================
# cmake-format: off
# SPDX-FileCopyrightText: Copyright (c) 2021-2026, NVIDIA CORPORATION & AFFILIATES. All rights reserved.
# SPDX-License-Identifier: Apache-2.0
# cmake-format: on
# =============================================================================
# Third-party projects (e.g. googletest) trigger author diagnostics that we can't fix
if(COMMAND cmake_diagnostic)
  cmake_diagnostic(DEMOTE CMD_AUTHOR WARN)
endif()
include(${rapids-cmake-dir}/cpm/init.cmake)

# Need to write out multiple default files
file(WRITE ${CMAKE_CURRENT_BINARY_DIR}/defaultsA.json
     [=[
{
  "packages": {
    "nvbench": {
      "version": "nvbench_version",
      "git_url": "nvbench_url",
      "git_tag": "nvbench_tag"
    }
  }
}
  ]=])

file(WRITE ${CMAKE_CURRENT_BINARY_DIR}/defaultsB.json
     [=[
{
  "packages": {
    "nvbench": {
      "version": "not_read_version",
      "git_url": "not_nvbench_url",
      "git_tag": "not_nvbench_tag"
    },
    "rmm": {
      "version": "rmm_version",
      "git_url": "rmm_url",
      "git_tag": "rmm_tag"
    },
  }
}
  ]=])

file(WRITE ${CMAKE_CURRENT_BINARY_DIR}/defaultsC.json
     [=[
{
  "packages": {
    "GTest": {
      "version": "GTest_version",
      "git_url": "GTest_url",
      "git_tag": "GTest_tag"
    }
  }
}
  ]=])

# Emulate multiple projects calling `rapids_cpm_init` with different default files
rapids_cpm_init(CUSTOM_DEFAULT_VERSION_FILE "${CMAKE_CURRENT_BINARY_DIR}/defaultsA.json")
rapids_cpm_init(CUSTOM_DEFAULT_VERSION_FILE "${CMAKE_CURRENT_BINARY_DIR}/defaultsB.json")
rapids_cpm_init(CUSTOM_DEFAULT_VERSION_FILE "${CMAKE_CURRENT_BINARY_DIR}/defaultsC.json")

foreach(proj IN ITEMS rmm nvbench GTest)
  # Verify that multiple custom defaults work
  include("${rapids-cmake-dir}/cpm/detail/package_details.cmake")
  rapids_cpm_package_details_internal(${proj} version repository tag src_subdir shallow exclude)
  if(NOT version STREQUAL "${proj}_version")
    message(FATAL_ERROR "${proj} default version field was removed.")
  endif()
  if(NOT repository STREQUAL "${proj}_url")
    message(FATAL_ERROR "${proj} default repository field was removed.")
  endif()
  if(NOT tag STREQUAL "${proj}_tag")
    message(FATAL_ERROR "${proj} default tag field was removed.")
  endif()
  if(CPM_DOWNLOAD_ALL)
    message(FATAL_ERROR "CPM_DOWNLOAD_ALL should be false since since we just specified a defaults version file'"
    )
  endif()
  unset(CPM_DOWNLOAD_ALL)
endforeach()

get_property(configure_depends DIRECTORY PROPERTY CMAKE_CONFIGURE_DEPENDS)
foreach(path IN
        ITEMS "${CMAKE_CURRENT_BINARY_DIR}/defaultsA.json"
              "${CMAKE_CURRENT_BINARY_DIR}/defaultsB.json"
              "${CMAKE_CURRENT_BINARY_DIR}/defaultsC.json")
  # Verify that each default file is registered as a configure dependency
  if(NOT "${path}" IN_LIST configure_depends)
    message(FATAL_ERROR "${path} was not registered as a configure dependency")
  endif()
endforeach()
