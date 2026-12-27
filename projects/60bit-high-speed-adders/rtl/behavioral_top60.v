`timescale 1ns / 1ps

// Registered 60-bit behavioral baseline (maps to Artix-7 CARRY4 chain)
// Pipeline registers intentionally omit reset for OOC timing benchmarking.
module behavioral_top60(
    input  wire        clk,
    input  wire [59:0] A, B,
    input  wire        Cin,
    output reg  [59:0] Sum,
    output reg         Cout
);

    reg  [59:0] a_r, b_r;
    reg         cin_r;
    wire [60:0] sum_w = {1'b0, a_r} + {1'b0, b_r} + {60'd0, cin_r};

    always @(posedge clk) begin
        a_r   <= A;
        b_r   <= B;
        cin_r <= Cin;
        Sum   <= sum_w[59:0];
        Cout  <= sum_w[60];
    end

endmodule
