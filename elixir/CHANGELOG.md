# Changelog

## 0.5.1

- One match in the code that reads a verifier key (`lib/log_checkpoint.ex`, `vkey/1`, and its source) is written in
  another form with the same meaning: Elixir 1.20 warned about the old form, so `mix compile --warnings-as-errors` failed
  there. No other code changed: the rest of `lib/` and `sources/` is that of 0.5.0.
- `README.md` states what the package needs: Erlang/OTP 27 or later, and to check an ML-DSA-87 signature, as a record of
  version 1 needs, Erlang/OTP 28 or later built on OpenSSL 3.5 or later. It names each Elixir and Erlang/OTP version the tests pass with, and its OpenSSL.
  In 0.5.0 it named no lowest OTP version and did not say that ML-DSA-87 needs that OpenSSL.
- The order of the checks is the same on every runtime, and
  only the ML-DSA-87 step itself answers usage, `mldsa87_unavailable_in_runtime`, on a runtime without ML-DSA-87.
- The suite passes in the pinned container image of the release build (Erlang/OTP 28 on OpenSSL 3.0.20, no ML-DSA-87)
  and on a runtime with ML-DSA-87. In 0.5.0 it failed in the container on 52 of the 546 receipt rows of the corpus: on 50
  whose `needs` marks were wrong (the offline verifier kit's `CHANGELOG.md` says which; the corrected marks are in its
  `conformance/`), and on the 2 rightly marked rows that name `held_after`, where the test expected the held-state
  file a pass writes although, on a runtime without ML-DSA-87, such a row answers usage and nothing is written.
  `test/v1_instant_test.exs` uses the runtime's temporary folder (the package folder is read-only in the container) and
  states the usage answer a pass gives without ML-DSA-87; `test/conformance_test.exs` finds the held-state file of a
  `needs` row as it was; `test/mldsa87_order_test.exs` is new.
- No Hex package of 0.5.0 was published: the release of its tag stopped in this suite.

## 0.5.0

- The log checkpoint of a record of version 1, in the evaluation environment. The command judges the flags of the
  evaluation environment's log checkpoint (`--checkpoint` and the others) for a record of version 1 once the record
  has passed under its floor, as for a record of version 0. Its leaf in the evaluation environment's log is the 48
  bytes of its `receipt_hash`, which must be the SHA-384 of its signed bytes, else `checkpoint_leaf_malformed`.
  Before, those flags with a record of version 1 were a usage error, exit 2. `--key-transition` also reads a key
  change record of the evaluation environment's log in the form of version 1 (signed `receipt_type`
  `requisition.log.key_transition.v1`): the old key's endorsement is over that type. A witness policy for the
  evaluation environment's log that does not read is a usage error, exit 2, before the record of version 1 is judged.
  A record of version 0, and a key change record of version 0, are judged as before.
- A SIGNATURE LINE IS CLOSED TOO. A record of version 1 whose signature line holds a member besides `key_id`,
  `algorithm` and `signature`, or two lines of one `key_id` and `algorithm` (a repeated line included), is
  `envelope_malformed`. Before, such a record passed: the member rode with the record unsigned.
- THE LOG'S KEY CHANGES (`CHECKPOINTS.md`, "Key changes"). `--key-transition` also takes the log's list of
  its key changes (a JSON array). A log key has one successor: two changes from one key are `checkpoint_key_fork`; the
  changes are followed from the key you start from and only the last key of the chain signs the checkpoint, a key the
  chain replaced signs nothing (`checkpoint_no_trusted_signature`). A held-state file now also names `log_keys`, the
  SHA-384 of the log key(s) that signed the checkpoint it holds (every pass prints and writes them): when it does, the
  chain starts from those keys and the witness policy's log keys are not read, so a refreshed pin list does not change
  the log's key without the log's own endorsed key change. A held-state file without `log_keys` is read as before. The
  pass line `signed by the log key <name>+<id>` gains `, public key SHA-384 <hex>`, and a file written by a pass
  gains the member: a tool that compares the held-state file's bytes sees it.
- THE ENVELOPE OF VERSION 1 IS CLOSED. The command refuses a record of version 1 with any member beside
  `signed_payload`, `receipt_hash` and `signatures` (`envelope_malformed`, exit 1); before, a record that displayed a
  `verdict`, kind, status or sequence of its own beside its signed bytes passed, and only a member `signature` or
  `key_id` of version 0 was refused. A record as the issuing system writes it carries only the three.
- THE FAMILY AND THE AUTHORITY GROUP ARE HELD. For a record of version 1 whose signed `receipt_type` is of the
  `requisition.` namespace, the command now holds the two rules the kit's `lab-verify` holds, after the signatures:
  outside the family, `lab_record_family_unsupported` (exit 5, not judged); an authority group the record format
  refuses, `lab_authority_group_inconsistent` (exit 1). A `receipt_type` that is not text is outside the family. A
  `receipt_type` of another namespace is judged on its signatures alone, as before, and its pass now says that no
  family or authority group rule was judged. Releases 0.4.0 and 0.4.1 pass such records: a pass of theirs judges the
  signatures and the key rule only.
- A VERDICT IS SIGNED BY ITS KIND ONLY. The authority group rule refuses a member `verdict` that the record's kind
  does not sign: a decision signs `allow` or `deny`, a refusal `refuse`, and no other kind signs one
  (`lab_authority_group_inconsistent`).
- THE INSTANT OF VERIFICATION IS NAMED. A record of version 1's verdict depends on the instant its key rule is judged
  at (`key_verification_ended`): every pass and every key rule refusal names it, `key rule judged at <instant> (from
  --at)` or `(from this machine's clock)`, and a pass's window line says `No execution window was compared` where it
  said `No time was compared`. No exit changed.
- A statement of record version 1 (signed `receipt_type` `requisition.statement.v1`) is reported as a statement after a
  pass: "This statement was valid until" its `exp`, and with `--at` whether its window was open, as for a lab
  statement. Before, the pass said the record carries no execution window. No verdict and no exit changed.
- The header of the two source scripts names a Requisition authority receipt (a comment; `SOURCES.md` gives the new
  digests).

## 0.4.1

- The package description and the README's opening name what 0.4.0 checks: records of version 1 (ML-DSA-87 and ECDSA
  P-384), the cutover instant and checkpoints of log version 1. No code changed; every verdict is that of 0.4.0.

## 0.4.0

- RECORDS OF VERSION 1. The command reads a record of version 1: signature lines of ML-DSA-87 and ECDSA P-384 (with
  SHA-384), judged under the floor the relying party gives, `--floor nss` (an ML-DSA-87 signature decides alone) or
  `--floor commercial` (an ML-DSA-87 and an ECDSA P-384 signature, both of which must verify). No `--floor`: usage,
  exit 2, `floor_missing`; another value: usage, `floor_unknown`; nothing is judged. Release 0.3.0 answers usage
  (exit 2) on a record of version 1, and on `--floor`. The new refusals and the key file of version 1 (one trust
  root) are those of `VERDICTS.md`, the same as the kit's `verifier/verify_receipt.py`. ML-DSA-87 and P-384 are
  checked with the runtime's `:crypto`; on an Erlang/OTP without ML-DSA-87 a verdict that needs one is usage, exit 2,
  `mldsa87_unavailable_in_runtime`. A record of version 0 without the new flags is judged as before.
- THE CUTOVER INSTANT. `--pq-required-from TIME` (the form `YYYY-MM-DDTHH:MM:SSZ`, a real day and time, else usage)
  is the relying party's cutover for records of version 0: a record signed at or after it is refused, `pq_missing`,
  unless an ML-DSA-87 co-signature that the record's signed metadata names covers the record's own signed bytes and
  verifies under a key of the key file valid when the record was signed; `--allow-classical-only` does not lift it. A
  record signed before the instant is judged as before. Release 0.3.0 answers usage (exit 2) on the flag.
- CHECKPOINTS OF LOG VERSION 1. A checkpoint whose root line is the base64 of 48 bytes is one of log version 1
  (`CHECKPOINTS.md`, "Log version 1"): an ML-DSA-87 log key in the witness policy, the note's ML-DSA-87 line over its
  three-line text, inclusion and consistency proofs over the SHA-384 tree, a held root of that tree, and the log's key
  change of version 1. A checkpoint of version 0 is judged as before.

## 0.3.0

- On an Erlang/OTP whose OpenSSL runs in FIPS mode, which refuses Ed25519, the command answers exit 2 with the new
  code `ed25519_unavailable_in_runtime` (nothing was judged); before this change it answered a valid receipt there
  `signature_malformed`, exit 1. `RequisitionReceiptVerifier.Ed25519Strict.check/3` answers
  `{:error, :ed25519_unavailable_in_runtime}`, and `verify/3` raises `RequisitionReceiptVerifier.Ed25519Strict.Unavailable`
  there, never false.
- A witness policy is read only when every byte is printable ASCII (0x20 to 0x7E) or LF, and its fields are split on
  the space; each line has exactly its kind's fields, a group names no member twice, one raw public key is one log
  key or one witness, and no component is named `none`. Otherwise the policy is not read (usage, exit 2). A policy
  that 0.2.0 read can therefore be refused.
- A witness policy whose quorum reaches one witness of the evaluation environment by more than one path (a group and
  that witness under one parent, two groups naming it, or a group named by two groups, at any depth) is refused with
  the new code `checkpoint_witness_reached_twice` (exit 5), whatever the checkpoint carries: one cosignature no
  longer meets two places of a quorum. Nesting that reaches each witness of the evaluation environment once is read.
- A signature or a registry key in a non-canonical base64 spelling has no bytes: `signature_malformed` (exit 1) or
  `key_fingerprint_mismatch` (exit 5).
- `--write-held-state` replaces the held-state file whole (a file beside it, synced, renamed over it) under a lock
  file, after reading it again, and never lowers it.
- An integer outside +-(2^53-1) is not read (the bound was 1024 characters). A registry an object entry of which names
  no `algorithm`, or one that is not exactly `ed25519` or `mldsa87`, is not read (exit 2, with
  `verdict_code: key_algorithm_unknown`). An entry `retired` with no `valid_to` is `key_status_not_active` (exit 5).
  Signed bytes with no metadata object are `signed_metadata_missing` (exit 5).
- One public key, one standing: where the signed metadata names a `key_id`, the receipt's must be that text
  (`key_id_mismatch`, exit 1); every entry of the registry that holds the receipt's public key is judged with it, so
  one public key under two key ids takes the strictest standing of its entries. The registry is one trust root: once
  the receipt's own entry has passed its own checks, a registry with another entry that fails its own form (not an
  object; no `key_id` that is text; no `public_key` that is canonical base64 of its algorithm's length; a fingerprint
  that is not the SHA-256 of those bytes; a `valid_from` that is not an instant, or a `valid_to` that is neither null
  nor one) is refused as a whole (`key_file_malformed`, exit 5).
- Post-quantum: a registry that holds an `mldsa87` entry expects a post-quantum signature this package does not check
  (`pq_missing`, exit 5, unless `--allow-classical-only`); a receipt whose signed `cosign.status` is `signed` and that
  carries no co-signature (no member `cosignature`, or one that is not an object whose `signature`, `key_id`,
  `signed_payload` and `receipt_hash` are text: null, empty, another type) was stripped (`cosignature_stripped`,
  exit 5), whatever flag is given: no flag lifts that refusal, and `--allow-classical-only` lifts the expectation
  alone.
- The exit statuses of the receipt verifier do not change (0, 1, 2, 5, 6); a receipt or registry that 0.2.0 passed
  can be refused by the rules above. The Python verifier of the same release answers every receipt case of the shared
  conformance corpus as this package does.
