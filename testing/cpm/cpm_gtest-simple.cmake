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
include(${rapids-cmake-dir}/cpm/gtest.cmake)

rapids_cpm_init()

if(TARGET GTest::gtest)
  message(FATAL_ERROR "Expected GTest::gtest not to exist")
endif()

rapids_cpm_gtest()

set(targets_made GTest::gtest GTest::gmock GTest::gtest_main GTest::gmock_main)

foreach(t IN LISTS targets_made)
  if(NOT TARGET ${t})
    message(FATAL_ERROR "Expected ${t} target to exist")
  endif()
endforeach()

# Make sure we can be called multiple times
rapids_cpm_gtest()
