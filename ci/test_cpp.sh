#!/bin/bash
# SPDX-FileCopyrightText: Copyright (c) 2023-2026, NVIDIA CORPORATION & AFFILIATES. All rights reserved.
# SPDX-License-Identifier: Apache-2.0

set -euo pipefail

# Select which CMake generators the tests use. A generator is OFF unless its flag is passed.
usage() {
  echo "Usage: $0 [--ninja] [--ninja-multi] [--makefile] [-j<N>]" >&2
}

RAPIDS_TEST_NINJA=OFF
RAPIDS_TEST_NINJA_MULTI=OFF
RAPIDS_TEST_MAKEFILE=OFF
# Number of tests that ctest runs at the same time. Set with -j<N>.
CTEST_JOBS=20

while [[ $# -gt 0 ]]; do
  case "$1" in
    --ninja) RAPIDS_TEST_NINJA=ON ;;
    --ninja-multi) RAPIDS_TEST_NINJA_MULTI=ON ;;
    --makefile) RAPIDS_TEST_MAKEFILE=ON ;;
    -j*) CTEST_JOBS="${1#-j}" ;;
    *)
      echo "Unknown argument: $1" >&2
      usage
      exit 2
      ;;
  esac
  shift
done

. /opt/conda/etc/profile.d/conda.sh

rapids-logger "Configuring conda strict channel priority"
conda config --set channel_priority strict

rapids-logger "Generate C++ testing dependencies"
rapids-dependency-file-generator \
  --output conda \
  --file-key test \
  --matrix "cuda=${RAPIDS_CUDA_VERSION%.*};arch=$(arch)" | tee env.yaml

rapids-mamba-retry env create --yes -f env.yaml -n test

# Temporarily allow unbound variables for conda activation.
set +u
conda activate test
set -u

# Disable `sccache` S3 backend since compile times are negligible
unset SCCACHE_BUCKET

rapids-print-env

rapids-logger "Check GPU usage"
nvidia-smi

rapids-logger "Begin cpp tests"
cmake -S testing -B build \
  -DRAPIDS_TEST_NINJA="${RAPIDS_TEST_NINJA}" \
  -DRAPIDS_TEST_NINJA_MULTI="${RAPIDS_TEST_NINJA_MULTI}" \
  -DRAPIDS_TEST_MAKEFILE="${RAPIDS_TEST_MAKEFILE}"

cd build

EXITCODE=0
trap "EXITCODE=1" ERR
set +e

ctest -j"${CTEST_JOBS}" --schedule-random --repeat until-pass:3 --output-on-failure --no-tests=error

rapids-logger "Test script exiting with value: $EXITCODE"
exit ${EXITCODE}
