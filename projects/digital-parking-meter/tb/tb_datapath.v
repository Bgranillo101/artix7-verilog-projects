`timescale 1ns / 1ps

module tb_datapath;

    reg        clk = 0;
    reg        rst = 1;
    reg        add_en = 0;
    reg        load15 = 0;
    reg        dec_en = 0;
    reg  [3:0] btn_pulse = 4'b0;

    wire [9:0] count_rca, count_cla;
    wire       zero_rca, zero_cla;
    wire       oflow_rca, oflow_cla;

    integer errors = 0;

    datapath #(.USE_CLA(0)) dut_rca (
        .clk(clk), .rst(rst),
        .add_en(add_en), .load15(load15), .dec_en(dec_en),
        .btn_pulse(btn_pulse),
        .count(count_rca), .zero(zero_rca), .oflow(oflow_rca)
    );

    datapath #(.USE_CLA(1)) dut_cla (
        .clk(clk), .rst(rst),
        .add_en(add_en), .load15(load15), .dec_en(dec_en),
        .btn_pulse(btn_pulse),
        .count(count_cla), .zero(zero_cla), .oflow(oflow_cla)
    );

    always #5 clk = ~clk;

    task check_state(input [9:0] exp_count, input exp_oflow, input exp_zero);
        begin
            if (count_rca !== exp_count || oflow_rca !== exp_oflow || zero_rca !== exp_zero) begin
                $display("FAIL RCA t=%0t: got %0d %b %b, exp %0d %b %b",
                         $time, count_rca, oflow_rca, zero_rca, exp_count, exp_oflow, exp_zero);
                errors = errors + 1;
            end
            if (count_cla !== exp_count || oflow_cla !== exp_oflow || zero_cla !== exp_zero) begin
                $display("FAIL CLA t=%0t: got %0d %b %b, exp %0d %b %b",
                         $time, count_cla, oflow_cla, zero_cla, exp_count, exp_oflow, exp_zero);
                errors = errors + 1;
            end
        end
    endtask

    task add(input [3:0] b);
        begin
            @(negedge clk); add_en = 1; btn_pulse = b;
            @(negedge clk); add_en = 0; btn_pulse = 0;
        end
    endtask

    task dec;
        begin
            @(negedge clk); dec_en = 1;
            @(negedge clk); dec_en = 0;
        end
    endtask

    task ld15;
        begin
            @(negedge clk); load15 = 1;
            @(negedge clk); load15 = 0;
        end
    endtask

`ifdef DUMP_VCD
    initial begin
        $dumpfile("tb_datapath.vcd");
        $dumpvars(0, tb_datapath);
    end
`endif

    initial begin
        @(negedge clk);
        @(negedge clk);
        rst = 0;
        check_state(10'd0, 1'b0, 1'b1);

        // Underflow protection: dec at 0 stays 0
        dec;          check_state(10'd0,   1'b0, 1'b1);

        add(4'b1000); check_state(10'd300, 1'b0, 1'b0);
        dec;          check_state(10'd299, 1'b0, 1'b0);
        add(4'b0100); check_state(10'd479, 1'b0, 1'b0);
        add(4'b0010); check_state(10'd599, 1'b0, 1'b0);
        add(4'b0001); check_state(10'd629, 1'b0, 1'b0);
        add(4'b1000); check_state(10'd929, 1'b0, 1'b0);
        add(4'b1000); check_state(10'd999, 1'b1, 1'b0); // >999 saturates & sets oflow
        dec;          check_state(10'd998, 1'b0, 1'b0);
        ld15;         check_state(10'd15,  1'b0, 1'b0);

        if (errors == 0)
            $display("PASS: tb_datapath (RCA & CLA parity + saturation/underflow verified)");
        else
            $fatal(1, "tb_datapath failed (%0d errors)", errors);
        $finish;
    end

    initial begin
        #100_000;
        $fatal(1, "tb_datapath TIMEOUT");
    end

endmodule
