# Changelog

## 0.5.0

- The conformance corpus holds 2,744 cases (`conformance/`): the 2,369 of 0.4.1 with their expected answers
  unchanged, and 375 rows over records of version 1 and a log that the issuing system itself wrote and signed
  (`conformance/README.md`, "Minted records"), in five new classes: `LK` (the log's key changes and the held log keys, below), `V1C` (the seats of an account chain are bound to
  the record that names them: `seat_record_unbound` and `authority_group_mismatch`, the chain verifier's two new codes;
  a chain row names its key file of version 1 as the input `registry_v1`), `V1D` (the envelope of version 1 is closed: a
  member beside `signed_payload`, `receipt_hash` and `signatures` is `envelope_malformed`), `V1F` (the family and the
  authority group, held by the receipt verifiers too) and `V1W` (a record file that holds two record forms is a usage
  error, `record_form_ambiguous`). The code table names `receipt` beside `lab_record_family_unsupported` and
  `lab_authority_group_inconsistent`. The records the rows of class `V1` sign now name a `receipt_type` of the
  corpus's own namespace (`conformance.record.v1`), so the receipt verifiers judge their signatures alone; their
  expected answers are unchanged. Their signed bytes changed with that member, so every synthetic record of class
  `V1` (the folders `conformance/cases/v1-*`) has a new `receipt_hash` and new signatures: a consumer that compares
  those records by hash sees all of them change.
- A SIGNATURE LINE IS CLOSED TOO. A record of version 1 whose signature line holds a member besides `key_id`,
  `algorithm` and `signature`, or two lines of one `key_id` and `algorithm` (a repeated line included), is
  `envelope_malformed` in `verify_receipt.py`, the Hex package, requisition-aws's chain verifier and requisition-ts.
  Before, such a record passed: the member rode with the record unsigned. Rows of class `V1D` hold it; class `V1W`
  gains the record file forms the offline verifier's own branches read (an envelope without `receipt_hash` that holds
  a record, a record of version 1 under `receipt`).
- THE LOG'S KEY CHANGES (`verifier/CHECKPOINTS.md`, "Key changes"; class `LK`). `--key-transition` also takes the log's list of
  its key changes (a JSON array). A log key has one successor: two changes from one key are `checkpoint_key_fork`; the
  changes are followed from the key you start from and only the last key of the chain signs the checkpoint, a key the
  chain replaced signs nothing (`checkpoint_no_trusted_signature`). A held-state file now also names `log_keys`, the
  SHA-384 of the log key(s) that signed the checkpoint it holds (every pass prints and writes them): when it does, the
  chain starts from those keys and the witness policy's log keys are not read, so a refreshed pin list does not change
  the log's key without the log's own endorsed key change. A held-state file without `log_keys` is read as before. The
  pass line `signed by the log key <name>+<id>` gains `, public key SHA-384 <hex>`, and a file written by a pass
  gains the member: a tool that compares the held-state file's bytes sees it.
- THE ENVELOPE OF VERSION 1 IS CLOSED. `verifier/verify_receipt.py` and the Hex package refuse a record of version 1
  with any member beside `signed_payload`, `receipt_hash` and `signatures` (`envelope_malformed`, exit 1); before, a
  record that displayed a `verdict`, kind, status or sequence of its own beside its signed bytes passed, and only a
  member `signature` or `key_id` of version 0 was refused. `lab-verify` and `verify_offline.py` give the same answer
  (they run the receipt verifier). A record as the issuing system writes it carries only the three.
- THE RECEIPT VERIFIERS HOLD THE FAMILY AND THE AUTHORITY GROUP. For a record of version 1 whose signed `receipt_type`
  is of the `requisition.` namespace, `verifier/verify_receipt.py` and the Hex package now hold the two rules
  `lab-verify` holds, after the signatures: outside the family, `lab_record_family_unsupported` (exit 5, not judged);
  an authority group the record format refuses, `lab_authority_group_inconsistent` (exit 1). A `receipt_type` that is
  not text is outside the family. A `receipt_type` of another namespace is judged on its signatures alone, as before,
  and its pass now says that no family or authority group rule was judged. Releases 0.4.0 and 0.4.1 pass such records:
  a pass of theirs judges the signatures and the key rule only.
- A VERDICT IS SIGNED BY ITS KIND ONLY. The authority group rule (the receipt verifiers and `lab-verify`) refuses a
  member `verdict` that the record's kind does not sign: a decision signs `allow` or `deny`, a refusal `refuse`, and no
  other kind signs one (`lab_authority_group_inconsistent`). Before, `lab-verify` judged the verdict of a statement and
  a decision only, so a refusal or an outcome that signed `allow` passed. `lab-verify` prints `signed verdict:` with
  the verdict for a decision only; for any other record of version 1 it prints that the record is not a decision.
- THE INSTANT OF VERIFICATION IS NAMED. A record of version 1's verdict depends on the instant its key rule is judged
  at (`key_verification_ended`): every pass and every key rule refusal of the receipt verifiers names it, `key rule
  judged at <instant> (from --at)` or `(from this machine's clock)`, and a pass's window line says `No execution
  window was compared` where it said `No time was compared`. README.md no longer says the exit never depends on
  `--at` for such a record. No exit changed. `pass-test.sh` (the Python receipt verifier, and `lab-verify`'s `signed
  verdict:` line) and `elixir/test/v1_instant_test.exs` (the Hex package) check it on a record the issuing system wrote.
- ONE RECORD FILE, ONE RECORD. `verify_offline.py` reads a record file by one rule (`record_in_file`): a file that is
  itself a record (a record of version 1, an envelope, an AgentReceipt form) and holds another record form under
  `decision`, `statement`, `record` or `receipt` is a usage error, `record_form_ambiguous` (exit 2); before, it read
  the outer record of version 1 and judged it while the libraries read the inner one. A file that is no record form is
  read through the one record it holds there, two being `record_form_ambiguous`, as before.
  The code table's row `record_form_ambiguous` names the record file readers of requisition-aws (`aws_lib`) and
  requisition-ts (`ts_lib`) beside `verify_offline.py`: they read a record file by the same rule.
- The hex.pm publish step's PASS line says the release is staged and must be approved on hex.pm before it is in the
  registry; RELEASING.md names the approval step.
- `elixir/.formatter.exs` (120 columns): `mix format --check-formatted` passes on the package's own code.
- The receipt verifiers' header names a Requisition authority receipt (a comment; new byte copies and digests).
- RELEASING.md: the AWS sign-in and the release key are checked before the tag is made.
- A statement of record version 1 (signed `receipt_type` `requisition.statement.v1`) is reported as a statement after a
  pass: "This statement was valid until" its `exp`, and with `--at` whether its window was open, as for a lab
  statement. Before, the pass said the record carries no execution window. No verdict and no exit changed
  (`verify_receipt.py`, the Elixir verifier, and the same text block in `lab-verify` and `verify_offline.py`).
- The log checkpoint of a record of version 1, in the evaluation environment. `verifier/verify_receipt.py` and the
  Hex package judge the flags of the evaluation environment's log checkpoint (`--checkpoint` and the others) for a
  record of version 1 once the record has passed under its floor, as for a record of version 0. Its leaf in the
  evaluation environment's log is the 48 bytes of its `receipt_hash`, which must be the SHA-384 of its signed bytes,
  else `checkpoint_leaf_malformed`. Before, those flags with a record of version 1 were a usage error, exit 2.
  `--key-transition` also reads a key change record of the evaluation environment's log in the form of version 1
  (signed `receipt_type` `requisition.log.key_transition.v1`): the old key's endorsement is over that type. A witness
  policy for the evaluation environment's log that does not read is a usage error, exit 2, before the record of
  version 1 is judged. A record of version 0, and a key change record of version 0, are judged as before.
- RECORDS OF VERSION 1 IN `lab-verify` AND `verify_offline.py`. `lab-verify --floor nss|commercial` judges a record of
  version 1 by `verify_receipt.py` (its answer passed through unchanged unless it passes), then reads its signed bytes
  and holds them to two rules: the family of version 1 (the signed `schema_version` `requisition.receipt.v1`, a
  `receipt_type` of the closed list of the twelve record kinds of version 1, the profile `production`; else
  `lab_record_family_unsupported`, exit 5) and the authority group of the record format (the statement and the allow
  decision carry the whole group and meet its consistency table, any other record and a deny decision carry none of
  it, no record carries `hands_evidence`; else `lab_authority_group_inconsistent`, exit 1, a new row of
  `conformance/codes.json`). It then checks the act against `--act-hash`: a pass is exit 0, `verdict_code:
  lab_v1_verified`, a new row, and prints the hands and the verdict the record signs; a record that binds no act (the
  approval, the enrolment record) answers `lab_act_hash_absent`, exit 1, as its record of version 0 does.
  `verify_offline.py --floor` binds a record of version 1 to the arguments (the approval and the enrolment record:
  `act_hash_mismatch`, exit 1) and passes it only on `lab_v1_verified`; any other answer of `lab-verify` is FAIL, exit
  3, with its code. `--accept-signer` and the log checkpoint's flags with a record of version 1 are usage (exit 2),
  and so is `--floor` with a record of version 0. No answer to a record of version 0 changed.
- The code table (`conformance/codes.json`) also gains `record_version_downgrade`, `occurred_at_backwards`,
  `seat_record_version_0`, `seat_record_absent` and `seat_record_shared`, printed by requisition-aws's chain check, and
  names `chain` and `ts_lib` beside the codes of version 1 they now print; the two codes of the family and the
  authority group name `chain` and `ts_lib` too, which hold the same rules.

- Every key of the conformance corpus's key files is one that `conformance/tools/build.py` derives from the corpus's published seed: the records of the 375 rows over records of version 1 and a log are the issuing system's output signed under the development keys the seed gives (`lab-dev-ed25519`, `lab-dev-mldsa87`) and under fresh log keys, and `conformance/tools/check_lab_keys.py` refuses a key file with any other entry (over the corpus's 3 key files, 6 entries, 0 not derived). The rows keep their ids and their expected answers; only the held states the log rows write changed, as the log key's digest did.

- `verifier/verify_receipt.py` and `verifier/verify_offline.py` open the vendored ML-DSA file (`verifier/vendor/mldsa.py`) without following a link and without waiting, and read it (at most 1 MiB + 1) only when it is a regular file; a pipe or a link at its name is refused at once ("not a readable regular file"), where a pipe made them wait for ever. `verifier/lab-verify` does the same for that file and reads the `verify_receipt.py` it pins only when it is a regular file: a pipe, a device or a folder at that name is absent, never a wait.
- Checks run before and during a release: `tools/check-kit-archive.py` compares a kit archive with the tree of its tag;
  `.github/release/check_workflow.py` judges the release workflow before the publish job runs anything the tag chooses,
  and the workflow gains the `judge` job that runs it; `tools/check-doc-claims.py` checks that the documents agree with
  the files that decide what they state, and the release workflow runs it with the kit's other checks.
- Community documents: `SECURITY.md` gains the section "Reporting a vulnerability" (a private report, what to include, the time to a first answer, which versions get fixes), and the repository gains `CONTRIBUTING.md` and `GOVERNANCE.md`.

## 0.4.1

- The package description and the README's opening name what 0.4.0 checks: records of version 1 (ML-DSA-87 and ECDSA
  P-384), the cutover instant and checkpoints of log version 1. No code changed; every verdict is that of 0.4.0.

## 0.4.0

The conformance corpus holds 2,369 cases (`conformance/`; `sh conformance/run.sh` runs this kit's rows): the 2,168 of
0.3.0 with their expected answers unchanged, and 201 new rows (87 of records of version 1, 15 of the cutover instant,
99 of co-signatures beside and inside a record's envelope, 72 of them for a member `cosignature` that is no
co-signature). Changes a caller can see:

- RECORDS OF VERSION 1. `verifier/verify_receipt.py` and the Hex package read a record of version 1: signature lines
  of ML-DSA-87 and ECDSA P-384 (with SHA-384), judged under the floor the relying party gives, `--floor nss` (an
  ML-DSA-87 signature decides alone) or `--floor commercial` (an ML-DSA-87 and an ECDSA P-384 signature, both of
  which must verify). No `--floor`: usage, exit 2, `floor_missing`; another value: usage, `floor_unknown`; nothing is
  judged. Release 0.3.0 answers usage (exit 2) on a record of version 1, and on `--floor`: it judges none. The new
  refusals: `required_line_missing` (the floor's lines are not all present and valid), `key_algorithm_not_v1` (a line
  names an Ed25519 key), `line_algorithm_mismatch`, `line_algorithm_unknown`, `public_key_malformed` (a key not of its
  algorithm's form: ML-DSA-87 2,592 bytes, ECDSA P-384 the 97 bytes 0x04 || X || Y of a point on the curve),
  `signed_bytes_over_bound` (signed bytes over 4,096 bytes), `key_verification_ended` (the instant of verification is
  at or after the key's `verify_until`). A key file of version 1 is one trust root: once the record's own entry has
  passed its checks, every other entry must be one the verifier reads and hold its algorithm's raw form of the key,
  else the whole file is refused, `key_file_malformed`. A record of version 0 without the new flags is judged as
  before. The Hex package checks ML-DSA-87 and P-384 with the runtime's `:crypto`; on an Erlang/OTP without ML-DSA-87
  a verdict that needs one is usage, exit 2, `mldsa87_unavailable_in_runtime`.
- THE CUTOVER INSTANT. `--pq-required-from TIME` (the form `YYYY-MM-DDTHH:MM:SSZ`, a real day and time, else usage)
  is the relying party's cutover for records of version 0: a record signed at or after it is refused, `pq_missing`,
  unless an ML-DSA-87 co-signature that the record's signed metadata names covers the record's own signed bytes and
  verifies under a key of the key file valid when the record was signed; `--allow-classical-only` does not lift it. A
  record signed before the instant is judged as before. Release 0.3.0 answers usage (exit 2) on the flag.
- CHECKPOINTS OF LOG VERSION 1. `verifier/verify_receipt.py` and the Hex package read a checkpoint whose root line is
  the base64 of 48 bytes as one of log version 1 (`verifier/CHECKPOINTS.md`, "Log version 1"): an ML-DSA-87 log key in
  the witness policy, the note's ML-DSA-87 line over its three-line text, inclusion and consistency proofs over the
  SHA-384 tree, a held root of that tree, and the log's key change of version 1 (the old key's endorsement and the new
  key's confirmation). A checkpoint of version 0 is judged as before.
- `verifier/lab-verify` pins the new `verify_receipt.py`'s SHA-256.
- CO-SIGNATURES (`verifier/verify_offline.py`). A co-signature beside a bare record envelope is judged as one beside a
  wrapped record; a co-signature inside a wrapped record's own four fields is the record's; a different one beside the
  wrapper as well is two co-signatures, usage (exit 2), since which one is meant is not read; the same bytes in both
  places are one. A member beside the wrapper that is no co-signature is none, and the report says so. A second
  co-signature given with `--cosignature` beside the record's own is usage. A co-signature that does not verify, or that
  the record's signed bytes do not announce, is refused, `cosignature_invalid`, never read as no co-signature.
- RELEASE CHECKS (`.github/release/verify-tag.sh` and `verifier/verify_release_sums.py`). The release tag carries an
  ML-DSA-87 signature of its tag statement (`RELEASE-TAG.json`, a git note; the statement binds the tag object, the
  commit, the tree and `tree_sha384`, the SHA-384 of every file's bytes), checked before its OpenPGP signature. The
  release key file is of version 2 (release, retired, standby and test keys: a retired key verifies only the digest
  lists it signed, a standby key signs only a revocation of the release key); `RELEASE-SHA384SUMS` beside `RELEASE-SHA256SUMS`; a key transition
  statement signed by the retired key names the new one. The OpenPGP check reads ECDSA P-384 keys beside Ed25519, key
  sets, expiry and several retired tag keys, and refuses a NUL byte in `RELEASE-SIGNERS` or the transition statement.
  Both tag checks refuse a repository with a ref under `refs/replace/`, a grafts file or a shallow history.
  verify-tag.sh refuses a signed tag object whose own `tag` header names another tag than the ref it is checked under,
  and `--tag-object OID` binds the ref to the object the caller resolved; the checker's `--expect-tag-object`,
  `--expect-commit` and `--expect-tree` tie the tag statement to the objects the caller resolved.
- RELEASE WORKFLOW. The publish job runs only copies of the files `.github/release/CHECKERS.sha256` lists, each
  checked against it, and the manifest against `RELEASE_CHECKERS_SHA256`, a value of the release environment held
  outside the repository; each job resolves the tag once, to its tag object, and both gates and every later step use
  that object; Gate 1 requires the tag statement to name the run's commit and the tree checked out; before anything is
  written, the tag on origin must still name the object the gates checked. SECURITY.md's steps take the checker from
  outside the release (step 0, by SHA-256) and check the tag's OpenPGP signature in a throwaway keyring.
- `verifier/verify_offline.py` reads a member `cosignature` beside the wrapped record of a `/v1` answer by the record
  format's rule, as it reads one beside the envelope's four fields: a value that is not a four-field envelope of text
  members (null, false, `""`, `{}`, `[]`, a partial envelope) is no co-signature, so a record that announces none
  passes as it does with no member (it was refused `cosignature_malformed`, exit 4, while the requisition-aws and
  requisition-ts libraries passed it); a record that announces one is still refused `cosignature_stripped`. The report
  says the member is no co-signature. A file named by `--cosignature` is still a co-signature, whatever it holds.
- The conformance corpus `conformance/` has 72 rows of class Q for a member `cosignature` that
  is no co-signature (null, false, `""`, `{}`, `[]`, a text, a number, a partial envelope) beside a record that
  announces none, in a `/v1` answer's `{decision, cosignature}` form and beside the bare envelope: the record passes
  as it does with no member, on every surface that reads the form (the record format's rule, "null, empty or another
  type is no co-signature", wherever the member sits). `conformance/tools/build.py` reads a co-signature by that rule
  too. `PROVENANCE.md` names the new `MANIFEST.sha256` (the one it named before was already not the committed file's).
- `tools/conformance_run.py` (the runner the requisition-aws tests share): a `record` row's file bytes go to the
  library's own reader (`requisition_aws.gate.read_record_file`), which reads the record and its one co-signature
  (ONE RECORD, ONE ANSWER); the runner no longer reads the record or applies that rule itself, so a library without
  the rule fails the rows of class Q, and one without the reader answers every record row usage. `PROVENANCE.md`
  names the runner's new SHA-256 (the one it named before was already not this file's).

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
