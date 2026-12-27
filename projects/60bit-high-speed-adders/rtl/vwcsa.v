`timescale 1ns / 1ps

// Variable-Width Carry Select Adder (stage widths 4, 5, 6, ... clamped to N)
module vwcsa #(parameter N = 60) (
    input  wire [N-1:0] A, B,
    input  wire         Cin,
    output wire [N-1:0] Sum,
    output wire         Cout
);

    function integer num_stages(input integer n);
        integer tot, s;
        begin
            tot = 0;
            s   = 0;
            while (tot < n) begin
                tot = tot + 4 + s;
                s   = s + 1;
            end
            num_stages = s;
        end
    endfunction

    localparam integer S = num_stages(N);
    wire [S:0] c;
    assign c[0] = Cin;

    genvar i;
    generate
        for (i = 0; i < S; i = i + 1) begin : stage
            localparam integer OFF = 4 * i + (i * (i - 1)) / 2;
            localparam integer W   = (OFF + 4 + i > N) ? (N - OFF) : (4 + i);
            csa_stage #(.K(W)) u (
                .a(A[OFF+W-1 : OFF]),
                .b(B[OFF+W-1 : OFF]),
                .cin(c[i]),
                .s(Sum[OFF+W-1 : OFF]),
                .cout(c[i+1])
            );
        end
    endgenerate

    assign Cout = c[S];

endmodule
