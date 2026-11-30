#!/bin/sh
# SPDX-License-Identifier: Apache-2.0
# Copyright 2026 Sudo Apt Holdings LLC (Script Kitty OS & Labs)
# The part of build.sh that runs inside the pinned container, in /src/elixir, writing to /out. Not for direct use.
set -eu
# a file's permissions can reach the package (npm pack keeps them as they are on disk): the same for every build
umask 022
versions=$(elixir -e 'IO.puts("#{System.version()} #{File.read!(Path.join([:code.root_dir(), "releases", :erlang.system_info(:otp_release), "OTP_VERSION"])) |> String.trim()}")')
[ "$versions" = "1.19.2 28.1.1" ] || { echo "build: Elixir/OTP $versions, the release is built with 1.19.2 on 28.1.1" >&2; exit 1; }
hex_version=$(mix hex.info | awk '$1 == "Hex:" {print $2}')
[ "$hex_version" = "2.5.3" ] || { echo "build: Hex '$hex_version', the release is built with Hex 2.5.3" >&2; exit 1; }
version=$(sed -n 's/^  @version "\(.*\)"$/\1/p' mix.exs)
case "$version" in
  [0-9]*.[0-9]*.[0-9]*) ;;
  *) echo "build: no @version in mix.exs" >&2; exit 1 ;;
esac
mix hex.build -o "/out/requisition_receipt_verifier-$version.tar"
mix escript.build
elixir /release/normalize_escript.exs verify_receipt
cp verify_receipt /out/verify_receipt
