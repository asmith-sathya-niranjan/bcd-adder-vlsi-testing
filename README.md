# Gate-Level BCD Adder: Stuck-At ATPG with Cadence Modus

A one-digit BCD adder written as a 33-gate Verilog netlist, with automatic test pattern generation (ATPG) for stuck-at faults in Cadence Modus DFT 20.12, pattern-limit experiments, exported test vectors, and a self-checking testbench.

## Core Features

✅ **Gate-level BCD adder**: 4-bit ripple-carry binary adder + correction detect (K = C4 + S3·(S2 + S1)) + add-0110 stage, 33 Verilog primitives  
✅ **Modus ATPG flow**: build_model → build_testmode (FULLSCAN) → verify_test_structures → build_faultmodel → create_logic_tests  
✅ **Six ATPG experiments**: unlimited, 1 / 2 / 3 / 5 pattern limits, and a 70 % coverage target  
✅ **Hard-fault report**: untested, aborted and redundant faults of the full run  
✅ **Exported vectors**: FULL pattern set in Verilog (mainsim + data) and STIL  
✅ **Self-checking testbench**: all 200 valid BCD inputs + replay of the 4 Modus patterns  
✅ **Coverage parser**: rebuilds the results tables from `modus.log` and checks every pattern against a gate-level model

## Circuit

```
 A[3:0] ─┐   ┌─────────────────┐ t[3:0] ┌──────────────┐  K  ┌─────────────────┐
 B[3:0] ─┼──►│ 4-bit binary    ├───────►│ K = C4 +     ├────►│ add 0110 when K ├──► Sum[3:0]
 Cin   ──┘   │ ripple adder    ├──C4───►│  t3·(t2+t1)  │     │ (t + 0110)      │
             └─────────────────┘        └──────┬───────┘     └─────────────────┘
                                               └──────────────────────────────────► Cout
```

## Quick Start

```bash
# Functional simulation (Icarus Verilog)
iverilog -o tb.vvp rtl/bcd_adder.v tb/tb_bcd_adder.v && vvp tb.vvp
# expected last line: TEST PASSED - 0 error(s)
```

```bash
# ATPG in Cadence Modus
cd modus
modus -file run_atpg.tcl
```

```bash
# Rebuild the results tables from the Modus log (Python 3, no packages needed)
python3 scripts/coverage_table.py                  # uses results/modus.log
python3 scripts/coverage_table.py modus/modus.log  # after a fresh Modus run
```

Or run everything available on your machine: `bash run_all.sh` (it skips Icarus or Modus if they are not installed).

## Results

**Fault universe:** 28 collapsed static (stuck-at-0 / stuck-at-1) faults, 18 on the 9 primary inputs and 10 on the 5 primary outputs; 0 redundant, 0 ignored. No scan chains (purely combinational design).

| Experiment | Limit | Patterns | Faults tested | Untested | Coverage (TCov / ATCov) |
|---|---|---|---|---|---|
| FULL | none | 4 | 28 / 28 | 0 | 100.00 % / 100.00 % |
| HS | 1 pattern | 1 | 14 / 28 | 14 | 50.00 % / 50.00 % |
| reduced_faults | 2 patterns | 2 | 21 / 28 | 7 | 75.00 % / 75.00 % |
| GP | 3 patterns | 3 | 26 / 28 | 2 | 92.86 % / 92.86 % |
| MP | 5 patterns | 4 | 28 / 28 | 0 | 100.00 % / 100.00 % |
| C70 | 70 % coverage | 4 | 28 / 28 | 0 | 100.00 % / 100.00 % |

**Full coverage:** 4 patterns detect all 28 faults; a 5-pattern limit is never reached.  
**Hard faults:** none (the untested / aborted / redundant list in `results/faults_hard_FULL.log` is empty).  
**C70:** the 70 % target is overshot, ending at 100 % with the same 4 patterns.

**FULL pattern set** (from `vectors/verilog`, checked against the gate-level model)

| # | A | B | Cin | Cout, Sum |
|---|---|---|---|---|
| 1 | 0 | 5 | 0 | 0, 5 |
| 2 | 15 | 14 | 0 | 1, 3 |
| 3 | 8 | 0 | 0 | 0, 8 |
| 4 | 1 | 1 | 1 | 0, 3 |

Pattern 2 uses non-BCD inputs (15 + 14): ATPG drives every input combination, not only valid digits.

## Repository Layout

```
rtl/        bcd_adder.v               gate-level netlist (33 primitives)
tb/         tb_bcd_adder.v            self-checking testbench
modus/      run_atpg.tcl              Modus command script
            modus_session_history.cmd the original interactive session
results/    modus.log                 full Modus console log
            faults_hard_FULL.log      untested / aborted / redundant faults
            logs/                     per-command Modus logs
vectors/    verilog/  stil/           exported FULL pattern set
scripts/    coverage_table.py         results tables + pattern check
```

## Tools

Cadence Modus DFT Software Solution 20.12-s002_1 · Icarus Verilog (or any Verilog-2001 simulator) · Python 3

## Team

| Name | Profile |
|---|---|
| Asmitha Sathya Niranjan | [GitHub](https://github.com/asmith-sathya-niranjan) |
| Raaga Mayuri | |
| A. Harika | |

## License

[MIT](LICENSE)
