# =============================================================================
# cmake-format: off
# SPDX-FileCopyrightText: Copyright (c) 2024-2026, NVIDIA CORPORATION & AFFILIATES. All rights reserved.
# SPDX-License-Identifier: Apache-2.0
# cmake-format: on
# =============================================================================
cmake_minimum_required(VERSION 4.3)
project(rapids-test-project LANGUAGES CXX)

# Third-party projects (e.g. googletest) trigger author diagnostics that we can't fix
if(COMMAND cmake_diagnostic)
  cmake_diagnostic(DEMOTE CMD_AUTHOR WARN)
endif()

add_subdirectory(a)
add_subdirectory(b)

# Turn on pin generation after cpm dependencies have been added to make sure it is order invariant
include(${rapids-cmake-dir}/cpm/init.cmake)
rapids_cpm_init(GENERATE_PINNED_VERSIONS)

include("${rapids-cmake-testing-dir}/cpm/verify_generated_pins.cmake")
verify_generated_pins(verify_pins PROJECTS benchmark GTest)
