/*
 * SPDX-FileCopyrightText: Copyright (c) 2026, NVIDIA CORPORATION & AFFILIATES. All rights reserved.
 * SPDX-License-Identifier: Apache-2.0
 */

#include <demo_git_version.hpp>
#include <nested_git_version.h>

constexpr const char* dbranch = DEMO_GIT_BRANCH;
constexpr const char* dsha1   = DEMO_GIT_SHA1;
constexpr const char* dvers   = DEMO_GIT_VERSION;

constexpr const char* nbranch = NESTED_GIT_BRANCH;
constexpr const char* nsha1   = NESTED_GIT_SHA1;
constexpr const char* nvers   = NESTED_GIT_VERSION;

int main()
{
  static_assert(sizeof(DEMO_GIT_BRANCH) > 1, "DEMO_GIT_BRANCH must be non-empty");
  static_assert(sizeof(DEMO_GIT_SHA1) > 1, "DEMO_GIT_SHA1 must be non-empty");
  static_assert(sizeof(DEMO_GIT_VERSION) > 1, "DEMO_GIT_VERSION must be non-empty");
  static_assert(sizeof(NESTED_GIT_BRANCH) > 1, "NESTED_GIT_BRANCH must be non-empty");
  static_assert(sizeof(NESTED_GIT_SHA1) > 1, "NESTED_GIT_SHA1 must be non-empty");
  static_assert(sizeof(NESTED_GIT_VERSION) > 1, "NESTED_GIT_VERSION must be non-empty");

  (void)dbranch;
  (void)dsha1;
  (void)dvers;
  (void)nbranch;
  (void)nsha1;
  (void)nvers;

  return 0;
}
