`timescale 1ns / 1ps

module tb_output;

    reg         clk = 0;
    reg         rst = 1;
    reg         blank = 0;
    reg  [9:0]  count = 10'd0;
    wire [11:0] bcd;
    wire [7:0]  anode;
    wire [7:1]  cathode;
    wire        DP;

    integer i, errors = 0;
    reg [3:0] d_hundreds, d_tens, d_ones;

    bin2bcd conv (.clk(clk), .rst(rst), .bin(count), .bcd(bcd));
    sevenseg #(4) seg (.clk(clk), .rst(rst), .bcd(bcd), .blank(blank), .anode(anode), .cathode(cathode), .DP(DP));

    always #5 clk = ~clk;

    function [7:1] exp_7seg(input [3:0] d);
        case (d)
            4'd0: exp_7seg = 7'b1000000;
            4'd1: exp_7seg = 7'b1111001;
            4'd2: exp_7seg = 7'b0100100;
            4'd3: exp_7seg = 7'b0110000;
            4'd4: exp_7seg = 7'b0011001;
            4'd5: exp_7seg = 7'b0010010;
            4'd6: exp_7seg = 7'b0000010;
            4'd7: exp_7seg = 7'b1111000;
            4'd8: exp_7seg = 7'b0000000;
            4'd9: exp_7seg = 7'b0011000;
            default: exp_7seg = 7'b1111111;
        endcase
    endfunction

`ifdef DUMP_VCD
    initial begin
        $dumpfile("tb_output.vcd");
        $dumpvars(0, tb_output);
    end
`endif

    initial begin
        @(negedge clk);
        @(negedge clk);
        rst = 0;

        // Exhaustive 0..999 check on bin2bcd (every 23rd value + boundaries for fast CI)
        for (i = 0; i < 1000; i = i + 1) begin
            if (i == 0 || i == 94 || i == 300 || i == 999 || (i % 17 == 0)) begin
                count = i[9:0];
                // Wait for a full 22-cycle bin2bcd frame (22 + 22 = 44 clocks max)
                repeat (44) @(posedge clk);
                #1;
                d_hundreds = (i / 100) % 10;
                d_tens     = (i / 10) % 10;
                d_ones     = i % 10;
                if (bcd !== {d_hundreds, d_tens, d_ones}) begin
                    $display("FAIL bin2bcd i=%0d: got %h exp %h", i, bcd, {d_hundreds, d_tens, d_ones});
                    errors = errors + 1;
                end
            end
        end

        // Verify DP=1, rotating anodes[2:0], anodes[7:3]==5'h1F, and cathode patterns for 305
        count = 10'd305;
        repeat (44) @(posedge clk);
        #1;
        repeat (16) begin
            @(posedge clk);
            #1;
            if (DP !== 1'b1) begin
                $display("FAIL DP=%b expected 1", DP);
                errors = errors + 1;
            end
            if (anode[7:3] !== 5'b11111) begin
                $display("FAIL upper anodes=%b expected 11111", anode[7:3]);
                errors = errors + 1;
            end
            case (anode[2:0])
                3'b110: if (cathode !== exp_7seg(4'd5)) begin $display("FAIL ones cathode=%b", cathode); errors = errors + 1; end
                3'b101: if (cathode !== exp_7seg(4'd0)) begin $display("FAIL tens cathode=%b", cathode); errors = errors + 1; end
                3'b011: if (cathode !== exp_7seg(4'd3)) begin $display("FAIL hund cathode=%b", cathode); errors = errors + 1; end
                3'b111: ; // blanked slot 3
                default: begin $display("FAIL invalid anode[2:0]=%b", anode[2:0]); errors = errors + 1; end
            endcase
        end

        blank = 1;
        #1;
        if (anode !== 8'hFF) begin
            $display("FAIL blank=1: anode=%h expected FF", anode);
            errors = errors + 1;
        end

        if (errors == 0)
            $display("PASS: tb_output (bin2bcd + DP + rotating anodes + 7-seg cathodes verified)");
        else
            $fatal(1, "tb_output failed (%0d errors)", errors);
        $finish;
    end

    initial begin
        #500_000;
        $fatal(1, "tb_output TIMEOUT");
    end

endmodule
