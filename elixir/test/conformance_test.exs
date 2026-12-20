# SPDX-License-Identifier: Apache-2.0
# Copyright 2026 Sudo Apt Holdings LLC (Script Kitty OS & Labs)
defmodule RequisitionReceiptVerifier.ConformanceTest do
  # The conformance corpus of the offline verifiers (../../conformance/, its README.md states the table), every row of
  # its `receipt` surface, through the package's command (RequisitionReceiptVerifier.CLI.main/1, what the escript and
  # the Mix task run), in a child VM because a verdict ends the VM with its exit code. verify_receipt.py runs the same
  # rows, so the two receipt verifiers give one verdict and one code on every row.
  #
  # A row answers by the receipt verifier's exit table: 0 pass; 1 and 5 refuse, the last `verdict_code:` line naming
  # the code; 6 refuse (key compromised, no code line); 2 usage. A row that names a code is answered with that code; a
  # row with `held_after` leaves the held-state file holding that value (null: no file).
  #
  # A row that names `mldsa87` in `needs` is one whose expected answer the package reaches only after its ML-DSA-87 step,
  # which it runs with the runtime's :crypto: on a runtime without it (an Erlang/OTP on OpenSSL older than 3.5) such a row answers usage,
  # `mldsa87_unavailable_in_runtime`, nothing judged (the runner's --without mldsa87), and on one with it as the row says.
  # Such a row that has a held-state input finds the held-state file as the run found it (nothing judged, nothing written),
  # whether or not it names `held_after`.
  #
  # The corpus is checked against its MANIFEST.sha256 first, and the test passes only when every receipt row of
  # cases.json ran and answered as the row says: a run of fewer rows, or of a changed file, is no verdict.
  use ExUnit.Case, async: true

  @corpus Path.expand("../../conformance", __DIR__)
  @checkpoint_flags [
    {"checkpoint", "--checkpoint"},
    {"inclusion_proof", "--inclusion-proof"},
    {"witness_policy", "--witness-policy"},
    {"held_state", "--held-state"},
    {"consistency_proof", "--consistency-proof"},
    {"key_transition", "--key-transition"},
    {"held_to_transition_proof", "--held-to-transition-proof"}
  ]

  defp path_of(row, name), do: Path.join([@corpus, "cases", Map.get(row, "files_of", row["id"]), name])

  defp argv(row, scratch) do
    inputs = row["inputs"]

    # `held_state_before`: the held state the relying party starts with, copied into the row's own folder first
    if Map.has_key?(inputs, "held_state_before"),
      do: File.cp!(path_of(row, inputs["held_state_before"]), input(row, inputs["held_state"], scratch))

    checkpoint =
      for {member, flag} <- @checkpoint_flags,
          Map.has_key?(inputs, member),
          arg <- [flag, input(row, inputs[member], scratch)],
          do: arg

    ["--receipt", path_of(row, inputs["receipt"]), "--registry", path_of(row, inputs["registry"])] ++
      checkpoint ++ row["flags"]
  end

  # `@scratch:NAME` is a file the runner creates in an empty folder of its own (the held-state file)
  defp input(_row, "@scratch:" <> name, scratch), do: Path.join(scratch, name)
  defp input(row, name, _scratch), do: path_of(row, name)

  defp code(out) do
    case Regex.scan(~r/^verdict_code: ([a-z_0-9]+)$/m, out) do
      [] -> nil
      found -> found |> List.last() |> List.last()
    end
  end

  defp answer(out, rc) do
    cond do
      out =~ "internal error (" -> {"crash", nil}
      rc == 0 -> {"pass", nil}
      rc in [1, 5] -> {"refuse", code(out)}
      rc == 6 -> {"refuse", "key_compromised"}
      # a usage error that names the form of an input it read ends with that form's code (the key file form's
      # key_algorithm_unknown); any other names none
      rc == 2 -> {"usage", code(out)}
      true -> {"crash", "exit #{rc}"}
    end
  end

  defp held(scratch) do
    file = Path.join(scratch, "held.json")
    if File.exists?(file), do: file |> File.read!() |> :json.decode(), else: :null
  end

  defp run(row, dir) do
    scratch = Path.join(dir, row["id"])
    File.mkdir_p!(scratch)

    {out, rc} =
      System.cmd(
        "elixir",
        ["-pa", Mix.Project.compile_path(), "-e", "RequisitionReceiptVerifier.CLI.main(System.argv())", "--"] ++
          argv(row, scratch),
        stderr_to_stdout: true
      )

    {got, got_code} = answer(out, rc)
    want = expected(row)

    misses =
      [
        if(got != want["answer"], do: "answered #{got} (exit #{rc}), expected #{want["answer"]}"),
        if(got == want["answer"] and want["code"] != :null and got_code != want["code"],
          do: "code #{inspect(got_code)}, expected #{want["code"]}"
        ),
        if(held_checked?(row) and held(scratch) != held_after(row),
          do: "held-state file #{inspect(held(scratch))}, expected #{inspect(held_after(row))}"
        )
      ]
      |> Enum.reject(&is_nil/1)

    {row["id"], row["class"], misses}
  end

  defp mldsa87?, do: :mldsa87 in :crypto.supports(:public_keys)

  # A row names `held_after`, or is not judged on this runtime (`needs` mldsa87, no ML-DSA-87) and has a held-state input:
  # then the file is checked, whether or not the row names `held_after`.
  defp held_checked?(row),
    do:
      Map.has_key?(row, "held_after") or
        ("mldsa87" in Map.get(row, "needs", []) and not mldsa87?() and Map.has_key?(row["inputs"], "held_state"))

  # The held-state file after the run. Where the row answers usage, mldsa87_unavailable_in_runtime (nothing judged), the
  # run wrote nothing: the file holds what the relying party started with (`held_state_before`), or does not exist.
  defp held_after(row) do
    if "mldsa87" in Map.get(row, "needs", []) and not mldsa87?() do
      case row["inputs"]["held_state_before"] do
        nil -> :null
        name -> row |> path_of(name) |> File.read!() |> :json.decode()
      end
    else
      row["held_after"]
    end
  end

  defp expected(row) do
    if "mldsa87" in Map.get(row, "needs", []) and not mldsa87?(),
      do: %{"answer" => "usage", "code" => "mldsa87_unavailable_in_runtime"},
      else: row["expect"]
  end

  setup do
    dir = Path.join(System.tmp_dir!(), "conformance-#{System.unique_integer([:positive])}")
    File.mkdir_p!(dir)
    on_exit(fn -> File.rm_rf!(dir) end)
    {:ok, dir: dir}
  end

  test "the corpus is the one its MANIFEST.sha256 lists" do
    listed =
      @corpus
      |> Path.join("MANIFEST.sha256")
      |> File.read!()
      |> String.split("\n", trim: true)
      |> Enum.map(fn line ->
        [digest, name] = String.split(line, "  ", parts: 2)
        {name, digest}
      end)

    assert {"cases.json", _} = List.keyfind(listed, "cases.json", 0)

    changed =
      for {name, digest} <- listed,
          :crypto.hash(:sha256, File.read!(Path.join(@corpus, name))) |> Base.encode16(case: :lower) != digest,
          do: name

    assert changed == [], "files that differ from MANIFEST.sha256: #{inspect(changed)}"
  end

  @tag timeout: 900_000
  test "every receipt row of the corpus answers as cases.json says", %{dir: dir} do
    table = @corpus |> Path.join("cases.json") |> File.read!() |> :json.decode()
    assert table["format"] == "requisition-conformance/v1"
    rows = Enum.filter(table["cases"], &(&1["surface"] == "receipt"))
    assert rows != [], "cases.json holds no receipt row"

    results =
      rows
      |> Task.async_stream(&run(&1, dir), timeout: 300_000, max_concurrency: 4, ordered: false)
      |> Enum.map(fn {:ok, result} -> result end)

    assert length(results) == length(rows), "#{length(results)} of #{length(rows)} receipt rows ran"

    failed = for {id, class, misses} <- results, misses != [], do: "#{class} #{id}: #{Enum.join(misses, "; ")}"
    assert failed == [], "#{length(failed)} of #{length(rows)} receipt rows:\n" <> Enum.join(Enum.sort(failed), "\n")
  end
end
