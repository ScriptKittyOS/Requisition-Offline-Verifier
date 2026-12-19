# SPDX-License-Identifier: Apache-2.0
# Copyright 2026 Sudo Apt Holdings LLC (Script Kitty OS & Labs)
"""Checks a kit archive against the tree of a tag as git records it. Standard library and git only; writes nothing.

  python3 -I tools/check-kit-archive.py --repo REPO --tag TAG ARCHIVE.tar.gz

REPO is a clone of this repository whose files the tag's signature covers (SECURITY.md step 1). The list of what the
archive must hold is `git ls-tree -r -z TAG^{tree}` read from that clone: each entry's path, mode and blob. The archive
is read as a tar stream and never unpacked. It must hold exactly those entries, under the folder named like the
archive (Requisition-Offline-Verifier-VERSION/):

- every file of the tree, a regular file whose bytes are the bytes of its blob, and whose mode is the one `git archive`
  writes for the blob's mode (0664 or 0644 for 100644, 0775 or 0755 for 100755: git's tar.umask 002 or 022);
- every folder that holds a file, as a folder of mode 0775 or 0755, and the root folder;
- nothing else: no `.git` entry, no link, device, fifo or hard link, no file or folder git does not list, no entry
  twice, no entry outside the root folder, nothing missing.

A tree entry that is not a file of mode 100644 or 100755 (a link, a submodule) is refused: this check does not read it.
Exit 0 and one `PASS` line: the archive is the tag's tree. Exit 1: each difference is printed on its own line,
"refused: ...". Exit 2: usage."""
import os
import re
import subprocess
import sys
import tarfile

ROOT_NAME = re.compile(r"Requisition-Offline-Verifier-[0-9A-Za-z.+-]+")
FILE_MODES = {"100644": (0o664, 0o644), "100755": (0o775, 0o755)}
DIR_MODES = (0o775, 0o755)


def git(repo, *args, data=None):
    env = {"PATH": os.environ.get("PATH", "/usr/bin:/bin"), "GIT_CONFIG_GLOBAL": os.devnull,
           "GIT_CONFIG_SYSTEM": os.devnull, "GIT_CONFIG_NOSYSTEM": "1", "GIT_OPTIONAL_LOCKS": "0", "LC_ALL": "C"}
    p = subprocess.run(["git", "-C", repo, *args], input=data, capture_output=True, env=env)
    if p.returncode != 0:
        raise SystemExit("refused: git %s failed: %s" % (" ".join(args[:2]), p.stderr.decode("utf-8", "replace").strip()))
    return p.stdout


def tree_entries(repo, tag):
    """{path bytes: (mode, blob id)} of the tag's tree as git records it."""
    out = git(repo, "ls-tree", "-r", "-z", "--full-tree", tag + "^{tree}")
    entries = {}
    for rec in out.split(b"\0"):
        if not rec:
            continue
        head, path = rec.split(b"\t", 1)
        mode, kind, oid = head.decode("ascii").split(" ")
        if kind != "blob" or mode not in FILE_MODES:
            raise SystemExit("refused: the tree holds %s (%s %s), which this check does not read" %
                             (path.decode("utf-8", "replace"), mode, kind))
        entries[path] = (mode, oid)
    return entries


def blob_bytes(repo, oids):
    """{oid: bytes} read from the clone's objects, one `git cat-file --batch` call."""
    out = git(repo, "cat-file", "--batch", data=("".join(o + "\n" for o in oids)).encode("ascii"))
    got, i = {}, 0
    for oid in oids:
        nl = out.index(b"\n", i)
        fields = out[i:nl].split(b" ")
        if len(fields) != 3 or fields[1] != b"blob" or fields[0].decode("ascii") != oid:
            raise SystemExit("refused: git has no blob %s" % oid)
        size = int(fields[2])
        got[oid] = out[nl + 1:nl + 1 + size]
        i = nl + 1 + size + 1
    return got


def check(repo, tag, archive):
    bad = []
    base = os.path.basename(archive)
    if not base.endswith(".tar.gz") or not ROOT_NAME.fullmatch(base[:-len(".tar.gz")]):
        return ["the archive's name is not Requisition-Offline-Verifier-VERSION.tar.gz: %s" % base]
    root = base[:-len(".tar.gz")]
    entries = tree_entries(repo, tag)
    want_dirs = {root}
    for path in entries:
        parts = path.decode("utf-8", "surrogateescape").split("/")
        for k in range(1, len(parts)):
            want_dirs.add(root + "/" + "/".join(parts[:k]))
    blobs = blob_bytes(repo, sorted({oid for _, oid in entries.values()}))
    want_files = {root + "/" + p.decode("utf-8", "surrogateescape"): v for p, v in entries.items()}
    seen = set()
    try:
        with tarfile.open(archive, "r:gz") as tar:
            for m in tar:
                name = m.name
                if name in seen:
                    bad.append("%s: held twice" % name)
                    continue
                seen.add(name)
                kind = "a file" if m.isreg() else "a folder" if m.isdir() else "a link, device or other entry (type %r)" % m.type
                if name in want_dirs:
                    if not m.isdir():
                        bad.append("%s: the tree has a folder here, the archive %s" % (name, kind))
                    elif (m.mode & 0o7777) not in DIR_MODES:
                        bad.append("%s: folder mode %o, git archive writes 775 or 755" % (name, m.mode & 0o7777))
                elif name in want_files:
                    mode, oid = want_files[name]
                    if not m.isreg():
                        bad.append("%s: the tree has a file here, the archive %s" % (name, kind))
                        continue
                    if (m.mode & 0o7777) not in FILE_MODES[mode]:
                        bad.append("%s: mode %o, the tree's %s is written by git archive as %s" %
                                   (name, m.mode & 0o7777, mode, " or ".join("%o" % x for x in FILE_MODES[mode])))
                    if tar.extractfile(m).read() != blobs[oid]:
                        bad.append("%s: the bytes are not the bytes of the tree's blob %s" % (name, oid))
                else:
                    bad.append("%s: %s the tree does not list" % (name, kind))
    except (tarfile.TarError, OSError, EOFError) as e:
        return bad + ["the archive cannot be read as a gzip tar stream: %s" % e]
    for name in sorted((set(want_files) | want_dirs) - seen):
        bad.append("%s: in the tree, missing from the archive" % name)
    if not bad:
        print("PASS: %s holds the %d files and %d folders of the tree of %s, each equal, and nothing else" %
              (base, len(want_files), len(want_dirs), tag))
    return bad


def main(argv):
    if len(argv) != 6 or argv[1] != "--repo" or argv[3] != "--tag" or argv[5].startswith("-"):
        print("usage: check-kit-archive.py --repo REPO --tag TAG ARCHIVE.tar.gz", file=sys.stderr)
        return 2
    try:
        bad = check(argv[2], argv[4], argv[5])
    except SystemExit as e:
        bad = [str(e).removeprefix("refused: ")]
    for b in bad:
        print("refused: %s" % b, file=sys.stderr)
    return 1 if bad else 0


if __name__ == "__main__":
    sys.exit(main(sys.argv))
