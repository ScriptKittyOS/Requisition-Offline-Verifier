# SPDX-License-Identifier: Apache-2.0
# Copyright 2026 Sudo Apt Holdings LLC (Script Kitty OS & Labs)
defmodule RequisitionReceiptVerifier.PolicyTest do
  # The witness policy's reading rule and its one-key-one-component rule (CHECKPOINTS.md), on policies generated here
  # from ../checkpoint-vectors/policies/main.policy, through the package's policy reader
  # (RequisitionReceiptVerifier.LogCheckpoint.policy/1, which answers the policy read or throws {:usage, message}):
  #
  #   * a policy is read only when every byte is printable ASCII (0x20 to 0x7E) or LF: each of the other 160 byte
  #     values, in a comment or in place of a field's separating space, is not read; fields are split on the space
  #     alone, so runs of spaces and spaces at either end of a line read as one separator;
  #   * a line has exactly its kind's fields, a group names no member twice, no two log or witness lines carry one raw
  #     public key (whatever their vkey names, key types or component names), and no component is named `none`.
  use ExUnit.Case, async: true

  alias RequisitionReceiptVerifier.LogCheckpoint

  @main Path.expand("../../checkpoint-vectors/policies/main.policy", __DIR__) |> File.read!()

  defp read(text) do
    case catch_throw_or_value(fn -> LogCheckpoint.policy(text) end) do
      {:thrown, {:usage, message}} -> {:usage, message}
      {:thrown, other} -> flunk("the policy reader threw #{inspect(other)}")
      {:value, %{} = policy} -> {:read, policy}
    end
  end

  defp catch_throw_or_value(fun) do
    {:value, fun.()}
  catch
    :throw, thrown -> {:thrown, thrown}
  end

  defp lines, do: String.split(@main, "\n", trim: true)
  defp vkey_of(line), do: line |> String.split(" ") |> List.last()

  # a vkey of `name` for the raw public key of `vkey`, with the key type byte `type`
  defp vkey(name, type, vkey) do
    %{public: public} = LogCheckpoint.vkey(vkey)
    id = LogCheckpoint.key_id(name, <<type>>, public)
    "#{name}+#{Base.encode16(id, case: :lower)}+#{Base.encode64(<<type>> <> public)}"
  end

  defp policy(lines), do: Enum.join(lines, "\n") <> "\n"

  test "the policy of the vectors, and the same with quorum none, are read" do
    assert {:read, %{quorum: "quorum-group"}} = read(@main)
    assert {:read, %{quorum: "none"}} = read(String.replace(@main, "quorum quorum-group", "quorum none"))
  end

  test "every byte outside printable ASCII and LF is not read, in a comment or as a separator; the others are" do
    [log, w1 | rest] = lines()

    # LF is the line separator: every policy here holds it, and in a comment it ends the comment's line
    for byte <- 0..255, byte != ?\n do
      in_comment = policy([log, "# a comment #{<<byte>>} here", w1 | rest])
      as_separator = policy([log, String.replace(w1, "witness w1", "witness" <> <<byte>> <> "w1") | rest])

      if byte in 0x20..0x7E do
        assert {:read, _} = read(in_comment), "byte 0x#{Base.encode16(<<byte>>)} in a comment"
      else
        assert {:usage, message} = read(in_comment), "byte 0x#{Base.encode16(<<byte>>)} in a comment"
        assert message =~ "line 2: the byte 0x#{Base.encode16(<<byte>>)}"
        assert {:usage, _} = read(as_separator), "byte 0x#{Base.encode16(<<byte>>)} as a separator"
      end
    end
  end

  test "a non-ASCII character, a CR LF line end or a tab is not read, wherever it stands" do
    for {from, to} <- [{"w1", "wé"}, {"\n", "\r\n"}, {"group quorum-group", "group\tquorum-group"}],
        text = String.replace(@main, from, to, global: false) do
      assert {:usage, _} = read(text), inspect(to)
    end

    for space <- [0x85, 0xA0, 0x1680, 0x180E, 0x2000, 0x2007, 0x200B, 0x2028, 0x202F, 0x205F, 0x3000, 0xFEFF] do
      assert {:usage, _} = read(String.replace(@main, "witness w1 ", "witness" <> <<space::utf8>> <> "w1 ")),
             "U+#{Integer.to_string(space, 16)}"
    end
  end

  test "fields are split on the space alone: runs of spaces and spaces at a line's ends are one separator" do
    spaced = @main |> String.split("\n") |> Enum.map_join("\n", &(" " <> String.replace(&1, " ", "   ") <> "  "))
    assert {:read, policy} = read(spaced)
    assert {:read, policy} == read(@main)
  end

  test "a line with more or fewer fields than its kind's is not read" do
    [log, w1, w2, w3, group, quorum] = lines()

    for broken <- [
          "log",
          log <> " extra",
          "witness w1",
          w1 <> " extra",
          group |> String.split(" ") |> Enum.take(3) |> Enum.join(" "),
          "quorum",
          quorum <> " extra",
          "quorum none extra"
        ] do
      replaced = [log, w1, w2, w3, group, quorum] |> Enum.map(&replace_kind(&1, broken)) |> policy()
      assert {:usage, _} = read(replaced), broken
    end
  end

  # a line of the policy, or `broken` in its place when `broken` is of its kind (for witness: the line of w1)
  defp replace_kind(line, broken) do
    kind = broken |> String.split(" ") |> hd()
    own = if kind == "witness", do: "witness w1 ", else: kind <> " "
    if String.starts_with?(line, own), do: broken, else: line
  end

  test "a group that names a member twice is not read, whatever its threshold" do
    [log, w1, w2, w3, _group, _quorum] = lines()

    for threshold <- ["1", "2", "3", "any", "all"], members <- ["w1 w1", "w1 w2 w1", "w2 w3 w3"] do
      assert {:usage, _} = read(policy([log, w1, w2, w3, "group g #{threshold} #{members}", "quorum g"])),
             "group g #{threshold} #{members}"
    end
  end

  test "two log or witness lines carrying one raw public key are not read, whatever their names and key types" do
    [log, w1, w2, w3, group, quorum] = lines()
    origin = log |> vkey_of() |> String.split("+") |> hd()
    w1_name = w1 |> vkey_of() |> String.split("+") |> hd()

    reused = [
      # the same vkey under two witness names
      [log, w1, String.replace(w1, "witness w1 ", "witness w4 "), w2, w3, group, quorum],
      # one raw key under two vkey names
      [log, w1, "witness w4 " <> vkey("another-name.invalid", 4, vkey_of(w1)), w2, w3, group, quorum],
      # one log key on two log lines, and under another log name
      [log, log, w1, w2, w3, group, quorum],
      [log, "log " <> vkey("another-origin.invalid", 1, vkey_of(log)), w1, w2, w3, group, quorum],
      # the log's key as a witness key, and a witness's key as a log key
      [log, w1, w2, w3, "witness w4 " <> vkey(origin, 4, vkey_of(log)), group, quorum],
      ["log " <> vkey(w1_name, 1, vkey_of(w1)), log, w1, w2, w3, group, quorum]
    ]

    for lines <- reused do
      assert {:usage, message} = read(policy(lines)), Enum.join(lines, " | ")
      assert message =~ "public key", message
    end

    # a key of its own under another witness name is read
    assert {:read, _} = read(policy([log, w1, w2, w3, group, quorum]))
  end

  test "a component named none is not read" do
    [log, w1, w2, w3, _group, _quorum] = lines()

    for lines <- [
          [log, String.replace(w1, "witness w1 ", "witness none "), w2, w3, "group g 1 none w2", "quorum g"],
          [log, w1, w2, w3, "group none 2 w1 w2 w3", "quorum none"],
          [log, w1, w2, w3, "group none 2 w1 w2 w3", "quorum w1"]
        ] do
      assert {:usage, message} = read(policy(lines)), Enum.join(lines, " | ")
      assert message =~ "none", message
    end
  end
end
