`timescale 1ns / 1ps

// Shared 2:1 mux and parameterized ripple-carry adder using common/rtl/full_adder.v
module mux2 #(parameter W = 1) (
    input  wire [W-1:0] d0,
    input  wire [W-1:0] d1,
    input  wire         sel,
    output wire [W-1:0] y
);

    assign y = sel ? d1 : d0;

endmodule

module rca #(parameter K = 4) (
    input  wire [K-1:0] a,
    input  wire [K-1:0] b,
    input  wire         cin,
    output wire [K-1:0] s,
    output wire         cout
);

    wire [K:0] c;
    assign c[0] = cin;

    genvar i;
    generate
        for (i = 0; i < K; i = i + 1) begin : fa_i
            full_adder fa (
                .A(a[i]),
                .B(b[i]),
                .Cin(c[i]),
                .Sum(s[i]),
                .Cout(c[i+1])
            );
        end
    endgenerate

    assign cout = c[K];

endmodule
