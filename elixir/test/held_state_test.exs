# SPDX-License-Identifier: Apache-2.0
# Copyright 2026 Sudo Apt Holdings LLC (Script Kitty OS & Labs)
defmodule RequisitionReceiptVerifier.HeldStateTest do
  # The held-state file (CHECKPOINTS.md, --held-state FILE --write-held-state), through the package's command
  # (RequisitionReceiptVerifier.CLI.main/1) in a child VM, over the passing case consistent-with-held of
  # ../checkpoint-vectors/ (held size 3, a checkpoint of size 7 and the consistency proof between them):
  #
  #   * the file is replaced whole: written beside it and renamed over it, never truncated and rewritten in place;
  #   * it never goes backwards: the file is read again, under a lock file, just before it is replaced, and replaced
  #     only when it is then absent or names the checkpoint's log at a smaller size. Another run that moved the file
  #     between this run's first read and its write (here: a test hook the verifier calls at that point, set by the
  #     child VM's own code and by no input of the verifier) leaves the file as that run wrote it, and the verdict
  #     stands;
  #   * a lock file that exists is not waited for: the run is a usage error (exit 2) and the file is not touched.
  use ExUnit.Case, async: true

  @vectors Path.expand("../../checkpoint-vectors", __DIR__)
  @hook {RequisitionReceiptVerifier.VerifyReceipt, :before_held_state_write}

  defp v(rel), do: Path.join(@vectors, rel)

  defp origin, do: v("notes/b.cosigned") |> File.read!() |> String.split("\n") |> hd()

  defp state(origin, size, root), do: ~s({"origin": "#{origin}", "root": "#{root}", "size": #{size}}\n)

  # what a pass writes: the state with log_keys, the SHA-384 (hex) of the log key that signed (the policy's one log key)
  defp written(origin, size, root),
    do: ~s({"log_keys": ["#{log_key()}"], "origin": "#{origin}", "root": "#{root}", "size": #{size}}\n)

  defp log_key do
    ["log " <> vkey] =
      v("policies/main.policy") |> File.read!() |> String.split("\n") |> Enum.filter(&String.starts_with?(&1, "log "))

    [_name, _id, blob] = String.split(vkey, "+", parts: 3)
    <<1, public::binary-size(32)>> = Base.decode64!(blob)
    Base.encode16(:crypto.hash(:sha384, public), case: :lower)
  end

  @held_root "vX1RFFKiRnb279bwykftVy0s05z9ydtASwUGorAzVY0="
  @other_root "KgFy66vCKi4B8DJ2K6E47RHm8RH9eOPT5drI3ScP/nw="

  # the child VM sets the hook only when HELD_STATE_HOOK_WRITES is given: the hook writes that text over the held file
  @setup """
  case System.get_env("HELD_STATE_HOOK_WRITES") do
    nil -> :ok
    text -> :persistent_term.put(#{inspect(@hook)}, fn path -> File.write!(path, text) end)
  end
  RequisitionReceiptVerifier.CLI.main(System.argv())
  """

  defp run(held, hook) do
    env = if hook, do: [{"HELD_STATE_HOOK_WRITES", hook}], else: []

    System.cmd(
      "elixir",
      ["-pa", Mix.Project.compile_path(), "-e", @setup, "--", "--receipt", v("records/main-1.json")] ++
        ["--registry", v("lab-keys.json"), "--checkpoint", v("notes/b.cosigned")] ++
        ["--inclusion-proof", v("proofs/inclusion-main-1-at-7.json"), "--witness-policy", v("policies/main.policy")] ++
        ["--consistency-proof", v("proofs/consistency-3-7.json"), "--held-state", held, "--write-held-state"],
      stderr_to_stdout: true,
      env: env
    )
  end

  defp inode(path), do: File.stat!(path).inode

  setup do
    dir = Path.join(System.tmp_dir!(), "held-state-#{System.unique_integer([:positive])}")
    File.mkdir_p!(dir)
    on_exit(fn -> File.rm_rf!(dir) end)
    held = Path.join(dir, "held.json")
    File.write!(held, state(origin(), 3, @held_root))
    {:ok, dir: dir, held: held}
  end

  @tag timeout: 300_000
  test "a pass replaces the file whole, by a rename, and leaves no other file", %{dir: dir, held: held} do
    before = inode(held)
    {out, rc} = run(held, nil)
    assert rc == 0, out
    assert out =~ "log checkpoint: the held-state file now holds size 7"
    assert File.read!(held) == written(origin(), 7, "KgFy66vCKi4B8DJ2K6E47RHm8RH9eOPT5drI3ScP/nw=")
    assert inode(held) != before, "the held-state file was rewritten in place, not replaced by a rename"
    assert File.ls!(dir) == ["held.json"]
  end

  @tag timeout: 300_000
  test "a file another run moved past this checkpoint is not regressed; the verdict stands", %{dir: dir, held: held} do
    larger = state(origin(), 9, @other_root)
    {out, rc} = run(held, larger)
    assert rc == 0, out
    assert out =~ "log checkpoint: the held-state file changed during this run; not written"
    refute out =~ "now holds"
    assert File.read!(held) == larger, "the held-state file was regressed"
    assert File.ls!(dir) == ["held.json"]
  end

  @tag timeout: 300_000
  test "a file another run moved to the checkpoint's own size is not rewritten", %{held: held} do
    same = state(origin(), 7, @other_root)
    {out, rc} = run(held, same)
    assert rc == 0, out
    assert out =~ "the held-state file changed during this run; not written"
    assert File.read!(held) == same
  end

  @tag timeout: 300_000
  test "a file another run moved, still below the checkpoint, is advanced", %{held: held} do
    {out, rc} = run(held, state(origin(), 5, @other_root))
    assert rc == 0, out
    assert out =~ "log checkpoint: the held-state file now holds size 7"
    assert File.read!(held) == written(origin(), 7, "KgFy66vCKi4B8DJ2K6E47RHm8RH9eOPT5drI3ScP/nw=")
  end

  @tag timeout: 300_000
  test "a file another run pointed at another log, or made unreadable, is not overwritten", %{held: held} do
    for text <- [state("another.log.invalid", 2, @held_root), "not json", ~s({"origin": "#{origin()}", "size": "2"})] do
      File.write!(held, state(origin(), 3, @held_root))
      {out, rc} = run(held, text)
      assert rc == 0, out
      assert out =~ "the held-state file changed during this run; not written", text
      assert File.read!(held) == text
    end
  end

  @tag timeout: 300_000
  test "a lock file that exists is a usage error, and nothing is written", %{dir: dir, held: held} do
    File.write!(held <> ".lock", "")
    {out, rc} = run(held, nil)
    assert rc == 2, out
    assert out =~ "cannot write the held-state file: #{held}.lock exists (another run, or a stale lock to remove)"
    assert File.read!(held) == state(origin(), 3, @held_root)
    assert Enum.sort(File.ls!(dir)) == ["held.json", "held.json.lock"]
  end
end
