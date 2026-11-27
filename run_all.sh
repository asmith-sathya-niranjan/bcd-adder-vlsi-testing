#!/usr/bin/env bash
# Runs every step whose tool is installed.
set -e
ROOT="$(cd "$(dirname "$0")" && pwd)"
cd "$ROOT"

if command -v iverilog >/dev/null 2>&1; then
  echo "== functional simulation (Icarus)"
  iverilog -o tb.vvp rtl/bcd_adder.v tb/tb_bcd_adder.v && vvp tb.vvp
else
  echo "== Icarus Verilog not found, skipping simulation"
fi

LOG=results/modus.log
if command -v modus >/dev/null 2>&1; then
  echo "== ATPG (Cadence Modus)"
  (cd modus && modus -file run_atpg.tcl)
  LOG=modus/modus.log
else
  echo "== Modus not found, using the shipped results/modus.log"
fi

echo "== results tables"
python3 scripts/coverage_table.py "$LOG"
