# SPDX-License-Identifier: Apache-2.0
# Copyright 2026 Sudo Apt Holdings LLC (Script Kitty OS & Labs)
"""Writes verify_receipt-VERSION.tar.gz: the escript with its licence files, so the program never travels without
them. Standard library only. The archive is reproducible: entries in a fixed order, each with the time 1980-01-01,
owner 0/0 with no names, permissions 0644 (0755 for the program), the gzip header without a name or a time.

  python3 -I package_escript.py VERSION ESCRIPT KIT_ROOT OUT_FILE"""

import gzip
import io
import pathlib
import sys
import tarfile

FIXED_TIME = 315532800  # 1980-01-01T00:00:00Z


def main(version, escript, kit_root, out_file):
    root = pathlib.Path(kit_root)
    here = pathlib.Path(__file__).resolve().parent / "escript"
    prefix = f"verify_receipt-{version}"
    members = [  # (name in the archive, source, mode)
        ("verify_receipt", pathlib.Path(escript), 0o755),
        ("README.md", here / "README.md", 0o644),
        ("LICENSE", root / "LICENSE", 0o644),
        ("NOTICE", root / "NOTICE", 0o644),
        ("LICENSE.elixir", here / "LICENSE.elixir", 0o644),
        ("LICENSE.unicode", here / "LICENSE.unicode", 0o644),
    ]
    raw = io.BytesIO()
    with tarfile.open(fileobj=raw, mode="w", format=tarfile.USTAR_FORMAT) as tar:
        for name, source, mode in members:
            data = source.read_bytes()
            info = tarfile.TarInfo(f"{prefix}/{name}")
            info.size, info.mtime, info.mode = len(data), FIXED_TIME, mode
            info.uid = info.gid = 0
            info.uname = info.gname = ""
            tar.addfile(info, io.BytesIO(data))
    with open(out_file, "wb") as handle:
        with gzip.GzipFile(filename="", mode="wb", compresslevel=9, fileobj=handle, mtime=0) as gz:
            gz.write(raw.getvalue())
    return 0


if __name__ == "__main__":
    if len(sys.argv) != 5:
        sys.exit(__doc__.splitlines()[-1].strip())
    sys.exit(main(*sys.argv[1:]))
