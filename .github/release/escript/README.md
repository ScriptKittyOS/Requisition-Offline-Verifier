# verify_receipt

The command-line program of the Hex package `requisition_receipt_verifier` (the offline verifier kit's Elixir
verifier), built with `mix escript.build` from the kit's `elixir/` folder at the release tag. It needs an Erlang/OTP
28 runtime (`escript` on PATH), and to check an ML-DSA-87 signature, as a record of version 1 needs, one built on
OpenSSL 3.5 or later. Without that OpenSSL the answer, where the verdict rests on an ML-DSA-87 signature, is exit 2,
`verdict_code: mldsa87_unavailable_in_runtime`. It opens no network connection.

    escript verify_receipt --receipt RECEIPT.json --registry REGISTRY.json

Run with no argument, it prints that usage line and exits 2. The flags, the exit codes and every verdict are those of
the Hex package (its `VERDICTS.md`). It reads no signer: a receipt and its registry have no signer member, so it gives
no KMS pass and no lab pass.

The program is Apache-2.0 (`LICENSE`, `NOTICE`). It embeds the compiled Elixir 1.19.2 standard library (the `elixir`
application), which The Elixir Team publishes under the Apache License 2.0 (`LICENSE.elixir`, the file `LICENSE` of
Elixir v1.19.2) and, for the Unicode data its string functions are built from, the Unicode data files licence
(`LICENSE.unicode`, the file `LICENSES/LicenseRef-scancode-unicode.txt` of Elixir v1.19.2). Erlang/OTP is not
embedded; the runtime that runs the program supplies it.

The archive's bytes are reproducible: `.github/release/build.sh` at the release tag rebuilds the same file, and its
SHA-256 is listed in the release's `RELEASE-SHA256SUMS`.
