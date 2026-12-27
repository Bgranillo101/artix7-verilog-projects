`timescale 1ns / 1ps

module tb_output;

    reg        clk100Mhz = 0;
    reg        rst = 1;
    reg        blank = 0;
    reg  [9:0] count = 10'd0;
    wire [11:0] bcd;
    wire [7:0]  anode;
    wire [7:1]  cathode;
    wire        DP;

    integer errors = 0;

    bin2bcd conv (
        .clk(clk100Mhz),
        .rst(rst),
        .bin(count),
        .bcd(bcd)
    );

    sevenseg #(4) seg (
        .clk(clk100Mhz),
        .rst(rst),
        .bcd(bcd),
        .blank(blank),
        .anode(anode),
        .cathode(cathode),
        .DP(DP)
    );

    always #5 clk100Mhz = ~clk100Mhz;

    initial begin
        #20 rst = 0;
        count = 10'd300;
        #220;
        if (bcd !== 12'h300) begin
            $display("FAIL: count=300 expected bcd=300, got %h", bcd);
            errors = errors + 1;
        end

        count = 10'd94;
        #220;
        if (bcd !== 12'h094) begin
            $display("FAIL: count=94 expected bcd=094, got %h", bcd);
            errors = errors + 1;
        end

        count = 10'd999;
        #220;
        if (bcd !== 12'h999) begin
            $display("FAIL: count=999 expected bcd=999, got %h", bcd);
            errors = errors + 1;
        end

        blank = 1;
        #20;
        if (anode !== 8'hFF) begin
            $display("FAIL: blank=1 expected anode=FF, got %h", anode);
            errors = errors + 1;
        end

        blank = 0;
        #100;
        if (anode === 8'hFF) begin
            $display("FAIL: blank=0 expected an active anode, got FF");
            errors = errors + 1;
        end

        if (errors == 0)
            $display("PASS: tb_output (BCD conversion + 7-seg blanking verified)");
        else begin
            $display("FAIL: tb_output (%0d errors)", errors);
            $fatal(1);
        end
        $finish;
    end

endmodule
