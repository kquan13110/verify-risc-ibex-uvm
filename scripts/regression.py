#!/usr/bin/env python3
"""Run deterministic Questa seeds and stop on the first failing UVM test."""

from __future__ import annotations

import argparse
from pathlib import Path
import subprocess


def main() -> int:
    parser = argparse.ArgumentParser()
    parser.add_argument("--bin", type=Path, required=True)
    parser.add_argument("--test", default="ibex_smoke_test")
    parser.add_argument("--seeds", type=int, default=10)
    parser.add_argument("--first-seed", type=int, default=1)
    args = parser.parse_args()
    root = Path(__file__).resolve().parents[1]
    for seed in range(args.first_seed, args.first_seed + args.seeds):
        log = root / "build/logs" / f"{args.test}_{seed}.log"
        log.parent.mkdir(parents=True, exist_ok=True)
        cmd = ["make", "run", f"TEST={args.test}", f"SEED={seed}",
               f"BIN={args.bin.resolve()}", f"LOG={log}"]
        result = subprocess.run(cmd, cwd=root)
        if result.returncode:
            print(f"FAIL seed={seed} log={log}")
            return result.returncode
        print(f"PASS seed={seed} log={log}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())

