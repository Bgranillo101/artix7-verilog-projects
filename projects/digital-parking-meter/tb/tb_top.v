`timescale 1ns / 1ps

module tb_top;

    reg        clk100Mhz = 0;
    reg        rst = 1;
    reg        sw = 0;
    reg  [3:0] btn = 4'b0;
    wire       OFLOW, DP;
    wire [7:0] anode;
    wire [7:1] cathode;

    integer errors = 0;

    parking_meter_top #(.ONE_SEC(2), .REFRESH(2), .DB(3), .USE_CLA(0)) dut (
        .clk100Mhz(clk100Mhz),
        .rst(rst),
        .sw(sw),
        .btn(btn),
        .OFLOW(OFLOW),
        .DP(DP),
        .anode(anode),
        .cathode(cathode)
    );

    always #5 clk100Mhz = ~clk100Mhz;

    task press(input integer i);
        begin
            btn[i] = 1'b1; #50;
            btn[i] = 1'b0; #50;
        end
    endtask

    task check_eq(input integer got, input integer exp, input [8*24-1:0] label);
        begin
            if (got !== exp) begin
                $display("FAIL [%0s] t=%0t: got=%0d expected=%0d", label, $time, got, exp);
                errors = errors + 1;
            end
        end
    endtask

    initial begin
        #20 rst = 0;
        #40;
        check_eq(dut.count, 0, "start_zero");

        press(3);
        check_eq(dut.count, 300, "after_btn3");

        press(2);
        check_eq(dut.count, 476, "after_btn2");

        press(3); press(3);
        check_eq(dut.count, 999, "overflow_cap");
        check_eq(OFLOW, 1, "overflow_flag");

        sw = 1; #120;
        check_eq(dut.count, 14, "sw_preset15");
        check_eq(OFLOW, 0, "overflow_cleared");

        #360;
        check_eq(dut.count, 0, "expired_zero");

        if (errors == 0)
            $display("PASS: tb_top (7/7 top-level checks passed)");
        else begin
            $display("FAIL: tb_top (%0d errors)", errors);
            $fatal(1);
        end
        $finish;
    end

endmodule
