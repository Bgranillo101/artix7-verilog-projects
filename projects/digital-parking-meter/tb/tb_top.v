`timescale 1ns / 1ps

module tb_top;

    reg        clk100Mhz = 0;
    reg        rst = 1;
    reg        sw = 0;
    reg  [3:0] btn = 4'b0;
    wire       OFLOW_rca, DP_rca, OFLOW_cla, DP_cla;
    wire [7:0] anode_rca, anode_cla;
    wire [7:1] cathode_rca, cathode_cla;

    integer errors = 0;

    parking_meter_top #(.ONE_SEC(2), .REFRESH(2), .DB(3), .USE_CLA(0)) dut_rca (
        .clk100Mhz(clk100Mhz), .rst(rst), .sw(sw), .btn(btn),
        .OFLOW(OFLOW_rca), .DP(DP_rca), .anode(anode_rca), .cathode(cathode_rca)
    );

    parking_meter_top #(.ONE_SEC(2), .REFRESH(2), .DB(3), .USE_CLA(1)) dut_cla (
        .clk100Mhz(clk100Mhz), .rst(rst), .sw(sw), .btn(btn),
        .OFLOW(OFLOW_cla), .DP(DP_cla), .anode(anode_cla), .cathode(cathode_cla)
    );

    always #5 clk100Mhz = ~clk100Mhz;

    task press(input integer i);
        begin
            btn[i] = 1'b1; #50;
            btn[i] = 1'b0; #50;
        end
    endtask

    task check_parity(input [8*24-1:0] label);
        begin
            if (OFLOW_rca !== OFLOW_cla || DP_rca !== DP_cla ||
                anode_rca !== anode_cla || cathode_rca !== cathode_cla) begin
                $display("FAIL parity [%0s] t=%0t: RCA={%b,%b,%h,%h} CLA={%b,%b,%h,%h}",
                         label, $time, OFLOW_rca, DP_rca, anode_rca, cathode_rca,
                         OFLOW_cla, DP_cla, anode_cla, cathode_cla);
                errors = errors + 1;
            end
        end
    endtask

`ifdef DUMP_VCD
    initial begin
        $dumpfile("tb_top.vcd");
        $dumpvars(0, tb_top);
    end
`endif

    initial begin
        // Wait for 2-FF reset bridge to release
        #40 rst = 0;
        #40;
        check_parity("after_reset");
        if (DP_rca !== 1'b1) begin $display("FAIL DP!=1"); errors = errors + 1; end

        press(0); check_parity("after_btn0");
        press(1); check_parity("after_btn1");
        press(2); check_parity("after_btn2");
        press(3); check_parity("after_btn3");
        press(3); press(3);
        if (OFLOW_rca !== 1'b1 || OFLOW_cla !== 1'b1) begin
            $display("FAIL expected OFLOW=1 after 2x btn3");
            errors = errors + 1;
        end
        check_parity("overflow");

        sw = 1; #120;
        if (OFLOW_rca !== 1'b0 || OFLOW_cla !== 1'b0) begin
            $display("FAIL expected OFLOW=0 after sw=1");
            errors = errors + 1;
        end
        check_parity("sw_preset15");

        #360;
        check_parity("expired");

        if (errors == 0)
            $display("PASS: tb_top (RCA & CLA top-level parity + I/O checks passed)");
        else
            $fatal(1, "tb_top failed (%0d errors)", errors);
        $finish;
    end

    initial begin
        #200_000;
        $fatal(1, "tb_top TIMEOUT");
    end

endmodule
