#!/bin/sh
# SPDX-License-Identifier: Apache-2.0
# Copyright 2026 Sudo Apt Holdings LLC (Script Kitty OS & Labs)
# Runs the conformance corpus (this folder; README.md states it) through this kit's verifiers: the `receipt` rows
# through verifier/verify_receipt.py, the `lab` rows through verifier/lab-verify, the `offline` rows through
# verifier/verify_offline.py with verifier/lab-verify, and the `kit` rows through verify.sh and interop/run-all.sh.
# With HEX_VERIFY set to the Hex package's escript (requisition_receipt_verifier, `mix escript.build` in elixir/), the
# `receipt` rows run through it as well. The runner is tools/conformance_run.py.
# Usage: sh conformance/run.sh [OUT_DIR]     OUT_DIR (new) receives each row's output; default: a new temporary folder.
# Exit 0 only when the corpus is the one MANIFEST.sha256 describes and every row of those surfaces ran and answered as
# cases.json says (its answer, its code by codes.json, its exit); 1 a row answered otherwise (the runner's, or the
# `--without mldsa87` run of tools/derive-needs.py: its exit 1 passes through); 2 OUT_DIR already holds a folder `kit`
# (the runner's usage error passes through); 3 tools/derive-needs.py failed to run (no verdict); 4 the corpus is changed
# (a check of the corpus's own files, the MANIFEST.sha256, or the `needs` marks differ).
# Offline: opens no network connection.
set -u
here=$(cd "$(dirname "$0")" && pwd)
kit=$(dirname "$here")
if [ $# -gt 0 ]; then out=$1; else out=$(mktemp -d)/conformance; fi
# every value of `class` in cases.json is a row of README.md's table "The classes", and every row of it is a class some
# row has: a class that goes undefined (or a definition no row tests) is a corpus that is not the one described (exit 4)
python3 -I - "$here" <<'PY' || exit 4
import json, os, sys
here = sys.argv[1]
rows = json.load(open(os.path.join(here, "cases.json"), encoding="utf-8"))["cases"]
parts = open(os.path.join(here, "README.md"), encoding="utf-8").read().split("\n## The classes\n")
lines = [l for l in parts[1].split("\n## ", 1)[0].splitlines() if l.startswith("| `")] if len(parts) == 2 else []
defined = [l.split("`")[1] for l in lines]
used = {r["class"] for r in rows}
if len(parts) != 2 or len(defined) != len(set(defined)) or used != set(defined) or \
        not all(l.split("|")[2].strip() for l in lines):
    print("the corpus README does not define each class once: undefined %s, unused %s"
          % (sorted(used - set(defined)), sorted(set(defined) - used)))
    sys.exit(1)
PY
# every verdict code the kit's README names is a row of codes.json, and the README's list of each verifier's codes is
# exactly the table's rows that name it; every other name of a code's shape there is a member of a record (declared)
python3 -I - "$here" "$kit/README.md" <<'PY' || exit 4
import json, os, re, sys
table = json.load(open(os.path.join(sys.argv[1], "codes.json"), encoding="utf-8"))["codes"]
codes = {r["code"]: set(r["printed_by"]) for r in table}
readme = open(sys.argv[2], encoding="utf-8").read()
members = {"act_hash_alg", "caller_id", "chain_scope", "decided_at", "display_projection_digest", "exec_not_after",
           "grant_id", "leaf_hash", "not_after", "occurred_at", "previous_hash", "receipt_hash", "receipt_type",
           "request_id", "requisition_receipt_verifier", "schema_version", "signed_payload", "statement_id"}
bad = []
listed = {}
for line in readme.splitlines():
    m = re.match(r"- `(receipt|lab|offline)` \(.*?\): (.*)\.$", line)
    if m:
        listed[m.group(1)] = set(re.findall(r"`([a-z0-9_]+)`", m.group(2)))
for checker in ("receipt", "lab", "offline"):
    if listed.get(checker) != {c for c, by in codes.items() if checker in by}:
        bad.append("the README's list of %s codes is not the table's" % checker)
names = set(re.findall(r"`([a-z][a-z0-9]*(?:_[a-z0-9]+)+)`", readme))
bad += ["the README names %s, neither a code of the table nor a declared member" % n for n in sorted(names - set(codes) - members)]
bad += ["a declared member the README no longer names: %s" % n for n in sorted(members - names)]
if bad:
    print("\n".join(bad))
    sys.exit(1)
PY
# COUNTS IN PROSE: every count of the corpus the kit's README.md, CHANGELOG.md and PROVENANCE.md state ("N cases" on a
# line that names the conformance corpus or its folder) is the count of cases.json. Of CHANGELOG.md the newest section
# alone is read: an entry of a published release stays as it was published, with the count of its own corpus
python3 -I - "$here" "$kit" <<'PY' || exit 4
import json, os, re, sys
here, kit = sys.argv[1:]
rows = json.load(open(os.path.join(here, "cases.json"), encoding="utf-8"))["cases"]
found, wrong = 0, []
for name in ("README.md", "CHANGELOG.md", "PROVENANCE.md"):
    text = open(os.path.join(kit, name), encoding="utf-8").read()
    if name == "CHANGELOG.md":
        first = text.find("\n## ")
        later = text.find("\n## ", first + 1)
        text = text if later == -1 else text[:later]
    for line in text.splitlines():
        if "conformance corpus" not in line and "conformance/" not in line:
            continue
        for m in re.finditer(r"(\d[\d,]*)\s+cases\b", line):
            found += 1
            if int(m.group(1).replace(",", "")) != len(rows):
                wrong.append("%s: %r (the corpus has %d cases)" % (name, " ".join(m.group(0).split()), len(rows)))
if not found or wrong:
    print("\n".join(wrong) or "no count of the corpus found in the kit's texts: the pattern no longer reads them")
    sys.exit(1)
PY
# the `needs` marks are derived, never written by hand (tools/derive-needs.py): they and the reference receipt verifier's
# run without its vendored ML-DSA-87 file (--without mldsa87) are checked here
python3 -I "$kit/tools/derive-needs.py" --corpus "$here" --check
derived=$?
case $derived in
  0) ;;
  1) exit 1 ;;
  4) exit 4 ;;
  *) echo "conformance: tools/derive-needs.py exited $derived: it gave no verdict on the corpus" >&2; exit 3 ;;
esac
python3 -I "$kit/tools/conformance_run.py" --corpus "$here" --out "$out/kit" \
  --receipt "$kit/verifier/verify_receipt.py" --lab "$kit/verifier/lab-verify" --lab-helper verify_receipt.py \
  --offline "$kit/verifier/verify_offline.py" --offline-lab "$kit/verifier/lab-verify" --kit "$kit"
status=$?
if [ -n "${HEX_VERIFY:-}" ]; then
  python3 -I "$kit/tools/conformance_run.py" --corpus "$here" --out "$out/hex" --receipt "$HEX_VERIFY" || status=1
fi
echo "output: $out"
exit "$status"
