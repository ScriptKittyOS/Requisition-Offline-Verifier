# Provenance

Where every file in this repository came from. Digests are SHA-256. `SHA256SUMS` lists every file.

## The records

Produced on 2026-11-13 by one run of the Requisition evaluation environment, signed by two keys in AWS KMS
(`us-east-2`). The files are byte-for-byte the files that run wrote; only their names were changed.

| File | Name in the run | SHA-256 |
|---|---|---|
| `record/statement.json` | `statement.json` | `f169706fe73dc2f9ba39d3086d99ea42f93ef634e11f0ec2be4ec57122366612` |
| `record/decision.json` | `v0-16.json` | `8da809260a7a5f292407532315d78d7750ef024e780ea8b6e565decc6409fe5f` |
| `record/arguments.json` | `arguments.json` | `2381724c2474fe72b6d184f6b1a40adda4ed952e1b55a1d801abc526aeee8333` |
| `record/public-keys.json` | `lab-keys-kms.json` | `16fe8eda6223197a5681752f32c723ea12d3e6087e465f4445b920e6de8ce3a3` |

The public key file was written on the signing host from the answers of AWS KMS `GetPublicKey` for the two
keys. Before publication the two public keys in it were compared with `GetPublicKey` answers fetched
separately, as the account that owns the keys.

## Release 0.5.0

The verifier files of this release (the table below) are their sources after the changes of releases 0.3.0 to 0.5.0: one
set of rules shared by the verifiers of this kit and of `requisition-aws` and `requisition-ts`, pinned by the conformance corpus in `conformance/`. As
before, the source commits are identified by each file's SHA-256 in the tables. What each release changed is in
`CHANGELOG.md`.

- `conformance/` is the conformance corpus: 2,744 cases with `cases.json`, the one code table `codes.json`, and
  `MANIFEST.sha256` (`a344521ca89f467aa2a6b9021c62de53b24cd179ed6fd8353dae62c7b38e4a19`) and `needs.json`. Release 0.5.1 corrected the `needs` marks of release 0.5.0 (`CHANGELOG.md`): the copies of the corpus in the requisition-aws and requisition-ts repositories of release 0.5.0 differ from this one in `cases.json`, `codes.json`, `minted.json`, `MANIFEST.sha256`, `README.md` and `tools/build.py`, and they have no `needs.json` (nor, like the copies of 0.5.1, `run.sh`); their copies of release 0.5.1 are byte copies of this corpus (every file but `run.sh`). Its
  files are written by `conformance/tools/build.py` from a public seed text, every key of them synthetic, except the
  records under `conformance/cases/m-commercial/` and `m-nss/`, which the issuing system wrote under the test keys of
  its own test suite (`conformance/README.md`, "Minted records"); `build.py` lists those bytes as they are.
- `conformance/run.sh` runs it through this kit's verifiers with `tools/conformance_run.py`, which is
  the runner of Requisition's and requisition-aws's own tests of release 0.5.0
  with two changes of release 0.5.1: the held-state file of every `needs` row that has a held-state input under `--without mldsa87`, and the manifest check requiring `minted.json` and `needs.json` to be listed (`CHANGELOG.md`; SHA-256 `8628fa9abe9f9b49a9ad15e3b554fc1c758efb63c16d3c54061871f117ec17f7`);
  `tests/conformance_run.py` of requisition-aws 0.5.1 is a byte copy of it.
  It gives a record row's file bytes to the library's own reader (`requisition_aws.gate.read_record_file`) and reads
  none of the record itself: a library without a rule of the corpus fails its rows.
- The kit's tag `v0.2.0` refuses the records the evaluation environment has signed since 2026-11-19, whose `hands`
  label is spelled without its earlier suffix; this release accepts both spellings (the kit's own `record/` signs the
  earlier one, and `verify.sh` runs it).

## The verifier

Copied from two private source repositories at the commits below. The commits are in those repositories' main
history.

| File | Source path | Source commit | SHA-256 | Changes |
|---|---|---|---|---|
| `verifier/verify_offline.py` | `bin/verify_offline.py` (requisition-aws) | see the note below the table | `88b188465c1dc7c5c161d48a783355711c8258a1c60741921a43dd81cc9ebbd5` | none |
| `verifier/lab-verify` | `bin/lab-verify` (requisition) | see the note below the table | `23f6470323b1dd37346d6cabbeeddc9def8ab41de2010ae42eca4d16a73145e1` (the source file's is given below the table) | one: see below |
| `verifier/verify_receipt.py` | `bench/holytrinity-v2/verifier/verify_receipt.py` (requisition) | see the note below the table | `f811c80835be590b48eba15b46e953f142de374bdb9c9599f37b5129a20fb274` | none |
| `verifier/vendor/mldsa.py` | mldsa-py 1.0.1, `src/mldsa/mldsa.py` | upstream release | `0e8885d01ed76919f3152caa160f90949c03efc6a3748865aaf4beb2737c7a4a` | none |
| `verifier/vendor/LICENSE.mldsa` | mldsa-py 1.0.1, `LICENSE` | upstream release | `74b344a43288283ca7896b38d859bd6b91035110bb9c69856afbc60a01ff65e4` | none |

**The source of the three files.** Each is its source file after the changes of releases 0.3.0, 0.4.0 and 0.5.0 ("Changes to the
verifier from the files of 2026-11-19 to release 0.5.0" below), which follow the changes of 2026-11-19 that state what a pass says and refuse an
argument a verifier does not take ("Changes to the verifier on 2026-11-19" below): `bin/lab-verify` and `verify_receipt.py` of the requisition
repository, and `bin/verify_offline.py` of the requisition-aws repository. The change of 2026-11-19 follows
requisition's main history of 2026-11-17 and `33862dab6f62` in requisition-aws's (the commit that requisition-aws's
public first commit was exported from); the commits of both changes are identified here by the files' SHA-256 in the
table (for `lab-verify`, the source file's).

The source file of `lab-verify` has the SHA-256 `6578b4ea3c179b242e058e31bd048ea5854115eb4e3afcaa830ac50ec0d1eba4`.

**The one change.** In its source tree `lab-verify` finds `verify_receipt.py` at
`../bench/holytrinity-v2/verifier/`. Here the two files sit in one directory, so the constant that holds
that path was changed. Nothing else differs. The complete difference from the source file:

```diff
266,272c266
< VERIFIER = os.path.join(
<     os.path.dirname(os.path.dirname(os.path.abspath(__file__))),
<     "bench",
<     "holytrinity-v2",
<     "verifier",
<     "verify_receipt.py",
< )
---
> VERIFIER = os.path.join(os.path.dirname(os.path.abspath(__file__)), "verify_receipt.py")
```

Because the source files are otherwise unchanged, their comments and some output lines use the source trees' paths
(`bin/lab-verify`, `bin/vendor/mldsa.py`), and `lab-verify` carries
a reference number of the project inside the earlier spelling of the two values of the signed `hands` label that it
accepts (`HANDS_VALUES_EARLIER`).

The table named commits `e3f9e732d291` (requisition) and `b8571e3e057f` (requisition-aws) for the files of
2026-11-15, with SHA-256 `7962ad75…738f` (`lab-verify`), `9c0a4998…10ba` (`verify_receipt.py`) and `61d48b17…b184`
(`verify_offline.py`). The files of 2026-11-16 replaced them; "Changes to the verifier on 2026-11-16" below lists
each difference.

For the files of 2026-11-16 the table named commit `61e49fea9938` (requisition) for `verify_receipt.py` and
`13f7729fcce3` (requisition-aws) for `verify_offline.py`, and for `lab-verify` a source file that follows `223774d6`
in requisition's main history, with SHA-256 `162c2e4d…3539` (`verify_receipt.py`), `813edaf0…2e24`
(`verify_offline.py`) and `6bd607ba…2f3b` (`lab-verify`; its source file `deef717c…83f1`). The files of 2026-11-19
above replace them; "Changes to the verifier on 2026-11-19" below lists each difference.

### Source commits, corrected on 2026-11-15

The table of the v0.1.0 tag named commit `22c75da4729a` for `lab-verify` and `verify_receipt.py`. That commit is in a
working copy made for the change, and it is not in the history of the `requisition` repository (`git cat-file -t`
finds no such object there). The v0.1.0 bytes of the two files are in that repository's main history: `lab-verify`
(with its one path change undone) is `bin/lab-verify` at `1761669a`, and `verify_receipt.py` is the file at `b7d2a78e`
(compared byte for byte, both equal). The v0.1.0 table named `97a2fceeafc3` for `verify_offline.py`; that commit is in
the main history of the `requisition-aws` repository and the file at it has the SHA-256 the v0.1.0 table gives. The
tag itself is not edited.

The files of 2026-11-16 are in the two repositories' main history: `verify_receipt.py` at `61e49fea9938` and
`verify_offline.py` at `13f7729fcce3` have the SHA-256 given for them above (measured again on 2026-11-19).
With them, `verify.sh` prints the same output as with the v0.1.0 files, and so does `tamper-test.sh`.

### Changes to the verifier from v0.1.0 to the files of 2026-11-15

Each line is a difference between a v0.1.0 file and the file of 2026-11-15, found by reading the difference of the two
files. Each difference in what a file prints or answers was checked by running both files on the same input, except
where a line says it was read in the code. "Exit" is the exit status of the file named.

`lab-verify` runs `verify_receipt.py`, and `verify_offline.py` runs `lab-verify`, so a refusal added to
`verify_receipt.py` can change their answers too. For example, for a record whose key has `valid_from`
`2026-02-30T00:00:00Z`, `lab-verify` now exits 5 with `key_valid_from_unusable` (v0.1.0: exit 5 with `lab_dev_key`, its
answer for a record that passes) and `verify_offline.py` exits 3 (v0.1.0: exit 0).

`verifier/verify_receipt.py`

- An input file is refused (exit 2, `cannot read input`) when it is larger than 1 MiB, nests arrays and objects more
  than 64 deep, holds `NaN`, `Infinity`, a number beyond a double, an integer of more than 1024 characters or `-0e5` (a
  negative zero with an exponent and no fraction), has an unpaired surrogate in a string or a member name, or has an
  object that repeats a member name at any depth. v0.1.0 read these (exit 0 for an otherwise valid receipt), except an
  integer of more than 4,300 digits (exit 2) and deep nesting (1,000 levels on Python 3.11.15, 100,000 on 3.12.3), which
  ended in a stack trace (exit 1).
- Signed bytes that repeat a member name, nest more than 64 deep, or hold `NaN`, `Infinity`, a number beyond a double,
  `-0e5`, an integer of more than 1024 characters or an unpaired surrogate are not read: `TRUST NOT ESTABLISHED`, exit
  5, `signed_occurred_at_unreadable`, and the message names the reason. v0.1.0 verified such a receipt (exit 0),
  except an integer of more than 4,300 digits (exit 5, the same code) and deep nesting (3,000 levels on Python
  3.11.15, 100,000 on 3.12.3), which ended in a stack trace (exit 1).
- The message of `signed_occurred_at_unreadable` also says that the instant must be a real calendar instant; when the
  signed bytes are not a JSON object, or are not read, it says which.
- A timestamp that ends in a newline after the `Z` is refused: the signed `occurred_at`
  (`signed_occurred_at_unreadable`), a key's `valid_from` (`key_valid_from_unusable`) or `valid_to`
  (`key_valid_to_unreadable`), each exit 5. v0.1.0 accepted it.
- A timestamp that has the form but is not a real instant (month 13, day 00, 30 February, 31 November, hour 24, second
  60) is refused with the same codes. v0.1.0 accepted these. 29 February 2028 is accepted by both.
- A base64 value is decoded only in its padded standard form: a key file `public_key` written with an `=` after a
  complete group of four characters is not decoded and is answered `key_fingerprint_mismatch`; v0.1.0 decoded it (exit
  5 in both).
- A record whose `key_id` is the empty text matches no key file entry, even one listed under the empty text: exit 5,
  `registry_missing_key` (v0.1.0: exit 0).
- A float shown beside the signed bytes is compared by its sign as well: `-0.0` shown over a signed `0.0` is refused,
  exit 1, `displayed_field_mismatch` (v0.1.0: exit 0).
- A key file that is not a JSON object (a list, a string, a number, `true`, `null`) is answered exit 5,
  `registry_missing_key`; v0.1.0 ended in a stack trace (exit 1).
- For a key marked compromised (exit 6), a `status_changed_at` that is absent or not text is printed as "an unstated
  instant"; v0.1.0 printed `None` or the value as Python writes it.
- On exit 0, the note that the signature binds the receipt's position in its chain is printed only when the signed bytes
  carry both `sequence` and `previous_hash`; otherwise one line names what they do not carry. v0.1.0 printed the note
  for every receipt it verified.
- When the output stream cannot encode a character of a message (an ASCII locale with Python's UTF-8 mode off), the
  character is written as an escape and a valid receipt exits 0; v0.1.0 ended in a stack trace (exit 1).
- The input files are read as UTF-8 whatever the locale: in an ASCII locale with Python's UTF-8 mode off, a valid
  receipt whose file holds a non-ASCII character exits 0, where v0.1.0 refused it (exit 2, `cannot read input`).
- An exception that no check foresaw ends in exit 2 with one line naming its type, not in a stack trace (read in the
  code, the last lines of the file; not run).

`verifier/lab-verify`

- A ninth check, on both of its paths: a record whose signed metadata has no `act_hash_alg` member is refused (exit 1,
  `lab_act_hash_alg_absent`), and one whose `act_hash_alg` is not one of the three labels in `ACT_HASH_ALGS` (another
  text, a number, a list, null) is refused (exit 1, `lab_act_hash_alg_unknown`). v0.1.0 passed such records (exit 5,
  `lab_dev_key`, `lab_kms_key` or `lab_signature_unchecked_mldsa87`). A record under one of the three labels, and a
  CEASE record, which carries no label, are answered as before.
- A key file entry whose `algorithm` is a list or an object is refused, exit 1, `lab_key_algorithm_unknown`; v0.1.0
  ended in a stack trace (exit 1).
- With `--accept-signer`, a key file entry whose `signer` is a list or an object is refused, exit 5,
  `lab_signer_not_accepted`; v0.1.0 ended in a stack trace (exit 1).
- The refusal `lab_act_hash_absent` reads "the signed metadata binds no act hash."; v0.1.0 went on "only a lab
  statement or decision binds an act."
- On the Ed25519 path, signed bytes that repeat a member name, nest 65 deep, or hold `NaN`, `Infinity`, `1e400` or an
  integer of 1025 characters now get `verify_receipt.py`'s answer, passed through (exit 5,
  `signed_occurred_at_unreadable`), where v0.1.0 answered exit 1, `lab_signed_payload_unreadable`. Signed bytes that
  hold `-0e5` or an unpaired surrogate, which v0.1.0 passed (exit 5, `lab_dev_key` or `lab_kms_key`), get the same
  answer. On the ML-DSA-87 path these answers did not change.

`verifier/verify_offline.py`

- A record with no `act_hash_alg` member is reported `act_hash_alg: ABSENT (...)` instead of
  `act_hash_alg: MISMATCH (... signed None)`; in both versions the binding fails (exit 1). As in v0.1.0, the act hash
  is derived under `sha384+canonical_payload.v3` only, and any other value of `act_hash_alg` is a mismatch.
- In a record whose signed metadata carries a `verdict` (not an outcome record), a signed `metadata.code` that is
  neither text nor null adds the line `code: NOT TEXT (signed ...)` and fails the binding (exit 1). v0.1.0 ended in a
  stack trace (exit 1) for `true`, a non-zero number, a non-empty list or a non-empty object, and passed `0`, `false`,
  `[]` and `{}` (exit 0).
- A co-signature whose signed `cosign` member marks its key a lab KMS key (it says `"signer": "kms"` or has a
  `kms_key_arn`) passes only if the key is one: the key file entry and the `cosign` member both say signer `kms`, the
  key id is the lab KMS prefix for its algorithm followed by a resource id, and the signed `cosign.kms_key_arn` is a KMS
  key ARN ending in `key/<that resource id>`. Otherwise the record fails, exit 4, with one line naming the values.
  v0.1.0 passed these records (exit 0) unless `--accept-signer` refused the co-signing key (exit 4).
- The PASS line of a record signed by a lab KMS key names the co-signing key's signed `kms_key_arn` only beside a
  co-signature that passed the check above. v0.1.0 also named the `kms_key_arn` of a `cosign` member when no
  co-signature was present. A co-signing key the signed bytes name no KMS key for is named by its key id and its key
  file entry's `signer`; v0.1.0 counted it among "the LAB key(s) the key file pins as AWS KMS keys".
- When the key file requires post-quantum and no flag asks for it, the line reads
  `post-quantum REQUIRED (key file policy): met`; v0.1.0 printed `post-quantum REQUIRED (--require-pq): met` although
  the flag was not given.
- When post-quantum is required and not met, the reason says what was found: a co-signature announced as signed and not
  present ("stripped"); no `cosign.status`, no co-signature and no single ML-DSA-87 key file entry for the record's own
  key; a record that does not bind the arguments; or a signature, co-signature or key entry that does not check out.
  v0.1.0 said "the record carries no cosign member and no ML-DSA-87 signature" also of records that carry a cosign
  member or an ML-DSA-87 signature. The exits are the same.
- A signed `cosign.status` that is a list or an object, with post-quantum required and no co-signature present, is
  printed in the reason (exit 4); v0.1.0 ended in a stack trace (exit 1).
- With `--accept-signer`, a key file entry whose `signer` is a list or an object fails: the record's own ML-DSA-87 key
  with exit 3, a co-signing key with exit 4; v0.1.0 ended in a stack trace (exit 1).
- The file holds a second encoder, `canonical_payload.v4`, which it does not use to verify a record:
  `derivation_label` returns the v3 label for every record (read in the code).

All three files

- Comments and docstrings were reworded. The docstring of `ed25519_signature_canonical`
  in `lab-verify` names the `verify_receipt.py` of the published receipt-verification release r4, which accepts a
  non-canonical R. `verifier/verify_receipt.py` in this repository refuses such a signature (exit 1,
  `signature_invalid`).

### Changes to the verifier on 2026-11-16

Each line is a difference between the file of 2026-11-15 and the one in the table above, found by reading the
difference of the two files. A line says "measured" when it was checked by running the files, and "read in the code"
otherwise.

All three files

- Each starts with the `SPDX-License-Identifier: Apache-2.0` line and the copyright line (as a convenience; see the
  licence section below).
- Comments and docstrings were reworded; most internal references were removed or replaced by a description.
- Without the flags of the evaluation environment's log checkpoint check (below), `verify.sh` prints the same output as with the files of 2026-11-15, equal to
  `expected-output.txt`, and `tamper-test.sh` the same output (measured).
- `ed25519_verify` in `verify_receipt.py`, and `ed25519_key_acceptable` and `ed25519_signature_canonical` in
  `lab-verify`, are unchanged; `check_ed25519_material` in `lab-verify` differs only in its docstring (read in the
  code, by comparing the source text of each function).

The log checkpoint check of the evaluation environment, in all three files. The flags `--checkpoint`, `--inclusion-proof`, `--witness-policy`,
`--held-size`, `--held-root`, `--held-state`, `--write-held-state`, `--consistency-proof` and `--key-transition`
check a record against a checkpoint of the evaluation environment's log. `verifier/CHECKPOINTS.md` and
`CHECKPOINTS.md` state each check of the evaluation environment's log, each input and each refusal.

- `verify_receipt.py` judges the evaluation environment's checkpoint after the receipt's own signature verified. A refusal exits 5 with a
  `checkpoint_` code, and a pass prints the `log checkpoint:` lines of the evaluation environment's checkpoint after
  the receipt's verdict. The file of 2026-11-15 skipped
  these flags without a word: given `--checkpoint`, it answered exit 0 for a valid receipt and said nothing of the
  evaluation environment's log (measured on `checkpoint-vectors/records/main-1.json`).
- `lab-verify` hands the flags to `verify_receipt.py` on the Ed25519 path and passes its refusals through. On its
  exit 0 it requires the line `log checkpoint: all checks held: ...`, which says that every check of the evaluation
  environment's checkpoint held, else exit 5, `lab_verifier_unavailable` (read
  in the code). On the ML-DSA-87 path (a record of the evaluation environment whose own signature is ML-DSA-87) the
  flags are refused, exit 5, `lab_checkpoint_unchecked_mldsa87` (read in the code). A flag given twice is a usage error, exit 2 (measured). The file of 2026-11-15 refused the flags as unknown
  arguments, exit 2 (measured).
- `verify_offline.py` hands the flags to `lab-verify`, with the co-signature beside the record. A refusal of the
  evaluation environment's checkpoint ends `verdict: FAIL (the log checkpoint: <code>)`, exit 6; a pass adds a section 4 with the `log checkpoint:` lines
  and one sentence to the PASS line (measured over the 32 cases of `checkpoint-vectors/`, see below). A usage error
  that `lab-verify` reports for these inputs is exit 2 (read in the code). The file of 2026-11-15 refused the flags as
  a usage error, exit 2 (measured).

`verifier/lab-verify`

- The signed `hands` label of a record of the evaluation environment may carry either of the two values of
  `HANDS_VALUES` in the file: the value signed in the records here, and a value for an approval by two accounts with
  two passkeys. Any other value is refused as before, exit 1, `lab_label_missing`, and the message lists the two values.
  A record signed with the second value must carry two distinct `sanctioners` and two distinct `approval_records`,
  else exit 1, `lab_hands_unsupported`; when it passes, its answer adds a line saying that the value rests on the
  signed `sanctioners` and `approval_records` and that it is not re-derived here. A record that carries a `hands_evidence` member is refused, exit 1,
  `lab_hands_unsupported`. The file of 2026-11-15 refused every value but the first, exit 1, `lab_label_missing`.
  (Read in the code; both records here carry the first value, and their answers did not change.)
- The message of `lab_label_missing` no longer names an internal decision; it says that every lab record is signed
  with the four labels (read in the code).

`verifier/verify_offline.py`

- Its second encoder, `canonical_payload.v4`, which it does not use to verify a record, refuses the integer `-0` as
  `negative_zero` (read in the code).

### Changes to the verifier on 2026-11-19

Each line is a difference between the file of 2026-11-16 and the one in the table above. A line says "measured" when
it was checked by running the files, and "read in the code" otherwise. The rule, every line a pass can end with and
the 73 rows that pin them are stated in `elixir/VERDICTS.md`, section "What a pass says"; the rows are
`elixir/test/pass_lines_vectors.v1.json`.

All three files

- A pass prints one fixed sentence after the verdict: "A pass shows these bytes were signed under the key you supplied. It is not permission to act. Whether an action may run is decided by the issuing system when it runs." A refusal does not print it (measured: `pass-test.sh`,
  a changed copy). Exit codes did not change (measured: `verify.sh`, `tamper-test.sh` and, over the evaluation
  environment's vectors, `checkpoint-test.sh` exit as before, the last two with the same output as with the files of
  2026-11-16).
- After the sentence a pass reports the deadline the record signs, as history, the time as signed, for two kinds of
  record and no other. A decision that allowed (its signed verdict is `allow`): `This decision allowed execution until
  <time>.`, read from the signed `exec_not_after`, or from `not_after` when that is absent. A statement (no signed
  verdict, and a signed `exp`): `This statement was valid until <time>.`, read from `exp`. Then `No time was
  compared.` (measured: `expected-output.txt`, both records). A record whose signed verdict is not `allow`, and a
  record with no signed verdict and no `exp`, such as a caller grant, have no such line (read in the code; no record
  here is of either kind; the rows of `elixir/test/pass_lines_vectors.v1.json` hold it for the Elixir verifier).
- A new flag, `--at YYYY-MM-DDTHH:MM:SSZ`, adds in place of `No time was compared.` one line saying whether the signed
  window was open or closed at that instant, by comparing the text of the signed values; the window starts at the
  signed `decided_at` of a decision, or the signed `nbf` of a statement, and is closed at its end. The exit status does not depend on the flag (measured:
  `pass-test.sh`, four instants, exit 0 each). A value that is not one instant of that form is a usage error, exit 2
  (measured). The files of 2026-11-16: `verify_receipt.py` skipped the flag without a word, exit 0, and `lab-verify`
  and `verify_offline.py` refused it as a usage error, exit 2 (measured).
- The same record presented twice passes twice with the same output (measured: `pass-test.sh`). None of the three
  files keeps a state between two runs for this (read in the code).

`verifier/verify_receipt.py`

- An argument it does not take is a usage error, exit 2, and nothing is judged. The message names the argument's
  position and does not echo it. The file of 2026-11-16 skipped such an argument and went on: with
  `--att 2026-11-13T15:57:00Z` after a valid receipt and key file it printed its verdict and exited 0, so a mistyped
  `--at` would have been a pass with no comparison (measured: `pass-test.sh`, with both files). `lab-verify` and
  `verify_offline.py` refused such an argument before, exit 2, and still do (measured).

`verifier/lab-verify`

- Its answer prints the sentence, the deadline and the time line before its `verdict_code:` line (measured). For a
  record of the evaluation environment whose own signature is ML-DSA-87, which it does not check, it prints a
  different sentence that says so (read in the code; no record here is of that kind).
- When a record carries or announces a co-signature that this tool does not check, the line that says so is followed
  by one line per co-signature, naming its key id and, from the key file given, its signer and algorithm, or saying
  why the signer is unknown. The file of 2026-11-16 printed the first line only (measured on `record/decision.json`
  with its co-signature beside it; `verify_offline.py` checks the co-signature itself and tells `lab-verify` so, and
  the lines are not printed then, as in `expected-output.txt`).

`verifier/verify_offline.py`

- It hands `--at` to `lab-verify` and prints the sentence, the deadline and the time line after its own
  `verdict: PASS` line (measured). It echoes the answer of `lab-verify` unchanged behind `  | `, so a run that ends
  `verdict: FAIL` after the Ed25519 check held shows the sentence of `lab-verify` in that echo; no line of
  `verify_offline.py` itself is the sentence then (read in the code).
- Its copy of the version 3 encoder gives each refusal the name the package it is copied from gives it:
  `float_refused`, `non_string_key`, `unencodable` and `invalid_string`. The file of 2026-11-16 raised the first
  three without a name, and a lone surrogate as a `UnicodeEncodeError`. What is refused did not change (read in the
  code; the source tree's tests measure it, and they are not in this repository).

`pass-test.sh`, which runs these cases on the two records here, and `elixir/test/pass_lines_test.exs` were written for
this repository. `elixir/test/pass_lines_vectors.v1.json` is the file `requisition_pass_lines_vectors.v1.json` of the
requisition repository, unchanged. On 2026-11-19 it held 73 rows; the copy of release 0.3.0 and this copy hold 75, SHA-256
`7c4c09dbb80ee13ef793895323724e9064c277812771370072000933c553d338`.

### Changes to the verifier from the files of 2026-11-19 to release 0.5.0

Each line is a difference between the files of 2026-11-19 and the ones in the tables above. A line says "measured"
when it was checked by running the files, and "read in the code" otherwise. The items of this section came with releases 0.3.0, 0.4.0 and 0.5.0; `CHANGELOG.md` says which. (Measured against the
published tags: this section is in the file of release 0.3.0, the paragraph on a co-signature member beside the record in an
answer is first in the file of release 0.4.0, and the blocks from "What a pass says" on are first in the file of release 0.5.0.)

The evaluation environment's log checkpoint check (`verify_receipt.py`, and the Elixir verifier in `elixir/`)

- After a key change of the evaluation environment's log (`--key-transition`), when the tree size you hold is below the
  size at which the old key endorsed the new one, a checkpoint of the evaluation environment passes only with two RFC
  9162 consistency proofs: a new flag,
  `--held-to-transition-proof`, from the tree you hold to the endorsed tree, checked against the endorsed root, and
  `--consistency-proof`, from the endorsed tree to the checkpoint. Without the first the evaluation environment's
  checkpoint is refused,
  `checkpoint_consistency_unproven`; a first proof that does not verify is `checkpoint_consistency_invalid`; one of
  other sizes is `checkpoint_proof_malformed`. The files of 2026-11-19 put the endorsed tree in the place of the tree
  you hold and compared your root with nothing, so a checkpoint of the evaluation environment of a history that does
  not extend your tree passed when the old key endorsed it (measured, the inputs of case `forked-transition-unproven` of `checkpoint-vectors/`:
  `verify_receipt.py` of 2026-11-19 exit 0, "all checks held"; this one exit 5, `checkpoint_consistency_unproven`). The flag without a held size or without `--key-transition` is a usage error,
  exit 2 (read in the code). `lab-verify` and `verify_offline.py` hand the flag on with the others (measured over the
  evaluation environment's 39 vector cases, each as expected).
- When the tree size you hold is the evaluation environment's transition point itself, the root the key change names
  must be your root, else `checkpoint_split_view_at_held_size`. The files of 2026-11-19 compared the endorsed root
  of the evaluation environment's key change with nothing there (measured: case `transition-at-held-size-other-root`
  of the evaluation environment's vectors, exit 0 with them, refused with these). Above that point, or with nothing
  held, the evaluation environment's endorsed root is still not checked (the copied `CHECKPOINTS.md` pages list it
  under what is not checked).
- A group threshold of the evaluation environment's witness policy is read only as a decimal with no sign and no leading zero; `+2` and `02`
  are a usage error, exit 2. The files of 2026-11-19 read both as 2 (read in the code).
- A file given to a JSON flag of the evaluation environment's checkpoint check (`--inclusion-proof`,
  `--consistency-proof`, `--key-transition`, `--held-to-transition-proof`, `--held-state`) is given whatever JSON value it
  holds: a file holding `false`, `null`, `0`, `""` or `[]` is a proof or a key-transition record of the wrong form,
  refused `checkpoint_proof_malformed` or `checkpoint_transition_unendorsed`, and a held-state file of that form is a
  usage error. The Elixir verifier of 2026-11-19 took a `--key-transition`, `--consistency-proof` or
  `--held-to-transition-proof` file holding `false` for the flag left out: with `--key-transition` it passed a
  checkpoint of the evaluation environment that the policy's own log key signed, where `verify_receipt.py` refused it
  (measured: `elixir/test/checkpoint_inputs_test.exs` over the inputs of case `included-no-held` of
  `checkpoint-vectors/` and a `--key-transition` file holding `false`: with the Elixir verifier of 2026-11-19 exit 0, a
  pass; with this one exit 5, `checkpoint_transition_unendorsed`). With the two other flags it answered
  `checkpoint_consistency_unproven` in place of `checkpoint_proof_malformed` (measured, the same test).
- A member of an input of the evaluation environment's checkpoint check that is written as `null` is present: a proof's
  `hash` written as `null` is `checkpoint_proof_malformed` (it is absent or `sha256`), a `leaf_hash` written as `null`
  is `checkpoint_inclusion_invalid`, and a record's `cosignature` written as `null`, as `{"signature": null}` or as `{}`
  is `checkpoint_leaf_malformed`. `verify_receipt.py` of 2026-11-19 read each of these as left out and passed
  (measured: `checkpoint-test.sh`, 7 runs over the evaluation environment's vectors that exit 0 with the files of
  2026-11-19 and are refused by their codes with these); the Elixir verifier of 2026-11-19 refused the forms with `null` and read `{}` as no co-signature (measured,
  `elixir/test/checkpoint_inputs_test.exs`).

`verifier/verify_offline.py`

- A co-signature beside the record is given when `--cosignature` is given or the member `cosignature` is written
  beside the record in an answer of the evaluation environment, whatever JSON value it holds. The file of 2026-11-19
  read a `null` there as no co-signature and passed, where it refused `false`, `0`, `true`, `[]` and `{}`; the file of release 0.3.0
  refused the `null` too: with the checkpoint flags of the evaluation environment `checkpoint_leaf_malformed`, without
  them "co-signature: not a four-field envelope" and a FAIL (measured: `checkpoint-test.sh`, 2 runs over the
  evaluation environment's vectors that exit 0 with the file of 2026-11-19 and end in a FAIL with the file of release 0.3.0).
  Since release 0.4.0 (the version its `CHANGELOG.md` entry and the Elixir package give), only
  `--cosignature` is a given co-signature whatever it holds: the member beside the record in an
  answer is read by the record format's rule ("null, empty or another type is no co-signature"), as the libraries
  read it, so a value there that is not a four-field envelope is no co-signature and the record passes as with no
  member (measured: `checkpoint-test.sh`, its 18 runs of such an answer end in a FAIL with the file of 0.3.0, which
  refused them, and pass with this one).

`verifier/verify_receipt.py` and the Elixir verifier

- A displayed `_note` that differs from a `_note` in the signed bytes is refused like any other displayed member,
  `displayed_field_mismatch`, exit 1. The files of 2026-11-19 did not compare `_note` (read in the code; neither
  record here carries one).

All three files, and the Elixir verifier

- The deadline line of a statement is printed only for a statement record (its signed `receipt_type` is
  `requisition.lab.statement.v0`). A record of another kind that signs `exp` and no verdict has no such line; the files
  of 2026-11-19 printed the statement's line for it (read in the code; the two rows of
  `elixir/test/pass_lines_vectors.v1.json` that hold it are new; the record here is a statement, and its answer did not
  change: `expected-output.txt`, measured).

`verifier/lab-verify`

- For a record of the evaluation environment whose own signature is ML-DSA-87, which it does not check, it exits 7, a
  status of its own, in place of 5, the status of a lab record whose Ed25519 signature checked out. No flag changes
  it. For such a record of the evaluation environment `verify_offline.py` accepts that answer only with exit 7 and
  checks the ML-DSA-87 signature itself, as before (read in the code; no record here is of that kind). When
  `lab-verify` gives the expected code with another status, the FAIL line of `verify_offline.py` names that status.
- The signed `hands` label is accepted in four spellings: the two values, and the same two in the earlier spelling, which ends in a reference number of
  the project (`HANDS_VALUES_EARLIER`). A record is judged alike under either spelling of a value. The two records here carry the
  first value in its earlier spelling, and their answers did not change (measured: `verify.sh`, `expected-output.txt`);
  a record of the evaluation environment's vectors signed with the later spelling passes (measured:
  `checkpoint-vectors/records/forked-transition-1.json` through `verify_offline.py`).

What a pass says (`verify_receipt.py`, the Elixir verifier in `elixir/`, and the same block in `lab-verify` and `verify_offline.py`)

- A statement of record version 1 (signed `receipt_type` `requisition.statement.v1`, with `exp` and no `verdict`) is
  reported as a statement: "This statement was valid until" its `exp`, and with `--at` whether its window was open,
  as for a lab statement (`requisition.lab.statement.v0`). Before, the pass said that the record carries no execution
  window. No verdict and no exit changed. `lab-verify` and `verify_offline.py` of that change read records of version 0
  only; they carry the block because the rule is one text in every verifier.

Records of version 1 (`lab-verify` and `verify_offline.py`)

- `lab-verify` takes `--floor nss|commercial`. A record with a member `signatures` is judged by `verify_receipt.py`
  under that floor and `--at`; any answer of it other than exit 0 is passed through unchanged. On exit 0 it reads the
  signed bytes: a schema, profile or kind not of the closed list of the twelve record kinds of version 1 is
  `lab_record_family_unsupported`, exit 5; an authority group other than the record format's (the statement and the
  allow decision carry the whole group and meet its consistency table, any other record carries none of it) is
  `lab_authority_group_inconsistent`, exit 1. It then checks the act against `--act-hash` (the approval and the
  enrolment record bind none: `lab_act_hash_absent`, exit 1); a pass is exit 0, `verdict_code: lab_v1_verified`.
  `--accept-signer` or a checkpoint flag with a record of version 1, and `--floor` with a record of version 0, are
  usage, exit 2. The file before this change answered a record of version 1 by its missing `signature` member, a
  usage error (read in the code). Measured: over cases of records of version 1 written by the evaluation
  environment's lab path and generated mutations of them and of their key file, `lab-verify` passed through every
  refusal of `verify_receipt.py` unchanged and refused, beyond it, the records that bind no act; over records the
  evaluation environment never writes, signed by its keys, it refused each with its class's code.
- `verify_offline.py` takes `--floor`. Given a record of version 1 (bare, or under `statement`, `decision` or
  `record`) and a key file of version 1 as `--registry`, it binds the record to the arguments as for version 0, then
  runs `lab-verify` with the floor, and passes (exit 0) only on `lab_v1_verified`; another answer is FAIL, exit 3, with
  its code, and its usage answer exit 2. `--cosignature`, `--accept-signer` and the checkpoint flags with a record of
  version 1 are usage. Measured over the same cases and records: `lab-verify`'s answer on every one.
- `verify_receipt.py` and the Elixir verifier: the envelope of version 1 is closed (a member beside `signed_payload`,
  `receipt_hash` and `signatures` is `envelope_malformed`, exit 1); for a `receipt_type` of the `requisition.`
  namespace (or none that is text) the family of version 1 (`lab_record_family_unsupported`, exit 5) and the authority
  group (`lab_authority_group_inconsistent`, exit 1) are held after the signatures, by the same rule as `lab-verify`'s;
  every pass and every key rule refusal names the instant of verification and where it came from. `lab-verify`: a
  verdict signed by a kind that does not sign one (a decision signs allow or deny, a refusal refuse, no other kind one)
  is `lab_authority_group_inconsistent`, and `signed verdict:` names a verdict for a decision only. `verify_offline.py`:
  one rule picks the record of a record file (`record_in_file`); a file that is a record and holds another under
  `decision`, `statement`, `record` or `receipt` is `record_form_ambiguous`, usage, exit 2. Measured: the conformance
  corpus's classes `V1D`, `V1F` and `V1W`, 320 rows over records the issuing system itself wrote and signed, answer
  as `cases.json` says, through both receipt verifiers, `lab-verify` and `verify_offline.py`.

## The evaluation environment's log checkpoint check: its documents, its test and its vectors

Added on 2026-11-16.

| Document on the evaluation environment's log checkpoint check | Source | Source commit | SHA-256 | Changes |
|---|---|---|---|---|
| `CHECKPOINTS.md` | `CHECKPOINTS.md` (requisition-aws) | the changes of releases 0.3.0, 0.4.0 and 0.5.0 | `450713f96438fb5bb650b16466e8744593a7ec134171604923c2c99c6bca5efe` | none |
| `verifier/CHECKPOINTS.md` | `bench/holytrinity-v2/verifier/CHECKPOINTS.md` (requisition) | the changes of releases 0.3.0, 0.4.0 and 0.5.0 | `d203dca7ab0f432d43e19c9fb2fdb383d5a0ea6350937ea387b780d877fe6bbd` | none |

The two documents are copied unchanged, so they name places in their source trees. Here:

- `bin/lab-verify` is `verifier/lab-verify`; requisition-aws's `bin/verify_offline.py` is `verifier/verify_offline.py`;
  `bench/holytrinity-v2/verifier/` is `verifier/`.
- For the evaluation environment's log, `verifier/CHECKPOINTS.md` also describes `verify_receipt.exs` and `verify_receipt_checkpoint.exs`, the Elixir
  verifier of the source tree, and `CHECKPOINTS.md` names `bin/verify_chain.py`; none of the three is in this
  repository.
- `lab/checkpoint-vectors/` of the Requisition repository, the evaluation environment's vectors, is
  `checkpoint-vectors/` here, without its provenance note.
  `verifier/CHECKPOINTS.md` says that folder of the evaluation environment's vectors holds 39 cases, 6 that pass
  and 33 that are refused, and so does `checkpoint-vectors/manifest.json` (measured). The copy of 2026-11-16 held 32
  cases, 6 that pass and 26 that are refused; the copy of release 0.3.0 holds seven more, among them a forked history across a key change,
  and two cases changed their answer (see "Changes to the verifier from the files of 2026-11-19 to release 0.5.0"). The copy of 2026-11-16 at
  `61e49fea` said 26 cases; its source was corrected at `a4f5e4cb`, and this copy is the corrected file. The vector
  files did not change between `61e49fea` and `223774d6` (measured, `git diff`). "The tests run all four verifiers" refers to the source tree's
  tests; here `checkpoint-test.sh` runs `verifier/verify_offline.py`, which runs the other two Python files, over the evaluation
  environment's vectors.

`checkpoint-test.sh`, which runs the check over the evaluation environment's vectors, was written for this
repository. It runs `verifier/verify_offline.py` with the checkpoint flags of each case of the evaluation environment
in `checkpoint-vectors/manifest.json` and compares the answer with the case's `expect`: exit 0 and the
PASS line's checkpoint sentence for `ok`, exit 6 and `verdict: FAIL (the log checkpoint: <code>)` for a refusal.

The vectors were made by the evaluation environment's own code, in one test run: the records by its signing path
under a development Ed25519 key whose seed is fixed, the checkpoints and the key change by its log, the witness
cosignatures by test witnesses written from the C2SP tlog-witness and tlog-cosignature specifications, and the
inclusion and consistency proofs by its read routes; the forked history by the same log rolled back and given other
records. Each negative case changes the producer's bytes in one stated way. The manifest's `expect` is the verdict
every offline verifier must give, and `lab_expect` the evaluation environment's own judgement; they differ in one
case, a policy naming an ML-DSA-44 witness, which the evaluation environment reads and these verifiers refuse by
name. None of these records is a 13 November record, and their key is not one of the AWS KMS keys of the
evaluation environment in `record/public-keys.json`. (Read in the source folder's provenance note.)

Each vector file of the evaluation environment is byte-equal to the file of the same name under `lab/checkpoint-vectors/` of requisition
(measured, by SHA-256). The copy of 2026-11-16 named `61e49fea9938`; the copy of release 0.3.0, the folder of this release too (measured, by SHA-256), is the folder after
the change of release 0.3.0, which adds the files `*forked-transition*`, `records/key-transition.forked.json` and
`proofs/consistency-3-7.old-changed.json` (the 3->7 proof with its `old` member changed to 2),
made by a later run of the same code (the source folder's provenance note says so), and changes `manifest.json`:

| Vector file of the evaluation environment | Source path (requisition) | SHA-256 |
|---|---|---|
| `checkpoint-vectors/arguments.json` | `lab/checkpoint-vectors/arguments.json` | `af1566902a162074748d1b8901ab241e9191425177848f3dc6fd2beeaf3f1aa9` |
| `checkpoint-vectors/lab-keys.json` | `lab/checkpoint-vectors/lab-keys.json` | `8983c19a52187ab93b57937cfe1f120cefec07325bd1b0e953572a81e1307b46` |
| `checkpoint-vectors/manifest.json` | `lab/checkpoint-vectors/manifest.json` | `c902043c6adf230084616d00be5dbed3bc8fa54e5d376751f0956de2a9e8de60` |
| `checkpoint-vectors/notes/a.cosigned` | `lab/checkpoint-vectors/notes/a.cosigned` | `59b9e1c7aba6de98e4a200889c32542dbdac28688bb144cf225b6c795cfb6cb4` |
| `checkpoint-vectors/notes/a.new-key` | `lab/checkpoint-vectors/notes/a.new-key` | `becfad92d8293a6ed62894dde85f18cb92d9c4a5e4c8f9d9ccb29cdca3b32fe0` |
| `checkpoint-vectors/notes/b.cosignature-time-over-max` | `lab/checkpoint-vectors/notes/b.cosignature-time-over-max` | `ca5bd1ddbc1211ad5ef2b0d77077a903b8218af6352beb0f2611c4ccbc3a6ebf` |
| `checkpoint-vectors/notes/b.cosigned` | `lab/checkpoint-vectors/notes/b.cosigned` | `180eb8308a5753bbac3f4f005ae34a0764622b701a0400c2d6822c3bbffdda16` |
| `checkpoint-vectors/notes/b.no-blank-line` | `lab/checkpoint-vectors/notes/b.no-blank-line` | `ce7e171117b0a24aa4106e974a5e9dec4e4dd38791ea473dc3083a5f0cf71856` |
| `checkpoint-vectors/notes/b.one-witness` | `lab/checkpoint-vectors/notes/b.one-witness` | `1453a993531b38d08f660a1d4d89ee530e7aaf218b86c5a178116e1e11beaded` |
| `checkpoint-vectors/notes/b.one-witness-twice` | `lab/checkpoint-vectors/notes/b.one-witness-twice` | `4506f51faa56a4a1ef24d9653b2dadfadf3a811892005b524ebafb6fa655530b` |
| `checkpoint-vectors/notes/b.outsider-and-one` | `lab/checkpoint-vectors/notes/b.outsider-and-one` | `a37ce49a3b7b6dd7a758d8eb1da8c061a5972107074f90516d0b441bb9e37e84` |
| `checkpoint-vectors/notes/b.three-witnesses` | `lab/checkpoint-vectors/notes/b.three-witnesses` | `0a30dd63196d71371773359bc72d12c229c96642cfc46ae480dc557c88c52476` |
| `checkpoint-vectors/notes/b.witness-line-changed` | `lab/checkpoint-vectors/notes/b.witness-line-changed` | `95ad304d3cbf8fcf48afaf0d78d3a28b36e9168271847e558a565ae76701cd3a` |
| `checkpoint-vectors/notes/c.cosigned` | `lab/checkpoint-vectors/notes/c.cosigned` | `95d7793793a46b8b417bd1ba35d6064905f6eb6c41d3ec2ffc4f2f96d10e5634` |
| `checkpoint-vectors/notes/fork.cosigned` | `lab/checkpoint-vectors/notes/fork.cosigned` | `6fcae6133c7bb34cbfcc8a8c00a6b8d9b7cc6d3c3a4cf8c0b8cf92d0eb7c8a0c` |
| `checkpoint-vectors/notes/fork.new-key` | `lab/checkpoint-vectors/notes/fork.new-key` | `2f373ada394cc7ac35b403bfb44c72654f6ae99bcd721b9a24979014e1d56de6` |
| `checkpoint-vectors/notes/forked-transition.cosigned` | `lab/checkpoint-vectors/notes/forked-transition.cosigned` | `fe30001fb7d372aa225e03670d7c7725f3990a51e7110cf1927022fca3a43830` |
| `checkpoint-vectors/notes/other-origin.log-note` | `lab/checkpoint-vectors/notes/other-origin.log-note` | `20a1bfac72832366d31ba0a707e150eda8e918899ef04d9e7a1692cacc0dfb44` |
| `checkpoint-vectors/notes/other-origin.relabelled` | `lab/checkpoint-vectors/notes/other-origin.relabelled` | `732c38b1c12670319c4c8d6127309d44dcc93551c071ddeefa92aa602d4ea451` |
| `checkpoint-vectors/policies/fork.policy` | `lab/checkpoint-vectors/policies/fork.policy` | `7e7d13c641d2c02b46f4a26f4478253dfa255c2830ecf4042be9ca5b70cff702` |
| `checkpoint-vectors/policies/forked-transition.policy` | `lab/checkpoint-vectors/policies/forked-transition.policy` | `c8a407c640f624ccf37887b4c6001fe14cafd2eb5f84525b58507cec11917e0e` |
| `checkpoint-vectors/policies/main.policy` | `lab/checkpoint-vectors/policies/main.policy` | `b77748d05eddc8661f6a69b8810b1f7cc03ada0f74f8386d99c7a51547f45015` |
| `checkpoint-vectors/policies/mldsa44-witness.policy` | `lab/checkpoint-vectors/policies/mldsa44-witness.policy` | `bb69a219ed7caa9b08449e62a78e38ff182abc1a470c051165ade42dd9c6bbed` |
| `checkpoint-vectors/policies/wrong-log-key.policy` | `lab/checkpoint-vectors/policies/wrong-log-key.policy` | `09f3c7fdfd7b6e13730dac724c37d9e011db6820c296580e5116731793e28b5f` |
| `checkpoint-vectors/proofs/consistency-3-7.json` | `lab/checkpoint-vectors/proofs/consistency-3-7.json` | `f7261811454f1fdf5cb459245272d3cc2f3fddd6cb0f7ee68d4f4d044cc36d13` |
| `checkpoint-vectors/proofs/consistency-3-7.old-changed.json` | `lab/checkpoint-vectors/proofs/consistency-3-7.old-changed.json` | `a55d0b451da14aaf549f217a3ce28e3c8cb4d994cb7ae68241b3e30e042f8284` |
| `checkpoint-vectors/proofs/consistency-3-8.json` | `lab/checkpoint-vectors/proofs/consistency-3-8.json` | `39e779cdb6de4c1ceffd05bfa42d28faad2a4f9652874079220233ef8dd93699` |
| `checkpoint-vectors/proofs/consistency-7-8.json` | `lab/checkpoint-vectors/proofs/consistency-7-8.json` | `42897ae9c74d0184847f4ebd38c26dc9664b172123f565b9491443b20cf48d6b` |
| `checkpoint-vectors/proofs/consistency-fork-3-7.json` | `lab/checkpoint-vectors/proofs/consistency-fork-3-7.json` | `e7b89eccf62d58e0abb6c3d1c26f449f5d91bfbddf7b8f18065a4abfc85b4785` |
| `checkpoint-vectors/proofs/consistency-forked-transition-3-7.json` | `lab/checkpoint-vectors/proofs/consistency-forked-transition-3-7.json` | `04304782538f312c249716eeb909b6cf5c6a5eb242c37578b1e6a2571d25c9f4` |
| `checkpoint-vectors/proofs/consistency-forked-transition-7-8.json` | `lab/checkpoint-vectors/proofs/consistency-forked-transition-7-8.json` | `370f87ffc00652d238eb857de86ca4b1726b51fa43b5a5682f4837df1a938160` |
| `checkpoint-vectors/proofs/inclusion-fork-1-at-7.json` | `lab/checkpoint-vectors/proofs/inclusion-fork-1-at-7.json` | `cb4bb3f4b54fcff6eac8eda42c9f591636fc1268be5dca4b0d8ef88b665eb620` |
| `checkpoint-vectors/proofs/inclusion-forked-transition-1-at-8.json` | `lab/checkpoint-vectors/proofs/inclusion-forked-transition-1-at-8.json` | `bb306bb27b4a3d1964f73fcda6918ca2e63aafcde63e5963f77d58ecbf96b654` |
| `checkpoint-vectors/proofs/inclusion-main-1-at-3.json` | `lab/checkpoint-vectors/proofs/inclusion-main-1-at-3.json` | `d85d46de7180afd836489d243df9b6eb9ac5cb0e3e72272b83ee94ea0df317f7` |
| `checkpoint-vectors/proofs/inclusion-main-1-at-7.index-moved.json` | `lab/checkpoint-vectors/proofs/inclusion-main-1-at-7.index-moved.json` | `98189d99e37e6b7466f79d4445dccdab74790d3ece7b22b6a9ea03348d3c589d` |
| `checkpoint-vectors/proofs/inclusion-main-1-at-7.json` | `lab/checkpoint-vectors/proofs/inclusion-main-1-at-7.json` | `b7da59f7376b01a5dadc83760727a3f2ca2b0b7f5e1f8ae23c24d7686c8b95dc` |
| `checkpoint-vectors/proofs/inclusion-main-1-at-7.other-leaf-hash.json` | `lab/checkpoint-vectors/proofs/inclusion-main-1-at-7.other-leaf-hash.json` | `5acfdacea7060855f696e97cce84694d3dc378b8203afbfe1084a75410018c20` |
| `checkpoint-vectors/proofs/inclusion-main-1-at-7.size-changed.json` | `lab/checkpoint-vectors/proofs/inclusion-main-1-at-7.size-changed.json` | `173c9bc19b79b7361cb659adfad902ad158feda6edc441b290dda0388fd679eb` |
| `checkpoint-vectors/proofs/inclusion-main-1-at-7.truncated.json` | `lab/checkpoint-vectors/proofs/inclusion-main-1-at-7.truncated.json` | `48aa7b3bfa522046d667ce4a79079d169953b63a75e25af48302b5ba51f41ab2` |
| `checkpoint-vectors/proofs/inclusion-main-1-at-8.json` | `lab/checkpoint-vectors/proofs/inclusion-main-1-at-8.json` | `37f0128170e0cf78d74f97b5d8e5fca37b1827b520f8f94076998e6a63213f0e` |
| `checkpoint-vectors/proofs/inclusion-other-1.json` | `lab/checkpoint-vectors/proofs/inclusion-other-1.json` | `dc34cd4578f1ca8c2c05eb3b2dc699fa809b002f5a0bea060b2bb35a0eadf8cb` |
| `checkpoint-vectors/records/fork-1.json` | `lab/checkpoint-vectors/records/fork-1.json` | `3c76a5b5950026e8c9bd74e40af3a79b1e02754b2a0e5d71ad094f7dd56cb6eb` |
| `checkpoint-vectors/records/forked-transition-1.json` | `lab/checkpoint-vectors/records/forked-transition-1.json` | `e37e2b3b6c473d03e902ee932b9bda707e51d59185989d2d734191c306854856` |
| `checkpoint-vectors/records/key-transition.endorsement-changed.json` | `lab/checkpoint-vectors/records/key-transition.endorsement-changed.json` | `dc17fbfbfce5ef85d1cb7e89accf88dc95ede6e910b605f7b1128791ece8bb3c` |
| `checkpoint-vectors/records/key-transition.forked.json` | `lab/checkpoint-vectors/records/key-transition.forked.json` | `5c3f605da1c9ec095173c97ac7c3199f50434a445181a77fdcc36943bfb56b5e` |
| `checkpoint-vectors/records/key-transition.json` | `lab/checkpoint-vectors/records/key-transition.json` | `d6785e582d2a73e09e23e9c67050fce51a5f124604509f5391173e4e4bd8ad1d` |
| `checkpoint-vectors/records/main-1.cosignature-not-base64.json` | `lab/checkpoint-vectors/records/main-1.cosignature-not-base64.json` | `6b244a95677b23ae92f6540c9fcdfc349bc8bef17895664cdd8d06737933f23d` |
| `checkpoint-vectors/records/main-1.json` | `lab/checkpoint-vectors/records/main-1.json` | `1907203dd2890d6417050e84bc0e337b6cf5aea1cb96af36eefb1b35b7bef670` |
| `checkpoint-vectors/records/main-2.json` | `lab/checkpoint-vectors/records/main-2.json` | `e737f54315381bbccb8d8d238bb7fb2c5ab32db9bdc841ad7d21396642273cf4` |
| `checkpoint-vectors/records/other-1.json` | `lab/checkpoint-vectors/records/other-1.json` | `8f3cbd15a8343f9be313442cc3d0ca61e8ee894be7a5ccd61cf2c901c3a4ba5e` |

## The Elixir package source (`elixir/`)

`elixir/` is the source of a Hex package, `requisition_receipt_verifier`: the Elixir
receipt verifier `verify_receipt.exs` and its module for the evaluation environment's log checkpoint check, as a
library and a command. It is not run by
`verify.sh`. Its own `README.md` and `SOURCES.md` say how it is built and where its code comes from.

| Package file (its checkpoint files concern the evaluation environment's log) | Source | Source commit | SHA-256 | Changes |
|---|---|---|---|---|
| `elixir/sources/verify_receipt.exs` | `bench/holytrinity-v2/verifier/verify_receipt.exs` (requisition) | the changes of releases 0.3.0, 0.4.0 and 0.5.0, as for the verifier above | `04e9dbf1c3c9ca06044b756fa35b4a517ba3e689574ae39ba09a27047b931943` | none |
| `elixir/sources/verify_receipt_checkpoint.exs` | `bench/holytrinity-v2/verifier/verify_receipt_checkpoint.exs` (requisition) | the changes of releases 0.3.0, 0.4.0 and 0.5.0, as for the verifier above | `2d0bb272a1256e529a1087a7805050d2756fd180f3df5fa36718bddf20ed8783` | in release 0.5.1, one match of `vkey/1` is written as two `binary_part` calls with the same meaning, so that it compiles without a warning on Elixir 1.20; the source named here still has the old form |
| `elixir/VERDICTS.md` | `bench/holytrinity-v2/verifier/VERDICTS.md` (requisition) | the changes of releases 0.3.0, 0.4.0 and 0.5.0, as for the verifier above | `167efec474debec4dee2cbad43860ad3001d235691fa603841b167914e4106c6` | none |
| `elixir/CHECKPOINTS.md` | `bench/holytrinity-v2/verifier/CHECKPOINTS.md` (requisition) | the changes of releases 0.3.0, 0.4.0 and 0.5.0, as for the verifier above | `d203dca7ab0f432d43e19c9fb2fdb383d5a0ea6350937ea387b780d877fe6bbd` | none |
| `elixir/LICENSE` | this repository's `LICENSE` | | `cfc7749b96f63bd31c3c42b5c471bf756814053e847c10f3eb003417bc523d30` | none |

`elixir/lib/verify_receipt.ex`, `elixir/lib/log_checkpoint.ex` and `elixir/lib/requisition_receipt_verifier/cli.ex`
are made from the two scripts by `elixir/scripts/derive.exs`, mechanically; `elixir/SOURCES.md` states each step.
The package's tests (`elixir/test/package_test.exs`) pin the two scripts by SHA-256 and compare each derived file
with what `derive.exs` makes, byte for byte. The other files of the folder (`mix.exs`, the Mix task, `README.md`,
`SOURCES.md`, `NOTICE`, `.gitignore`, `derive.exs`, the tests) were written for the package.

The script of 2026-11-19 loads OTP's crypto application in a line of its own before its first module. An Erlang build
that warns when the crypto module is loaded before its application then writes nothing ahead of the verifier's first
line (measured on OTP 28 built against OpenSSL 3.5: without the line, a blank line and a two-line warning on standard
output before the verdict; with it, none). In the package that line is the first of
`RequisitionReceiptVerifier.CLI.main/1`.

For the files of 2026-11-16, measured on that date: `mix test` in `elixir/` gives 7 tests, 0 failures; `mix
hex.build` from two fresh copies of this repository gives the same tarball, byte for byte.

## The interoperability folder (`interop/`)

Added after v0.1.0. Written for this repository: `interop/README.md`, `interop/build-cases.py`, `interop/run-all.sh`,
`interop/cases.tsv` (derived by `build-cases.py` from `record/` and `interop/vectors/`; SHA-256
`be385c339c765ead8dfd68645d5116b873c806f6002e6a8df8fd6ed4e94a3f96`), and everything under `interop/verifiers/`.
The harnesses call the libraries they test and contain no copy of them.

The test vectors are third-party files. Their sources, pinned commits and licences are in
`interop/vectors/PROVENANCE.md`.

| File | Source | SHA-256 | Changes |
|---|---|---|---|
| `interop/vectors/acvp_sigver_mldsa87_pure_external.json` | NIST ACVP-Server v1.1.0.43, ML-DSA-sigVer-FIPS204 | `768460682c2d81e101eeeefac12a0cfdb5d4712e0f718c2212bcfdf0a4a90522` | a subset of the upstream file, as described in `interop/vectors/PROVENANCE.md` |
| `interop/vectors/wycheproof_mldsa_87_verify_test.json` | C2SP Wycheproof, `testvectors_v1/mldsa_87_verify_test.json` | `54adffe10f6dad7941ffd97f77ad4e5c85cb3a54d44cf5ce1c95cb1757b9ba14` | none |
| `interop/vectors/LICENSE.nist-acvp-server` | NIST ACVP-Server | `7d1308ff19c82f712268ec64951db2fa0ed04b7ec6158b449842210ad79e3d85` | none |
| `interop/vectors/LICENSE.wycheproof` | C2SP Wycheproof | `58d1e17ffe5109a7ae296caafcadfdbe6a7d176f0bc4ab01e12a689b0499d8bd` | none |

`interop/vectors/PROVENANCE.md` is the provenance note of the vector files; it was reworded in four places for this repository: two
referred to files outside this repository, and two used a term not defined here.

Up to the change of licence below, no file from v0.1.0 changed except `README.md` (an `interop/` entry in the file list, a section "Other verifiers", a
licence line for the vectors, the description of Requisition worded as "an authority of record", and the paragraph on
`DEGRADED (lab)` narrowed to the two records here), this file, `SHA256SUMS`, the three files
`verifier/verify_offline.py`, `verifier/lab-verify` and `verifier/verify_receipt.py` (see "The verifier" above), and
`verifier/vendor/VENDORED.md` (one sentence: the two vector files are now in this repository).

## How the copy was checked

For the v0.1.0 copy, before that tag was published:

- `sh verify.sh` passes on Python 3.11.15 and 3.12.3, in an empty environment (`env -i`), with identical output.
- A system-call trace (`strace -f -e trace=network`) of `sh verify.sh` shows no network system calls.
- `sh tamper-test.sh` passes: the untouched copy verifies and each of the eight tampered copies is refused.
- The strict Ed25519 rules in `verify_receipt.py` and `lab-verify` were reviewed independently against 102
  adversarial inputs (small-order, mixed-order and non-canonical keys and signatures) with no acceptance.

For the files of 2026-11-15, measured on that date:

- `sh verify.sh` exits 0 and prints the same output as with the v0.1.0 files, equal to `expected-output.txt`, on
  Python 3.11.15 and 3.12.3, in an empty environment (`env -i`).
- `sh tamper-test.sh` exits 0: the untouched copy verifies and each of the eight tampered copies is refused; its
  output equals the output with the v0.1.0 files.
- A system-call trace (`strace -f -e trace=network`) of `sh verify.sh` shows no network system calls.
- The 102 inputs of that review (4 valid signatures that must be accepted, 98 adversarial inputs that must be
  refused), given to `ed25519_verify` of `verifier/verify_receipt.py`: all 102 get the expected answer, 4 accepted and
  98 refused, on Python 3.11.15 and 3.12.3. The v0.1.0 file gives the same 102 answers. `ed25519_key_acceptable` and
  `ed25519_signature_canonical` of `verifier/lab-verify` answer the same on all 102 inputs as in v0.1.0. The inputs
  were given to these functions directly; the 95 of them that the review also ran through the command line were not
  run again.

For the files of 2026-11-16, measured on that date:

- `sh verify.sh` exits 0 and its output equals `expected-output.txt`, on Python 3.11.15 and 3.12.3, in an empty
  environment (`env -i`).
- `sh tamper-test.sh` exits 0, with the same output as with the files of 2026-11-15.
- `sh checkpoint-test.sh` exits 0: 32 cases of the evaluation environment, 6 pass and 26 are refused by name, each as the manifest expects, on
  Python 3.11.15 and 3.12.3, with the same output on both.
- A system-call trace (`strace -f -e trace=network`) of `sh verify.sh`, and one of `sh checkpoint-test.sh` over the
  evaluation environment's vectors, shows no network system calls.
- `python3 -B -I tools/check-licence.py` passes.

For the files of 2026-11-19 (the tables above), measured on that date:

- `sh verify.sh` exits 0 and its output equals `expected-output.txt`, on Python 3.11.15 and 3.12.3, in an empty
  environment (`env -i`). `expected-output.txt` changed with these files: each of the four passing answers in it now
  prints the fixed sentence, the signed deadline and `No time was compared.`, 14 lines more in all, and no other line
  differs from the output with the files of 2026-11-16.
- `sh tamper-test.sh`, and `sh checkpoint-test.sh` over the evaluation environment's vectors, exit 0 on both Python
  versions, each with the same output as with the files of 2026-11-16.
- `sh pass-test.sh` exits 0 on both Python versions, with the same output on both: 15 cases, each as expected. With
  the files of 2026-11-16 it exits 1: 10 of the 15 cases are not as expected.
- A system-call trace (`strace -f -e trace=network`) of `sh verify.sh`, and one of `sh pass-test.sh`, shows no
  network system calls.
- `python3 -B -I tools/check-licence.py` passes.
- In `elixir/`, `mix compile --warnings-as-errors` and `mix test` pass (17 tests) on Elixir 1.19.2 and OTP 28.

## The licence from release 0.2.0 (Apache License 2.0)

Releases up to and including v0.1.0 were published under the Requisition-Offline-Verifier Verification Licence 1.0,
and they stay under it: that text is `LICENSE` at the tag v0.1.0. From release 0.2.0, this repository is licensed
under the Apache License 2.0 (`LICENSE` is the same file at the tag v0.2.0):

- `LICENSE` is the Apache License 2.0 text, 11,358 bytes, SHA-256
  `cfc7749b96f63bd31c3c42b5c471bf756814053e847c10f3eb003417bc523d30`.
- `NOTICE` names the copyright holder and the NIST source of the ACVP vectors; `THIRD-PARTY.md` lists the files
  that keep their own licences. The Apache License does not require either file of this repository; they are kept
  so that the copyright holder and the third-party licences are stated in one place.
- Each source file written for this repository starts with an `SPDX-License-Identifier: Apache-2.0` line and the
  copyright line, as a convenience for readers and tools; the licence does not require them.
  `python3 -B -I tools/check-licence.py` checks the licence text, the NOTICE, those headers, and that the
  interop downloads are pinned by hash.
- The interop harnesses' downloads are pinned: `interop/verifiers/pyca-cryptography/requirements.txt` (pip, by
  SHA-256), `interop/verifiers/noble-post-quantum/package-lock.json` (npm, by SHA-512), and the Bouncy Castle jar by
  SHA-256 in `interop/run-all.sh`. Each harness's README says where its digest came from.

## The stand-alone check (`tools/check-stands-alone.py`), 2026-11-19

`tools/check-stands-alone.py` was written for this repository. `python3 -B -I tools/check-stands-alone.py` reads
every text file here and reports a line that points a reader at something the reader cannot open: the source tree
of the issuing server (its application name, one of its Elixir source files, one of its functions, a path under one
of its folders in whatever form the path is written, one of its own commands), a home directory, a private working
folder, the project's internal workflow wording, or a secret-shaped string. What it keeps is listed in the file,
each entry with its reason:

- `verifier/lab-verify` and `verifier/verify_offline.py`. They are byte copies (see "The verifier" above), and
  their comments cite source files of the issuing server by name. A copy is not edited here; the wording is
  corrected in each source, and a copy made after that correction carries it. The entry is reported once a copy
  cites nothing.
- The reference number inside the signed `hands` label, in two places only: the `hands` member of a signed payload,
  which is under the record's signature, and the backtick quotation of exactly that label as signed in `README.md`,
  before its first section and in its correction note. A quotation that holds anything more is read like any other
  text, and the same characters anywhere else are reported.
- `record/public-keys.json`, the key file as the evaluation environment served it. Three of its `note` members
  carry a reference number, and its notes name the command that made each key.
- Paths that hold the name of a folder of the issuing server's tree and that a reader can open elsewhere: the lab
  record checker and three files of requisition-aws, named by their paths in their own repositories (the tables
  above give each one's copy here), and the library file of a Botan, an AWS-LC and a wolfSSL install folder in the
  three `compile.sh` scripts under `interop/verifiers/`. With them, files of the reader's own system: the program
  named in the first line of a script, and the Go tool and the Python of the folders a reader makes for two of the
  programs under `interop/verifiers/`.
- The source folder of the evaluation environment's vectors, in this file only: the table of vector files above
  gives the source path of every copied file, and a path under that folder is kept only when the file of the same
  name is in `checkpoint-vectors/`. `verifier/CHECKPOINTS.md` and `elixir/CHECKPOINTS.md`, byte copies of one page
  on the evaluation environment's log, name the same folder and are not read by this rule.
- The source folder of the receipt verifier, in this file and in `CHECKPOINTS.md` (a copy of requisition-aws's page
  on the evaluation environment's log, which says where that verifier's own page is): the tables above give the
  source path of every copied file of that verifier, and a path under that folder is kept only when the file of the
  same name is in `verifier/`, `elixir/` or `elixir/sources/`.
- `elixir/VERDICTS.md`, a byte copy of the receipt verifier's page of verdicts. One line of it cites a page of the
  issuing server's source tree by its path, so this rule does not read the copy. A copy is not edited here; the
  wording is corrected in its source, and a copy made after that correction carries it. The entry is reported
  once the copy cites no such path.

The same file checks what is said of the record's approval. It reads the `hands` label from the signed bytes of
`record/statement.json` and `record/decision.json`, and requires `README.md` to say, before its first section, that
one person operated both approver accounts, quoting the label as signed, and to say it again in its list of what
a pass does not prove. It refuses, in every file, the wordings
that would say otherwise: the wordings of the classes its file lists (a person noun after a
word that counts more than one or sets one person apart from another; a compound of two or four with man, person,
party or eyes; "dual" right before control, approval or authorisation; approvers said to be named), with every hyphen
and dash read as a hyphen, zero-width characters removed and each paragraph read whole across its line breaks (a
blank line holds only spaces and tabs), where the file of 2026-11-19 refused
three spellings on one line only; wordings outside those classes are not found; what it keeps is the dated
correction note in `README.md`, which quotes what the tag `v0.1.0` said, `verifier/lab-verify`, a byte copy whose two
lines say what the label does not show, and, word for word, the one sentence of the list of what a pass does not prove
that states the opposite (the same words without their "not" are refused: measured, in a copy).
`README.md` gained that sentence in its second paragraph, the item in that list, and the section
"Correction (2026-11-19)".

On the same date the "Install" section of `README.md` was changed: it named the three published companion
packages, their registry pages and the value each download is compared with. The digests then were computed
from the files of the release of 2026-11-17; the npm and Hex files were also downloaded from their registries
and gave the same digests. The "Install" section of release 0.5.1 names the 0.5.1 packages of `requisition-aws` and `requisition-ts`, released before
this one, and the 0.5.1 package of this repository, and gives the digests of the packages built for those releases; the
0.5.0 packages of `requisition-aws` and `requisition-ts` stay published.

## Signed releases

Up to 0.2.0, the commits and release tags of this repository were signed with the OpenPGP key of Ayla Croft,
fingerprint `24FE 4F05 E3E8 EC26 1462  A0C7 82A6 7035 D628 7F15`. That public key is published independently at
`https://github.com/HackTuah.gpg`, Ayla Croft's GitHub account.

Release 0.3.0 was signed with the OpenPGP key `D768 0C0A 9809 7814 BEA0  D390 41CF 37DD AE6B 3873` (Ed25519), the
release key of Sudo Apt Holdings LLC (Script Kitty OS & Labs) at that time. That key is now retired: `RELEASE-SIGNERS`
lists it with the status `retired`, it signs no tag, and it signed once the statement `RELEASE-SIGNERS-TRANSITION`.

From 0.4.0, a release tag carries two signatures. The first, the one that counts, is the ML-DSA-87 signature of the
release key, which names the tag in the statement `RELEASE-TAG.json` (`RELEASE-KEYS.json` lists the release keys). The
second, the classical second line, is an OpenPGP signature made by one of two ECDSA P-384 hardware keys, fingerprints
`C771 A566 5D5C F034 B41C  088F 30B6 E419 A791 420A` and `EB19 574E 7D29 DA1C FF68  9BF0 E134 CB4A 761F 7132`;
`RELEASE-SIGNERS` lists both with the status `release`, and `RELEASE-SIGNERS.asc` holds their public keys. To check a
release, follow "Verify this release" in `SECURITY.md`, and take the fingerprints and the key digest from a place
outside the release: this repository or the release itself does not show who signed it.

On 2026-12-06 the release keys changed for release 0.4.0. The ML-DSA-87 release key before it, whose SHA-256 begins
`f9f126a1`, signed the statement `RELEASE-KEY-TRANSITION.json` naming the new release key, whose SHA-256 begins
`e3a5a890`. The OpenPGP key `D768...` signed the statement `RELEASE-SIGNERS-TRANSITION`, which names the two hardware
keys above. Both earlier keys are retired and sign no release. The earlier ML-DSA-87 key stays in `RELEASE-KEYS.json`
with the status `retired` and the digest lists it signed. A standby key, listed with the status `standby`, signs only
a revocation of the release key.
