#!/usr/bin/env bash
# SPDX-License-Identifier: Apache-2.0
# Copyright 2026 Sudo Apt Holdings LLC (Script Kitty OS & Labs)
# Writes the kit archive of the tag object TAG_OBJECT (its 40-digit id, as the release workflow resolved the tag once),
# Requisition-Offline-Verifier-VERSION.tar.gz, into OUT (an existing folder), and checks
# what it holds. Fails closed: exit 0 only when, unpacked into a new folder, the archive holds exactly the files that
# SHA256SUMS names plus SHA256SUMS itself, and `sha256sum -c SHA256SUMS` passes there.
# The archive's bytes are not in RELEASE-SHA256SUMS: the archive holds RELEASE-SHA256SUMS, so its digest cannot be
# written in it. It is checked by its contents instead (above, against SHA256SUMS, which the signed tag covers), and its
# digest is listed in the release's ALL-ASSETS.sha256 and in the build attestation.
# Usage: kit-archive.sh TAG_OBJECT VERSION OUT
set -euo pipefail
[ "$#" = 3 ] || { echo "usage: kit-archive.sh TAG_OBJECT VERSION OUT" >&2; exit 2; }
[[ "$1" =~ ^[0-9a-f]{40}$ ]] || { echo "kit-archive.sh: '$1' is not a 40-digit lower-case object id" >&2; exit 2; }
tag_object=$1
version=$2
out=$(cd "$3" && pwd)
fail() { echo "kit-archive: FAIL: $*" >&2; exit 1; }
root=$(git rev-parse --show-toplevel)
[ "$(git -C "$root" cat-file -t "$tag_object" 2>/dev/null)" = tag ] || fail "$tag_object is not a tag object"
name="Requisition-Offline-Verifier-$version"
archive="$out/$name.tar.gz"
[ ! -e "$archive" ] || fail "$archive already exists"
git -C "$root" archive --format=tar --prefix="$name/" "$tag_object^{commit}" | gzip -n -9 > "$archive"
check=$(mktemp -d "${RUNNER_TEMP:-$out/..}/kit-archive-check.XXXXXX")
trap 'rm -rf "$check"' EXIT
tar -x -z -f "$archive" -C "$check"
cd "$check/$name" || fail "the archive has no folder $name/"
[ -f SHA256SUMS ] || fail "the archive holds no SHA256SUMS"
listed=$( (awk '{print $2}' SHA256SUMS; echo SHA256SUMS) | LC_ALL=C sort)
held=$(find . -type f -printf '%P\n' | LC_ALL=C sort)
if [ "$listed" != "$held" ]; then
  diff <(printf '%s\n' "$listed") <(printf '%s\n' "$held") >&2 || true
  fail "the archive's files are not the files SHA256SUMS names (< listed only, > held only)"
fi
sha256sum --strict --quiet --check SHA256SUMS || fail "a file in the archive is not the one SHA256SUMS names"
echo "kit-archive: PASS: $name.tar.gz holds the $(printf '%s\n' "$listed" | wc -l) files SHA256SUMS names, each equal"
