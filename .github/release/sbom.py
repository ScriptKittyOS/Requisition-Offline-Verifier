# SPDX-License-Identifier: Apache-2.0
# Copyright 2026 Sudo Apt Holdings LLC (Script Kitty OS & Labs)
"""Writes the CycloneDX 1.5 software bills of materials of this kit's release files. Standard library only.

The Hex package has no dependency (elixir/mix.exs: deps: [], extra_applications: [:crypto], which is part of
Erlang/OTP), so its bill lists the package alone. The kit archive carries one third-party file, the vendored ML-DSA
verifier (verifier/vendor/VENDORED.md), listed with its SHA-256.

The program archive verify_receipt-VERSION.tar.gz embeds the compiled Elixir 1.19.2 standard library.

  python3 -I sbom.py VERSION HEX_TAR KIT_ARCHIVE ESCRIPT_ARCHIVE OUT_DIR"""

import hashlib
import json
import pathlib
import sys


def sha256(path):
    return hashlib.sha256(pathlib.Path(path).read_bytes()).hexdigest()


def bom(component, components):
    return {"bomFormat": "CycloneDX", "specVersion": "1.5", "version": 1,
            "metadata": {"component": component}, "components": components,
            "dependencies": [{"ref": component["bom-ref"], "dependsOn": []}]}


def main(version, hex_tar, kit_archive, escript_archive, out_dir):
    root = pathlib.Path(__file__).resolve().parent.parent.parent
    out = pathlib.Path(out_dir)
    apache = [{"license": {"id": "Apache-2.0"}}]
    hex_ref = f"pkg:hex/requisition_receipt_verifier@{version}"
    hex_bom = bom({"type": "library", "bom-ref": hex_ref, "name": "requisition_receipt_verifier",
                   "version": version, "purl": hex_ref, "licenses": apache,
                   "hashes": [{"alg": "SHA-256", "content": sha256(hex_tar)}]}, [])
    mldsa = root / "verifier" / "vendor" / "mldsa.py"
    mldsa_ref = "pkg:pypi/mldsa@1.0.1"
    kit_ref = f"pkg:github/ScriptKittyOS/Requisition-Offline-Verifier@v{version}"
    kit_bom = bom({"type": "application", "bom-ref": kit_ref, "name": "Requisition-Offline-Verifier",
                   "version": version, "purl": kit_ref, "licenses": apache,
                   "hashes": [{"alg": "SHA-256", "content": sha256(kit_archive)}]},
                  [{"type": "library", "bom-ref": mldsa_ref, "name": "mldsa", "version": "1.0.1",
                    "purl": mldsa_ref, "licenses": [{"expression": "CC0-1.0 OR 0BSD"}],
                    "description": "verifier/vendor/mldsa.py, src/mldsa/mldsa.py of mldsa-py 1.0.1, unmodified",
                    "hashes": [{"alg": "SHA-256", "content": sha256(mldsa)}]}])
    kit_bom["dependencies"][0]["dependsOn"] = [mldsa_ref]
    kit_bom["dependencies"].append({"ref": mldsa_ref, "dependsOn": []})
    elixir_ref = "pkg:github/elixir-lang/elixir@v1.19.2"
    escript_ref = f"pkg:generic/verify_receipt@{version}"
    escript_bom = bom({"type": "application", "bom-ref": escript_ref, "name": "verify_receipt", "version": version,
                       "purl": escript_ref, "licenses": apache,
                       "hashes": [{"alg": "SHA-256", "content": sha256(escript_archive)}]},
                      [{"type": "library", "bom-ref": elixir_ref, "name": "elixir", "version": "1.19.2",
                        "purl": elixir_ref, "licenses": [{"expression": "Apache-2.0 AND LicenseRef-scancode-unicode"}],
                        "description": "the compiled Elixir standard library (the elixir application), embedded"}])
    escript_bom["dependencies"][0]["dependsOn"] = [elixir_ref]
    escript_bom["dependencies"].append({"ref": elixir_ref, "dependsOn": []})
    for name, value in ((f"requisition_receipt_verifier-{version}.cdx.json", hex_bom),
                        (f"Requisition-Offline-Verifier-{version}.cdx.json", kit_bom),
                        (f"verify_receipt-{version}.cdx.json", escript_bom)):
        (out / name).write_text(json.dumps(value, indent=2) + "\n", encoding="utf-8")
    return 0


if __name__ == "__main__":
    if len(sys.argv) != 6:
        sys.exit(__doc__.splitlines()[-1].strip())
    sys.exit(main(*sys.argv[1:]))
