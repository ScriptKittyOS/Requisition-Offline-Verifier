# SPDX-License-Identifier: Apache-2.0
# Copyright 2026 Sudo Apt Holdings LLC (Script Kitty OS & Labs)
defmodule RequisitionReceiptVerifier.KeyChainCycleTest do
  # The log key chain (LogCheckpoint.key_chain/3) over key changes that form a cycle, with keys generated at each run.
  # A chain that returns to a key it retired is refused (checkpoint_transition_unendorsed, "which the chain retired"),
  # and the call ends: a chain without that refusal follows [A>B, B>A] for ever, so each call is given 10 seconds.
  use ExUnit.Case, async: true

  alias RequisitionReceiptVerifier.LogCheckpoint

  defp key do
    public = :crypto.strong_rand_bytes(32)
    %{public: public, id: binary_part(:crypto.hash(:sha256, public), 0, 4)}
  end

  defp change(previous, new, size), do: %{previous: previous, new: Map.put(new, :size, size)}

  defp chain(changes, start, listed) do
    task =
      Task.async(fn ->
        try do
          LogCheckpoint.key_chain(changes, listed, start)
        catch
          :throw, thrown -> thrown
        end
      end)

    case Task.yield(task, 10_000) || Task.shutdown(task, :brutal_kill) do
      {:ok, answer} -> answer
      nil -> :hung
    end
  end

  setup do
    {:ok, a: key(), b: key(), c: key()}
  end

  test "equal-size cycle, start A and start B", %{a: a, b: b} do
    changes = [change(a, b, 3), change(b, a, 3)]
    assert {:refused, "checkpoint_transition_unendorsed", message} = chain(changes, [a], true)
    assert message =~ "which the chain retired" and message =~ Base.encode16(a.id, case: :lower)
    assert {:refused, "checkpoint_transition_unendorsed", message} = chain(changes, [b], true)
    assert message =~ Base.encode16(b.id, case: :lower)
  end

  test "growing cycle, three-key cycle, a key handed to itself, a cycle that does not pass the start", %{
    a: a,
    b: b,
    c: c
  } do
    for {changes, listed} <- [
          {[change(a, b, 3), change(b, a, 4)], true},
          {[change(a, b, 3), change(b, c, 3), change(c, a, 3)], true},
          {[change(a, a, 3)], false},
          {[change(a, b, 3), change(b, c, 3), change(c, b, 3)], true}
        ] do
      assert {:refused, "checkpoint_transition_unendorsed", message} = chain(changes, [a], listed)
      assert message =~ "which the chain retired"
    end
  end

  test "controls: a chain that does not return is followed to its last key", %{a: a, b: b, c: c} do
    assert {[%{public: public}], _followed} = chain([change(a, b, 3), change(b, c, 3)], [a], true)
    assert public == c.public
    assert {[%{public: public}], _followed} = chain([change(a, b, 3)], [a], true)
    assert public == b.public
  end
end
