#!/usr/bin/env python3
"""Generate and compile one Ibex-compatible RISC-V DV random program."""

from __future__ import annotations

import argparse
import os
from pathlib import Path
import shutil
import subprocess

import yaml
from mako.template import Template


def prepare_target(ibex_root: Path, output: Path) -> Path:
    source = ibex_root / "dv/uvm/core_ibex/riscv_dv_extension"
    target = output / "target"
    if target.exists():
        shutil.rmtree(target)
    shutil.copytree(source, target, ignore=shutil.ignore_patterns("riscv_core_setting.sv"))
    configs = yaml.safe_load((ibex_root / "ibex_configs.yaml").read_text())
    rendered = Template(filename=str(target / "riscv_core_setting.tpl.sv")).render(
        ibex_config=configs["small"]
    )
    (target / "riscv_core_setting.sv").write_text(rendered)
    return target


def main() -> int:
    parser = argparse.ArgumentParser()
    parser.add_argument("--test", default="riscv_arithmetic_basic_test")
    parser.add_argument("--seed", type=int, required=True)
    parser.add_argument("--iterations", type=int, default=1)
    parser.add_argument("--output", type=Path, required=True)
    parser.add_argument("--out-bin", type=Path, required=True)
    parser.add_argument("--ibex-root", type=Path,
                        default=Path(__file__).resolve().parents[2] / "ibex_verify/ibex")
    args = parser.parse_args()

    ibex_root = args.ibex_root.resolve()
    riscv_dv = ibex_root / "vendor/google_riscv-dv"
    output = args.output.resolve()
    output.mkdir(parents=True, exist_ok=True)
    target = prepare_target(ibex_root, output)
    python = ibex_root / ".venv/bin/python"
    cmd = [
        str(python), str(riscv_dv / "run.py"),
        "--testlist", str(target / "testlist.yaml"),
        "--custom_target", str(target),
        "--csr_yaml", str(target / "csr_description.yaml"),
        "--simulator", "questa",
        "--isa", "rv32imc",
        "--mabi", "ilp32",
        "--test", args.test,
        "--start_seed", str(args.seed),
        "--iterations", str(args.iterations),
        "--steps", "gen,gcc_compile",
        "--output", str(output / "run"),
        "--end_signature_addr", "8ffffffc",
        "--gcc_opts=" + os.environ.get("VERIFY_RISCV_DV_GCC_OPTS", "-mno-strict-align"),
        "--sim_opts", "+uvm_set_inst_override=riscv_asm_program_gen,ibex_asm_program_gen,uvm_test_top.asm_gen "
                      "+require_signature_addr=1 +signature_addr=8ffffffc "
                      "+pmp_num_regions=4 +pmp_granularity=0 +tvec_alignment=8",
    ]
    env = os.environ.copy()
    env.setdefault("RISCV_GCC", "/usr/bin/riscv64-unknown-elf-gcc")
    env.setdefault("RISCV_OBJCOPY", "/usr/bin/riscv64-unknown-elf-objcopy")
    subprocess.run(cmd, check=True, cwd=riscv_dv, env=env)

    bins = sorted((output / "run").rglob(f"{args.test}_*.bin"))
    if not bins:
        bins = sorted((output / "run").rglob("*.bin"))
    if not bins:
        raise FileNotFoundError("RISC-V DV completed without producing a .bin file")
    args.out_bin.parent.mkdir(parents=True, exist_ok=True)
    shutil.copy2(bins[0], args.out_bin)
    if args.iterations > 1:
        manifest = args.out_bin.parent / "bins.list"
        copied = []
        for index, source_bin in enumerate(bins):
            destination = args.out_bin.parent / f"test_{index}.bin"
            shutil.copy2(source_bin, destination)
            copied.append(str(destination.resolve()))
        manifest.write_text("\n".join(copied) + "\n")
    print(args.out_bin.resolve())
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
