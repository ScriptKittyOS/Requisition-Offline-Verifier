#!/usr/bin/env bash
# SPDX-License-Identifier: Apache-2.0
# Copyright 2026 Sudo Apt Holdings LLC (Script Kitty OS & Labs)
# Uploads the reviewed Hex package file itself to hex.pm (`POST https://hex.pm/api/publish`, the call `mix hex.publish`
# makes after it builds a package), so the bytes published are the bytes the build job checked, not a rebuild.
# Fails closed: exit 0 only when hex.pm answers 201 with a release (or a staged release) whose checksum is the file's
# SHA-256. HEX_API_KEY is the environment secret of the "release" environment (a key with the publish permission for
# this one package and api:read), readable only after the required reviewer approved the job. The key never appears
# in a command line (where any process of the same user, process accounting and audit logs can read it): it reaches
# curl as one line of its configuration, on curl's standard input, written by the shell's own printf.
# Usage: hex-publish.sh PACKAGE_TAR
set -euo pipefail
[ "$#" = 1 ] || { echo "usage: hex-publish.sh PACKAGE_TAR" >&2; exit 2; }
tar=$1
[ -f "$tar" ] || { echo "hex-publish: $tar is not a file" >&2; exit 2; }
[ -n "${HEX_API_KEY:-}" ] || { echo "hex-publish: HEX_API_KEY is not set" >&2; exit 1; }
# a Hex API key is letters and digits; anything else could not be written into curl's quoted configuration line as is
[[ "$HEX_API_KEY" =~ ^[A-Za-z0-9_-]+$ ]] || { echo "hex-publish: HEX_API_KEY holds a character a Hex key does not have" >&2; exit 1; }
sha=$(sha256sum "$tar" | awk '{print $1}')
answer="${RUNNER_TEMP:-$(dirname "$tar")}/hex-publish-answer.json"
code=$(printf 'header = "authorization: %s"\n' "$HEX_API_KEY" |
  curl --config - --silent --show-error --proto '=https' --output "$answer" --write-out '%{http_code}' \
  --header 'content-type: application/octet-stream' \
  --header 'accept: application/json' --data-binary "@$tar" https://hex.pm/api/publish)
python3 -I - "$answer" "$code" "$sha" <<'PY'
import json, sys
path, code, sha = sys.argv[1:]
try:
    with open(path, encoding="utf-8") as handle:
        body = json.load(handle)
except (OSError, ValueError):
    body = None
if code != "201" or not isinstance(body, dict):
    print(f"hex-publish: FAIL: hex.pm answered {code}: {body!r}")
    sys.exit(1)
checksum = body.get("checksum") or (body.get("release") or {}).get("checksum")
if checksum != sha:
    print(f"hex-publish: FAIL: hex.pm names checksum {checksum!r}, the reviewed file is {sha}")
    sys.exit(1)
kind = body.get("kind") or "release"
print(f"hex-publish: PASS: hex.pm accepted it ({kind}), checksum {checksum} (the reviewed file's SHA-256)")
PY
