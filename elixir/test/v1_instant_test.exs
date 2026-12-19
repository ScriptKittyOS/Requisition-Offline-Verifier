# SPDX-License-Identifier: Apache-2.0
# Copyright 2026 Sudo Apt Holdings LLC (Script Kitty OS & Labs)
defmodule RequisitionReceiptVerifier.V1InstantTest do
  # THE INSTANT OF VERIFICATION IS NAMED (VERDICTS.md, "Record version 1"): the verdict on a record of version 1
  # depends on the instant the key rule is judged at (a key file can end a key's verification), so every pass and
  # every key rule refusal names that instant and where it came from: --at, or this machine's clock. A pass of a record
  # that carries no execution window says no execution window was compared. The record is one the issuing system
  # wrote (the conformance corpus's cases/m-nss/, a statement under the floor nss); the key file is the corpus's with
  # the key's signing ending on 2027-06-01 and its verification on 2028-01-01. Run through the package's command in a
  # child VM, because a verdict ends the VM with its exit code.
  use ExUnit.Case, async: true

  @world Path.expand("../../conformance/cases/m-nss", __DIR__)
  @record Path.join(@world, "records/statement.json")

  @moduletag :tmp_dir

  # the end of the statement's own window: its signed `exp`, read from the record, so a record written again names its own
  defp window_end do
    signed = @record |> File.read!() |> :json.decode() |> Map.fetch!("signed_payload")
    signed = if is_binary(signed), do: signed, else: signed |> :json.encode() |> IO.iodata_to_binary()
    [_, window_end] = Regex.run(~r/"exp":"([^"]+)"/, signed)
    window_end
  end

  defp ended_keys(dir) do
    keys = @world |> Path.join("keys.json") |> File.read!() |> :json.decode()

    entries =
      for entry <- keys["entries"],
          do: Map.merge(entry, %{"sign_until" => "2027-06-01T00:00:00Z", "verify_until" => "2028-01-01T00:00:00Z"})

    path = Path.join(dir, "keys-verify-until.json")
    File.write!(path, keys |> Map.put("entries", entries) |> :json.encode() |> IO.iodata_to_binary())
    path
  end

  defp run(keys, flags) do
    {output, status} =
      System.cmd(
        "elixir",
        ["-pa", Mix.Project.compile_path(), "-e", "RequisitionReceiptVerifier.CLI.main(System.argv())", "--"] ++
          ["--receipt", @record, "--registry", keys, "--floor", "nss"] ++ flags,
        stderr_to_stdout: true
      )

    {status, output}
  end

  test "a pass names the instant given as --at", %{tmp_dir: dir} do
    {status, output} = run(ended_keys(dir), ["--at", "2027-01-01T00:00:00Z"])
    assert status == 0, output
    assert output =~ "key rule judged at 2027-01-01T00:00:00Z (from --at)"
    # given --at, the statement's own window is compared at that instant
    assert output =~ "\nAt 2027-01-01T00:00:00Z the window was closed (it ended at #{window_end()}).\n"
    refute output =~ "No time was compared"
  end

  test "a key rule refusal names the instant given as --at", %{tmp_dir: dir} do
    {status, output} = run(ended_keys(dir), ["--at", "2029-01-01T00:00:00Z"])
    assert status == 5, output
    assert output =~ "verdict_code: key_verification_ended"
    assert output =~ "key rule judged at 2029-01-01T00:00:00Z (from --at)"
  end

  test "with no --at, a pass names this machine's clock" do
    {status, output} = run(Path.join(@world, "keys.json"), [])
    assert status == 0, output
    assert output =~ ~r/key rule judged at \d{4}-\d\d-\d\dT\d\d:\d\d:\d\dZ \(from this machine's clock\)/
    assert output =~ "\nNo execution window was compared.\n"
    refute output =~ "No time was compared"
  end
end
