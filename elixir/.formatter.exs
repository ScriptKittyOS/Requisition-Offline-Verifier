# SPDX-License-Identifier: Apache-2.0
# Copyright 2026 Sudo Apt Holdings LLC (Script Kitty OS & Labs)
# `mix format`: the package's own code at the 120 columns it is written in. Left out on purpose: sources/ (the
# verifier scripts, byte for byte, pinned by SHA-256) and the two library files derived from them by scripts/derive.exs
# (lib/verify_receipt.ex, lib/log_checkpoint.ex), whose bytes test/package_test.exs compares with the derivation.
[
  inputs: [
    "{mix,.formatter}.exs",
    "lib/mix/**/*.ex",
    "lib/requisition_receipt_verifier/**/*.ex",
    "{scripts,test}/**/*.{ex,exs}"
  ],
  line_length: 120
]
