# =============================================================================
# cmake-format: off
# SPDX-FileCopyrightText: Copyright (c) 2023-2026, NVIDIA CORPORATION & AFFILIATES. All rights reserved.
# SPDX-License-Identifier: Apache-2.0
# cmake-format: on
# =============================================================================
# Third-party projects (e.g. googletest) trigger author diagnostics that we can't fix
if(COMMAND cmake_diagnostic)
  cmake_diagnostic(DEMOTE CMD_AUTHOR WARN)
endif()
include(${rapids-cmake-dir}/cpm/init.cmake)
include(${rapids-cmake-dir}/cpm/gbench.cmake)

rapids_cpm_init()
rapids_cpm_gbench(BUILD_STATIC)

get_target_property(type benchmark TYPE)
if(NOT type STREQUAL STATIC_LIBRARY)
  message(FATAL_ERROR "rapids_cpm_gbench failed to get a static version of gbench")
endif()
