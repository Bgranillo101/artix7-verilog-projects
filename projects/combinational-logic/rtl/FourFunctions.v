`timescale 1ns / 1ps

// Reconstructed from CSE 320 Lab 1 report simulation waveform
module FourFunctions(
    input  A,
    input  B,
    input  C,
    output O1,
    output O2,
    output O3,
    output O4
);

    assign O1 = (A & C) | (~A & B);
    assign O2 = (A & ~B) | (A & C);
    assign O3 = ~(A & B) | C;
    assign O4 = ~B & ~C;

endmodule
