#!/usr/bin/env python3
import argparse
import shutil
import subprocess
import sys
from pathlib import Path

parser = argparse.ArgumentParser(description="Simulation xsim d'un design VHDL")
parser.add_argument("design", help="fichier du design, ex: blink.vhd (ou juste blink)")
parser.add_argument("--time", default="1100ms", help="durée de simulation (défaut: 1100ms)")
parser.add_argument("--signal", default="led0_tb",
                    help="signal à enregistrer (défaut: led0_tb, '*' pour tout)")
args = parser.parse_args()

name = Path(args.design).stem            # blink
tb = f"testbench_{name}"                 # testbench_blink
snapshot = f"sim_{name}"

sim_dir = Path(__file__).resolve().parent
src_file = sim_dir.parent / "src" / f"{name}.vhd"
tb_file = sim_dir / f"{tb}.vhd"
build = sim_dir / "build"

for f in (src_file, tb_file):
    if not f.exists():
        sys.exit(f"Fichier introuvable : {f}")

shutil.rmtree(build, ignore_errors=True)
build.mkdir()

signal_path = "*" if args.signal == "*" else f"/{tb}/{args.signal}"
(build / "run.tcl").write_text(
    f"open_vcd {name}.vcd\n"
    f"log_vcd {signal_path}\n"
    f"run {args.time}\n"
    "close_vcd\n"
    "exit\n"
)

def run(cmd):
    print("$", " ".join(cmd))
    subprocess.run(cmd, cwd=build, check=True)

run(["xvhdl", "--2008", str(src_file), str(tb_file)])
run(["xelab", tb, "-s", snapshot, "-debug", "typical"])
run(["xsim", snapshot, "-tclbatch", "run.tcl"])

print(f"\nRésultat : {build / (name + '.vcd')}")