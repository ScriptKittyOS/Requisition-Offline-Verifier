#!/usr/bin/env python3
# SPDX-License-Identifier: Apache-2.0
# Copyright 2026 Sudo Apt Holdings LLC (Script Kitty OS & Labs)
"""Derives which receipt rows of the conformance corpus `need` ML-DSA-87, and checks the corpus against that.

    python3 -I tools/derive-needs.py [--corpus DIR] [--receipt VERIFY_RECEIPT_PY] --write | --check

A row's `needs: ["mldsa87"]` is never written by hand. A receipt row needs ML-DSA-87 exactly when the reference
receipt verifier (verifier/verify_receipt.py), run on the row with its pinned vendored ML-DSA-87 file ABSENT, answers
usage, `mldsa87_unavailable_in_runtime`: that verifier checks in one fixed order, and only the ML-DSA-87 step itself
answers so. The verifier file is copied alone into a new folder, so no file named vendor/mldsa.py can stand beside it.
The rows are run by tools/conformance_run.py; its results are read, not its verdict.

--write  writes the derived ids to needs.json of the corpus folder (conformance/tools/build.py adds the marks to
         cases.json from it): to a new file in the same folder, then renamed over needs.json; it refuses to write when
         needs.json is a symlink.
--check  exits 0 only when (1) needs.json is the derived list, (2) the rows of cases.json that carry `needs` are exactly
         the derived rows and each holds ["mldsa87"], and (3) the runner, run with `--without mldsa87` on the same
         copy over every receipt row, gives 0 RED (every row answers as cases.json says, a `needs` row answering
         usage, mldsa87_unavailable_in_runtime). Standard library only.

It works in a new temporary folder, removed on every exit, and writes nothing else but needs.json under --write.
Exit codes: 0 ok; 1 a row answered otherwise (the runner's --without run gave RED), or under --write needs.json is a
symlink and was not written; 2 usage; 3 an internal error (the runner or this script crashed: no verdict); 4 the
corpus is not the one described: its MANIFEST.sha256 does not match, or needs.json or the marks of cases.json are not
the derived list.
"""

import json
import os
import shutil
import subprocess
import sys
import tempfile

HERE = os.path.dirname(os.path.abspath(__file__))
KIT = os.path.dirname(HERE)
RUNNER = os.path.join(KIT, "tools", "conformance_run.py")
CODE = "mldsa87_unavailable_in_runtime"


def run_runner(corpus, receipt, out, extra=()):
    command = [sys.executable, "-I", RUNNER, "--corpus", corpus, "--out", out, "--receipt", receipt] + list(extra)
    return subprocess.run(command, capture_output=True, text=True)


class CorpusChanged(Exception):
    pass


def derive(corpus, receipt, work):
    """The sorted ids of the receipt rows the verifier answers usage, mldsa87_unavailable_in_runtime without its file."""
    alone = os.path.join(work, "verifier")
    os.makedirs(alone)
    copy = os.path.join(alone, os.path.basename(receipt))
    shutil.copyfile(receipt, copy)
    assert os.listdir(alone) == [os.path.basename(receipt)], "the verifier is not alone in its folder"
    out = os.path.join(work, "derive-out")
    done = run_runner(corpus, copy, out)
    if done.returncode == 4:
        raise CorpusChanged("the corpus is not the one its MANIFEST.sha256 describes:\n" + done.stdout[-2000:])
    if done.returncode not in (0, 1):
        raise RuntimeError("the runner exited %d: %s" % (done.returncode, (done.stderr or done.stdout)[-2000:]))
    with open(os.path.join(out, "results.tsv"), encoding="utf-8") as handle:
        header = handle.readline().rstrip("\n").split("\t")
        rows = [dict(zip(header, line.rstrip("\n").split("\t"))) for line in handle]
    assert rows and all(r["surface"] == "receipt" for r in rows), "the runner ran a row of another surface"
    return copy, sorted(r["case"] for r in rows if r["actual"] == "usage" and r["actual_code"] == CODE)


def write_needs(path, text):
    """Writes needs.json through a new file of the same folder and a rename; refuses a symlink."""
    if os.path.islink(path):
        print("derive-needs: %s is a symlink; not written" % path, file=sys.stderr)
        return False
    handle, temp = tempfile.mkstemp(prefix=".needs.json.", dir=os.path.dirname(path))
    try:
        with os.fdopen(handle, "w", encoding="utf-8") as out:
            out.write(text)
        os.chmod(temp, 0o644)
        os.replace(temp, path)
    except BaseException:
        if os.path.exists(temp):
            os.unlink(temp)
        raise
    return True


def run(argv):
    corpus = os.path.join(KIT, "conformance")
    receipt = os.path.join(KIT, "verifier", "verify_receipt.py")
    mode, index = None, 0
    while index < len(argv):
        if argv[index] == "--corpus" and index + 1 < len(argv):
            corpus, index = os.path.abspath(argv[index + 1]), index + 2
        elif argv[index] == "--receipt" and index + 1 < len(argv):
            receipt, index = os.path.abspath(argv[index + 1]), index + 2
        elif argv[index] in ("--write", "--check") and mode is None:
            mode, index = argv[index], index + 1
        else:
            print(__doc__.split("\n\n")[1].strip(), file=sys.stderr)
            return 2
    if mode is None:
        print(__doc__.split("\n\n")[1].strip(), file=sys.stderr)
        return 2
    with tempfile.TemporaryDirectory(prefix="derive-needs-") as work:
        copy, ids = derive(corpus, receipt, work)
        needs_path = os.path.join(corpus, "needs.json")
        text = json.dumps({"format": "requisition-conformance-needs/v1", "mldsa87": ids}, indent=1, sort_keys=True) + "\n"
        if mode == "--write":
            if not write_needs(needs_path, text):
                return 1
            print("derive-needs: %d rows need mldsa87; needs.json written" % len(ids))
            return 0
        problems, corpus_problems = [], 0
        with open(needs_path, encoding="utf-8") as handle:
            if handle.read() != text:
                problems.append("needs.json is not the derived list (%d rows derived)" % len(ids))
        with open(os.path.join(corpus, "cases.json"), encoding="utf-8") as handle:
            marked = {}
            for row in json.load(handle)["cases"]:
                if "needs" in row:
                    marked[row["id"]] = row["needs"]
        wrong = sorted(i for i in set(marked) | set(ids) if marked.get(i) != (["mldsa87"] if i in ids else None))
        if wrong:
            problems.append("cases.json marks differ from the derivation on %d rows: %s" % (len(wrong), ", ".join(wrong[:8])))
        corpus_problems = len(problems)
        done = run_runner(corpus, copy, os.path.join(work, "without-out"), ["--without", "mldsa87"])
        if done.returncode not in (0, 1):
            raise RuntimeError("the runner with --without exited %d: %s" % (done.returncode, (done.stderr or done.stdout)[-2000:]))
        red = [line for line in done.stdout.splitlines() if line.startswith("RED ")]
        summary = [line for line in done.stdout.splitlines() if line.startswith("rows run:")]
        if done.returncode != 0 or red:
            problems.append("the runner with --without mldsa87 on the verifier alone: exit %d, %d RED" % (done.returncode, len(red)))
            problems.extend(red[:8])
        for problem in problems:
            print("derive-needs: " + problem)
        if corpus_problems:
            return 4
        if problems:
            return 1
        print("derive-needs: OK (%d rows need mldsa87; --without mldsa87 run: %s)" % (len(ids), summary[-1] if summary else "?"))
        return 0


def main(argv):
    try:
        return run(argv)
    except CorpusChanged as error:
        print("derive-needs: " + str(error))
        return 4
    except Exception as error:  # the runner or this script crashed: no verdict, and not a changed corpus
        print("derive-needs: internal error, no verdict: %s: %s" % (type(error).__name__, error))
        return 3


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
