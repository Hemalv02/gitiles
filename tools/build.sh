#!/bin/sh
#
# Copyright 2026 Google Inc. All Rights Reserved.
#
# Licensed under the Apache License, Version 2.0 (the "License");
# you may not use this file except in compliance with the License.
# You may obtain a copy of the License at
#
#     http://www.apache.org/licenses/LICENSE-2.0
#
# Unless required by applicable law or agreed to in writing, software
# distributed under the License is distributed on an "AS IS" BASIS,
# WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
# See the License for the specific language governing permissions and
# limitations under the License.
#
# One-shot build script for Gitiles. Initializes git submodules and builds
# the //:gitiles WAR target. Pass --test to additionally run //... tests.

set -e

ROOT="$(cd "$(dirname "$0")/.."; pwd)"

RUN_TESTS=0
for arg in "$@"; do
  case "$arg" in
    --test|--tests) RUN_TESTS=1 ;;
    -h|--help)
      echo "Usage: $0 [--test]"
      echo "  --test   Run 'bazelisk test //...' after the build."
      exit 0
      ;;
    *)
      echo "Unknown argument: $arg" >&2
      exit 1
      ;;
  esac
done

BAZEL="${BAZEL:-bazelisk}"
if ! command -v "$BAZEL" >/dev/null 2>&1; then
  if command -v bazel >/dev/null 2>&1; then
    BAZEL=bazel
  else
    echo "Neither bazelisk nor bazel found on PATH." >&2
    echo "Install bazelisk: https://github.com/bazelbuild/bazelisk" >&2
    exit 1
  fi
fi

cd "$ROOT"

echo "==> Updating git submodules"
git submodule update --init --recursive

echo "==> Building //:gitiles with $BAZEL"
"$BAZEL" build //:gitiles

if [ "$RUN_TESTS" -eq 1 ]; then
  echo "==> Running tests"
  "$BAZEL" test //...
fi

echo
echo "Build complete."
echo "Output WAR: $ROOT/bazel-bin/gitiles.war"
