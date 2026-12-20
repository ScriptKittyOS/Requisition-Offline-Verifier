# Security

## Reporting a vulnerability

Report a suspected vulnerability privately, through GitHub's private vulnerability reporting: open the Security tab of
this repository and choose "Report a vulnerability". Do not open a public issue for a suspected vulnerability.

Please include:

- the version, or the commit, you used;
- what you ran;
- what you expected;
- what happened.

You get a first answer within 14 days. A fix is released as a new version, and the entry of that version in
[`CHANGELOG.md`](CHANGELOG.md) names the change. The reporter is credited in that entry unless they ask not to be.

Fixes are made for the newest release only; the newest version is the first heading of [`CHANGELOG.md`](CHANGELOG.md).

Ordinary bugs and questions go to the repository's issues, as [`CONTRIBUTING.md`](CONTRIBUTING.md) describes.

## Records of version 1

Release 0.4.0's receipt verifiers (`verifier/verify_receipt.py` and the Hex package) read a record of version 1
(ML-DSA-87 and ECDSA P-384 signature lines) only under the floor the relying party gives, `--floor nss` or `--floor
commercial`; without one they judge nothing (usage, exit 2, `floor_missing`). `--pq-required-from TIME` is the relying
party's cutover instant: a record of version 0 signed at or after it needs an ML-DSA-87 co-signature that verifies,
else it is refused, `pq_missing`. Release 0.3.0 reads neither: it answers usage (exit 2) on a record of version 1 and
on both flags, so a relying party that receives records of version 1 needs 0.4.0. `CHANGELOG.md` lists every change of
an answer.

From release 0.5.0, `verifier/lab-verify` and `verifier/verify_offline.py` read a record of version 1 with `--floor`, through
`verify_receipt.py`, and pass it only when it passes (`lab_v1_verified`, exit 0). No signer set applies to a record of
version 1: a pass rests on the key file of version 1 you give.

`VERSIONS` maps every version published before this release to the source commit and tree it was made from, and says
which are not traceable. A tree cannot name its own commit, so this release's own rows are added by the next one.

## Verify this release

Every release of Requisition-Offline-Verifier is built by the workflow `.github/workflows/release.yml` from a signed
tag. The release files listed in `RELEASE-SHA256SUMS` (the Hex package and the program archive) are published only
when each one is byte for byte the file that was reviewed before the tag. The kit archive, the bills of materials and
the attestation bundle are written by the workflow when it releases, so they have no reviewed digest: the attestation
(step 5) covers the release files, the kit archive and the bills of materials, and the kit archive is checked file
by file against your clone of the tag (step 8). These steps check that, from the outside. Each step names the files it needs;
all of them are attached to the GitHub release
(`https://github.com/ScriptKittyOS/Requisition-Offline-Verifier/releases/tag/v0.5.1`). The examples are for 0.5.1.

What the release holds:

| File | What it is |
|---|---|
| `requisition_receipt_verifier-0.5.1.tar`, `verify_receipt-0.5.1.tar.gz` | the release files |
| `RELEASE-SHA256SUMS`, `RELEASE-SHA384SUMS` | the SHA-256 and the SHA-384 of each release file, as reviewed (also in the repository at the tag) |
| `RELEASE-SHA256SUMS.mldsa87.json`, `RELEASE-SHA384SUMS.mldsa87.json` | the ML-DSA-87 signature of each list by the release key |
| `RELEASE-KEY-TRANSITION.json`, `RELEASE-KEY-TRANSITION.mldsa87.json` | the statement, signed by the earlier release key, that names the release key (step 9) |
| `RELEASE-TAG.json`, `RELEASE-TAG.mldsa87.json` | the statement that names the release tag, its commit, its tree and the SHA-384 of its files, and its ML-DSA-87 signature by the release key (step 1) |
| `RELEASE-KEYS.json` | the release's ML-DSA-87 public keys: the release key, the earlier key with the status `retired`, and the standby key with the status `standby` |
| `verify_receipt-0.5.1.tar.gz` | the command-line program (an escript; it needs an Erlang/OTP 28 runtime, and to check an ML-DSA-87 signature, as a record of version 1 needs, one built on OpenSSL 3.5 or later) with its licence files: it embeds the Elixir 1.19.2 standard library (`LICENSE.elixir`, `LICENSE.unicode`) |
| `verify_receipt-0.5.1.cdx.json` | the program archive's bill of materials |
| `Requisition-Offline-Verifier-0.5.1.tar.gz` | this repository at the tag (step 8) |
| `Requisition-Offline-Verifier-0.5.1.cdx.json` | the kit archive's bill of materials (the vendored ML-DSA verifier) |
| `requisition_receipt_verifier-0.5.1.cdx.json` | the software bill of materials (CycloneDX 1.5) |
| `v0.5.1.provenance.sigstore.json` | the build provenance attestation (SLSA v1, Sigstore bundle) |
| `CHECKERS.sha256` | the manifest of the checker files the publish job ran, with the SHA-256 of each (its own SHA-256 is in the release notes and on the company's domain) |
| `ALL-ASSETS.sha256` | the SHA-256 of every file attached to the release |

The ML-DSA-87 release key, from 2026-12-03, has this SHA-256 (of its raw 2,592-byte public key):

    e3a5a8901d97f2b6e7f4d8c9d3e56ea2ce254c6bd6415a556b9bfdabd77f98f2

The same value is printed in the notes of each GitHub release (the workflow writes there the value its `release`
environment holds, outside the repository) and on the profile of the project's GitHub organisation
(`https://github.com/ScriptKittyOS`). A value read from the same place as the release proves only that the two agree:
compare the three, or use the value you recorded at an earlier release. `RELEASE-KEYS.json` at the tag lists the release
keys; `RELEASE-SIGNERS` lists the OpenPGP keys that sign the tags, with the status `release`, and the retired one, which
signs none (the classical second line, step 4), and the steps below take their fingerprints, obtained the same way, as
`OPENPGP_FPRS` (40 hexadecimal digits each).

The registries' own signatures and attestations (npm, PyPI, Hex) are made with the registries' keys, not with the
release key: they are not the check to rely on. Steps 1 and 2 are.

Outside GitHub, the same values (the release key's SHA-256, the OpenPGP fingerprints and the checker's SHA-256 of
step 0) are published at `https://scriptkittyos.com/.well-known/release-keys.txt`, on the company's own domain over
HTTPS, and each OpenPGP release key can be fetched by its fingerprint from `https://keys.openpgp.org`. The release
notes, this file and the organisation profile are all edited through the same GitHub account; the domain is not. When
the places disagree, trust none of them.

Take the release key's value from two places that agree: the key listed in `RELEASE-KEYS.json` at the signed tag, and the
value at `https://scriptkittyos.com/.well-known/release-keys.txt`. If the two differ, trust neither and stop.

Some release files are made with the release key only when a version is released (RELEASING.md sections 1, 2 and 6):
`RELEASE-SHA256SUMS`, `RELEASE-SHA384SUMS` and their signatures, the tag statement `RELEASE-TAG.json` and its
signature, and, when the release key changed, `RELEASE-KEY-TRANSITION.json` and its signature. They are attached to
that version's GitHub release, and the digest lists and the transition statement are in the repository at its tag.
Between releases the default branch can hold an earlier release's lists, or none: check a release at its tag, never
at the default branch.

### 0. The checker

Steps 1, 2 and the other ML-DSA-87 steps run the checker of this repository, `verifier/verify_release_sums.py` (one
standard-library Python file, short enough to read before you run it), with the ML-DSA-87 verifier it pins by its
SHA-256 (`verifier/vendor/mldsa.py`); step 4 runs its `.github/release/verify-tag.sh`. Do not take them from the release
you are checking: a release whose checker was changed would pass its own check. `<kit>` is a copy you checked at an
earlier release, or a new clone of the kit whose two files you compare, before you run anything, with the SHA-256 values
published outside the release: in the notes of the kit's GitHub release (its publish job prints there the SHA-256 of
`verifier/verify_release_sums.py` and the SHA-256 of the manifest `CHECKERS.sha256`, which lists the SHA-256 of
`verify-tag.sh`; it has checked both against the manifest pinned by its release environment) and on the company's
domain, which lists both files (above). For this release:

```sh
echo "9e87a5c158e6e3fcc3b6f3c7094244e7127ed57ac5d3fd69036a8fad28f5c1df  <kit>/verifier/verify_release_sums.py" | sha256sum --strict -c
echo "9661f391438553d758b3f304b13c8ff58497c4cbd6beb316f71d1efd4677c74f  <kit>/.github/release/verify-tag.sh" | sha256sum --strict -c
```

Each line must print `OK`. Offline.

### 1. The tag's post-quantum signature (ML-DSA-87)

The release tag is signed twice; this signature is the one that counts. The release key signs, with ML-DSA-87
(FIPS 204, the pure form, empty context), the statement `RELEASE-TAG.json`: it names the tag, the tag object's id and
the SHA-384 of its content, the commit the tag names, that commit's tree, and `tree_sha384`, the SHA-384 of every
file of that commit (requisition-tree-sha384/v1, defined in RELEASING.md section 2: one record per file, its mode, its
path and the SHA-384 of its bytes, sorted by path). The checker derives the statement again from your clone of the tag,
reading each file's bytes as the clone's git objects hold them (what `git checkout` writes), and refuses the file unless
it is the same, byte for byte. It reads git's objects, not the files in the clone's folder: a file edited there after
the checkout is not covered, which is why the two lines after the clone check that the folder is at the tag's commit
and holds that commit's files and no others.
The checker also refuses a clone that holds a ref under `refs/replace/`, a grafts file or a shallow history (a
clone made with `--depth`), in which git would show other objects or another history than the objects hold. `<repo>` is a clone of this repository at the tag you check, and `<kit>` the checker's copy of step 0. In the folder that holds
`RELEASE-TAG.json`, `RELEASE-TAG.mldsa87.json` and `RELEASE-KEYS.json` from the release:

```sh
git clone https://github.com/ScriptKittyOS/Requisition-Offline-Verifier <repo> && git -C <repo> checkout v0.5.1
test "$(git -C <repo> rev-parse HEAD)" = "$(git -C <repo> rev-parse 'v0.5.1^{commit}')"
git -C <repo> status --porcelain --untracked-files=all --ignored | (! grep .)
python3 -I <kit>/verifier/verify_release_sums.py --mldsa <kit>/verifier/vendor/mldsa.py --keys RELEASE-KEYS.json \
    --tag-statement RELEASE-TAG.json --tag-signature RELEASE-TAG.mldsa87.json --tag v0.5.1 --repository <repo> \
    --expect-key e3a5a8901d97f2b6e7f4d8c9d3e56ea2ce254c6bd6415a556b9bfdabd77f98f2
```

The second line compares the commit the clone's folder is at (`HEAD`) with the tag's; its exit status is 1 when they
differ. The third must print nothing: it lists each file of the clone's folder that is edited, deleted, not tracked by
git, or ignored by git (`.gitignore`, `.git/info/exclude` or your own `core.excludesFile`), and its exit status is 1
when there is one. Both rely on the clone's git folder (`.git`) being as `git clone` made it: a flag written into its
index, such as `git update-index --assume-unchanged`, hides an edited file from the third. The last must print
`PASS: ...` and name the key above; then use the files of that clone. The repository holds the same signature file as a git note on the
tag object (`git -C <repo> fetch origin refs/notes/release-mldsa87:refs/notes/release-mldsa87`, then
`git -C <repo> notes --ref=release-mldsa87 show v0.5.1`). git names the commit and its tree by object ids it computes
with SHA-1; the statement does not rest on them alone: the tag object is named by the SHA-384 of its content, and the
files by `tree_sha384`, computed from their bytes as git's objects hold them. A retired or standby key's
signature on a tag is refused. Offline once cloned.

### 2. The post-quantum signature on the digests (ML-DSA-87)

`RELEASE-SHA256SUMS` and `RELEASE-SHA384SUMS` are each signed with ML-DSA-87 (FIPS 204, the pure form, empty context)
by the release key before the tag is made. In the folder that holds the downloaded release files, the two lists,
their two `.mldsa87.json` signatures and `RELEASE-KEYS.json`, check both with the kit's checker.
`<kit>` is the checker's copy of step 0, not the copy in the release you check:

```sh
python3 -I <kit>/verifier/verify_release_sums.py --mldsa <kit>/verifier/vendor/mldsa.py --keys RELEASE-KEYS.json \
    --sums RELEASE-SHA384SUMS --signature RELEASE-SHA384SUMS.mldsa87.json \
    --expect-key e3a5a8901d97f2b6e7f4d8c9d3e56ea2ce254c6bd6415a556b9bfdabd77f98f2
python3 -I <kit>/verifier/verify_release_sums.py --mldsa <kit>/verifier/vendor/mldsa.py --keys RELEASE-KEYS.json \
    --sums RELEASE-SHA256SUMS --signature RELEASE-SHA256SUMS.mldsa87.json \
    --expect-key e3a5a8901d97f2b6e7f4d8c9d3e56ea2ce254c6bd6415a556b9bfdabd77f98f2
```

Each must print `PASS: ...` and name the key above. Offline (standard library Python and the vendored pure-Python ML-DSA
verifier, which the script refuses unless its SHA-256 is the pinned one). `--expect-key` is what ties the lists to the
release key. The statuses in `RELEASE-KEYS.json` (a `retired` key accepted only on the digest lists the file names for
it, a `standby` key never, a `test` key only with `--allow-test-keys`, which the release workflow never gives) are read
from a file that comes with the release: they bind only when that file is the one at a tag you checked (step 1), or when
the release key is pinned, as here.

### 3. The digests

In the folder of step 2, now that both lists are known to be the reviewed ones:

```sh
sha384sum --strict -c RELEASE-SHA384SUMS
sha256sum --strict -c RELEASE-SHA256SUMS
```

Every line must say `OK`. Offline.

### 4. The tag's classical signature (OpenPGP)

```sh
git clone https://github.com/ScriptKittyOS/Requisition-Offline-Verifier && cd Requisition-Offline-Verifier && git checkout v0.5.1
<kit>/.github/release/verify-tag.sh --release-signers "OPENPGP_FPRS" v0.5.1 0.5.1
```

`<kit>` is the copy of step 0, by its full path (the lines run in the clone; `verify-tag.sh` is the same file in the kit
and in this repository). It must print `verify-tag: PASS`: it makes the check the workflow's publish job makes, in a
new, empty keyring of its own, into which it imports the tag's `RELEASE-SIGNERS.asc` and which it removes when it ends;
your own keyring is neither read nor changed. Do not import `RELEASE-SIGNERS.asc` into your own keyring: its keys come
with the release you are checking, and once imported they would be trusted by every later `git verify-tag` and `git
verify-commit` on your machine. The fingerprints in `OPENPGP_FPRS` are the ones obtained outside the release (above),
never read from it. The two hardware keys carry the user id of their holder, not the company's name: the fingerprint is
what you compare. It checks: an annotated tag on the commit checked out, signed by one of the keys `OPENPGP_FPRS` names
(one or more, separated by spaces; any one of them may sign), and `RELEASE-SIGNERS` at the tag lists exactly those keys,
each with the status `release`. Offline once cloned. This OpenPGP signature is the classical second line (Ed25519 or
ECDSA P-384, no post-quantum algorithm); step 1 is the first. A signature by a key that has expired since is accepted
when it is dated before the expiry; that date is set by the signer. When the tag keys changed at this release,
`RELEASE-SIGNERS` lists the old keys with the status `retired`, and `RELEASE-SIGNERS-TRANSITION`, signed by one of them
(the one on its `retired` line), names the new ones; if you trusted the old key, add `--retired-signer` and its
fingerprint to the `verify-tag.sh` line: it then requires that statement, signed by that key.

### 5. The build provenance (GitHub artifact attestation)

The publishing job attests every release file. With the GitHub CLI:

```sh
gh attestation verify requisition_receipt_verifier-0.5.1.tar --repo ScriptKittyOS/Requisition-Offline-Verifier \
    --signer-workflow ScriptKittyOS/Requisition-Offline-Verifier/.github/workflows/release.yml \
    --source-ref refs/tags/v0.5.1 --deny-self-hosted-runners
```

This asks GitHub for the attestation. To check it offline, fetch the trusted root once
(`gh attestation trusted-root > trusted_root.jsonl`) and give the bundle attached to the release:

```sh
gh attestation verify requisition_receipt_verifier-0.5.1.tar --repo ScriptKittyOS/Requisition-Offline-Verifier --bundle v0.5.1.provenance.sigstore.json \
    --custom-trusted-root trusted_root.jsonl --signer-workflow ScriptKittyOS/Requisition-Offline-Verifier/.github/workflows/release.yml
```

The attestation states that the file was built by that workflow, from that tag, on a GitHub-hosted runner (SLSA v1.0
Build Level 2, as GitHub describes its artifact attestations).

### 6. Build it yourself

The build is reproducible: the same tag and the pinned tools give the same bytes.

```sh
git clone https://github.com/ScriptKittyOS/Requisition-Offline-Verifier && cd Requisition-Offline-Verifier && git checkout v0.5.1
# docker; the build runs in the image named in .github/release/elixir-image, pinned by digest, without network
.github/release/install-hex.sh ../mix-home          # Hex 2.5.3; Mix checks the archive's signature
.github/release/build.sh v0.5.1 ../rebuilt ../mix-home
.github/release/check-sums.sh RELEASE-SHA256SUMS ../rebuilt
```

`check-sums.sh` must print `PASS`: the folder holds exactly the two files `RELEASE-SHA256SUMS` lists, each with the
reviewed SHA-256. `install-hex.sh` downloads Hex 2.5.3 (`mix local.hex`); the build itself runs without network.

### 7. The package on Hex

hex.pm serves the same package file. The checksum hex.pm lists for it is the SHA-256 of that file, and must be the digest
of `requisition_receipt_verifier-0.5.1.tar` in `RELEASE-SHA256SUMS` (in bash; no output means it is):

```sh
curl -s https://hex.pm/api/packages/requisition_receipt_verifier/releases/0.5.1 \
  | python3 -I -c 'import json, sys; r = json.load(sys.stdin); print(r["checksum"] + "  requisition_receipt_verifier-" + r["version"] + ".tar")' \
  | diff - <(grep '\.tar$' RELEASE-SHA256SUMS)
```

To compute it from the file itself: `mix hex.package fetch requisition_receipt_verifier 0.5.1`, then `sha256sum
requisition_receipt_verifier-0.5.1.tar`. `mix hex.info` does not print a checksum.

In a project that depends on it, the last value of the package's entry in `mix.lock` is that checksum, and Mix
refuses a later download that does not match it.

### 8. The kit archive

The kit archive, `Requisition-Offline-Verifier-0.5.1.tar.gz`, holds this repository at the tag. It is not listed in
`RELEASE-SHA256SUMS` (it contains that file, so its digest cannot be written there), and the `SHA256SUMS` inside it
cannot vouch for it: whoever changes a file of the archive can write that list again. Check it against the tree of the
tag as git records it, read from the clone of step 1 (`<repo>`):

```sh
python3 -I <repo>/tools/check-kit-archive.py --repo <repo> --tag v0.5.1 Requisition-Offline-Verifier-0.5.1.tar.gz
```

The checker reads the archive without unpacking it. For every entry of `git ls-tree -r` of the tag's tree it requires
a regular file of the archive with the bytes of that entry's blob and the mode `git archive` writes for the entry's
mode; it requires each folder that holds a file, and nothing else: no `.git` entry, link, device, named pipe or other
file or folder, no entry twice, no entry outside the folder named like the archive, and no entry missing. It prints
`PASS: ...` and exits 0 when the archive is the tag's tree; otherwise it prints each difference on a line that begins
`refused:`, naming the entry, and exits 1: the archive is not the tagged repository; use the clone instead.

### 9. If you trusted the earlier release key

The earlier ML-DSA-87 release key (retired), SHA-256 `f9f126a107bf1be822f4c5be069ddbd5778b421e25ba4c7619293348c153ec3e`,
signed once a statement naming the release key: `RELEASE-KEY-TRANSITION.json`, attached to the release and in the
repository at the tag. If you recorded the earlier key, check the statement with it, in the folder of step 2:

```sh
python3 -I <kit>/verifier/verify_release_sums.py --mldsa <kit>/verifier/vendor/mldsa.py --keys RELEASE-KEYS.json \
    --transition RELEASE-KEY-TRANSITION.json --transition-signature RELEASE-KEY-TRANSITION.mldsa87.json \
    --expect-retired-key f9f126a107bf1be822f4c5be069ddbd5778b421e25ba4c7619293348c153ec3e \
    --expect-key e3a5a8901d97f2b6e7f4d8c9d3e56ea2ce254c6bd6415a556b9bfdabd77f98f2
```

It must print `PASS: ...` ending in `it names the new release key`, the release key's SHA-256 given above in full, and
the date. Then check each new
release with the release key pinned (step 2), not with the earlier key: which digest lists the earlier key signed
before is written in `RELEASE-KEYS.json`, which comes with the release, so its `retired` status holds only when that
file is the one at a tag you checked (step 1). Given a digest list and this statement together, the checker requires
the list to be signed by the key the statement names.

### 10. If the release key is revoked

If the release key is ever lost or exposed, the standby release key (listed in `RELEASE-KEYS.json` with the status
`standby`) signs a statement that revokes it: `RELEASE-KEY-REVOCATION.json`, with its signature
`RELEASE-KEY-REVOCATION.mldsa87.json`, published with the release notes. Check it against the `RELEASE-KEYS.json` of
the last release you checked, with the standby key's `key_sha256` from that file as `STANDBY_KEY_SHA256`:

```text
python3 -I <kit>/verifier/verify_release_sums.py --mldsa <kit>/verifier/vendor/mldsa.py --keys RELEASE-KEYS.json \
    --revocation RELEASE-KEY-REVOCATION.json --revocation-signature RELEASE-KEY-REVOCATION.mldsa87.json \
    --expect-standby-key STANDBY_KEY_SHA256
```

Given beside a tag or a digest list, the revocation makes the checker refuse the revoked key's signature on them.
