`timescale 1ns / 1ps

module multiplier_datapath (
    input             clk,
    input             reset,
    input             load,
    input             step,
    input             add,
    input             done,
    input      [7:0]  A,
    input      [7:0]  B,
    output            q0,
    output            last,
    output reg [15:0] P
);
    reg [15:0] M;
    reg [7:0]  Q;
    reg [15:0] ACC;
    reg [2:0]  count;
    reg        neg;

    wire [8:0] a9    = {A[7], A};
    wire [8:0] b9    = {B[7], B};
    wire [8:0] a_mag = A[7] ? (~a9 + 9'd1) : a9;
    wire [8:0] b_mag = B[7] ? (~b9 + 9'd1) : b9;

    wire [15:0] acc_sum  = ACC + M;
    wire [15:0] acc_next = add ? acc_sum : ACC;
    wire [15:0] p_next   = neg ? (~ACC + 16'd1) : ACC;

    assign q0   = Q[0];
    assign last = (count == 3'd7);

    always @(posedge clk) begin
        if (reset) begin
            M <= 16'd0;  Q <= 8'd0;  ACC <= 16'd0;
            count <= 3'd0;  neg <= 1'b0;  P <= 16'd0;
        end
        else begin
            if (load) begin
                M     <= {8'd0, a_mag[7:0]};
                Q     <= b_mag[7:0];
                ACC   <= 16'd0;
                count <= 3'd0;
                neg   <= A[7] ^ B[7];
            end
            else if (step) begin
                ACC <= acc_next;
                M   <= M << 1;
                Q   <= Q >> 1;
                if (!last) count <= count + 3'd1;
            end
            if (done)
                P <= p_next;
        end
    end
endmodule
