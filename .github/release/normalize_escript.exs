# SPDX-License-Identifier: Apache-2.0
# Copyright 2026 Sudo Apt Holdings LLC (Script Kitty OS & Labs)
# Rewrites an escript that `mix escript.build` wrote so that its bytes depend only on its contents. Mix stores each
# file of the escript's zip archive with the time of the build as its modification time, so two builds of the same
# sources differ. This keeps the escript's three header lines byte for byte and the archive's files byte for byte and
# in the same order, compressed the same way (deflate, as Mix does), and gives every file the fixed time
# 1980-01-01 00:00:00 (the earliest time a zip archive stores) and the permissions 0644.
# Usage: elixir normalize_escript.exs ESCRIPT      (rewrites the file in place; exit 0 only on success)
[path] = System.argv()
bytes = File.read!(path)

# the header: "#!" line, "%%" comment line, "%%!" emulator arguments line (Mix always writes the three)
[l1, l2, l3, archive] = :binary.split(bytes, "\n", [:global]) |> then(fn parts ->
  [a, b, c | rest] = parts
  [a, b, c, Enum.join(rest, "\n")]
end)

unless String.starts_with?(l1, "#!") and String.starts_with?(l2, "%%") and String.starts_with?(l3, "%%!") and
         binary_part(archive, 0, 4) == <<"PK", 3, 4>> do
  IO.puts(:stderr, "normalize-escript: #{path} is not an escript of the form mix escript.build writes")
  System.halt(1)
end

{:ok, names} = :zip.list_dir(archive)
order = for {:zip_file, name, _info, _comment, _offset, _size} <- names, do: name
{:ok, files} = :zip.extract(archive, [:memory])
contents = Map.new(files)
true = map_size(contents) == length(order)

# a file:file_info() record (kernel/include/file.hrl), in its field order
fixed = {{1980, 1, 1}, {0, 0, 0}}
info = fn size ->
  {:file_info, size, :regular, :read_write, fixed, fixed, fixed, 0o100644, 1, 0, 0, 0, 0, 0}
end

entries =
  for name <- order do
    data = Map.fetch!(contents, name)
    {name, data, info.(byte_size(data))}
  end

# no extra fields: the extended timestamp would turn the fixed local time into UTC by the time zone of the build
{:ok, {_, zip}} = :zip.create(~c"mem", entries, [:memory, {:extra, []}])
File.write!(path, [l1, "\n", l2, "\n", l3, "\n", zip])
