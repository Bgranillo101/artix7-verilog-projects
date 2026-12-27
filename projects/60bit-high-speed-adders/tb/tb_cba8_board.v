`timescale 1ns / 1ps

module tb_cba8_board;

    reg  [15:0] SW;
    wire [15:0] LED;

    cba8_board dut (.SW(SW), .LED(LED));

    integer a, b, errors = 0;
    reg [8:0] exp;

`ifdef DUMP_VCD
    initial begin
        $dumpfile("tb_cba8_board.vcd");
        $dumpvars(0, tb_cba8_board);
    end
`endif

    initial begin
        for (a = 0; a < 256; a = a + 16) begin
            for (b = 0; b < 256; b = b + 15) begin
                SW = {a[7:0], b[7:0]};
                #5;
                exp = {1'b0, a[7:0]} + {1'b0, b[7:0]};
                if (LED[8:0] !== exp || LED[15:9] !== 7'b0) begin
                    $display("FAIL a=%0d b=%0d: got LED=%h, exp=%h", a, b, LED, {7'b0, exp});
                    errors = errors + 1;
                end
            end
        end

        SW = 16'hFFFF;
        #5;
        if (LED !== 16'h01FE) begin
            $display("FAIL max: got LED=%h, exp=01FE", LED);
            errors = errors + 1;
        end

        if (errors == 0)
            $display("PASS: tb_cba8_board (all checks passed)");
        else
            $fatal(1, "tb_cba8_board failed");
        $finish;
    end

endmodule
