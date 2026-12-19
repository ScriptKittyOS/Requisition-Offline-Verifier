#!/bin/sh
# SPDX-License-Identifier: Apache-2.0
# Copyright 2026 Sudo Apt Holdings LLC (Script Kitty OS & Labs)
# What a pass says, checked on the two signed records in record/. A pass prints one fixed sentence after its verdict:
# it shows the bytes were signed under the key supplied, and it is not permission to act. The deadline a record signs
# (a decision's, and a statement's, each in its own words) is reported
# as what the record says; it is compared with a time only when one is given (--at), and the exit status is the same
# whether that time is inside the record's window or years after it. The same record given twice gets the same answer.
# An argument a verifier does not take is a usage error, never skipped.
# Offline. Leaves this folder untouched; the one changed copy is made in a temporary directory removed at the end.
# Usage: sh pass-test.sh        Exit status 0 only if every case is as expected.
set -u
here=$(cd "$(dirname "$0")" && pwd) || exit 2
work=$(mktemp -d) || exit 2
trap 'rm -r "$work"' EXIT
bad=0
sentence='A pass shows these bytes were signed under the key you supplied. It is not permission to act. Whether an action may run is decided by the issuing system when it runs.'

verify() {  # $1 = folder holding record/ and verifier/, $2 = record name, the rest = further flags
  folder=$1; record=$2; shift 2
  python3 -I "$folder/verifier/verify_offline.py" \
    --arguments "$folder/record/arguments.json" --act-type payments.refund_send \
    --record "$folder/record/$record.json" --registry "$folder/record/public-keys.json" \
    --lab-verify "$folder/verifier/lab-verify" \
    --accept-signer kms --require-pq "$@"
}

after_sentence() {  # the lines that follow the line that is exactly the sentence; "NO SENTENCE" when no line is
  awk -v s="$sentence" 'found { print } $0 == s { found = 1 } END { if (!found) print "NO SENTENCE" }' "$1"
}

echoed() {  # the same lines in lab-verify's own answer, which verify_offline.py prints unchanged behind "  | "
  awk -v s="  | $sentence" 'found && !/^  \|/ { exit } found && /^  \| ./ && !/^  \| verdict_code: / { print substr($0, 5) }
    $0 == s { found = 1 } END { if (!found) print "NO SENTENCE" }' "$1"
}

run_case() {  # $1 = name, $2 = record, $3 = expected exit status, $4 = expected lines after the sentence, the rest = flags
  name=$1; record=$2; want_status=$3; want_lines=$4; shift 4
  verify "$here" "$record" "$@" > "$work/output.txt" 2>&1; got_status=$?
  got_lines=$(after_sentence "$work/output.txt")
  # on a pass lab-verify's own answer must end with the same lines: the time given reached it and it compared the same
  if [ "$want_status" = 0 ]; then got_echo=$(echoed "$work/output.txt"); else got_echo=$want_lines; fi
  if [ "$got_status" = "$want_status" ] && [ "$got_lines" = "$want_lines" ] && [ "$got_echo" = "$want_lines" ]; then echo "ok          $name"
  else echo "UNEXPECTED  $name -> exit $got_status (expected $want_status), after the sentence:"; echo "$got_lines"
    echo "and after the sentence in lab-verify's own answer:"; echo "$got_echo"; bad=1; fi
}

until='This decision allowed execution until 2026-11-13T15:57:48Z.'
run_case "the decision, no time given: its signed deadline is reported and nothing is compared" decision 0 "$until
No time was compared."
run_case "one second before the decision was made: closed, and still a pass" decision 0 "$until
At 2026-11-13T15:56:47Z the window was closed (it opened at 2026-11-13T15:56:48Z)." --at 2026-11-13T15:56:47Z
run_case "at the instant the decision was made: open" decision 0 "$until
At 2026-11-13T15:56:48Z the window was open (from 2026-11-13T15:56:48Z, until 2026-11-13T15:57:48Z)." --at 2026-11-13T15:56:48Z
run_case "one second before the deadline: open" decision 0 "$until
At 2026-11-13T15:57:47Z the window was open (from 2026-11-13T15:56:48Z, until 2026-11-13T15:57:48Z)." --at 2026-11-13T15:57:47Z
run_case "at the deadline: closed, and still a pass" decision 0 "$until
At 2026-11-13T15:57:48Z the window was closed (it ended at 2026-11-13T15:57:48Z)." --at 2026-11-13T15:57:48Z
run_case "years after the deadline: an expired decision is still a valid record" decision 0 "$until
At 2030-01-01T00:00:00Z the window was closed (it ended at 2026-11-13T15:57:48Z)." --at 2030-01-01T00:00:00Z
run_case "the statement, no time given: its signed exp is reported" statement 0 "This statement was valid until 2026-11-13T16:01:38Z.
No time was compared."
run_case "the statement at its exp: closed, and still a pass" statement 0 "This statement was valid until 2026-11-13T16:01:38Z.
At 2026-11-13T16:01:38Z the window was closed (it ended at 2026-11-13T16:01:38Z)." --at 2026-11-13T16:01:38Z
run_case "a time with an offset is a usage error, and nothing passes" decision 2 "NO SENTENCE" --at 2026-11-13T15:57:48+00:00
run_case "30 February is a usage error, and nothing passes" decision 2 "NO SENTENCE" --at 2026-02-30T00:00:00Z
run_case "a flag one letter longer than --at is a usage error: no argument is skipped" decision 2 "NO SENTENCE" --att 2026-11-13T15:57:00Z
run_case "a value with no flag before it is a usage error, and nothing passes" decision 2 "NO SENTENCE" 2026-11-13T15:57:00Z

# The receipt verifier alone, on the decision's Ed25519 envelope with its co-signature beside it: it passes, and an
# argument it does not take is a usage error. A verifier that skipped "--att TIME" would pass and compare nothing, in
# silence. The key file pins ML-DSA-87 keys and the receipt verifier checks no ML-DSA-87 signature, so it is told
# that the relying party accepts the Ed25519 signature alone (--allow-classical-only); verify_offline.py, above, is
# the check of both signatures.
python3 -I -c 'import json, sys
r = json.load(open(sys.argv[1]))
json.dump(dict(r["decision"], cosignature=r["cosignature"]), open(sys.argv[2], "w"))' "$here/record/decision.json" "$work/envelope.json" || exit 2
receipt() { python3 -I "$here/verifier/verify_receipt.py" --receipt "$work/envelope.json" --registry "$here/record/public-keys.json" --allow-classical-only "$@"; }
receipt > "$work/output.txt" 2>&1; plain=$?
receipt --att 2026-11-13T15:57:00Z > "$work/unknown.txt" 2>&1; unknown=$?
if [ "$plain" = 0 ] && grep -q -x -F "$sentence" "$work/output.txt" && [ "$unknown" = 2 ] && ! grep -q -x -F "$sentence" "$work/unknown.txt"
then echo "ok          verify_receipt.py alone: a pass, and with an argument it does not take a usage error and no pass"
else echo "UNEXPECTED  verify_receipt.py alone -> exit $plain, and with an argument it does not take exit $unknown (expected 0 and 2)"; bad=1; fi

# Replay protection is not the verifier's: the same valid decision record presented twice gives the same pass, the
# same lines and the same exit status.
verify "$here" decision > "$work/first.txt" 2>&1; first=$?
verify "$here" decision > "$work/second.txt" 2>&1; second=$?
if [ "$first" = 0 ] && [ "$second" = 0 ] && cmp -s "$work/first.txt" "$work/second.txt" && grep -q -x -F "$sentence" "$work/first.txt"
then echo "ok          the same decision presented twice: the same pass, the same lines, the same exit status"
else echo "UNEXPECTED  the same decision presented twice -> exit $first, then $second"; bad=1; fi

# A record that does not verify prints no line that is the sentence.
mkdir "$work/changed" && cp -R "$here/record" "$here/verifier" "$work/changed/" || exit 2
(cd "$work/changed" && python3 -I -c 'import json
r = json.load(open("record/decision.json")); p = r["decision"]["signed_payload"]
r["decision"]["signed_payload"] = p.replace("allow", "deny ", 1); json.dump(r, open("record/decision.json", "w"))') || exit 2
verify "$work/changed" decision > "$work/output.txt" 2>&1; got_status=$?
if [ "$got_status" != 0 ] && [ "$(after_sentence "$work/output.txt")" = "NO SENTENCE" ] && ! grep -q -x -F "$sentence" "$work/output.txt"
then echo "ok          one word changed in the signed payload of the decision: no pass, and no sentence"
else echo "UNEXPECTED  one word changed in the signed payload of the decision -> exit $got_status"; bad=1; fi

# THE INSTANT OF VERIFICATION IS NAMED: a record of version 1 the issuing system wrote (conformance/cases/m-nss/, a
# statement under the floor nss), under its key file with the key's signing ending on 2027-06-01 and its verification
# on 2028-01-01, so the verdict depends on the instant the key rule is judged at. Every pass and every key rule
# refusal names that instant and where it came from (--at, or this machine's clock). A pass never says that no time
# was compared: given --at, the statement's own window is compared at that instant; with no --at, the pass says that
# no execution window was compared.
v1=$here/conformance/cases/m-nss
python3 -I -c 'import json, sys
keys = json.load(open(sys.argv[1]))
for entry in keys["entries"]:
    entry["sign_until"], entry["verify_until"] = "2027-06-01T00:00:00Z", "2028-01-01T00:00:00Z"
json.dump(keys, open(sys.argv[2], "w"))' "$v1/keys.json" "$work/keys-v1.json" || exit 2
v1_case() {  # $1 = name, $2 = key file, $3 = expected exit status, $4 = a pattern a line must match, $5 = the window
  # line a pass must print (fixed text), the rest = flags
  name=$1; keys=$2; want_status=$3; want_line=$4; want_window=$5; shift 5
  python3 -I "$here/verifier/verify_receipt.py" --receipt "$v1/records/statement.json" --registry "$keys" \
    --floor nss "$@" > "$work/output.txt" 2>&1; got_status=$?
  if [ "$got_status" = "$want_status" ] && grep -q -E "$want_line" "$work/output.txt" \
      && { [ "$want_status" != 0 ] || { grep -q -x -F "$want_window" "$work/output.txt" \
           && ! grep -q -F "No time was compared" "$work/output.txt"; }; }
  then echo "ok          $name"
  else echo "UNEXPECTED  $name -> exit $got_status (expected $want_status):"; cat "$work/output.txt"; bad=1; fi
}
# the end of the statement's own window: its signed `exp`, read from the record (so a record written again names its own)
window_end=$(python3 -I -c 'import json, re, sys
signed = json.load(open(sys.argv[1]))["signed_payload"]
print(re.search(r"\"exp\":\"([^\"]+)\"", signed if isinstance(signed, str) else json.dumps(signed)).group(1))' "$v1/records/statement.json") || exit 2
v1_case "a record of version 1 before its key's verification ends: the pass names the instant given" \
  "$work/keys-v1.json" 0 '^key rule judged at 2027-01-01T00:00:00Z \(from --at\)' \
  "At 2027-01-01T00:00:00Z the window was closed (it ended at $window_end)." --at 2027-01-01T00:00:00Z
v1_case "a record of version 1 after its key's verification ends: the refusal names the instant given" \
  "$work/keys-v1.json" 5 'key rule judged at 2029-01-01T00:00:00Z \(from --at\)' "" --at 2029-01-01T00:00:00Z
v1_case "a record of version 1 with no time given: the pass names this machine's clock" \
  "$v1/keys.json" 0 '^key rule judged at [0-9]{4}-[0-9]{2}-[0-9]{2}T[0-9]{2}:[0-9]{2}:[0-9]{2}Z \(from this machine.s clock\)' \
  "No execution window was compared."
# lab-verify's "signed verdict" line names a verdict for a decision of version 1 only: the window ledger's refusal signs
# the verdict refuse, which allows or denies no act, and its line says it is not a decision.
act=$(python3 -I -c 'import json, sys; print(json.load(open(sys.argv[1]))["act_hash"])' "$v1/world.json") || exit 2
lab_case() {  # $1 = name, $2 = record, $3 = the line expected
  python3 -I "$here/verifier/lab-verify" --receipt "$v1/records/$2.json" --registry "$v1/keys.json" --floor nss \
    --act-hash "$act" > "$work/output.txt" 2>&1; got_status=$?
  if [ "$got_status" = 0 ] && grep -q -x -F "$3" "$work/output.txt"; then echo "ok          $1"
  else echo "UNEXPECTED  $1 -> exit $got_status:"; cat "$work/output.txt"; bad=1; fi
}
lab_case "the window ledger's refusal of version 1: lab-verify names no verdict" refusal \
  "signed verdict: none (a requisition.refusal.v1, not a decision)"
lab_case "an allow decision of version 1: lab-verify names its verdict" decision_allow \
  "signed verdict: allow (the record's own; the exit code does not tell an allow from a deny)"

if [ "$bad" -eq 0 ]; then echo "RESULT: PASS (every case as expected)"; else echo "RESULT: FAIL (at least one case was not as expected)"; fi
exit "$bad"
