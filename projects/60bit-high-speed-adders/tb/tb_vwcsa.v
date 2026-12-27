`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 11/13/2026 04:46:57 PM
// Design Name: 
// Module Name: tb_vwcsa
// Project Name: 
// Target Devices: 
// Tool Versions: 
// Description: 
// 
// Dependencies: 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////


module vwcsa_check #(parameter N = 8) (output reg done, output reg [31:0] errors);
    reg [N-1:0] A, B;
    reg Cin;
    wire [N-1:0] Sum;
    wire Cout;
    reg [N:0] expected;
    integer i, tests;
    
    vwcsa #(.N(N)) dut (.A(A), .B(B), .Cin(Cin), .Sum(Sum), .Cout(Cout));
    
    task check(input [N-1:0] a, input [N-1:0] b, input c);
        begin 
            A = a;
            B = b;
            Cin = c;
            #10;
            expected = {1'b0, a} + {1'b0, b} + {{N{1'b0}}, c}; 
            tests = tests + 1;
            if ({Cout, Sum} !== expected) begin
                errors = errors + 1;
                $display("MISMATCH N=%0d A=%h B=%h Cin=%b got=%h expected=%h", 
                            N, a, b, c, {Cout, Sum}, expected);
            end
        end
    endtask
    
    function [N-1:0] rand_n(input dummy);
        integer k;
        begin
            rand_n = 0;
            for (k = 0; k < N; k = k +32) rand_n = (rand_n << 32) | $random;
        end
    endfunction
    
    reg [N-1:0] ones, one, top_bits;
    integer off, w;
    initial begin
        done = 0; 
        errors = 0; 
        tests = 0;
        ones = {N{1'b1}};
        one = {{(N-1){1'b0}}, 1'b1};
        top_bits = 0; off =0; w=4;
        while (off < N) begin
            top_bits[off + w - 1] = 1'b1;
            off = off + w;
            w = w + 1;
        end
        
        check(0, 0, 0);
        check(0, 0, 1);
        
        check(ones, ones, 0);
        check(one, one, 0);
        
        check(ones, one, 0);
        check(ones, 0, 1);
        check(top_bits, top_bits, 0);
        check(top_bits, ones ^ top_bits, 1);
        
        check(ones, ones, 1);
        check(ones, 0, 0);
        
        for (i = 0; i < 500; i = i + 1) check(rand_n(0), rand_n(0), i[0]);
        if (errors == 0) $display("VWCSA N=%0d: PASS (%0d tests)", N, tests);
        else $display("VWCSA N=%0d: FAIL (%0d errors in %0d tests)", N, errors, tests);
        done = 1;
    end
endmodule


module tb_vwcsa;
    wire d4, d9, d15, d16, d30, d60, d64, d130;
    wire [31:0] e4, e9, e15, e16, e30, e60, e64, e130;

    vwcsa_check #(.N(4))   t4   (.done(d4),   .errors(e4));
    vwcsa_check #(.N(9))   t9   (.done(d9),   .errors(e9));
    vwcsa_check #(.N(15))  t15  (.done(d15),  .errors(e15));
    vwcsa_check #(.N(16))  t16  (.done(d16),  .errors(e16));
    vwcsa_check #(.N(30))  t30  (.done(d30),  .errors(e30));
    vwcsa_check #(.N(60))  t60  (.done(d60),  .errors(e60));
    vwcsa_check #(.N(64))  t64  (.done(d64),  .errors(e64));
    vwcsa_check #(.N(130)) t130 (.done(d130), .errors(e130));

`ifdef DUMP_VCD
    initial begin
        $dumpfile("tb_vwcsa.vcd");
        $dumpvars(0, tb_vwcsa);
    end
`endif

    initial begin
        wait (d4 & d9 & d15 & d16 & d30 & d60 & d64 & d130);
        if (e4 + e9 + e15 + e16 + e30 + e60 + e64 + e130 == 0) begin
            $display("==== VWCSA FINAL: PASS ====");
        end else begin
            $display("==== VWCSA FINAL: FAIL ====");
            $fatal(1, "tb_vwcsa failed");
        end
        $finish;
    end

    initial begin
        #10_000_000;
        $fatal(1, "tb_vwcsa TIMEOUT");
    end
endmodule
