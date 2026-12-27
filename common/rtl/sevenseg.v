`timescale 1ns / 1ps

// Active-low 1-digit BCD to 7-segment decoder
module bcd_seven_1digit(
    input      [3:0] bcd,
    output reg [7:1] seven
);

    always @(*) begin
        case (bcd)
            4'd0:    seven = 7'b1000000;
            4'd1:    seven = 7'b1111001;
            4'd2:    seven = 7'b0100100;
            4'd3:    seven = 7'b0110000;
            4'd4:    seven = 7'b0011001;
            4'd5:    seven = 7'b0010010;
            4'd6:    seven = 7'b0000010;
            4'd7:    seven = 7'b1111000;
            4'd8:    seven = 7'b0000000;
            4'd9:    seven = 7'b0011000;
            default: seven = 7'b1111111;
        endcase
    end

endmodule

// Multiplexed 3-digit active-low 7-segment display driver (anodes[7:3] off)
module sevenseg #(parameter REFRESH = 100_000) (
    input             clk,
    input             rst,
    input      [11:0] bcd,
    input             blank,
    output reg [7:0]  anode,
    output     [7:1]  cathode,
    output            DP
);

    localparam integer CNT_W = (REFRESH > 1) ? $clog2(REFRESH) : 1;

    reg [CNT_W-1:0] cnt;
    reg [1:0]       sel;
    reg [3:0]       digit;

    assign DP = 1'b1;

    always @(posedge clk) begin
        if (rst) begin
            cnt <= {CNT_W{1'b0}};
            sel <= 2'd0;
        end else if (cnt == REFRESH - 1) begin
            cnt <= {CNT_W{1'b0}};
            sel <= (sel == 2'd3) ? 2'd0 : sel + 2'd1;
        end else begin
            cnt <= cnt + {{(CNT_W-1){1'b0}}, 1'b1};
        end
    end

    always @(*) begin
        anode = 8'b1111_1111;
        digit = bcd[3:0];
        case (sel)
            2'd0: anode[0] = 1'b0;
            2'd1: begin anode[1] = 1'b0; digit = bcd[7:4]; end
            2'd2: begin anode[2] = 1'b0; digit = bcd[11:8]; end
            2'd3: begin anode[3] = 1'b1; digit = 4'd0; end
            default: anode = 8'b1111_1111;
        endcase
        if (blank)
            anode = 8'b1111_1111;
    end

    bcd_seven_1digit dec (.bcd(digit), .seven(cathode));

endmodule
