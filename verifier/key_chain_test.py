# SPDX-License-Identifier: Apache-2.0
# Copyright 2026 Sudo Apt Holdings LLC (Script Kitty OS & Labs)
"""The log key chain (verify_receipt.py, checkpoint_key_chain) over key changes that form a cycle, with keys generated
at each run (32 random bytes each: the chain compares keys and never checks an endorsement, which the reader of a
change does before the chain sees it). A chain that returns to a key it retired must be refused, by the code
checkpoint_transition_unendorsed and a message that says the key was retired, and the call must end: a chain with
no such refusal follows [A>B, B>A] for ever. Each case is given 10 seconds, after which the test fails instead of
hanging. Usage: python3 -B -I verifier/key_chain_test.py [folder of verify_receipt.py]   (exit 0 only if every case holds)."""
import hashlib
import os
import signal
import sys

HERE = os.path.dirname(os.path.abspath(sys.argv[0]))
sys.path.insert(0, os.path.abspath(sys.argv[1]) if len(sys.argv) > 1 else HERE)
import verify_receipt as V  # noqa: E402


def key():
    public = os.urandom(32)
    return {"public": public, "id": hashlib.sha256(public).digest()[:4]}


def change(previous, new, size):
    return {"previous": previous, "new": dict(new, size=size)}


class Hung(Exception):
    pass


def alarm(signum, frame):
    raise Hung()


def run(changes, start, listed=False):
    signal.signal(signal.SIGALRM, alarm)
    signal.alarm(10)
    try:
        logs, followed = V.checkpoint_key_chain(changes, listed, start)
        return ("signers", [k["public"] for k in logs])
    except V.CheckpointRefused as refused:
        return ("refused", refused.code, str(refused))
    except Hung:
        return ("hung",)
    finally:
        signal.alarm(0)


A, B, C = key(), key(), key()
CASES = [
    # (label, changes, start, listed, the key the refusal names as handed back)
    ("equal-size cycle [A>B@3, B>A@3], start A", [change(A, B, 3), change(B, A, 3)], [A], True, A),
    ("equal-size cycle [A>B@3, B>A@3], start B", [change(A, B, 3), change(B, A, 3)], [B], True, B),
    ("growing cycle [A>B@3, B>A@4], start A", [change(A, B, 3), change(B, A, 4)], [A], True, A),
    ("three-key cycle [A>B@3, B>C@3, C>A@3], start A", [change(A, B, 3), change(B, C, 3), change(C, A, 3)], [A], True, A),
    ("a key handed to itself [A>A@3], start A", [change(A, A, 3)], [A], False, A),
    ("a cycle that does not pass the start [A>B@3, B>C@3, C>B@3], start A",
     [change(A, B, 3), change(B, C, 3), change(C, B, 3)], [A], True, B),
]
bad = 0
for label, changes, start, listed, expect in CASES:
    answer = run(changes, start, listed)
    ok = (answer[0] == "refused" and answer[1] == "checkpoint_transition_unendorsed" and "which the chain retired" in answer[2]
          and "the key %s," % expect["id"].hex() in answer[2])
    print("%s  %s -> %s" % ("ok  " if ok else "FAIL", label, answer[:2]))
    bad += not ok
# controls: a chain that does not return is followed to its last key, equal sizes allowed
for label, changes, start, last in [("control [A>B@3, B>C@3], start A", [change(A, B, 3), change(B, C, 3)], [A], C),
                                    ("control [A>B@3], start A", [change(A, B, 3)], [A], B)]:
    answer = run(changes, start, True)
    ok = answer == ("signers", [last["public"]])
    print("%s  %s -> %s" % ("ok  " if ok else "FAIL", label, answer[:1]))
    bad += not ok
# a change at a lower size than the one before it is refused; the same size is the control above
for label, changes, start in [("a lower size [A>B@3, B>C@2], start A", [change(A, B, 3), change(B, C, 2)], [A]),
                              ("a lower size after three keys [A>B@5, B>C@6, C>A2@4], start A",
                               [change(A, B, 5), change(B, C, 6), change(C, key(), 4)], [A])]:
    answer = run(changes, start, True)
    ok = (answer[0] == "refused" and answer[1] == "checkpoint_transition_unendorsed" and "follows the key change at size" in answer[2])
    print("%s  %s -> %s" % ("ok  " if ok else "FAIL", label, answer[:2]))
    bad += not ok
print("RESULT: %s (%d cases)" % ("FAIL" if bad else "PASS", len(CASES) + 4))
sys.exit(1 if bad else 0)
