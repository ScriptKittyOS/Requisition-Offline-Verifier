#!/bin/sh
# SPDX-License-Identifier: Apache-2.0
# Copyright 2026 Sudo Apt Holdings LLC (Script Kitty OS & Labs)
# Negative tests. Each case copies this folder, changes one thing, and expects verify.sh to FAIL (and, where a case
# names it, to name the refusal's code). Then two checks of what the scripts ask for: the checks verify.sh asks
# verifier/verify_offline.py to make (a stand-in records its arguments), and interop/run-all.sh refusing a verifier
# that reports fewer cases than the cases file holds (a stand-in for the mldsa-py verifier).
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

if [ "$bad" -eq 0 ]; then echo "RESULT: PASS (the untouched copy verifies; every tampered copy is refused)"; else echo "RESULT: FAIL"; fi
exit "$bad"
