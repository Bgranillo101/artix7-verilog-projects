`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 11/16/2026 06:37:30 PM
// Design Name: 
// Module Name: tb_top60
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


module tb_top60;
    reg clk = 0;
    reg [59:0] A = 0, B =0;
    reg Cin = 0;
    wire [59:0] s_cba, s_csa, s_vw;
    wire c_cba, c_csa, c_vw;
    reg [60:0] exp_q1, exp_q2;
    integer i, errors = 0, checks = 0;
    
    always #5 clk = ~clk;
    
    cba_top60 u_cba (.clk(clk), .A(A), .B(B), .Cin(Cin), .Sum(s_cba), .Cout(c_cba));
    csa_top60 u_csa (.clk(clk), .A(A), .B(B), .Cin(Cin), .Sum(s_csa), .Cout(c_csa));
    vwcsa_top60 u_vw (.clk(clk), .A(A), .B(B), .Cin(Cin), .Sum(s_vw), .Cout(c_vw));
    
    always @(posedge clk) begin
        exp_q1 <= {1'b0, A} + {1'b0, B} + Cin;
        exp_q2 <= exp_q1;
    end
    
    always @(negedge clk) if (i >= 2) begin
        checks = checks + 1;
        if ({c_cba, s_cba} !== exp_q2 || {c_csa, s_csa} !== exp_q2 || {c_vw, s_vw} !== exp_q2) begin
            errors = errors + 1;
            $display("MISMATCH t=%0t exp=%h cba=%h csa=%h vwcsa=%h", $time, exp_q2, {c_cba, s_cba}, {c_csa,s_csa}, {c_vw,s_vw});
        end
    end
    
    initial begin
        for(i = 0; i < 40; i = i + 1) begin
            @(negedge clk);
            case(i)
                0: begin A =0; B =0; Cin = 0; end 
                1: begin A = {60{1'b1}}; B = 1; Cin = 0; end
                2: begin A = {60{1'b1}}; B = {60{1'b1}}; Cin = 1; end
                default: begin A = {$random, $random}; B = {$random, $random}; Cin = $random; end
            endcase
         end
         @(negedge clk); 
         @(negedge clk);
         if(errors == 0) $display("==== 60-bit registered wrappers: PASS (%0d checks) ====", checks);
         else $display("==== 60-bit registered wrappers: FAIL (%0d errors) ====", errors);
         $finish;
    end
    
endmodule
