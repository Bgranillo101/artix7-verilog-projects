`timescale 1ns / 1ps

// 4-bit Carry Bypass Adder stage and parameterized N-bit CBA (default N=60)
module cba_stage #(parameter K = 4) (
    input  wire [K-1:0] a, b,
    input  wire         cin,
    output wire [K-1:0] s,
    output wire         cout
);

    wire         ripple_cout;
    wire [K-1:0] p = a ^ b;
    wire         P = &p;

    rca #(.K(K)) adder (.a(a), .b(b), .cin(cin), .s(s), .cout(ripple_cout));
    mux2 #(.W(1)) bypass (.d0(ripple_cout), .d1(cin), .sel(P), .y(cout));

endmodule

module cba #(parameter N = 60) (
    input  wire [N-1:0] A, B,
    input  wire         Cin,
    output wire [N-1:0] Sum,
    output wire         Cout
);

    localparam integer S   = N / 4;
    localparam integer REM = N - 4 * S;

    wire [S:0] c;
    assign c[0] = Cin;

    genvar i;
    generate
        for (i = 0; i < S; i = i + 1) begin : stage
            cba_stage #(.K(4)) u (
                .a(A[4*i+3 : 4*i]),
                .b(B[4*i+3 : 4*i]),
                .cin(c[i]),
                .s(Sum[4*i+3 : 4*i]),
                .cout(c[i+1])
            );
        end
        if (REM > 0) begin : tail
            cba_stage #(.K(REM)) u_tail (
                .a(A[N-1 : 4*S]),
                .b(B[N-1 : 4*S]),
                .cin(c[S]),
                .s(Sum[N-1 : 4*S]),
                .cout(Cout)
            );
        end else begin : no_tail
            assign Cout = c[S];
        end
    endgenerate

endmodule
