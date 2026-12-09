# =============================================================================
# cmake-format: off
# SPDX-FileCopyrightText: Copyright (c) 2026, NVIDIA CORPORATION & AFFILIATES. All rights reserved.
# SPDX-License-Identifier: Apache-2.0
# cmake-format: on
# =============================================================================
include_guard(GLOBAL)

#[=======================================================================[.rst:
rapids_cpm_rtcx
---------------

.. versionadded:: v27.02.00

Allow projects to find or build `rtcx` via `CPM` with built-in
tracking of these dependencies for correct export support.

Uses the version of rtcx :ref:`specified in the version file <cpm_versions>` for consistency
across all RAPIDS projects.

.. code-block:: cmake

  rapids_cpm_rtcx( [BUILD_EXPORT_SET <export-name>]
                   [INSTALL_EXPORT_SET <export-name>]
                   [EXCLUDE_FROM_ALL]
                   [<CPM_ARGS> ...])

.. |PKG_NAME| replace:: rtcx
.. include:: common_package_args.txt

Result Targets
^^^^^^^^^^^^^^
  rtcx::rtcx target will be created

Result Variables
^^^^^^^^^^^^^^^^
  :cmake:variable:`rtcx_SOURCE_DIR` is set to the path to the source directory of rtcx.
  :cmake:variable:`rtcx_BINARY_DIR` is set to the path to the build directory of rtcx.
  :cmake:variable:`rtcx_ADDED`      is set to a true value if rtcx has not been added before.
  :cmake:variable:`rtcx_VERSION`    is set to the version of rtcx specified by the versions.json.

#]=======================================================================]
function(rapids_cpm_rtcx)
  list(APPEND CMAKE_MESSAGE_CONTEXT "rapids.cpm.rtcx")

  include("${rapids-cmake-dir}/cpm/detail/package_info.cmake")
  rapids_cpm_package_info(rtcx ${ARGN} VERSION_VAR version FIND_VAR find_args CPM_VAR cpm_find_info
                          TO_INSTALL_VAR to_install)

  # rtcx uses rapids-cmake commands but only includes the files when it is the root project
  include("${rapids-cmake-dir}/find/package.cmake")
  include("${rapids-cmake-dir}/export/export.cmake")

  include("${rapids-cmake-dir}/cpm/find.cmake")
  rapids_cpm_find(rtcx ${version} ${find_args} GLOBAL_TARGETS rtcx::rtcx CPM_ARGS ${cpm_find_info}
                  OPTIONS "RTCX_BUILD_TESTS OFF" "RTCX_INSTALL ${to_install}")

  include("${rapids-cmake-dir}/cpm/detail/display_patch_status.cmake")
  rapids_cpm_display_patch_status(rtcx)

  # Propagate up variables that CPMFindPackage provide
  set(rtcx_SOURCE_DIR "${rtcx_SOURCE_DIR}" PARENT_SCOPE)
  set(rtcx_BINARY_DIR "${rtcx_BINARY_DIR}" PARENT_SCOPE)
  set(rtcx_ADDED "${rtcx_ADDED}" PARENT_SCOPE)
  set(rtcx_VERSION ${version} PARENT_SCOPE)

endfunction()
