#!/usr/bin/env python3
# SPDX-License-Identifier: Apache-2.0
# Copyright 2026 Sudo Apt Holdings LLC (Script Kitty OS & Labs)
"""The verifiers that read the vendored ML-DSA file beside them (verify_receipt.py, verify_offline.py) read it only
when it is a regular file: a named pipe or a symbolic link put at vendor/mldsa.py in a copy of the verifier folder is
refused at once, with the message "not a readable regular file", where an ordinary open waits for ever on the pipe and
follows the link. Each run is given 20 seconds, after which the case fails (a hang is the failure of the pipe case).
A pipe at the name of the verify_receipt.py that lab-verify pins is refused at once as well. Controls: the untouched copy passes. Usage: python3 -B -I verifier/vendored_loader_test.py   (exit 0 only if every case
holds). Records and keys: the conformance corpus's minted ML-DSA-87 record under the floor nss (verify_receipt.py) and the
kit's own record with its ML-DSA-87 co-signature (verify_offline.py --require-pq)."""
import os
import shutil
import subprocess
import sys
import tempfile

HERE = os.path.dirname(os.path.abspath(sys.argv[0]))
KIT = os.path.dirname(HERE)
NSS = os.path.join(KIT, "conformance", "cases", "m-nss")
REFUSAL = "not a readable regular file"


def commands(folder):
    return {
        "verify_receipt.py": [sys.executable, "-I", os.path.join(folder, "verify_receipt.py"), "--receipt",
                              os.path.join(NSS, "records", "approval.json"), "--registry", os.path.join(NSS, "keys.json"),
                              "--floor", "nss", "--at", "2026-12-12T00:00:00Z"],
        "verify_offline.py": [sys.executable, "-I", os.path.join(folder, "verify_offline.py"), "--arguments",
                              os.path.join(KIT, "record", "arguments.json"), "--act-type", "payments.refund_send",
                              "--record", os.path.join(KIT, "record", "decision.json"), "--registry",
                              os.path.join(KIT, "record", "public-keys.json"), "--lab-verify",
                              os.path.join(folder, "lab-verify"), "--accept-signer", "kms", "--require-pq"],
    }


def run(argv):
    try:
        done = subprocess.run(argv, capture_output=True, text=True, timeout=20)
    except subprocess.TimeoutExpired:
        return None, "no answer in 20 seconds"
    return done.returncode, done.stdout + done.stderr


bad = 0
with tempfile.TemporaryDirectory() as work:
    for variant in ("control", "pipe", "link", "verifier-pipe"):
        folder = os.path.join(work, variant)
        shutil.copytree(os.path.join(HERE, "vendor"), os.path.join(folder, "vendor"))
        for name in ("verify_receipt.py", "verify_offline.py", "lab-verify"):
            shutil.copy(os.path.join(HERE, name), os.path.join(folder, name))
        target = os.path.join(folder, "vendor", "mldsa.py")
        if variant == "pipe":
            os.remove(target)
            os.mkfifo(target)
        elif variant == "link":
            real = os.path.join(work, "elsewhere-mldsa.py")
            shutil.copy(os.path.join(HERE, "vendor", "mldsa.py"), real)
            os.remove(target)
            os.symlink(real, target)
        if variant == "verifier-pipe":
            # lab-verify reads the verify_receipt.py it pins: a pipe at that name is absent, never a wait
            os.remove(os.path.join(folder, "verify_receipt.py"))
            os.mkfifo(os.path.join(folder, "verify_receipt.py"))
        for name, argv in commands(folder).items():
            if variant == "verifier-pipe" and name != "verify_offline.py":
                continue
            code, out = run(argv)
            ok = (code == 0) if variant == "control" else (code not in (None, 0) and (REFUSAL in out or variant == "verifier-pipe"))
            print("%s  %s, %s -> %s" % ("ok  " if ok else "FAIL", name, variant, "exit %s" % code if code is not None else out))
            bad += not ok
print("RESULT: %s (7 cases)" % ("FAIL" if bad else "PASS"))
sys.exit(1 if bad else 0)
