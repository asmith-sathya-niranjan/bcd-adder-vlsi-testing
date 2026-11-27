#!/usr/bin/env python3
"""Rebuild the README results tables from the Modus outputs.

    python3 scripts/coverage_table.py                       # uses results/modus.log
    python3 scripts/coverage_table.py modus/modus.log       # after a fresh Modus run

Prints (1) a markdown table of the six ATPG experiments and (2) the FULL pattern set
decoded from the exported Verilog vectors, each checked against a gate-level model
of rtl/bcd_adder.v.
"""
import os
import re
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
LOG = sys.argv[1] if len(sys.argv) > 1 else os.path.join(ROOT, "results", "modus.log")
VEC = os.path.join(ROOT, "vectors", "verilog", "VER.FULLSCAN.FULL.data.logic.ex1.ts1.verilog")


def experiments(text):
    """One entry per create_logic_tests run, in log order."""
    out = []
    parts = re.split(r"^@modus:\S+ \d+>\s*create_logic_tests", text, flags=re.M)[1:]
    for p in parts:
        cmd = p.splitlines()[0]
        name = re.search(r"-experiment (\S+)", cmd).group(1)
        lim = re.search(r"-max(patterns|coverage) (\S+)", cmd)
        limit = "none" if not lim else ((f"{lim.group(2)} pattern" + ("s" if lim.group(2) != "1" else "")) if lim.group(1) == "patterns"
                                         else f"{float(lim.group(2)):g} % coverage")
        prog = re.findall(r"TDA-220\):\s+(\d+)\s+(\d+)\s+(\d+)\s+([\d.]+)%", p)
        sim, eff, det, _ = prog[-1]
        stat = re.findall(r"^Total Static\s+(\d+)\s+(\d+)\s+(\d+)\s+(\d+)\s+(\d+)\s+([\d.]+)\s+([\d.]+)", p, re.M)[-1]
        total, tested, _, redund, untested, tcov, atcov = stat
        pats = re.search(r"Final Pattern Statistics.*?Total\s+(\d+)", p, re.S).group(1)
        out.append(dict(name=name, limit=limit, sim=sim, pats=pats, total=total, tested=tested,
                        redund=redund, untested=untested, tcov=tcov, atcov=atcov))
    return out


def bcd_model(A, B, Cin):
    """Gate-level model of rtl/bcd_adder.v (same gates, same order)."""
    a = [(A >> i) & 1 for i in range(4)]
    b = [(B >> i) & 1 for i in range(4)]
    t, c = [0] * 4, Cin
    for i in range(4):
        p = a[i] ^ b[i]
        t[i] = p ^ c
        c = (a[i] & b[i]) | (p & c)
    K = c | (t[3] & (t[2] | t[1]))
    s1, cc2, cp2 = t[1] ^ K, t[1] & K, t[2] ^ K
    s2 = cp2 ^ cc2
    s3 = t[3] ^ ((t[2] & K) | (cp2 & cc2))
    return t[0] | s1 << 1 | s2 << 2 | s3 << 3, K


def patterns(path):
    """Pairs (stimulus, expected) from the Modus Verilog data file."""
    lines = open(path).read().split("\n")
    pi = [l.split()[1] for l in lines if l.startswith("200 ")]
    po = [l.split()[1] for l in lines if l.startswith("202 ")]
    return list(zip(pi, po))


def main():
    exps = experiments(open(LOG).read())
    print("| Experiment | Limit | Patterns | Faults tested | Untested | Coverage (TCov / ATCov) |")
    print("|---|---|---|---|---|---|")
    for e in exps:
        print(f"| {e['name']} | {e['limit']} | {e['pats']} | {e['tested']} / {e['total']} | "
              f"{e['untested']} | {float(e['tcov']):.2f} % / {float(e['atcov']):.2f} % |")

    print()
    print("| # | A | B | Cin | Expected Cout, Sum | Model | Match |")
    print("|---|---|---|---|---|---|---|")
    bad = 0
    for k, (pi, po) in enumerate(patterns(VEC), 1):
        bits = [int(x) for x in pi]                          # A[0..3], B[0..3], Cin
        A = sum(bits[i] << i for i in range(4))
        B = sum(bits[4 + i] << i for i in range(4))
        Cin = bits[8]
        o = [int(x) for x in po]                             # Cout, Sum[0..3]
        exp_cout, exp_sum = o[0], sum(o[1 + i] << i for i in range(4))
        s, co = bcd_model(A, B, Cin)
        ok = (s, co) == (exp_sum, exp_cout)
        bad += not ok
        print(f"| {k} | {A} | {B} | {Cin} | {exp_cout}, {exp_sum} | {co}, {s} | {'yes' if ok else 'NO'} |")

    func_bad = sum(bcd_model(a, b, c) != ((a + b + c) % 10, int(a + b + c >= 10))
                   for a in range(10) for b in range(10) for c in range(2))
    print()
    print(f"gate-level model vs decimal sum, 200 valid BCD inputs: {func_bad} error(s)")
    print("ALL CHECKS PASSED" if bad == 0 and func_bad == 0 else "CHECK FAILED")
    return int(bad + func_bad > 0)


if __name__ == "__main__":
    sys.exit(main())
