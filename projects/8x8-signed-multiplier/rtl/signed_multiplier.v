`timescale 1ns / 1ps

module signed_multiplier (
    input         clk,
    input         reset,
    input         start,
    input  [7:0]  A,
    input  [7:0]  B,
    output [15:0] P,
    output        busy,
    output        done_flag
);
    wire load, step, add, done, q0, last;
    wire [1:0] state;

    multiplier_controller u_ctrl (
        .clk(clk), .reset(reset), .start(start), .q0(q0), .last(last),
        .load(load), .step(step), .add(add), .done(done),
        .busy(busy), .done_flag(done_flag), .state(state)
    );

    multiplier_datapath u_dp (
        .clk(clk), .reset(reset), .load(load), .step(step), .add(add), .done(done),
        .A(A), .B(B), .q0(q0), .last(last), .P(P)
    );
endmodule
