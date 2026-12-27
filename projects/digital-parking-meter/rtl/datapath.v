`timescale 1ns / 1ps

// Parking meter datapath: 10-bit saturating counter (0..999) with RCA or CLA adder
module datapath #(parameter USE_CLA = 0) (
    input            clk100Mhz,
    input            rst,
    input            add_en,
    input            load15,
    input            dec_en,
    input      [3:0] btn_pulse,
    output reg [9:0] count,
    output           zero,
    output reg       oflow
);

    wire [9:0] coin = btn_pulse[3] ? 10'd300 :
                      btn_pulse[2] ? 10'd180 :
                      btn_pulse[1] ? 10'd120 : 10'd30;

    wire [15:0] sum;

    generate
        if (USE_CLA) begin : gen_cla
            cla16 u_cla (.a({6'b0, count}), .b({6'b0, coin}), .cin(1'b0), .sum(sum), .cout());
        end else begin : gen_rca
            assign sum = {6'b0, count} + {6'b0, coin};
        end
    endgenerate

    assign zero = (count == 10'd0);

    always @(posedge clk100Mhz) begin
        if (rst) begin
            count <= 10'd0;
            oflow <= 1'b0;
        end else if (add_en) begin
            if (sum > 16'd999) begin
                count <= 10'd999;
                oflow <= 1'b1;
            end else begin
                count <= sum[9:0];
                oflow <= 1'b0;
            end
        end else if (load15) begin
            count <= 10'd15;
            oflow <= 1'b0;
        end else if (dec_en && !zero) begin
            count <= count - 10'd1;
            oflow <= 1'b0;
        end
    end

endmodule
