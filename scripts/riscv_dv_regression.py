#!/usr/bin/env python3
"""Generate N RISC-V DV programs, run each through Ibex UVM + Spike, log seeds."""

from __future__ import annotations

import argparse
import csv
from pathlib import Path
import subprocess
import sys


def main() -> int:
    parser = argparse.ArgumentParser()
    parser.add_argument("--test", default="riscv_arithmetic_basic_test")
    parser.add_argument("--first-seed", type=int, default=100)
    parser.add_argument("--seeds", type=int, default=10)
    parser.add_argument("--ibex-root", type=Path, required=True)
    parser.add_argument("--output", type=Path, required=True)
    args = parser.parse_args()

    root = Path(__file__).resolve().parents[1]
    output = args.output.resolve()
    nominal_bin = output / "test.bin"
    subprocess.run([
        sys.executable, str(root / "scripts/gen_riscv_dv.py"),
        "--test", args.test,
        "--seed", str(args.first_seed),
        "--iterations", str(args.seeds),
        "--output", str(output),
        "--out-bin", str(nominal_bin),
        "--ibex-root", str(args.ibex_root.resolve()),
    ], check=True, cwd=root)

    bins = [Path(line) for line in (output / "bins.list").read_text().splitlines()]
    report = root / "build/reports" / f"{args.test}_seed_log.csv"
    report.parent.mkdir(parents=True, exist_ok=True)
    rows = []
    for index, binary in enumerate(bins):
        seed = args.first_seed + index
        log = root / "build/logs" / f"{args.test}_{seed}.log"
        ucdb = root / "build/coverage" / f"{args.test}_{seed}.ucdb"
        result = subprocess.run([
            "make", "run", "TEST=ibex_smoke_test", f"SEED={seed}",
            f"BIN={binary}", f"LOG={log}", f"UCDB={ucdb}",
        ], cwd=root)
        rows.append({"seed": seed, "binary": binary, "status":
                     "PASS" if result.returncode == 0 else "FAIL", "log": log,
                     "ucdb": ucdb})
        if result.returncode:
            break

    with report.open("w", newline="") as stream:
        writer = csv.DictWriter(stream,
                                fieldnames=["seed", "binary", "status", "log", "ucdb"])
        writer.writeheader()
        writer.writerows(rows)
    print(report)
    return 0 if len(rows) == args.seeds and all(r["status"] == "PASS" for r in rows) else 1


if __name__ == "__main__":
    raise SystemExit(main())

