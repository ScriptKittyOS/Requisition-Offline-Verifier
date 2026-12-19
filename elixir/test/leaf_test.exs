# SPDX-License-Identifier: Apache-2.0
# Copyright 2026 Sudo Apt Holdings LLC (Script Kitty OS & Labs)
defmodule RequisitionReceiptVerifier.LeafTest do
  # The leaf of a record of version 1 in the evaluation environment's log (CHECKPOINTS.md), through the package's leaf
  # rule (RequisitionReceiptVerifier.LogCheckpoint.leaf/1, which answers the leaf or throws {:refused, code, message}):
  #
  #   * a record of version 1 (`signed_payload`, `receipt_hash`, `signatures`) is the 48 bytes of its receipt hash;
  #   * a receipt hash that is not the SHA-384 of the signed bytes, in lower-case hex, is checkpoint_leaf_malformed.
  use ExUnit.Case, async: true

  alias RequisitionReceiptVerifier.LogCheckpoint

  @payload ~s({"chain_scope":"requisition:account:a","receipt_type":"requisition.decision.v1"})

  defp record(overrides \\ %{}) do
    Map.merge(
      %{
        "signed_payload" => @payload,
        "receipt_hash" => Base.encode16(:crypto.hash(:sha384, @payload), case: :lower),
        "signatures" => []
      },
      overrides
    )
  end

  defp leaf(receipt) do
    {:leaf, LogCheckpoint.leaf(receipt)}
  catch
    :throw, thrown -> thrown
  end

  test "the leaf of a record of version 1 is the 48 bytes of its receipt hash" do
    assert leaf(record()) == {:leaf, :crypto.hash(:sha384, @payload)}
  end

  test "a receipt hash that is not the SHA-384 of the signed bytes is checkpoint_leaf_malformed" do
    other = Base.encode16(:crypto.hash(:sha384, @payload <> " "), case: :lower)

    for receipt <- [
          record(%{"receipt_hash" => other}),
          record(%{"receipt_hash" => String.upcase(record()["receipt_hash"])}),
          record(%{"receipt_hash" => Base.encode16(:crypto.hash(:sha256, @payload), case: :lower)}),
          record(%{"receipt_hash" => nil}),
          record(%{"signed_payload" => %{"not" => "text"}})
        ] do
      assert {:refused, "checkpoint_leaf_malformed", _message} = leaf(receipt)
    end
  end
end
