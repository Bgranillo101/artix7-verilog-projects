`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 11/13/2026 04:46:57 PM
// Design Name: 
// Module Name: tb_cba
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


module cba_check #(parameter N = 8) (output reg done, output reg [31:0] errors);
    reg [N-1:0] A, B;
    reg Cin;
    wire [N-1:0] Sum;
    wire Cout;
    reg [N:0] expected;
    integer i, tests;
    
    cba #(.N(N)) dut (.A(A), .B(B), .Cin(Cin), .Sum(Sum), .Cout(Cout));
    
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
    
    reg [N-1:0] ones, one;
    initial begin
        done = 0; 
        errors = 0; 
        tests = 0;
        ones = {N{1'b1}};
        one = {{(N-1){1'b0}}, 1'b1};
        
        check(0, 0, 0);
        check(0, 0, 1);
        
        check(ones, ones, 0);
        check(one, one, 0);
        
        check(ones, one, 0);
        check(ones, 0, 1);
        check({N/4{4'b1000}}, {N/4{4'b1000}}, 0);
        check({N/4{4'b0101}}, {N/4{4'b1010}}, 1);
        
        check(ones, ones, 1);
        check(ones, 0, 0);
        
        for (i = 0; i < 500; i = i + 1) check(rand_n(0), rand_n(0), i[0]);
        if (errors == 0) $display("CBA N=%0d: PASS (%0d tests)", N, tests);
        else $display("CBA N=%0d: FAIL (%0d errors in %0d tests)", N, errors, tests);
        done = 1;
    end
endmodule


module tb_cba;
    wire d4, d7, d8, d13, d16, d32, d60, d64, d128;
    wire [31:0] e4, e7, e8, e13, e16, e32, e60, e64, e128;

    cba_check #(.N(4))   t4   (.done(d4),   .errors(e4));
    cba_check #(.N(7))   t7   (.done(d7),   .errors(e7));
    cba_check #(.N(8))   t8   (.done(d8),   .errors(e8));
    cba_check #(.N(13))  t13  (.done(d13),  .errors(e13));
    cba_check #(.N(16))  t16  (.done(d16),  .errors(e16));
    cba_check #(.N(32))  t32  (.done(d32),  .errors(e32));
    cba_check #(.N(60))  t60  (.done(d60),  .errors(e60));
    cba_check #(.N(64))  t64  (.done(d64),  .errors(e64));
    cba_check #(.N(128)) t128 (.done(d128), .errors(e128));

`ifdef DUMP_VCD
    initial begin
        $dumpfile("tb_cba.vcd");
        $dumpvars(0, tb_cba);
    end
`endif

    initial begin
        wait (d4 & d7 & d8 & d13 & d16 & d32 & d60 & d64 & d128);
        if (e4 + e7 + e8 + e13 + e16 + e32 + e60 + e64 + e128 == 0) begin
            $display("==== CBA FINAL: PASS ====");
        end else begin
            $display("==== CBA FINAL: FAIL ====");
            $fatal(1, "tb_cba failed");
        end
        $finish;
    end

    initial begin
        #10_000_000;
        $fatal(1, "tb_cba TIMEOUT");
    end
endmodule
