#!/usr/bin/env bash
set -euo pipefail

bazel="${1:?usage: bazel-cache.sh BAZEL_BINARY}"
script_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd -P)"
test_dir="$(mktemp -d)"
trap 'sudo rm -rf "$test_dir"' EXIT
cache_dir="$test_dir/cache"
mkdir -p "$cache_dir/_bazel_root"

# Reproduce a runner-owned cache restored into a root build container.
status=0
output="$(sudo "$bazel" --batch --output_user_root="$cache_dir/_bazel_root" version 2>&1)" || status=$?
if [ "$status" -ne 36 ]; then
  printf '%s\n' "$output" >&2
  echo "expected Bazel to reject a cache owned by another user (exit 36), got $status" >&2
  exit 1
fi

bash "$script_dir/../prepare-bazel-cache.sh" "$cache_dir"
sudo "$bazel" --batch --output_user_root="$cache_dir/_bazel_root" version

# Repeated preparation must also work with a populated, root-owned cache.
bash "$script_dir/../prepare-bazel-cache.sh" "$cache_dir"
sudo "$bazel" --batch --output_user_root="$cache_dir/_bazel_root" version
