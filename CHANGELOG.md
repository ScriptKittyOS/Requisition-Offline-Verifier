# Changelog

## 0.3.0

The verifiers of this kit, the Hex package `requisition_receipt_verifier` (built from `elixir/`), and the offline
verifiers of requisition-aws and requisition-ts now answer alike on every case of one conformance corpus, which pins
them: `conformance/` (2,168 cases; `sh conformance/run.sh` runs this kit's rows). Changes a caller can see:

- The Hex package, on an Erlang/OTP whose OpenSSL runs in FIPS mode (which refuses Ed25519): exit 2,
  `ed25519_unavailable_in_runtime`, nothing judged (before this change it answered a valid receipt `signature_malformed`, exit 1);
  `verifier/verify_receipt.py` is not affected (standard library only).
- `verifier/lab-verify`: a lab pass (`lab_dev_key`, `lab_kms_key`) exits 8, a status of its own (it was 5, the status
  of an answer about trust). A record of a family this release does not read (a signed `profile` other than `lab`,
  or a later `requisition.<kind>.v<n>` type) is answered `lab_record_family_unsupported`, exit 5: not judged. It
  checks the SHA-256 of `verify_receipt.py` before running it (`lab_helper_hash_mismatch`), reads its two files
  within 1,048,576 bytes by the reading rule, compares displayed members on the ML-DSA-87 path, and writes the
  `--held-state` file itself, only after its own pass. Its key rule asks for a real date and time: a signed
  `occurred_at` or an end of the key's window of the form `YYYY-MM-DDTHH:MM:SSZ` that names none (31 November,
  29 February 2027, hour 24, minute 60, a leap second) is refused, `lab_signed_instant_unreadable` or
  `lab_key_window_unreadable` (exit 5), on both key paths.
- `verifier/verify_offline.py`: an input not read is usage, exit 2 (it was 1); a record file holding two record forms
  is usage; it accepts lab-verify's lab pass only with exit 8; new flags `--expect-receipt-type` and
  `--expect-statement-id`; a key file entry of an unknown algorithm is not read; post-quantum is expected from the
  pinned key file and the flags alone; the key rule asks for a real date and time, on the ML-DSA-87 path too. Every
  refusal ends with `verdict_code: <code>`; every code is a row of `conformance/codes.json`.
- `verifier/verify_receipt.py` and the Hex package: a witness policy is read only when it is printable ASCII and LF,
  each line has exactly its fields, one raw public key is one log key or one witness, no component is named `none`;
  a policy whose quorum reaches one witness of the evaluation environment by more than one path (a group and that
  witness under one parent, two groups naming it, at any depth) is refused, `checkpoint_witness_reached_twice`
  (exit 5), whatever the checkpoint carries; a signature or key in a non-canonical base64 spelling has no bytes; the held-state file is replaced whole under a
  lock and never lowered. Their exit statuses do not change.
- The receipt verifiers (`verifier/verify_receipt.py` and the Hex package) answer the rules every other reader
  had: an integer outside +-(2^53-1) is not read (the bound was 1024 characters); a registry an object entry of which
  names no `algorithm`, or one that is not exactly `ed25519` or `mldsa87`, is not read (exit 2, with
  `verdict_code: key_algorithm_unknown`); an entry `retired` with no `valid_to` is `key_status_not_active`; signed
  bytes with no metadata object are `signed_metadata_missing` (exit 5). ONE PUBLIC KEY, ONE STANDING: where the signed
  metadata names a `key_id`, the receipt's must be that text (`key_id_mismatch`, exit 1), and every entry of the
  registry that holds the receipt's public key is judged with it (its status, its window, a compromise): one public key
  under two key ids takes the strictest standing of its entries. THE REGISTRY IS ONE TRUST ROOT: once the receipt's own
  entry has passed its own checks, a registry with another entry that fails its own form (not an object; no `key_id`
  that is text; no `public_key` that is canonical base64 of its algorithm's length; a fingerprint that is not the
  SHA-256 of those bytes; a `valid_from` that is not an instant, or a `valid_to` that is neither null nor one) is
  refused as a whole (`key_file_malformed`, exit 5): such an entry is never dropped from its key's standing.
  POST-QUANTUM:
  a registry that holds an `mldsa87` entry expects a post-quantum signature these verifiers do not check
  (`pq_missing`, exit 5, unless `--allow-classical-only`), and a receipt whose signed `cosign.status` is `signed`
  with no co-signature beside it (no member `cosignature`, or one that is not an object whose `signature`, `key_id`,
  `signed_payload` and `receipt_hash` are text: null, empty, another type) was stripped (`cosignature_stripped`,
  exit 5), whatever flag is given: no flag lifts that refusal, and `--allow-classical-only` lifts the post-quantum
  expectation alone. A registry or a receipt that
  0.2.x passed can therefore be refused; the exit statuses are still 0, 1, 2, 5 and 6.
- `verifier/lab-verify` follows them as well: its key file form is a usage error, exit 2, ending
  `verdict_code: lab_key_algorithm_unknown` (it was a refusal, exit 1); an envelope with no `receipt_hash` as text is
  refused `lab_receipt_hash_missing`, exit 1 (it was usage); its key rule is applied to every entry of the record's
  public key, and a key file with another entry that fails its own form is refused as a whole
  (`lab_key_file_malformed`, exit 5); a stripped co-signature (none, or a member `cosignature` of another form) is
  `lab_cosignature_stripped` (exit 5), whatever flag is given, and under a key file that pins an ML-DSA-87
  key an Ed25519 record is `lab_pq_missing` (exit 5), or not checked, exit 7, when it carries a co-signature
  (`--allow-classical-only` lifts the expectation).
- One default accept set: `verifier/lab-verify` and `verifier/verify_offline.py` accept the signer `kms` alone unless
  `--accept-signer` names more (`--accept-signer dev`; `--accept-signer any` for every signer, given alone): a
  development key's record is refused `lab_signer_not_accepted` (before, any signer verified). The receipt verifiers
  read no signer (the registry they read names none).
- `verifier/lab-verify` no longer takes `--cosignature-checked-by-caller` (0.2.x's, which left out its lines naming a
  co-signature it did not check): it is a usage error, exit 2, and no flag lifts a refusal. It runs `verify_receipt.py`
  with `--allow-classical-only` (it judges the post-quantum expectation
  itself) and no other flag; `verifier/verify_offline.py` runs `verifier/lab-verify` with `--allow-classical-only` (it
  judges the expectation itself) and hands it the co-signature beside the record, so lab-verify's own answer, shown
  behind "  | ", names a carried co-signature as not checked by lab-verify (`expected-output.txt` shows the lines).
- `verifier/verify_offline.py`: a pass under a key that is not a lab KMS key is a lab pass, exit 8, ending
  `verdict_code: lab_dev_key`, as lab-verify's (exit 0 only for a KMS pass: the record's signed signer is `kms` and
  every entry of the key file that holds a key that signed says signer `kms`; lab-verify answers `lab_kms_key` only
  then, else `lab_dev_key`); a record
  with no `receipt_hash` as text is refused `receipt_hash_missing`, exit 1; its key rule is applied to every entry of
  the record's public key (a key file with another entry that fails its own form is refused by lab-verify,
  `lab_key_file_malformed`, exit 3); a record whose signed `cosign.status` is `signed` and whose co-signature is not a
  four-field envelope of text members is `cosignature_stripped` (it was `cosignature_malformed`).
- Releases: before it writes anything, the release workflow's publish job checks the tag's OpenPGP signer and the
  ML-DSA-87 key that signed `RELEASE-SHA256SUMS` against values held outside the repository (the variables
  `RELEASE_OPENPGP_FPRS` and `RELEASE_MLDSA87_KEY_SHA256` of its `release` environment), and requires
  `RELEASE-SIGNERS` and `RELEASE-KEYS.json` to list exactly those keys: `.github/release/verify-tag.sh
  --release-signers` and `verifier/verify_release_sums.py --release-key` (new options; the existing arguments are
  unchanged). `SECURITY.md`'s steps are run as written by `.github/release/test-release-scripts.sh`.
- `verify.sh` checks that `record/statement.json` holds a statement and that the decision's signed `statement_id` is
  that statement's `receipt_hash`; its RESULT line names the decision's signed verdict.
- `interop/run-all.sh` gives a verdict only about the release's cases file, and only when every verifier that ran
  reports every case of it.
- The tag `v0.2.0` refuses records signed since 2026-11-19 (the `hands` label's new spelling); 0.3.0 accepts both.
