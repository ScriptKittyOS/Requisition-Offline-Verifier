#!/bin/sh
# SPDX-License-Identifier: Apache-2.0
# Copyright 2026 Sudo Apt Holdings LLC (Script Kitty OS & Labs)
# Verifies the signed statement and the signed decision in record/, and that they are the statement and the decision
# of one act: the statement file must hold a statement record, the decision file a decision record whose signed
# statement_id is the statement's receipt_hash. Offline: opens no network connection.
# Usage: sh verify.sh        Exit status 0 only if both records pass.
set -u
cd "$(dirname "$0")" || exit 2
run() {
  name=$1
  shift
  python3 -I verifier/verify_offline.py \
    --arguments record/arguments.json --act-type payments.refund_send \
    --record "record/$name.json" --registry record/public-keys.json \
    --lab-verify verifier/lab-verify \
    --accept-signer kms --require-pq "$@"
}
# a member of the record file's signed bytes, read only after verify_offline.py passed the record (it checked that
# receipt_hash is the SHA-256 of those bytes and that they are read by the reading rule)
signed() {
  python3 -I -c 'import json, sys
record = json.load(open(sys.argv[1], encoding="utf-8"))[sys.argv[2]]
value = record["receipt_hash"] if sys.argv[3] == "receipt_hash" else json.loads(record["signed_payload"])["metadata"][sys.argv[3]]
print(value)' "record/$1.json" "$1" "$2"
}
status=0
echo "######## record/statement.json"
run statement --expect-receipt-type requisition.lab.statement.v0 || status=1
echo
statement_id=""
[ "$status" -eq 0 ] && statement_id=$(signed statement receipt_hash) || status=1
echo "######## record/decision.json"
if [ -n "$statement_id" ]; then
  run decision --expect-receipt-type requisition.lab.decision.v0 --expect-statement-id "$statement_id" || status=1
else
  echo "not run: the statement did not pass, so the decision has no statement to be bound to"
  status=1
fi
echo
if [ "$status" -eq 0 ]; then
  verdict=$(signed decision verdict) || verdict="(not read)"
  echo "RESULT: PASS (the statement and the decision verify; the decision's signed verdict is $verdict)"
else
  echo "RESULT: FAIL (at least one record did not verify)"
fi
exit "$status"
