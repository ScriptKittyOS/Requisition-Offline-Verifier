#!/usr/bin/env bash
# SPDX-License-Identifier: Apache-2.0
# Copyright 2026 Sudo Apt Holdings LLC (Script Kitty OS & Labs)
# Builds the release files of COMMIT's elixir/ folder into OUT (a new folder): the Hex package
# (requisition_receipt_verifier-VERSION.tar, `mix hex.build`) and the command-line program verify_receipt
# (`mix escript.build`, then normalize_escript.exs gives every archived file a fixed time), packed with its licence
# files into verify_receipt-VERSION.tar.gz (package_escript.py). The sources are `git archive COMMIT elixir LICENSE
# NOTICE`, unpacked into a new folder beside OUT. The build runs in the container image named by
# elixir-image, pinned by digest (Elixir 1.19.2 on Erlang/OTP 28.1.1), with no network, as the calling user, with
# Hex 2.5.3 read from MIX_HOME_DIR (a folder holding archives/hex-2.5.3: the release workflow fills it with
# `mix local.hex 2.5.3 --force`, which checks the archive's signature against Hex's key built into Mix).
# Usage: build.sh COMMIT OUT MIX_HOME_DIR
set -euo pipefail
# a file's permissions can reach the package (npm pack keeps them as they are on disk): the same for every build
umask 022
IMAGE=$(cat "$(dirname "$0")/elixir-image")
[ "$#" = 3 ] || { echo "usage: build.sh COMMIT OUT MIX_HOME_DIR" >&2; exit 2; }
commit=$1
out=$2
mix_home=$(cd "$3" && pwd)
here=$(cd "$(dirname "$0")" && pwd)
root=$(git -C "$here" rev-parse --show-toplevel)
[ ! -e "$out" ] || { echo "build.sh: $out already exists" >&2; exit 2; }
mkdir -p "$out"
out=$(cd "$out" && pwd)
src="$out.src"
mkdir "$src"
git -C "$root" archive "$commit" elixir LICENSE NOTICE | tar -x -C "$src"
docker run --rm --network none --user "$(id -u):$(id -g)" --tmpfs /build-home:exec,mode=1777 \
  -e HOME=/build-home -e HEX_HOME=/build-home/.hex -e MIX_HOME=/mix -e MIX_ENV=prod -e HEX_OFFLINE=1 \
  -v "$mix_home":/mix:ro -v "$here":/release:ro -v "$src":/src -v "$out":/out -w /src/elixir \
  "$IMAGE" sh /release/build-in-container.sh
# the program travels only inside an archive with its licence files (it embeds the Elixir standard library)
version=$(sed -n 's/^  @version "\(.*\)"$/\1/p' "$src/elixir/mix.exs")
python3 -I "$here/package_escript.py" "$version" "$out/verify_receipt" "$src" "$out/verify_receipt-$version.tar.gz"
mv "$out/verify_receipt" "$out.verify_receipt"
(cd "$out" && sha256sum -- *)
