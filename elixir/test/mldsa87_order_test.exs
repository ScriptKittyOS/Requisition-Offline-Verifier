# SPDX-License-Identifier: Apache-2.0
# Copyright 2026 Sudo Apt Holdings LLC (Script Kitty OS & Labs)
defmodule RequisitionReceiptVerifier.Mldsa87OrderTest do
  # THE ORDER OF THE CHECKS DOES NOT DEPEND ON THE RUNTIME. Only the ML-DSA-87 step itself, when a record comes to it,
  # answers usage, `mldsa87_unavailable_in_runtime`, on a runtime without ML-DSA-87 (nothing judged); every refusal that
  # comes before that step is the same refusal on every runtime. Each test below states an answer that must be the same on
  # a runtime with and one without ML-DSA-87, and the one that differs is asserted for the runtime in hand.
  #
  #   * a record of version 1 whose envelope is not closed (a member beside the three, one beside a line's three, a
  #     repeated line, version 0's signature or key_id) is envelope_malformed, exit 1, on every runtime;
  #   * a refusal of the key rule comes before the ML-DSA-87 step: key_revoked, exit 5, on every runtime;
  #   * a record that comes to the step: a pass with ML-DSA-87, usage and the code without;
  #   * a checkpoint of log version 1 whose held-state file does not read is a usage error with no code on every
  #     runtime: the held state is read before any checkpoint check.
  use ExUnit.Case, async: true

  @nss Path.expand("../../conformance/cases/m-nss", __DIR__)
  @log Path.expand("../../conformance/cases/m-log", __DIR__)
  @unavailable "verdict_code: mldsa87_unavailable_in_runtime"
  @at ["--floor", "nss", "--at", "2026-12-12T00:00:00Z"]

  defp mldsa87?, do: :mldsa87 in :crypto.supports(:public_keys)

  setup do
    dir = Path.join(System.tmp_dir!(), "mldsa87-order-#{System.unique_integer([:positive])}")
    File.mkdir_p!(dir)
    on_exit(fn -> File.rm_rf!(dir) end)
    {:ok, dir: dir}
  end

  defp run(args) do
    {output, status} =
      System.cmd(
        "elixir",
        ["-pa", Mix.Project.compile_path(), "-e", "RequisitionReceiptVerifier.CLI.main(System.argv())", "--"] ++ args,
        stderr_to_stdout: true
      )

    {status, output}
  end

  defp json(path), do: path |> File.read!() |> :json.decode()
  defp write(path, value), do: File.write!(path, value |> :json.encode() |> IO.iodata_to_binary())

  defp record_run(dir, record, keys) do
    receipt = Path.join(dir, "record.json")
    registry = Path.join(dir, "keys.json")
    write(receipt, record)
    write(registry, keys)
    run(["--receipt", receipt, "--registry", registry] ++ @at)
  end

  defp displayed, do: json(Path.join(@nss, "displayed/note.json"))
  defp issued, do: json(Path.join(@nss, "records/statement.json"))
  defp keys, do: json(Path.join(@nss, "keys.json"))

  defp assert_refusal({status, output}, exit_code, code) do
    assert status == exit_code, output
    assert output =~ "verdict_code: #{code}"
    refute output =~ @unavailable
  end

  test "a member beside the three is envelope_malformed on every runtime", %{dir: dir} do
    assert_refusal(record_run(dir, displayed(), keys()), 1, "envelope_malformed")
  end

  test "a member beside a line's three, a repeated line, version 0's members: the same", %{dir: dir} do
    record = displayed() |> Map.delete("_note")
    lines = for line <- record["signatures"], do: Map.put(line, "_note", "shown")
    assert_refusal(record_run(dir, Map.put(record, "signatures", lines), keys()), 1, "envelope_malformed")
    twice = Map.put(record, "signatures", record["signatures"] ++ record["signatures"])
    assert_refusal(record_run(dir, twice, keys()), 1, "envelope_malformed")
    assert_refusal(record_run(dir, Map.put(record, "signature", "AAAA"), keys()), 1, "envelope_malformed")
    assert_refusal(record_run(dir, Map.put(record, "key_id", "k"), keys()), 1, "envelope_malformed")
  end

  test "an envelope that is not shaped is envelope_malformed on every runtime", %{dir: dir} do
    record = displayed()
    [line | _] = record["signatures"]

    assert_refusal(
      record_run(dir, Map.put(record, "signatures", [Map.delete(line, "algorithm")]), keys()),
      1,
      "envelope_malformed"
    )

    assert_refusal(record_run(dir, Map.put(record, "signatures", ["not a line"]), keys()), 1, "envelope_malformed")
    assert_refusal(record_run(dir, Map.put(record, "signatures", %{}), keys()), 1, "envelope_malformed")
  end

  test "a key the key rule refuses is refused before the ML-DSA-87 step on every runtime", %{dir: dir} do
    revoked = Map.put(keys(), "entries", for(entry <- keys()["entries"], do: Map.put(entry, "status", "revoked")))
    assert_refusal(record_run(dir, issued(), revoked), 5, "key_revoked")
  end

  test "a record that comes to the ML-DSA-87 step: a pass with it, usage and the code without", %{dir: dir} do
    {status, output} = record_run(dir, issued(), keys())

    if mldsa87?() do
      assert status == 0, output
    else
      assert status == 2, output
      assert output =~ @unavailable
    end
  end

  test "a receipt_hash that does not match is refused before the step on every runtime", %{dir: dir} do
    assert_refusal(
      record_run(dir, Map.put(issued(), "receipt_hash", String.duplicate("0", 96)), keys()),
      1,
      "receipt_hash_mismatch"
    )
  end

  defp log_args(held) do
    [
      "--receipt",
      Path.join(@log, "records/r1.json"),
      "--registry",
      Path.join(@log, "lab-keys.json"),
      "--checkpoint",
      Path.join(@log, "notes/c4.b.v1"),
      "--inclusion-proof",
      Path.join(@log, "proofs/inclusion-r1-at-4.json"),
      "--witness-policy",
      Path.join(@log, "policies/b.policy"),
      "--held-state",
      held,
      "--allow-classical-only"
    ]
  end

  test "a checkpoint of log version 1 with a held-state file that does not read: usage, no code, on every runtime",
       %{dir: dir} do
    held = Path.join(dir, "held.json")
    File.cp!(Path.join(@log, "held/bad-empty.json"), held)
    {status, output} = run(log_args(held))
    assert status == 2, output
    refute output =~ "verdict_code", output
  end
end
