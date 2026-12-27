`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 11/13/2026 04:32:29 PM
// Design Name: 
// Module Name: vwcsa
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


module vwcsa #(parameter N =60) (
    input wire [N-1:0] A, B,
    input wire Cin,
    output wire [N-1:0] Sum,
    output wire Cout
    );
    
    function integer num_stages(input integer n);
        integer tot, s;
        begin
            tot = 0; s = 0;
            while (tot < n) begin
                tot = tot + 4 + s;
                s = s + 1;
            end
            num_stages = s;
        end
    endfunction
    
    localparam S = num_stages(N);
    wire [S:0] c;
    assign c[0] = Cin;
    genvar i;
    generate
        for (i = 0; i < S; i = i + 1) begin : stage
            localparam integer W = 4 + i;
            localparam integer OFF = 4*i + (i*(i - 1))/2;
            csa_stage #(.K(W)) u (
                .a(A[OFF+W-1 : OFF]), .b(B[OFF+W-1 : OFF]),
                .cin(c[i]), .s(Sum[OFF+W-1 : OFF]), .cout(c[i+1]));
        end
    endgenerate
    assign Cout = c[S];
endmodule
