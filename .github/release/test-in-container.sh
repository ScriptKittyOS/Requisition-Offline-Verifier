#!/usr/bin/env bash
# SPDX-License-Identifier: Apache-2.0
# Copyright 2026 Sudo Apt Holdings LLC (Script Kitty OS & Labs)
# Runs the Elixir package's suite (compile with warnings as errors, then mix test) in the pinned container image
# (elixir-image), with no network, as the calling user, on the checkout (the tests read ../conformance and
# ../checkpoint-vectors). The Mix build folder is a new folder beside the checkout, so the checkout gains no file.
# Usage: test-in-container.sh MIX_HOME_DIR BUILD_DIR
set -euo pipefail
[ "$#" = 2 ] || { echo "usage: test-in-container.sh MIX_HOME_DIR BUILD_DIR" >&2; exit 2; }
mix_home=$(cd "$1" && pwd)
mkdir "$2"
build=$(cd "$2" && pwd)
root=$(git -C "$(dirname "$0")" rev-parse --show-toplevel)
image=$(cat "$(dirname "$0")/elixir-image")
docker run --rm --network none --user "$(id -u):$(id -g)" --tmpfs /build-home:exec,mode=1777 \
  -e HOME=/build-home -e HEX_HOME=/build-home/.hex -e MIX_HOME=/mix -e MIX_ENV=test -e HEX_OFFLINE=1 \
  -e MIX_BUILD_PATH=/build -e EXUNIT_MAX_CASES=4 \
  -v "$mix_home":/mix:ro -v "$root":/src:ro -v "$build":/build -w /src/elixir "$image" \
  sh -c 'mix compile --warnings-as-errors && mix test --max-cases 4'
