#!/bin/sh
# SPDX-License-Identifier: Apache-2.0
# Copyright 2026 Sudo Apt Holdings LLC (Script Kitty OS & Labs)
# Negative tests. Each case copies this folder, changes one thing, and expects verify.sh to FAIL (and, where a case
# names it, to name the refusal's code). Then two checks of what the scripts ask for: the checks verify.sh asks
# verifier/verify_offline.py to make (a stand-in records its arguments), and interop/run-all.sh refusing a verifier
# that reports fewer cases than the cases file holds (a stand-in for the mldsa-py verifier). Last, lab-verify running
# the verify_receipt.py bytes it checked when the file is swapped after the check.
# Offline. Leaves this folder untouched; works in a temporary directory that is removed at the end.
# Usage: sh tamper-test.sh        Exit status 0 only if the untouched copy passes and every tampered copy fails.
set -u
here=$(cd "$(dirname "$0")" && pwd) || exit 2
work=$(mktemp -d) || exit 2
trap 'rm -r "$work"' EXIT
bad=0

run_case() {  # $1 = name, $2 = expected outcome (passed|failed), $3 = python edit (may be empty), $4 = a line the
              # output must hold (may be absent)
  dir="$work/$1"
  mkdir "$dir" && cp -R "$here/record" "$here/verifier" "$here/verify.sh" "$dir/" || exit 2
  if [ -n "$3" ]; then (cd "$dir" && python3 -I -c "$3") || exit 2; fi
  if sh "$dir/verify.sh" > "$dir/output.txt" 2>&1; then got=passed; else got=failed; fi
  if [ "$got" = "$2" ] && { [ -z "${4:-}" ] || grep -qxF "$4" "$dir/output.txt"; }; then
    echo "ok          $1 -> verification ${got}, as expected${4:+ ($4)}"
  else echo "UNEXPECTED  $1 -> verification ${got}, expected $2${4:+ with the line: $4}"; bad=1; fi
}

edit_json='import json,base64
def load(p): return json.load(open(p))
def save(p,o): json.dump(o,open(p,"w"))
def flip(b64,i):
    raw=bytearray(base64.b64decode(b64)); raw[i]^=1; return base64.b64encode(bytes(raw)).decode()
'

run_case "untouched copy" passed ""
run_case "amount changed by one minor unit" failed "$edit_json
a=load('record/arguments.json'); a['args']['amount_minor']+=1; save('record/arguments.json',a)"
run_case "one bit flipped in the Ed25519 signature of the decision" failed "$edit_json
r=load('record/decision.json'); r['decision']['signature']=flip(r['decision']['signature'],10); save('record/decision.json',r)"
run_case "one bit flipped in the ML-DSA-87 signature of the decision" failed "$edit_json
r=load('record/decision.json'); r['cosignature']['signature']=flip(r['cosignature']['signature'],100); save('record/decision.json',r)"
run_case "one bit flipped in the Ed25519 signature of the statement" failed "$edit_json
r=load('record/statement.json'); r['statement']['signature']=flip(r['statement']['signature'],10); save('record/statement.json',r)"
run_case "one character changed in the signed payload of the decision" failed "$edit_json
r=load('record/decision.json'); p=r['decision']['signed_payload']; r['decision']['signed_payload']=p.replace('allow','deny ',1) if 'allow' in p else p[:-2]+'x'+p[-1]; save('record/decision.json',r)"
run_case "Ed25519 public key replaced by another valid key" failed "$edit_json
k=load('record/public-keys.json'); e=k['entries']; t=[x for x in e if x['signer']=='kms' and x['algorithm']=='ed25519'][0]; o=[x for x in e if x['signer']!='kms' and x['algorithm']=='ed25519'][0]
t['public_key']=o['public_key']; t['public_key_fingerprint']=o['public_key_fingerprint']; save('record/public-keys.json',k)"
run_case "Ed25519 public key replaced by the identity point, signature forged to match" failed "$edit_json
import hashlib
k=load('record/public-keys.json'); t=[x for x in k['entries'] if x['signer']=='kms' and x['algorithm']=='ed25519'][0]
ident=bytes([1])+bytes(31); t['public_key']=base64.b64encode(ident).decode(); t['public_key_fingerprint']=hashlib.sha256(ident).hexdigest(); save('record/public-keys.json',k)
B=bytes.fromhex('5866666666666666666666666666666666666666666666666666666666666666')
r=load('record/decision.json'); r['decision']['signature']=base64.b64encode(B+bytes([1])+bytes(31)).decode(); save('record/decision.json',r)"
run_case "ML-DSA-87 co-signature removed from the decision" failed "$edit_json
r=load('record/decision.json'); del r['cosignature']; save('record/decision.json',r)"
run_case "the decision given bare, its ML-DSA-87 co-signature beside its four fields" passed "$edit_json
r=load('record/decision.json'); save('record/decision.json',dict(r['decision'],cosignature=r['cosignature']))"
run_case "the decision given bare, a co-signature over other bytes beside its four fields" failed "$edit_json
r=load('record/decision.json'); c=dict(r['cosignature'],signed_payload='not the record')
save('record/decision.json',dict(r['decision'],cosignature=c))" "verdict_code: cosignature_invalid"
run_case "the decision's ML-DSA-87 co-signature inside its own four fields, none beside it" passed "$edit_json
r=load('record/decision.json'); save('record/decision.json',{'decision':dict(r['decision'],cosignature=r['cosignature'])})"
run_case "a co-signature over other bytes inside the decision's four fields, the genuine one beside it" failed "$edit_json
r=load('record/decision.json'); c=dict(r['cosignature'],signature=flip(r['cosignature']['signature'],100))
r['decision']['cosignature']=c; save('record/decision.json',r)" "verdict: USAGE (an input is not read; nothing was judged)"
run_case "the statement copied over the decision" failed "$edit_json
save('record/decision.json',load('record/statement.json'))" "verdict_code: receipt_type_unexpected"
run_case "the decision given as the statement" failed "$edit_json
d=load('record/decision.json'); save('record/statement.json',{'statement':d['decision'],'cosignature':d['cosignature']})" \
  "verdict_code: receipt_type_unexpected"

# what verify.sh asks verifier/verify_offline.py to check: a stand-in records its arguments and passes
dir="$work/the checks verify.sh asks for"
mkdir "$dir" && cp -R "$here/record" "$here/verifier" "$here/verify.sh" "$dir/" || exit 2
printf '%s\n' 'import sys' 'open(sys.argv[0] + ".calls", "a").write(" ".join(sys.argv[1:]) + "\n")' 'print("verdict: PASS (stand-in)")' \
  > "$dir/verifier/verify_offline.py"
sh "$dir/verify.sh" > "$dir/output.txt" 2>&1
statement_id=$(python3 -I -c 'import json,sys; print(json.load(open(sys.argv[1]))["statement"]["receipt_hash"])' "$dir/record/statement.json")
calls="$dir/verifier/verify_offline.py.calls"
if [ "$(wc -l < "$calls")" -eq 2 ] \
   && sed -n 1p "$calls" | grep -q -- "--record record/statement.json .* --expect-receipt-type requisition.lab.statement.v0\$" \
   && sed -n 2p "$calls" | grep -q -- "--record record/decision.json .* --expect-receipt-type requisition.lab.decision.v0 --expect-statement-id $statement_id\$"; then
  echo "ok          verify.sh asks for the statement's type, the decision's type and the decision's statement_id"
else echo "UNEXPECTED  verify.sh did not ask for every binding check: $(tr '\n' '|' < "$calls")"; bad=1; fi

# interop/run-all.sh: a verifier that reports fewer cases than the cases file holds is a failure, never agreement
for reported in 260 259; do
  dir="$work/run-all with a verifier reporting $reported cases"
  mkdir "$dir" && cp -R "$here/record" "$here/interop" "$dir/" || exit 2
  printf '%s\n' "print('stand-in: $reported cases, 0 disagree with the expected result []')" > "$dir/interop/verifiers/mldsa-py/verify.py"
  if sh "$dir/interop/run-all.sh" > "$dir/output.txt" 2>&1; then got=0; else got=1; fi
  want=$([ "$reported" -eq 260 ] && echo 0 || echo 1)
  if [ "$got" -eq "$want" ]; then echo "ok          interop/run-all.sh with a verifier reporting $reported of 260 cases -> exit $got, as expected"
  else echo "UNEXPECTED  interop/run-all.sh with a verifier reporting $reported of 260 cases -> exit $got, expected $want"; bad=1; fi
done

# lab-verify runs the verify_receipt.py bytes its pin check read: a file put there after the check (a swap during the run)
# is never run, and the run never names the kit's file. lab-verify's own functions run in one Python process whose
# subprocess.run puts a stand-in that prints SWAPPED VERIFIER RAN and exits 0 at verifier/verify_receipt.py, right after
# the pin check and again just before the run. The file that runs is a private copy: mode 0600, in a folder of mode 0700.
dir="$work/a verify_receipt.py swapped in after lab-verify's pin check"
mkdir "$dir" && cp -R "$here/verifier" "$dir/" || exit 2
printf '%s\n' 'import sys' 'print("SWAPPED VERIFIER RAN")' 'sys.exit(0)' > "$dir/swapped.py"
python3 -I -c '
import os, runpy, subprocess, sys
script, target, swapped = sys.argv[1:4]
ns = runpy.run_path(script, run_name="swap_check")
real_run, seen, modes = subprocess.run, [], []
def swap():
    with open(swapped, "rb") as source, open(target + ".swap", "wb") as out:
        out.write(source.read())
    os.replace(target + ".swap", target)
def swapping_run(argv, *args, **kwargs):
    seen.append([str(a) for a in argv])
    modes.append("%o %o" % (os.stat(argv[2]).st_mode & 0o777, os.stat(os.path.dirname(argv[2])).st_mode & 0o777))
    swap()
    return real_run(argv, *args, **kwargs)
subprocess.run = swapping_run
ns["check_helper_pin"]()
swap()
rc, out, err = ns["run_verifier"](b"{\"not\": \"a record\"}", b"{\"entries\": []}")
sys.stdout.write(out.decode("utf-8", "replace"))
names = any(os.path.realpath(a) == os.path.realpath(target) for argv in seen for a in argv)
print("runs %d rc %d names the kit file %s modes %s" % (len(seen), rc, names, ",".join(modes)))
' "$dir/verifier/lab-verify" "$dir/verifier/verify_receipt.py" "$dir/swapped.py" > "$dir/output.txt" 2>&1
if grep -qxF "runs 1 rc 2 names the kit file False modes 600 700" "$dir/output.txt" && ! grep -q "SWAPPED VERIFIER RAN" "$dir/output.txt"; then
  echo "ok          lab-verify with verify_receipt.py swapped after its pin check -> the checked bytes ran (exit 2), as expected"
else echo "UNEXPECTED  lab-verify with verify_receipt.py swapped after its pin check: $(tr '\n' '|' < "$dir/output.txt")"; bad=1; fi

# the words of a refusal: a statement of version 1 that lacks one member of the authority group is refused with the
# text that names the member (the verdict code alone cannot tell this refusal from the next check's)
if python3 -I -c '
import runpy, sys
ns = runpy.run_path(sys.argv[1], run_name="detail_check")
group = ns["V1_GROUP"]
for gone in group:
    said = ns["v1_authority_fault"]({"receipt_type": "requisition.statement.v1"}, {n: 0 for n in group if n != gone})
    assert said.endswith("and it lacks " + gone), (gone, said)
print("a statement lacking each of the %d members of the authority group is refused naming it" % len(group))
' "$here/verifier/verify_receipt.py" > "$work/detail.txt" 2>&1; then
  echo "ok          a statement that lacks one member of the authority group -> the refusal names that member, as expected"
else echo "UNEXPECTED  a statement that lacks one member of the authority group: $(tr '\n' '|' < "$work/detail.txt")"; bad=1; fi

# a `needs` mark of the conformance corpus is derived, never written by hand: a copy whose cases.json carries a mark the
# reference verifier's answers do not give (its MANIFEST.sha256 line made again, so the corpus is otherwise whole) is refused
# by conformance/run.sh (exit 4), naming derive-needs
dir="$work/needs-mark"
mkdir "$dir" && cp -R "$here/conformance" "$here/tools" "$here/verifier" "$here/interop" "$here/record" "$here/verify.sh" "$here/README.md" "$here/CHANGELOG.md" "$here/PROVENANCE.md" "$dir/" || exit 2
(cd "$dir/conformance" && python3 -I -c '
import hashlib, json
t = json.load(open("cases.json"))
row = [r for r in t["cases"] if r["surface"] == "receipt" and not r.get("needs")][0]
row["needs"] = ["mldsa87"]
data = (json.dumps(t, indent=1, sort_keys=True, ensure_ascii=True) + "\n").encode()
open("cases.json", "wb").write(data)
lines = [l for l in open("MANIFEST.sha256").read().splitlines() if not l.endswith("  cases.json")]
lines.append(hashlib.sha256(data).hexdigest() + "  cases.json")
open("MANIFEST.sha256", "w").write("".join(l + "\n" for l in sorted(lines, key=lambda l: l.split("  ", 1)[1])))
') || exit 2
sh "$dir/conformance/run.sh" "$dir/out" > "$dir/output.txt" 2>&1
status=$?
if [ "$status" -eq 4 ] && grep -q '^derive-needs: cases.json marks differ from the derivation' "$dir/output.txt"; then
  echo "ok          a needs mark written by hand into cases.json -> conformance/run.sh refuses it (exit 4), as expected"
else echo "UNEXPECTED  a needs mark written by hand: exit $status, $(tail -3 "$dir/output.txt" | tr '\n' '|')"; bad=1; fi

# the other two ways to move a `needs` mark, each with its MANIFEST.sha256 line made again so the corpus is otherwise
# whole: a mark removed from a row the reference verifier answers usage, mldsa87_unavailable_in_runtime without its
# vendored file; and needs.json edited (one id dropped). Both are refused by conformance/run.sh (exit 4), naming derive-needs
for variant in remove-mark edit-needs-json; do
  dir="$work/needs-$variant"
  mkdir "$dir" && cp -R "$here/conformance" "$here/tools" "$here/verifier" "$here/interop" "$here/record" "$here/verify.sh" "$here/README.md" "$here/CHANGELOG.md" "$here/PROVENANCE.md" "$dir/" || exit 2
  (cd "$dir/conformance" && python3 -I -c '
import hashlib, json, sys
variant = sys.argv[1]
def remake(name, data):
    open(name, "wb").write(data)
    lines = [l for l in open("MANIFEST.sha256").read().splitlines() if not l.endswith("  " + name)]
    lines.append(hashlib.sha256(data).hexdigest() + "  " + name)
    open("MANIFEST.sha256", "w").write("".join(l + "\n" for l in sorted(lines, key=lambda l: l.split("  ", 1)[1])))
if variant == "remove-mark":
    t = json.load(open("cases.json"))
    row = [r for r in t["cases"] if r["surface"] == "receipt" and r.get("needs")][0]
    del row["needs"]
    remake("cases.json", (json.dumps(t, indent=1, sort_keys=True, ensure_ascii=True) + "\n").encode())
else:
    t = json.load(open("needs.json"))
    t["mldsa87"] = t["mldsa87"][1:]
    remake("needs.json", (json.dumps(t, indent=1, sort_keys=True) + "\n").encode())
' "$variant") || exit 2
  sh "$dir/conformance/run.sh" "$dir/out" > "$dir/output.txt" 2>&1
  status=$?
  if [ "$variant" = remove-mark ]; then said='^derive-needs: cases.json marks differ from the derivation'; what="a needs mark removed from cases.json"
  else said='^derive-needs: needs.json is not the derived list'; what="needs.json edited"; fi
  if [ "$status" -eq 4 ] && grep -q "$said" "$dir/output.txt"; then
    echo "ok          $what -> conformance/run.sh refuses it (exit 4), as expected"
  else echo "UNEXPECTED  $what: exit $status, $(tail -3 "$dir/output.txt" | tr '\n' '|')"; bad=1; fi
done

if [ "$bad" -eq 0 ]; then echo "RESULT: PASS (the untouched copy verifies; every tampered copy is refused)"; else echo "RESULT: FAIL"; fi
exit "$bad"
