#!/usr/bin/env bash
set -euo pipefail

cache_dir="${1:?usage: prepare-bazel-cache.sh CACHE_DIR}"
mkdir -p "$cache_dir"
# Bazel requires output_user_root to belong to the user running Bazel, even root.
sudo chown -R 0:0 "$cache_dir"
