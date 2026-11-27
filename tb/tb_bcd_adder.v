// Self-checking testbench for the gate-level BCD adder.
//
//   1. Exhaustive functional test: every valid BCD input (A, B in 0..9, Cin in 0..1,
//      200 cases) is compared with the decimal result.
//   2. ATPG pattern replay: the 4 patterns Modus generated for experiment FULL
//      (vectors/verilog/VER.FULLSCAN.FULL.data.logic.ex1.ts1.verilog) are applied and
//      the outputs compared with the values Modus expects.
//
//   iverilog -o tb.vvp rtl/bcd_adder.v tb/tb_bcd_adder.v && vvp tb.vvp
`timescale 1ns/1ps

module tb_bcd_adder;
    reg  [3:0] A, B;
    reg        Cin;
    wire [3:0] Sum;
    wire       Cout;

    bcd_adder dut (.A(A), .B(B), .Cin(Cin), .Sum(Sum), .Cout(Cout));

    integer a, b, c, total, errors;

    // ATPG patterns from Modus. PI order: A[0..3], B[0..3], Cin. PO order: Cout, Sum[0..3].
    reg [1:9] pat_pi [0:3];
    reg [1:5] pat_po [0:3];
    integer   k;
    reg [1:5] got;
    reg [3:0] exp_sum;
    reg       exp_cout;

    initial begin
        errors = 0;
        total  = 0;

        // 1. exhaustive functional test
        for (a = 0; a < 10; a = a + 1)
            for (b = 0; b < 10; b = b + 1)
                for (c = 0; c < 2; c = c + 1) begin
                    A = a; B = b; Cin = c;
                    #10;
                    total    = total + 1;
                    exp_sum  = (a + b + c) % 10;
                    exp_cout = (a + b + c) >= 10;
                    if ({Cout, Sum} !== {exp_cout, exp_sum}) begin
                        errors = errors + 1;
                        $display("FAIL  %0d + %0d + %0d : got Cout=%b Sum=%0d", a, b, c, Cout, Sum);
                    end
                end
        $display("functional: %0d cases, %0d error(s)", total, errors);

        // 2. replay of the Modus FULL patterns
        pat_pi[0] = 9'b000010100;  pat_po[0] = 5'b01010;   // 0 + 5 + 0  = 5
        pat_pi[1] = 9'b111101110;  pat_po[1] = 5'b11100;   // 15 + 14 + 0 (non-BCD input)
        pat_pi[2] = 9'b000100000;  pat_po[2] = 5'b00001;   // 8 + 0 + 0  = 8
        pat_pi[3] = 9'b100010001;  pat_po[3] = 5'b01100;   // 1 + 1 + 1  = 3
        for (k = 0; k < 4; k = k + 1) begin
            {A[0], A[1], A[2], A[3], B[0], B[1], B[2], B[3], Cin} = pat_pi[k];
            #10;
            got = {Cout, Sum[0], Sum[1], Sum[2], Sum[3]};
            if (got !== pat_po[k]) begin
                errors = errors + 1;
                $display("FAIL  ATPG pattern %0d: expected %b got %b", k + 1, pat_po[k], got);
            end else
                $display("PASS  ATPG pattern %0d: PI=%b PO=%b", k + 1, pat_pi[k], got);
        end

        if (errors == 0) $display("TEST PASSED - 0 error(s)");
        else             $display("TEST FAILED - %0d error(s)", errors);
        $finish;
    end
endmodule
