# Requisition offline verifier: two signed records of one approval, from an evaluation environment with Ed25519 and ML-DSA-87 keys in AWS KMS

This repository holds two signed records of one approval, a statement and a decision, and the program that verifies them. Anyone can run the verification on their own machine, offline, with one command.

The records come from a run on 13 November 2026 in Requisition's evaluation environment, in which an AI agent asked to send a refund. [Requisition](#about-requisition), an authority of record for agent actions, held the request until it was approved by two separate accounts, then signed its decision. Both approver accounts were operated by one person in this run, as the signed `hands` label of each record states: `"hands": "one-person (G-301)"`.

Each of the two records carries two signatures over the same bytes, both made inside AWS KMS keys of the evaluation environment: Ed25519 (RFC 8032) and ML-DSA-87 (FIPS 204), a post-quantum signature standard.

The evaluation environment is not part of a production release of Requisition. A production release refuses to start with the evaluation environment's development keys. By default a production release of Requisition does not serve `/v1`, and it signs its own receipts with Ed25519 under a key it reads from its environment. An install can switch on the `/v1` execute API and records of version 1 (signed with ML-DSA-87, alone or with ECDSA P-384); both are off by default. [What a pass proves, and what it does not](#what-a-pass-proves-and-what-it-does-not) states the limits exactly.

## Verify it

Requirements: Python 3.11 or newer and a POSIX shell. It was tested with Python 3.11.15, 3.12.3, 3.13.12, 3.14.3 and 3.15.3 on Linux; other versions were not tested. From a copy of this repository there is nothing to install. No network access is used.

```
sh verify.sh
```

The last line is `RESULT: PASS (the statement and the decision verify; the decision's signed verdict is allow)` and the exit status is 0. `verify.sh` also checks that the two records are the statement and the decision of one act: the decision's signed `statement_id` must be the statement's `receipt_hash`. The full output should equal [`expected-output.txt`](expected-output.txt):

```
sh verify.sh | diff - expected-output.txt && echo identical
```

To see verification fail, run the negative tests. Each one copies the folder to a temporary directory, changes one thing, and expects a refusal:

```
sh tamper-test.sh
```

| Change | Result |
|---|---|
| Refund amount changed by one minor unit | Refused: the recomputed action hash no longer equals the signed one |
| One bit flipped in an Ed25519 signature | Refused: `signature_invalid` |
| One bit flipped in the ML-DSA-87 signature | Refused: ML-DSA-87 signature invalid |
| One character changed in the signed payload | Refused: the record hash no longer matches |
| Ed25519 public key replaced by another valid key | Refused: `signature_invalid` |
| Ed25519 public key replaced by the identity point, with a signature forged to match | Refused: `lab_key_not_prime_order` |
| ML-DSA-87 co-signature removed | Refused: the post-quantum signature is required |
| The statement copied over the decision | Refused: `receipt_type_unexpected` |
| The decision given as the statement | Refused: `receipt_type_unexpected` |

It then checks what the scripts ask for: that `verify.sh` asks `verify_offline.py` for the statement's type, the decision's type and the decision's `statement_id`, and that `interop/run-all.sh` fails when a verifier reports fewer cases than its cases file holds.

To run the conformance corpus through this kit's verifiers (every row of the receipt verifier, lab-verify, `verify_offline.py` and the two scripts; the last line says whether every row answered as `conformance/cases.json` says):

```
sh conformance/run.sh
```

Every refusal of these verifiers ends with a line `verdict_code: <code>`, and every code is a row of the corpus's one
code table, `conformance/codes.json`. The codes of each verifier of this kit, as the table lists them
(`conformance/run.sh` checks these lines against it):

- `receipt` (`verifier/verify_receipt.py` and the Hex package): `checkpoint_algorithm_unsupported`, `checkpoint_before_transition`, `checkpoint_consistency_invalid`, `checkpoint_consistency_unproven`, `checkpoint_inclusion_invalid`, `checkpoint_key_fork`, `checkpoint_leaf_malformed`, `checkpoint_no_trusted_signature`, `checkpoint_note_malformed`, `checkpoint_older_than_held`, `checkpoint_origin_mismatch`, `checkpoint_proof_malformed`, `checkpoint_quorum_not_met`, `checkpoint_signature_invalid`, `checkpoint_split_view_at_held_size`, `checkpoint_transition_root_mismatch`, `checkpoint_transition_unendorsed`, `checkpoint_witness_reached_twice`, `cosignature_stripped`, `displayed_field_mismatch`, `ed25519_unavailable_in_runtime`, `envelope_malformed`, `floor_missing`, `floor_unknown`, `key_algorithm_not_v1`, `key_algorithm_unknown`, `key_file_malformed`, `key_fingerprint_mismatch`, `key_id_mismatch`, `key_is_example`, `key_not_valid_at_signing`, `key_public_key_malformed`, `key_revoked`, `key_status_not_active`, `key_status_unusable`, `key_valid_from_unusable`, `key_valid_to_unreadable`, `key_verification_ended`, `key_window_unreadable`, `lab_authority_group_inconsistent`, `lab_record_family_unsupported`, `line_algorithm_mismatch`, `line_algorithm_unknown`, `mldsa87_unavailable_in_runtime`, `pq_missing`, `public_key_malformed`, `receipt_hash_mismatch`, `receipt_hash_missing`, `registry_duplicate_key`, `registry_missing_key`, `registry_not_supplied`, `required_line_missing`, `signature_invalid`, `signature_malformed`, `signed_bytes_over_bound`, `signed_instant_unreadable`, `signed_metadata_missing`, `signed_occurred_at_unreadable`, `signed_outside_key_validity`.
- `lab` (`verifier/lab-verify`): `lab_act_hash_absent`, `lab_act_hash_alg_absent`, `lab_act_hash_alg_unknown`, `lab_act_hash_mismatch`, `lab_authority_group_inconsistent`, `lab_checkpoint_unchecked_mldsa87`, `lab_cosignature_stripped`, `lab_dev_key`, `lab_displayed_field_mismatch`, `lab_hands_unsupported`, `lab_helper_hash_mismatch`, `lab_key_algorithm_unknown`, `lab_key_file_malformed`, `lab_key_fingerprint_mismatch`, `lab_key_id_mismatch`, `lab_key_not_dev`, `lab_key_not_prime_order`, `lab_key_not_valid_at_signing`, `lab_key_public_key_malformed`, `lab_key_revoked`, `lab_key_status_not_active`, `lab_key_window_unreadable`, `lab_kms_key`, `lab_kms_key_arn_mismatch`, `lab_kms_key_not_kms`, `lab_label_missing`, `lab_pq_missing`, `lab_receipt_hash_mismatch`, `lab_receipt_hash_missing`, `lab_record_family_unsupported`, `lab_record_kind_not_lab`, `lab_recorded_no_authority`, `lab_signature_malformed`, `lab_signature_non_canonical`, `lab_signature_unchecked_mldsa87`, `lab_signed_instant_unreadable`, `lab_signed_payload_unreadable`, `lab_signer_not_accepted`, `lab_v1_verified`, `lab_verifier_unavailable`.
- `offline` (`verifier/verify_offline.py`): `act_hash_alg_unknown`, `act_hash_mismatch`, `checkpoint_not_established`, `cosignature_invalid`, `cosignature_malformed`, `cosignature_stripped`, `inner_answer_unexpected`, `key_algorithm_unknown`, `key_fingerprint_mismatch`, `key_not_valid_at_signing`, `key_public_key_malformed`, `key_revoked`, `key_status_unusable`, `key_window_unreadable`, `lab_cosignature_stripped`, `lab_dev_key`, `lab_kms_key`, `lab_recorded_no_authority`, `lab_signature_unchecked_mldsa87`, `lab_v1_verified`, `pq_missing`, `receipt_hash_mismatch`, `receipt_hash_missing`, `receipt_type_unexpected`, `record_form_ambiguous`, `signature_invalid`, `signature_malformed`, `signed_instant_unreadable`, `signed_payload_unreadable`, `signer_not_accepted`, `statement_id_mismatch`.

No flag of these verifiers lifts the refusal of a record whose signed bytes announce a co-signature it does not
carry; `--allow-classical-only` lifts the post-quantum expectation alone (`--cosignature-checked-by-caller`, which a
caller once gave, is an argument none of them takes). `lab-verify` and `verify_offline.py` accept the signer `kms`
alone unless `--accept-signer` names more (`--accept-signer any`: every signer). A pass is a KMS pass only when the
record's signed signer is `kms` and every entry of the key file that holds its public key says signer `kms`; any other
pass is a lab pass (exit 8, `lab_dev_key`), never exit 0. The receipt verifiers read no signer: a receipt and its
registry have no signer member.

To check that the files are the ones published here:

```
sha256sum -c SHA256SUMS
```

On macOS use `shasum -a 256 -c SHA256SUMS`.

## Install

This verifier is not a package: it is the files of this repository. There are two ways to get them, and neither downloads and runs a script.

- **A copy of this repository.** There is nothing to install; run `sh verify.sh` as above.
- **The release's kit archive**, `Requisition-Offline-Verifier-<version>.tar.gz`, attached to the GitHub release. It holds the files of this repository at the release tag, in the folder `Requisition-Offline-Verifier-<version>/`, among them `SHA256SUMS`. A digest inside the same archive is not an anchor by itself: whoever changes a file of the archive can write `SHA256SUMS` again. So check the archive first, as step 8 of "Verify this release" in [`SECURITY.md`](SECURITY.md#verify-this-release) says: it compares the archive with the tree of the signed tag, whose signature step 1 checks. Then:

```
python3 -I <repo>/tools/check-kit-archive.py --repo <repo> --tag v<version> Requisition-Offline-Verifier-<version>.tar.gz
tar -xzf Requisition-Offline-Verifier-<version>.tar.gz
cd Requisition-Offline-Verifier-<version>
sha256sum -c SHA256SUMS
sh verify.sh
```

`<repo>` is a clone of this repository at the tag, as step 1 of that section makes it.

Three companion packages are published. None of them is needed to run this verifier.

| package | version | registry page | what it is |
|---|---|---|---|
| `requisition-aws` | 0.5.1 | PyPI: <https://pypi.org/project/requisition-aws/0.5.1/> | Python adapters for Requisition's evaluation environment and an offline check of its records |
| `requisition-ts` | 0.5.1 | npm: <https://www.npmjs.com/package/requisition-ts/v/0.5.1> | a TypeScript SDK and an MCP proxy for the same environment |
| `requisition_receipt_verifier` | 0.5.1 | Hex: <https://hex.pm/packages/requisition_receipt_verifier/0.5.1> | the Elixir receipt verifier, built from [`elixir/`](elixir/README.md) of this repository |

These are the only package names this project publishes under: `requisition-aws` on PyPI (<https://pypi.org/project/requisition-aws/>), `requisition-ts` on npm (<https://www.npmjs.com/package/requisition-ts>) and `requisition_receipt_verifier` on Hex (<https://hex.pm/packages/requisition_receipt_verifier>). A package with a similar name on any registry is not ours.

Earlier versions: `requisition-aws` 0.1.0, 0.2.0 and 0.2.1 are yanked on PyPI; `requisition-ts` 0.0.0-stage, 0.1.0, 0.2.0 and 0.2.1 are deprecated on npm; `requisition_receipt_verifier` 0.1.0 and 0.2.0 are retired on Hex. Versions 0.3.0, 0.4.0 and 0.5.0 of `requisition-aws` and `requisition-ts`, and 0.3.0, 0.4.0 and 0.4.1 of `requisition_receipt_verifier`, stay published; release 0.5.1 does not yank, deprecate or retire them.

A registry page is not an anchor by itself. Compare what you download with the values below: they are in this repository, whose release tags are signed (see [Signed releases](PROVENANCE.md#signed-releases)).

**PyPI, by the file's SHA-256.** Download without installing, then compute the digest:

```
python3 -m pip download --no-deps requisition-aws==0.5.1
sha256sum requisition_aws-0.5.1-py3-none-any.whl
```

| file | SHA-256 |
|---|---|
| `requisition_aws-0.5.1-py3-none-any.whl` | `13e23213975c7fc0a1e31a7398ddc4e661c9279553c86502e3269cc39178bf3f` |
| `requisition_aws-0.5.1.tar.gz` | `6c0319c7c16c4b9a414e91ed13a43e2799a4e8feaba85c6ae332a4d844010803` |

To make pip refuse any other file, install with `python3 -m pip install --require-hashes -r requirements.txt`, where `requirements.txt` gives `--hash=sha256:<digest>` for this package and for each of its dependencies.

**npm, by the registry's `integrity` value.** npm compares the package file it downloads (the tarball) with that value, and a `package-lock.json` keeps it.

```
npm view requisition-ts@0.5.1 dist.integrity
```

Expected: `sha512-rl/1HbQAdKAacJ9vlE05khahkm8W+JJjQDzbleK5V+bi8laCgO4mP7tzIB6MHdIJvL/SQ6LynedzQX1TKiYlnQ==`. To compute it from the file: `npm pack requisition-ts@0.5.1`, then `openssl dgst -sha512 -binary requisition-ts-0.5.1.tgz | openssl base64 -A` prints the part after `sha512-`. The SHA-256 of that file is `410de7905fffa4b592cc1ab54ce119be0f26ed036e2e074d1b5d2a093c06d886`.

**Hex, by the checksum in `mix.lock` and the signed tag.** After `mix deps.get`, the last value of the package's entry in `mix.lock` is the SHA-256 of the downloaded package file, and Mix refuses a later download that does not match it. Expected: `1324a5cbfc35e9f9eab212001e8779798eee98c0459d2012f713f306b833661e`. `mix hex.package fetch requisition_receipt_verifier 0.5.1` downloads the same file without adding a dependency, for `sha256sum`. Each of the 12 files inside the package is, byte for byte, the file of the same name under `elixir/` at this repository's signed tag `v0.5.1`.

## What happened in the run

1. An AI agent asked, through a tool call, to refund 12.50 USD to a customer account, reason "duplicate charge". The exact arguments are in [`record/arguments.json`](record/arguments.json).
2. The request was approved by two separate accounts, neither of them the requester's.
3. Requisition signed a **statement** ([`record/statement.json`](record/statement.json), sequence 15). It fixes the hash of the action, a digest of what the approvers were shown, and the identifiers of the two approver accounts.
4. Requisition signed a **decision** ([`record/decision.json`](record/decision.json), sequence 16, verdict `allow`). It names the statement it follows and carries the same action hash.

## What the verifier checks

`verify.sh` runs the same three checks on the statement and on the decision. Each check judges one record: its authenticity and its binding to the action.

**1. The record is bound to this exact action.** The verifier recomputes a SHA-384 hash over a canonical form of the arguments and the action type, and compares it with the hash inside the signed bytes. It does the same for the digest of what the approvers were shown. An approval for "refund 12.50" cannot be presented as an approval for "refund 12.51".

**2. The Ed25519 signature is valid.** The signature and the record hash are checked against the Ed25519 public key in [`record/public-keys.json`](record/public-keys.json). The check is stricter than the bare RFC 8032 equation. It refuses:

- a non-canonical encoding of the public key or of R,
- a public key or R of small order,
- a public key outside the prime-order subgroup,
- S not below the group order.

The bare equation accepts some inputs it should not. Under the identity public key, for example, a signature can be forged for any message. The negative tests include that case.

**3. The ML-DSA-87 signature is valid.** A second signature over the same bytes is checked against the ML-DSA-87 public key in the key file (pure ML-DSA, empty context string). `--require-pq` makes a missing or invalid post-quantum signature a failure. `--accept-signer kms` refuses a record whose key entry is not marked as a KMS key.

As `verify.sh` runs it, the verifier reads three inputs and nothing else: the record, the arguments, and the public key file. Check 4 below adds the inputs it names. The verifier does not read the system clock.

**4. A log checkpoint of the evaluation environment, when you ask for one.** `verify.sh` does not run this check, and this repository holds no checkpoint of the evaluation environment for the two records above.

Given the flags `--checkpoint`, `--inclusion-proof` and `--witness-policy`, and optionally the tree size you hold, `verify_offline.py` also checks what the transparency log of the evaluation environment says of a record, after the record's own signature has verified:

- the record is included, by an RFC 9162 inclusion proof, under a checkpoint of the evaluation environment's log that the log key your policy names signed and that the witnesses your policy names cosigned, meeting its quorum;
- a checkpoint larger than the tree size you hold is shown, by an RFC 9162 consistency proof, to extend your tree;
- a checkpoint smaller than the tree size you hold, or of that size with another root, is refused.

A pass of this check shows that the record is in the evaluation environment's log at the checkpoint's tree size, and that this tree is an append-only extension of the tree you hold. It does not show that the checkpoint is the newest the evaluation environment's log has made, that the action ran, or anything about another record.

In the evaluation environment, a consistency proof covers only the tree you hold and the checkpoint given, and cannot show that another party was shown a different history; witness cosignatures are what can make that detectable, only for witness keys you configure yourself, at a threshold you choose, and as far as those witnesses are independent of the log. A cosignature of the evaluation environment shows what a key signed, never who holds the key.

If you keep the tree size you hold in a held-state file (`--held-state`), the evaluation environment's checkpoint is compared with that file and the check holds only as far as the file does: a lost or reset file compares the next checkpoint with nothing, and a file restored from a backup, copied from an older machine or written by someone else compares it with that older or chosen state. The file carries no signature or checksum of its own.

A refused checkpoint of the evaluation environment is named by its code, and `verify_offline.py` then ends with `verdict: FAIL (the log checkpoint: <code>)` and exit status 6. Not checked, in the evaluation environment: ML-DSA-44 witness cosignatures and a record whose own signature is ML-DSA-87 (both refused by name), the age of a checkpoint, and who runs a witness.

Each check of the evaluation environment's log, each input, every refusal code and what is not checked are stated in [`verifier/CHECKPOINTS.md`](verifier/CHECKPOINTS.md); what `verify_offline.py` adds to them is in [`CHECKPOINTS.md`](CHECKPOINTS.md). Both are unchanged copies from their source trees, so they name paths there; [`PROVENANCE.md`](PROVENANCE.md) maps those paths to this repository and states what differs.

To run the check on inputs made by the evaluation environment's own code, run `sh checkpoint-test.sh`. It runs `verify_offline.py` with these flags (and `--accept-signer any`: the key file of the vectors names no signer) over the 39 cases in [`checkpoint-vectors/`](checkpoint-vectors/manifest.json) and compares each answer with the one the case's manifest entry expects: 6 cases pass (a lab pass, exit 8: the vectors are signed by a development key) and 33 are refused, each by its code. It then gives the check 138 inputs of another form, made from four passing cases: each JSON file flag given a file that holds a bare JSON value (`false`, `null`, `0`, `""`, `[]` and four more); a proof's `hash`, its `leaf_hash`, the record's `cosignature` or the `signature` of a cosignature object written as `null`, `false`, `true`, `0`, `""`, `[]` or `{}`, or left out; and a bare JSON value as a co-signature beside the record (`--cosignature`, or the member beside the record in an answer), with and without the checkpoint flags of the evaluation environment. Each is refused (a held-state file of that form is a usage error), except a member left out, the empty text as the co-signature member, and the member beside the record in an answer, which pass: a value there that is not a four-field envelope is no co-signature (the record format: "null, empty or another type is no co-signature"), and the report says so in a line `co-signature: none (...)`. Last, it gives the held-state writer of `verify_receipt.py`, `verify_offline.py` and `lab-verify` a link planted at every name its temporary file may take: each must refuse the write and leave the file the link names unchanged. The last line is `RESULT: PASS (39 cases: 6 pass, 33 refused by name, each as expected; 17 runs with a held-state file; 138 runs with an input of another form, each as expected; 3 held-state writers never write through a planted link)`. The vectors were made in a test run of the evaluation environment, under a development key and with test witnesses; they are not the 13 November records, and their key is not one of the AWS KMS keys of the evaluation environment named below. Each negative case changes the producer's bytes in one stated way. [`PROVENANCE.md`](PROVENANCE.md) says where they come from.

### About `DEGRADED (lab)` in the output

The Ed25519 check prints `DEGRADED (lab)` and exits with code 8 for both records here, although both are valid. That is deliberate: this tool does not report full trust for a key that is not anchored in a trust root. The outer verifier expects exactly that answer for this profile and reports `verdict: PASS` when all three checks hold, and not otherwise. With the flags of check 4 it also requires that check to hold.

## What a pass proves, and what it does not

A pass proves that:

- each record is bound to exactly the arguments and action type in `record/arguments.json`;
- the Ed25519 signature and the ML-DSA-87 signature on each record are valid, over the same bytes, under the two public keys in `record/public-keys.json` that the key file marks as AWS KMS keys of the evaluation environment;
- the records have not changed since they were signed.

Every pass prints this sentence after the verdict:

> A pass shows these bytes were signed under the key you supplied. It is not permission to act. Whether an action may run is decided by the issuing system when it runs.

An expired decision is still a valid record. The verifier reports the deadline a record signs as history, with the time as the record signs it: `This decision allowed execution until <time>.` for a decision that allowed, and `This statement was valid until <time>.` for a statement. A record that is neither has no such line. It compares no window unless you give an instant: `--at YYYY-MM-DDTHH:MM:SSZ` adds one line saying whether the signed window was open or closed at that instant, and the exit status never depends on the window. A record of version 1 is different in one way: its key file can end a key's verification at an instant, so its verdict depends on the instant of verification, `--at` when given, else this machine's clock; every such pass names it (`key rule judged at <instant> (from --at)` or `(from this machine's clock)`), and so does every refusal by the key
rule. An argument a verifier does not take is a usage error (exit status 2), never skipped: a mistyped `--at` cannot pass in silence. The same record presented twice passes twice, with the same lines: refusing a second use is the work of the issuing system, not of a verifier. To run these cases on the two records here, run `sh pass-test.sh`; its last line is `RESULT: PASS (every case as expected)`. The rule and every line a pass can end with are stated in [`elixir/VERDICTS.md`](elixir/VERDICTS.md), section "What a pass says".

A pass does not prove the following, and this repository does not claim it.

- **The keys are evaluation keys, not a trust root.** Each entry of the key file is marked `"profile": "lab"`. You are trusting this repository to give you the right key file. A production deployment anchors its keys in a trust root that the relying party controls; that is not shown here.
- **Key custody is asserted, not verified.** The key file says the two private keys, keys of the evaluation environment, are held in AWS KMS and cannot be exported. An offline check cannot confirm where a private key lives.
- **The two approvals were not made by two independent persons.** Both approver accounts were operated by one person in this run. The signed bytes of each record say so, in the `hands` label quoted in the second paragraph of this page. What the run shows is that the action was held until two distinct approver accounts had approved it.
- **Nothing proves the action was carried out.** The records are a statement and a decision. A pass says nothing about what happened after the decision.
- **Signed times are not compared with the current time.** The statement carries `occurred_at`, `iat`, `nbf` and `exp`; the decision carries `occurred_at`, `decided_at`, `not_after` and `exec_not_after`. The verifier checks that each key was valid at the record's signed `occurred_at`; it does not check whether a record has since expired, and a time given with `--at` is reported and never changes the verdict. These are historical records.
- **One record is judged at a time.** A pass says nothing about other records of the same environment: whether a later record exists, or whether a record was withheld.
- **The server is not public.** You can verify the signed output of the run. You cannot reproduce the run.

## Keys

Two AWS KMS keys of the evaluation environment, in `us-east-2`, signed both records.

| | Ed25519 | ML-DSA-87 |
|---|---|---|
| KMS key spec | `ECC_NIST_EDWARDS25519` | `ML_DSA_87` |
| KMS signing algorithm | `ED25519_SHA_512` | `ML_DSA_SHAKE_256` |
| KMS message type | `RAW` | `RAW` |
| KMS key id | `303190ba-5445-49ec-9d8c-95b804b8c5cf` | `fd9cf1e7-608c-4f34-b5fe-cdf4cc37620d` |
| Public key length | 32 bytes | 2,592 bytes |
| Signature length | 64 bytes | 4,627 bytes |
| SHA-256 of the raw public key | `0e04c89cf177db8eb5db4d89dd6fbb89dd6d0ddbf08cc69c8131e91e65da210c` | `f28a4da4a0657c6dbc0a1558055ed8992f58dace0478492841ba86342893c71c` |
| SHA-256 of the SPKI DER returned by `GetPublicKey` | `54a22d4cc38d8b696fa65c4768dae955607ace1ff41d55096d47ff246e5fd9f2` | `30b2e060162cf4e0df25cd50b3d3168151f79a60d01d4a56a3e50954efbeac29` |

The full key ARNs, including the account id, appear inside the signed bytes of each record and in the key file. They are public on purpose.

The key file also lists two development keys of the evaluation environment (`"signer": "dev"`). They signed nothing in this repository, and `--accept-signer kms` refuses any record that names them.

## Reading the records

Each record file has two members: the Ed25519-signed envelope (`statement` or `decision`) and the ML-DSA-87 envelope (`cosignature`). Both envelopes carry the same `signed_payload`, a JSON string, and its SHA-256 as `receipt_hash`.

Fields in the signed payload that a reader may ask about:

| Field | Meaning |
|---|---|
| `metadata.act_hash`, `act_hash_alg` | The SHA-384 hash that binds the record to the action, and the name of the canonical form it was computed over |
| `metadata.display_digest` (statement), `display_projection_digest` (decision) | Digest of what the approvers were shown |
| `metadata.sanctioners` | Identifiers of the two approver accounts |
| `metadata.verdict` | The decision: `allow` |
| `metadata.statement_id` (decision) | The `receipt_hash` of the statement this decision follows |
| `metadata.kms_key_arn`, `metadata.cosign` | The AWS KMS keys of the evaluation environment that the record says signed it |
| `metadata.hands` | The hands label; its signed value is quoted in the second paragraph of this page |
| `metadata.profile` | `lab`: the evaluation key profile |
| `sequence`, `previous_hash` | Position in the environment's append-only record chain. The statement's `previous_hash` points to an earlier record that is not published here; the decision's points to the statement |
| `metadata.principal`, `caller_id`, `grant_id`, `request_id`, `chain_scope` | Identifiers internal to the evaluation environment |

## Repository contents

The list names the main files and folders; it is not every file (`SHA256SUMS` lists every file).

```
verify.sh              the one command
tamper-test.sh         negative tests
checkpoint-test.sh     check 4 over the evaluation environment's checkpoint vectors
pass-test.sh           what a pass says: the fixed sentence, the signed deadline, a time given with --at, the
                       instant a record of version 1 was judged at, lab-verify's signed verdict line
expected-output.txt    the output of verify.sh
CHANGELOG.md           what changed in each release
record/
  arguments.json       the arguments of the action
  statement.json       the signed statement
  decision.json        the signed decision
  public-keys.json     the public key file
verifier/
  verify_offline.py    binds the record to the arguments; checks the ML-DSA-87 signature; runs lab-verify
  lab-verify           checks the record's kind, labels and key entry; runs verify_receipt.py
  verify_receipt.py    checks the Ed25519 signature and the record hash; check 4
  CHECKPOINTS.md       check 4: each check, input and refusal, and what is not checked
  vendor/mldsa.py      third-party ML-DSA (FIPS 204) verification, unmodified
CHECKPOINTS.md         check 4: what verify_offline.py adds
checkpoint-vectors/    39 cases for check 4: records, checkpoints, proofs, policies, and the manifest
interop/
  README.md            what was measured with nine ML-DSA-87 verifiers, and what it does not show
  cases.tsv            260 cases built from the record and two sets of test vectors
  build-cases.py       derives cases.tsv; --check compares it with the committed file
  run-all.sh           runs every verifier it finds
  verifiers/           one folder per verifier: the harness and how to build and run it
  vectors/             the two test-vector files, their provenance and licences
elixir/                the Elixir receipt verifier, verify_receipt.exs, as the source of a Hex package
conformance/           the conformance corpus that this kit's verifiers and the `requisition-aws` and `requisition-ts` packages run: 2,744 cases, the
                       expected answers (cases.json), the one table of codes (codes.json), and run.sh, which runs
                       this kit's rows (the receipt verifier's, lab-verify's, verify_offline.py's, the scripts')
tools/
  conformance_run.py   the corpus runner run.sh uses (the same file the other repositories' tests run)
  check-licence.py     checks the licence, the NOTICE, the source headers and the interop download pins
  check-stands-alone.py  checks that no file points at a private source tree, at one machine or at internal workflow,
                       and that the page says who operated the approver accounts, as the record's signed label does
  check-kit-archive.py   checks a kit archive, file by file and mode by mode, against the tree of the tag it was made from
  check-doc-claims.py    checks that the documents agree with the files that decide what they state: keys, release
                       file names, versions, printed SHA-256 values, links
SECURITY.md            how to report a vulnerability privately, and how to verify a release
CONTRIBUTING.md        how to report a bug, propose a change, and what a change comes with
GOVERNANCE.md          who maintains the repository and who decides
PROVENANCE.md          where every file came from, with digests
SHA256SUMS             SHA-256 of every file
LICENSE                Apache License 2.0
NOTICE                 the copyright holder and the source of the NIST test vectors
THIRD-PARTY.md         the files that keep their own licences
```

The verifier uses the Python standard library and one vendored file, [`verifier/vendor/mldsa.py`](verifier/vendor/mldsa.py): mldsa-py 1.0.1 by Filippo Valsorda, pure Python, licensed CC0-1.0 OR 0BSD, copied unmodified. `verify_offline.py` refuses to load it unless its SHA-256 equals the pinned value. Its origin, digests and the test vectors it is checked against are in [`verifier/vendor/VENDORED.md`](verifier/vendor/VENDORED.md).

Tested with Python 3.11.15, 3.12.3, 3.13.12, 3.14.3 and 3.15.3 on Linux. A system-call trace of `verify.sh` shows no network calls.

## Other verifiers

`verify.sh` checks the ML-DSA-87 signatures with one library, mldsa-py. The folder [`interop/`](interop/README.md) holds a case file built from this record and from two sets of public test vectors, and a harness for each of nine ML-DSA-87 verifiers: mldsa-py, pyca/cryptography, Erlang/OTP `crypto`, @noble/post-quantum, Go `crypto/mldsa`, Bouncy Castle, AWS-LC, wolfSSL and Botan. [`interop/README.md`](interop/README.md) records that in runs on 14 November 2026 each reported no disagreement with the expected result on the cases it ran, and gives the versions, the commands to repeat the runs, which of these libraries share code, and what the runs do not show.

## About Requisition

Requisition is an authority of record for what AI agents and other automated actors are allowed to do. A consequential action is held until the approver accounts it requires have approved it, and the statements and decisions Requisition signs can be verified by a third party without access to the system that produced them. This repository shows that last property.

An approval record for a consequential action may need to be relied on for many years. A record whose signature could be forged later is a record that could be rewritten later. That is the reason for the second, post-quantum signature on the records here, which Requisition adds in its evaluation environment and, where an install switches it on, in a production release.

The Requisition server is not open source. This verifier and these records are published so that the verification can be checked independently.

## Records of version 1 and the cutover instant (release 0.4.0)

From release 0.4.0, the receipt verifiers (`verifier/verify_receipt.py` and the Hex package) read a record of version 1, whose signature lines are ML-DSA-87 and ECDSA P-384 (with SHA-384), only under the floor the relying party gives: `--floor nss` (an ML-DSA-87 signature decides alone) or `--floor commercial` (an ML-DSA-87 and an ECDSA P-384 signature, both of which must verify). Without a floor nothing is judged (usage, exit 2, `floor_missing`).

```sh
python3 verifier/verify_receipt.py --receipt RECORD.json --registry KEYS.json --floor nss|commercial [--at TIME]
python3 verifier/verify_receipt.py --receipt RECEIPT.json --registry KEYS.json --pq-required-from TIME
```

From release 0.5.0, `verifier/lab-verify` and `verifier/verify_offline.py` read a record of version 1 too. `lab-verify --floor nss|commercial` runs `verify_receipt.py` on it and passes through any answer other than a pass, unchanged. On a pass it reads the signed bytes and holds them to two rules (the receipt verifiers hold both too, below): the family of version 1 (the signed `schema_version` `requisition.receipt.v1`, a `receipt_type` of the closed list of the twelve record kinds of version 1, the profile `production`; else `lab_record_family_unsupported`, exit 5, not judged) and the authority group of the record format (the statement and the allow decision carry the whole group, its approval rule, basis, requester, seats, approval records, authenticator classes and hands, and meet its consistency table; any other record, and a deny decision, carries none of it; else `lab_authority_group_inconsistent`, exit 1). It then checks the act against `--act-hash`; a pass is exit 0, `verdict_code: lab_v1_verified`, and prints the hands and the verdict the record signs; a record that binds no act (the approval, the enrolment record) is `lab_act_hash_absent`, exit 1, as its record of version 0 is. `verify_offline.py --floor nss|commercial`, given a key file of version 1 as `--registry` and `lab-verify` as `--lab-verify`, binds the record to the arguments as for version 0 (the approval and the enrolment record bind no act: `act_hash_mismatch`, exit 1), then runs `lab-verify`, and passes (exit 0) only on `lab_v1_verified`; any other answer is FAIL, exit 3, with its code. No signer set applies to a record of version 1, so `--accept-signer` with one is usage (exit 2), and so are the log checkpoint's flags. Both were run over records of version 1 that the evaluation environment's lab path wrote and over generated mutations of them and of their key file: they passed through every refusal of the receipt verifier unchanged, and refused, beyond it, the records that bind no act. Both refuse, with its class's code, each record that the evaluation environment never writes but signed with its own keys (so the receipt verifier passes each): an authority group changed one way, an evidence record given a member of it, a record of another kind, schema or profile.

```sh
python3 verifier/verify_offline.py --arguments ARGS.json --act-type TYPE --record RECORD.json --registry KEYS-V1.json --lab-verify verifier/lab-verify --floor nss|commercial
```

From release 0.5.0, the receipt verifiers hold the same two rules for a record of version 1 whose `receipt_type` is of the `requisition.` namespace (`lab_record_family_unsupported`, exit 5; `lab_authority_group_inconsistent`, exit 1), and a member `verdict` only where its kind signs one (a decision `allow` or `deny`, a refusal `refuse`); a record of another namespace is judged on its signatures alone, and its pass says so. Releases 0.4.0 and 0.4.1 judge the signatures and the key rule only: a pass of theirs says nothing about the family, the profile or the authority group. The envelope of version 1 is closed: a member beside `signed_payload`, `receipt_hash` and `signatures` is `envelope_malformed` in every verifier of this kit (0.4.0 and 0.4.1 pass such a record and do not show the member as signed). A record file that is a record and also holds one under `decision`, `statement`, `record` or `receipt`, or holds two there, is a usage error, `record_form_ambiguous`, in `verify_offline.py`, as in the libraries. `lab-verify` prints the signed verdict of a decision only.

`--pq-required-from TIME` is the relying party's cutover instant for records of version 0: a record signed at or after it is refused, `pq_missing`, unless an ML-DSA-87 co-signature its signed metadata names covers its own signed bytes and verifies under a key of the key file valid when it was signed. Release 0.3.0 reads neither: it answers usage (exit 2) on a record of version 1 and on both flags. [`CHANGELOG.md`](CHANGELOG.md) lists every change of an answer.

## Release 0.3.0 and the tag v0.2.0

The tag `v0.2.0` refuses the records the evaluation environment has signed since 2026-11-19, whose `hands` label is spelled without its earlier suffix. Release 0.3.0 accepts both spellings, and its verifiers, the Hex package and the offline verifiers of requisition-aws and requisition-ts answer one set of rules, pinned by the corpus in [`conformance/`](conformance/README.md). What changed is in [`CHANGELOG.md`](CHANGELOG.md).

## Correction (2026-11-19)

The message of the tag `v0.1.0`, and the title of this page at that tag, said "two-person approval". The record does not show that. It shows two approver accounts, and one person operated both of them in this run; the signed bytes of each record say so: `"hands": "one-person (G-301)"`. The page at `v0.1.0` said this among the things a pass does not prove. The page at `v0.2.0` left that statement out; this page states it in its second paragraph and again among the things a pass does not prove. The published tags are not changed.

## Licence

From release 0.2.0, the files of this repository that are its own are licensed under the [Apache License 2.0](LICENSE), copyright Sudo Apt Holdings LLC (Script Kitty OS & Labs); see [`NOTICE`](NOTICE).

Earlier releases keep the licence they were published under: v0.1.0 is under the Requisition-Offline-Verifier Verification Licence 1.0.

The vendored ML-DSA library keeps its own licence: [`verifier/vendor/LICENSE.mldsa`](verifier/vendor/LICENSE.mldsa).

The test vectors in `interop/vectors/` keep their own licences: [`LICENSE.nist-acvp-server`](interop/vectors/LICENSE.nist-acvp-server) for the NIST ACVP file and [`LICENSE.wycheproof`](interop/vectors/LICENSE.wycheproof) for the Wycheproof file. [`THIRD-PARTY.md`](THIRD-PARTY.md) lists the files that keep their own licences.

The release tags are signed; [Signed releases](PROVENANCE.md#signed-releases) says which keys signed them and how to check one.

## Reporting a problem

If verification fails on an unmodified copy, please open an issue in this repository ([`CONTRIBUTING.md`](CONTRIBUTING.md)).

If you find an input that this verifier accepts and should refuse, or any other suspected vulnerability, do not open a public issue: report it privately, as [`SECURITY.md`](SECURITY.md), "Reporting a vulnerability", describes.
