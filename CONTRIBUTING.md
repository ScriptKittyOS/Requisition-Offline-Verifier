# Contributing

This file says how to report a bug or ask a question, how to propose a change, and what a change comes with.

## Reporting a bug or asking a question

Open an issue in this repository on GitHub. Say which version or commit you used, what you ran, what you expected and
what happened.

Do not report a suspected vulnerability in an issue. Report it privately, as [`SECURITY.md`](SECURITY.md), "Reporting a
vulnerability", describes.

## Proposing a change

Open an issue that describes the change, or open a pull request with it.

## What a change comes with

- Tests for new behaviour: a case of the conformance corpus (`conformance/`), a test script in the root folder, or a test
  in `elixir/test/`, whichever holds the behaviour the change touches.
- The repository's own checks pass. Run these from the root folder of a clone:

```
sh verify.sh
sh pass-test.sh
sh tamper-test.sh
sh checkpoint-test.sh
sh conformance/run.sh
python3 -B -I tools/check-licence.py
python3 -B -I tools/check-stands-alone.py
python3 -B -I tools/check-doc-claims.py
sha256sum --strict --quiet --check SHA256SUMS
```

- For a change under `elixir/`, also run these from the `elixir/` folder, with an Erlang/OTP whose crypto supports
  ML-DSA-87 (the tests were run with OpenSSL 3.5.9):

```
mix compile --warnings-as-errors
mix test --max-cases 4
```

- `SHA256SUMS` lists every file of the repository. A change that adds, removes or edits a file updates it.

## Style

The style rules a tool of this repository enforces are these:

- Every source file starts with the SPDX identifier and the copyright line (`tools/check-licence.py`).
- No file points at a private source tree or a path on one machine (`tools/check-stands-alone.py`).
- The Elixir package compiles without warnings (`mix compile --warnings-as-errors`).

## Licence

A contribution is made under the Apache License 2.0, the licence of this repository ([`LICENSE`](LICENSE)).

## How a change reaches `main`

The maintainer reviews a proposed change and applies the changes it accepts. An accepted change arrives on `main` in a
commit made by the maintainer, and [`CHANGELOG.md`](CHANGELOG.md) credits the contributor. Releases are signed as
[`RELEASING.md`](RELEASING.md) describes.

See [`GOVERNANCE.md`](GOVERNANCE.md) for who maintains the repository.
