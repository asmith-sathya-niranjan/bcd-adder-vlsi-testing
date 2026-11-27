# Cadence Modus
#   Cadence(R) Modus(TM) DFT Software Solution, Version 20.12-s002_1, built Feb 26 2021 (linux26_64)
#   Date: Tuesday, November 03, 2026
set fh [open bcd_adder.v w]
puts $fh {
module bcd_adder (
    input  [3:0] A, B,
    input        Cin,
    output [3:0] Sum,
    output       Cout
);

    wire [3:0] t, p, g, h;
    wire c1, c2, c3, c4;
    wire m12, K;
    wire corr_c2, corr_p2;
    wire corr_a2, corr_b2, corr_d2, corr_c3;

    // First stage: four-bit binary addition.

    xor xp0(p[0], A[0], B[0]);
    xor xs0(t[0], p[0], Cin);
    and ag0(g[0], A[0], B[0]);
    and ah0(h[0], p[0], Cin);
    or  oc0(c1, g[0], h[0]);

    xor xp1(p[1], A[1], B[1]);
    xor xs1(t[1], p[1], c1);
    and ag1(g[1], A[1], B[1]);
    and ah1(h[1], p[1], c1);
    or  oc1(c2, g[1], h[1]);

    xor xp2(p[2], A[2], B[2]);
    xor xs2(t[2], p[2], c2);
    and ag2(g[2], A[2], B[2]);
    and ah2(h[2], p[2], c2);
    or  oc2(c3, g[2], h[2]);

    xor xp3(p[3], A[3], B[3]);
    xor xs3(t[3], p[3], c3);
    and ag3(g[3], A[3], B[3]);
    and ah3(h[3], p[3], c3);
    or  oc3(c4, g[3], h[3]);

    // Detect when BCD correction is required.

    or  k0(m12, t[2], t[1]);
    and k1(corr_a2, t[3], m12);
    or  k2(K, c4, corr_a2);

    // Second stage: add 0110 when K is 1.
    // Otherwise, pass the binary sum unchanged.

    buf q0(Sum[0], t[0]);

    xor q1(Sum[1], t[1], K);
    and q2(corr_c2, t[1], K);

    xor q3(corr_p2, t[2], K);
    xor q4(Sum[2], corr_p2, corr_c2);

    and q5(corr_b2, t[2], K);
    and q6(corr_d2, corr_p2, corr_c2);
    or  q7(corr_c3, corr_b2, corr_d2);

    xor q8(Sum[3], t[3], corr_c3);

    buf q9(Cout, K);

endmodule
}
close $fh
file exists bcd_adder.v
build_model -designsource bcd_adder.v
build_testmode -testmode FULLSCAN
verify_test_structures -testmode FULLSCAN
build_faultmodel
create_logic_tests -testmode FULLSCAN -experiment FULL -append no
report_fault_statistics -testmode FULLSCAN -experiment FULL
create_logic_tests -testmode FULLSCAN -experiment HS -append no -maxpatterns 1
report_fault_statistics -testmode FULLSCAN -experiment HS
create_logic_tests -testmode FULLSCAN -experiment GP -append no -maxpatterns 3
report_fault_statistics -testmode FULLSCAN -experiment GP
create_logic_tests -testmode FULLSCAN -experiment MP -append no -maxpatterns 5
report_fault_statistics -testmode FULLSCAN -experiment MP
create_logic_tests -testmode FULLSCAN -experiment reduced_faults -append no -maxpatterns 2
report_fault_statistics -testmode FULLSCAN -experiment reduced_faults
create_logic_tests -testmode FULLSCAN -experiment C70 -append no -maxcoverage 70.0
report_fault_statistics -testmode FULLSCAN -experiment C70
report_faults -testmode FULLSCAN -experiment FULL -experimentonly yes -faulttype static -faultstatus untested,aborted,redundant -logfile faults_hard_FULL.log
report_fault_statistics -testmode FULLSCAN -experiment C70
file mkdir exports/verilog exports/stil
write_vectors -testmode FULLSCAN -inexperiment FULL -language verilog -exportdir [file normalize exports/verilog]
write_vectors -testmode FULLSCAN -inexperiment FULL -language stil -exportdir [file normalize exports/stil]
