#!/bin/bash
# SPDX-FileCopyrightText: Copyright (c) 2023-2026, NVIDIA CORPORATION & AFFILIATES. All rights reserved.
# SPDX-License-Identifier: Apache-2.0

set -euo pipefail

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

# Authenticate git clones of https://github.com/ with the workflow token, when the job provides one.
# CMake FetchContent and CPM run `git clone` as child processes, so they inherit this configuration.
gh_token="${GH_TOKEN:-${GITHUB_TOKEN:-}}"
if [[ -n "${gh_token}" ]]; then
  rapids-logger "Configure git to authenticate to GitHub with the workflow token"
  gh_auth="$(printf 'x-access-token:%s' "${gh_token}" | base64 -w0)"
  echo "::add-mask::${gh_auth}"
  export GIT_CONFIG_COUNT=1
  export GIT_CONFIG_KEY_0="http.https://github.com/.extraheader"
  export GIT_CONFIG_VALUE_0="AUTHORIZATION: basic ${gh_auth}"

  rapids-logger "Check git access to GitHub (authenticated)"
  GIT_TERMINAL_PROMPT=0 GIT_CURL_VERBOSE=1 \
    git ls-remote --heads https://github.com/dmlc/dlpack.git 2>&1 | head -n 40 || true
else
  rapids-logger "No GH_TOKEN or GITHUB_TOKEN in the environment: git clones stay anonymous"
fi
unset gh_token

rapids-logger "Begin cpp tests"
cmake -S testing -B build

cd build

EXITCODE=0
trap "EXITCODE=1" ERR
set +e

ctest -j20 --schedule-random --repeat until-pass:3 --output-on-failure --no-tests=error

rapids-logger "Test script exiting with value: $EXITCODE"
exit ${EXITCODE}
