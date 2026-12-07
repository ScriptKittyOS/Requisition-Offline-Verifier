# Changelog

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
