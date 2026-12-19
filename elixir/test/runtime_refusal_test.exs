# SPDX-License-Identifier: Apache-2.0
# Copyright 2026 Sudo Apt Holdings LLC (Script Kitty OS & Labs)
defmodule RequisitionReceiptVerifier.RuntimeRefusalTest do
  # THE RUNTIME (verify_receipt.exs, VERDICTS.md "A runtime that refuses Ed25519"): an Erlang/OTP whose OpenSSL runs in
  # FIPS mode refuses EdDSA, and the OTP call raises. The library never answers false for that: Ed25519Strict.check/3
  # answers {:error, :ed25519_unavailable_in_runtime}, verify/3 raises Ed25519Strict.Unavailable, available?/0 is
  # false; the command answers exit 2, verdict_code ed25519_unavailable_in_runtime, never signature_malformed. The seam
  # REQUISITION_VERIFIER_TEST_EDDSA_NOTSUP plants the error the OTP call raises: both FIPS guards' messages as notsup,
  # badarg and error tuples, and one of no known shape; ",after-probe" plants it at every call but the up-front probe's.
  use ExUnit.Case, async: false
  alias RequisitionReceiptVerifier.Ed25519Strict

  @seam "REQUISITION_VERIFIER_TEST_EDDSA_NOTSUP"
  @corpus Path.expand("../../conformance/cases", __DIR__)
  @shapes ["1", "eddsa-fips", "badarg", "error", "no-known-shape"]

  # RFC 8032 section 7.1, test 1
  @key :binary.decode_hex("D75A980182B10AB7D54BFED3C964073A0EE172F3DAA62325AF021A68F707511A")
  @signature :binary.decode_hex(
               "E5564300C360AC729086E2CC806E828A84877F1EB8E5D974D873E065224901555FB8821590A33BACC61E39701CF9B46BD25BF5F0595BBE24655141438E7A100B"
             )

  setup do
    on_exit(fn -> System.delete_env(@seam) end)
  end

  test "control: on this runtime the test vector verifies, check/3 is :ok, available?/0 is true" do
    assert Ed25519Strict.available?()
    assert Ed25519Strict.check(@signature, "", @key) == :ok
    assert Ed25519Strict.verify(@signature, "", @key) == true
    assert Ed25519Strict.check(@signature, "x", @key) == {:error, :signature_invalid}
  end

  for shape <- @shapes do
    test "a runtime that refuses Ed25519 (#{shape}): a distinct error tuple, a raise, never false" do
      System.put_env(@seam, unquote(shape))
      refute Ed25519Strict.available?()
      assert Ed25519Strict.check(@signature, "", @key) == {:error, :ed25519_unavailable_in_runtime}
      assert_raise Ed25519Strict.Unavailable, fn -> Ed25519Strict.verify(@signature, "", @key) end
      System.put_env(@seam, unquote(shape) <> ",after-probe")
      assert Ed25519Strict.available?()
      assert Ed25519Strict.check(@signature, "", @key) == {:error, :ed25519_unavailable_in_runtime}
    end

    for seam <- [shape, shape <> ",after-probe"] do
      test "the command on a valid record under a runtime that refuses Ed25519 (#{seam}): exit 2, the cannot-check code" do
        {out, rc} = cli(unquote(seam))
        assert rc == 2, out
        assert out =~ "verdict_code: ed25519_unavailable_in_runtime", out
        refute out =~ "signature_malformed"
        refute out =~ "SIGNATURE INVALID"
      end
    end
  end

  test "control: the command verifies the same record with no seam" do
    {out, rc} = cli(nil)
    assert rc == 0, out
    refute out =~ "ed25519_unavailable_in_runtime"
  end

  defp cli(seam) do
    case_dir = Path.join(@corpus, "c4-control-no-mldsa-entry")
    env = if seam, do: [{@seam, seam}], else: []

    System.cmd(
      "elixir",
      [
        "-pa",
        Mix.Project.compile_path(),
        "-e",
        "RequisitionReceiptVerifier.CLI.main(System.argv())",
        "--",
        "--receipt",
        Path.join(case_dir, "record.json"),
        "--registry",
        Path.join(case_dir, "keys.json")
      ],
      stderr_to_stdout: true,
      env: env
    )
  end
end
