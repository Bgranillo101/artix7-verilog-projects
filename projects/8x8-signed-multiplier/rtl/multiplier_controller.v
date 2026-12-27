`timescale 1ns / 1ps

module multiplier_controller (
    input clk, reset, start, q0, last,
    output load, step, add, done, busy,
    output reg done_flag, 
    output reg [1:0] state
);

localparam IDLE = 2'b00, ITER = 2'b01, DONE = 2'b10;

reg [1:0] next;

assign load = (state == IDLE) & start;
assign step = (state == ITER);
assign add = (state == ITER) & q0;
assign done = (state == DONE);
assign busy = (state != IDLE);

//NS logic
always @(*) begin 
    next = IDLE;
    case (state)
        IDLE : next = start ? ITER : IDLE;
        ITER : next = last ? DONE : ITER;
        DONE : next = IDLE;
        default: next = IDLE;
    endcase
end

always @(posedge clk) begin
    if (reset) begin
        state <= IDLE;
        done_flag <= 1'b0;
    end
    else begin
        state <= next;
        if(load) done_flag <= 1'b0;
        else if(done) done_flag <= 1'b1;
    end
end

endmodule
