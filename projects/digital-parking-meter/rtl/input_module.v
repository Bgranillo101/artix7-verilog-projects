`timescale 1ns / 1ps

// Debounced button/switch synchronizer with rising-edge pulse outputs
module input_module #(parameter DB = 20) (
    input        clk,
    input        rst,
    input        sw,
    input  [3:0] btn,
    output [3:0] btn_pulse,
    output       sw_pulse
);

    wire [4:0] db;
    reg  [4:0] prev;

    debouncer #(DB) d0 (.clk(clk), .rst(rst), .i_sig(btn[0]), .o_sig_debounced(db[0]));
    debouncer #(DB) d1 (.clk(clk), .rst(rst), .i_sig(btn[1]), .o_sig_debounced(db[1]));
    debouncer #(DB) d2 (.clk(clk), .rst(rst), .i_sig(btn[2]), .o_sig_debounced(db[2]));
    debouncer #(DB) d3 (.clk(clk), .rst(rst), .i_sig(btn[3]), .o_sig_debounced(db[3]));
    debouncer #(DB) d4 (.clk(clk), .rst(rst), .i_sig(sw),     .o_sig_debounced(db[4]));

    always @(posedge clk) begin
        if (rst)
            prev <= 5'b0;
        else
            prev <= db;
    end

    assign {sw_pulse, btn_pulse} = db & ~prev;

endmodule
