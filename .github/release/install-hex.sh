#!/usr/bin/env bash
# SPDX-License-Identifier: Apache-2.0
# Copyright 2026 Sudo Apt Holdings LLC (Script Kitty OS & Labs)
# Installs Hex 2.5.3, the version that built the reviewed package file, into MIX_HOME_DIR (a new folder), with
# `mix local.hex 2.5.3 --force` in the pinned container image (elixir-image). Mix checks the downloaded archive's
# signature against the Hex public key built into Mix before it installs it. This is the only step of the kit's
# release build that uses the network.
# Usage: install-hex.sh MIX_HOME_DIR
set -euo pipefail
[ "$#" = 1 ] || { echo "usage: install-hex.sh MIX_HOME_DIR" >&2; exit 2; }
mkdir "$1"
mix_home=$(cd "$1" && pwd)
image=$(cat "$(dirname "$0")/elixir-image")
docker run --rm --user "$(id -u):$(id -g)" --tmpfs /build-home:exec,mode=1777 -e HOME=/build-home \
  -e MIX_HOME=/mix -v "$mix_home":/mix "$image" sh -c 'mix local.hex 2.5.3 --force && mix hex.info'
