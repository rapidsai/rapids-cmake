# =============================================================================
# cmake-format: off
# SPDX-FileCopyrightText: Copyright (c) 2026, NVIDIA CORPORATION & AFFILIATES. All rights reserved.
# SPDX-License-Identifier: Apache-2.0
# cmake-format: on
# =============================================================================
include(${rapids-cmake-dir}/cpm/init.cmake)
include(${rapids-cmake-dir}/cpm/rtcx.cmake)

rapids_cpm_init()

if(TARGET rtcx::rtcx)
  message(FATAL_ERROR "Expected rtcx::rtcx target not to exist")
endif()

rapids_cpm_rtcx()
if(NOT TARGET rtcx::rtcx)
  message(FATAL_ERROR "Expected rtcx::rtcx target to exist")
endif()

# Ensure that calls are idempotent.
rapids_cpm_rtcx()
