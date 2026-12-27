`timescale 1ns / 1ps

// 10-bit binary to 3-digit BCD converter (double-dabble)
module bin2bcd(
    input             clk,
    input             rst,
    input      [9:0]  bin,
    output reg [11:0] bcd
);

    reg [21:0] sh;
    reg [4:0]  step;

    always @(posedge clk) begin
        if (rst) begin
            sh   <= 22'd0;
            step <= 5'd0;
            bcd  <= 12'd0;
        end else begin
            if (step == 5'd0)
                sh <= {12'd0, bin};
            else if (step == 5'd21)
                bcd <= sh[21:10];
            else if (step[0]) begin
                if (sh[21:18] >= 5) sh[21:18] <= sh[21:18] + 4'd3;
                if (sh[17:14] >= 5) sh[17:14] <= sh[17:14] + 4'd3;
                if (sh[13:10] >= 5) sh[13:10] <= sh[13:10] + 4'd3;
            end else begin
                sh <= sh << 1;
            end

            step <= (step == 5'd21) ? 5'd0 : step + 5'd1;
        end
    end

endmodule
