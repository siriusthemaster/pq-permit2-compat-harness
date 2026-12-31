#!/usr/bin/env python3
"""Build docs/matrix.json from the fragments the Foundry tests write, and check the docs.

Author: Sirius (@siriusthemaster)

Usage (from the repo root, after `forge test`):

    python3 -I scripts/matrix.py build   # docs/matrix/*.json -> docs/matrix.json
    python3 -I scripts/matrix.py sync    # rewrite the marked tables in docs/matrix.md and README.md
    python3 -I scripts/matrix.py check   # exit 1 on any mismatch

`check` verifies that:
  1. docs/matrix.json is exactly what `build` makes from the test fragments,
  2. every generated docs/*-table.md file renders to the same rows as docs/matrix.json,
  3. every marked table in docs/matrix.md and README.md equals the rendering of
     docs/matrix.json, and each document contains every section,
  4. the accepted counts ("N of M") of each permit matrix appear in docs/matrix.md and README.md,
  5. README.md, docs/*.md and docs/matrix.json contain no em or en dashes.

Standard library only. Nothing here touches the network.
"""

import json
import pathlib
import re
import sys

ROOT = pathlib.Path(__file__).resolve().parent.parent
DOCS = ROOT / "docs"
MATRIX_JSON = DOCS / "matrix.json"
DOC_FILES = [DOCS / "matrix.md", ROOT / "README.md"]

PERMIT_COLS = [
    ("fixture", "fixture"),
    ("verifier_style", "verifier style"),
    ("permit_type", "permit type"),
    ("auth_method", "auth method"),
    ("result", "result"),
    ("gas", "gas"),
]

SECTIONS = [
    {
        "name": "baseline",
        "title": "Baseline: before any PQ migration",
        "source": "test/Baseline.t.sol test_baselineMatrix",
        "fragment": "docs/matrix/baseline.json",
        "table_md": "docs/baseline-table.md",
        "columns": PERMIT_COLS,
        "counted": True,
    },
    {
        "name": "after_migration",
        "title": "After migration to the PQ default account",
        "source": "test/AfterMigration.t.sol test_afterMigrationMatrix",
        "fragment": "docs/matrix/after-migration.json",
        "table_md": "docs/after-migration-table.md",
        "columns": PERMIT_COLS,
        "counted": True,
    },
    {
        "name": "stealth_withdraw",
        "title": "Relayed stealth withdrawal, before and after migration",
        "source": "test/StealthWithdraw.t.sol test_stealthWithdrawMatrix",
        "fragment": "docs/matrix/stealth-withdraw.json",
        "table_md": "docs/stealth-withdraw-table.md",
        "columns": [
            ("phase", "phase"),
            ("auth_method", "auth method"),
            ("verifier_style", "verifier style"),
            ("permit_type", "permit type"),
            ("result", "result"),
            ("gas", "gas"),
        ],
        "counted": True,
    },
    {
        "name": "pq_verify_gas",
        "title": "Real PQ verifier gas",
        "source": "test/RealPqVerifier.t.sol test_realVerifiersAcceptVectorAndMeasureGas",
        "fragment": "docs/matrix/pq-verify-gas.json",
        "table_md": "docs/pq-verify-gas.md",
        "columns": [
            ("algorithm", "algorithm"),
            ("pk_bytes", "pk bytes"),
            ("sig_bytes", "sig bytes"),
            ("verify_gas", "verify gas"),
        ],
        "counted": False,
    },
]

GAS_LABEL = (
    "local Foundry EVM, measured. Execution gas of one inner CALL, read with gasleft() inside "
    "test/utils/GasMeter.sol (warm target, no 21000 base cost, no calldata cost). forge 1.10.1, "
    "solc 0.8.28, optimizer 200 runs, evm_version prague. Not mainnet receipts. Rows that run a PQ "
    "check through ERC-1271 use MockPqVerifier, so their gas is mock verifier gas. Vouch rows "
    "exclude the separate vouch call. Rejected rows have gas null."
)

DASHES = ("\u2013", "\u2014")


def fail(msg):
    print("matrix check FAILED: " + msg)
    sys.exit(1)


def build():
    sections = {}
    for sec in SECTIONS:
        path = ROOT / sec["fragment"]
        if not path.exists():
            fail(f"{sec['fragment']} missing, run forge test first")
        raw = json.loads(path.read_text())["rows"]
        keys = [k for k, _ in sec["columns"]]
        rows = []
        for r in raw:
            if len(r) != len(keys):
                fail(f"{sec['fragment']}: row has {len(r)} cells, want {len(keys)}: {r}")
            rows.append(dict(zip(keys, r)))
        out = {
            "title": sec["title"],
            "source": sec["source"],
            "columns": [{"key": k, "title": t} for k, t in sec["columns"]],
            "rows": rows,
        }
        if sec["counted"]:
            out["accepted"] = sum(1 for r in rows if r["result"] == "accepted")
            out["total"] = len(rows)
            for r in rows:
                if (r["result"] == "accepted") != (r["gas"] is not None):
                    fail(f"{sec['name']}: gas must be set exactly on accepted rows: {r}")
        sections[sec["name"]] = out
    return {
        "author": "Sirius (@siriusthemaster)",
        "generated_by": "forge test, then python3 -I scripts/matrix.py build",
        "gas_label": GAS_LABEL,
        "sections": sections,
    }


def dump(obj):
    return json.dumps(obj, indent=2, ensure_ascii=False) + "\n"


def render(section):
    titles = [c["title"] for c in section["columns"]]
    keys = [c["key"] for c in section["columns"]]
    lines = ["| " + " | ".join(titles) + " |", "|" + "---|" * len(titles)]
    for r in section["rows"]:
        cells = ["n/a" if r[k] is None else str(r[k]) for k in keys]
        lines.append("| " + " | ".join(cells) + " |")
    return "\n".join(lines) + "\n"


def block_re(name):
    return re.compile(
        r"(<!-- generated:" + re.escape(name) + r" -->\n)(.*?)(<!-- /generated:" + re.escape(name) + r" -->)",
        re.S,
    )


def sync(data):
    for doc in DOC_FILES:
        text = doc.read_text()
        for name, sec in data["sections"].items():
            text, n = block_re(name).subn(lambda m: m.group(1) + render(sec) + m.group(3), text)
            if n == 0:
                fail(f"{doc.relative_to(ROOT)} has no block <!-- generated:{name} -->")
        doc.write_text(text)


def check(data):
    if not MATRIX_JSON.exists():
        fail("docs/matrix.json missing, run build")
    if MATRIX_JSON.read_text() != dump(data):
        fail("docs/matrix.json differs from the test fragments, run build")
    for sec in SECTIONS:
        if (ROOT / sec["table_md"]).read_text() != render(data["sections"][sec["name"]]):
            fail(f"{sec['table_md']} differs from docs/matrix.json")
    for doc in DOC_FILES:
        text = doc.read_text()
        rel = doc.relative_to(ROOT)
        for name, sec in data["sections"].items():
            blocks = block_re(name).findall(text)
            if len(blocks) != 1:
                fail(f"{rel}: want exactly one block for {name}, found {len(blocks)}")
            if blocks[0][1] != render(sec):
                fail(f"{rel}: table {name} differs from docs/matrix.json, run sync")
            if "accepted" in sec and f"{sec['accepted']} of {sec['total']}" not in text:
                fail(f"{rel}: count '{sec['accepted']} of {sec['total']}' for {name} not found")
    for path in [ROOT / "README.md", MATRIX_JSON, *sorted(DOCS.glob("*.md"))]:
        if any(d in path.read_text() for d in DASHES):
            fail(f"{path.relative_to(ROOT)} contains an em or en dash")
    n = sum(len(s["rows"]) for s in data["sections"].values())
    print(f"matrix check OK: {len(data['sections'])} sections, {n} rows, docs/matrix.md and README.md match")


def main():
    cmd = sys.argv[1] if len(sys.argv) > 1 else "check"
    data = build()
    if cmd == "build":
        MATRIX_JSON.write_text(dump(data))
        print(f"wrote {MATRIX_JSON.relative_to(ROOT)}")
    elif cmd == "sync":
        sync(data)
        print("synced docs/matrix.md and README.md")
    elif cmd == "check":
        check(data)
    else:
        fail(f"unknown command {cmd}")


if __name__ == "__main__":
    main()
