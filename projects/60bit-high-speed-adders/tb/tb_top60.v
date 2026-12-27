`timescale 1ns / 1ps

module tb_top60;

    reg         clk = 0;
    reg  [59:0] A = 60'd0, B = 60'd0;
    reg         Cin = 1'b0;
    reg         stim_valid = 1'b0;
    wire [59:0] s_cba, s_csa, s_vw, s_beh;
    wire        c_cba, c_csa, c_vw, c_beh;

    reg  [60:0] exp_q1 = 61'd0, exp_q2 = 61'd0;
    reg  [1:0]  valid_pipe = 2'b00;
    integer     i, errors = 0, checks = 0;

    always #5 clk = ~clk;

    cba_top60        u_cba (.clk(clk), .A(A), .B(B), .Cin(Cin), .Sum(s_cba), .Cout(c_cba));
    csa_top60        u_csa (.clk(clk), .A(A), .B(B), .Cin(Cin), .Sum(s_csa), .Cout(c_csa));
    vwcsa_top60      u_vw  (.clk(clk), .A(A), .B(B), .Cin(Cin), .Sum(s_vw),  .Cout(c_vw));
    behavioral_top60 u_beh (.clk(clk), .A(A), .B(B), .Cin(Cin), .Sum(s_beh), .Cout(c_beh));

    always @(posedge clk) begin
        exp_q1     <= {1'b0, A} + {1'b0, B} + {60'd0, Cin};
        exp_q2     <= exp_q1;
        valid_pipe <= {valid_pipe[0], stim_valid};
    end

    always @(negedge clk) begin
        if (valid_pipe[1]) begin
            checks = checks + 1;
            if ({c_cba, s_cba} !== exp_q2 ||
                {c_csa, s_csa} !== exp_q2 ||
                {c_vw,  s_vw}  !== exp_q2 ||
                {c_beh, s_beh} !== exp_q2) begin
                errors = errors + 1;
                $display("MISMATCH t=%0t exp=%h cba=%h csa=%h vwcsa=%h beh=%h",
                         $time, exp_q2, {c_cba, s_cba}, {c_csa, s_csa}, {c_vw, s_vw}, {c_beh, s_beh});
            end
        end
    end

`ifdef DUMP_VCD
    initial begin
        $dumpfile("tb_top60.vcd");
        $dumpvars(0, tb_top60);
    end
`endif

    initial begin
        for (i = 0; i < 1000; i = i + 1) begin
            @(negedge clk);
            stim_valid = 1'b1;
            case (i)
                0: begin A = 60'd0;          B = 60'd0;          Cin = 1'b0; end
                1: begin A = {60{1'b1}};     B = 60'd1;          Cin = 1'b0; end
                2: begin A = {60{1'b1}};     B = {60{1'b1}};     Cin = 1'b1; end
                3: begin A = 60'h5555_5555_5555_555; B = 60'hAAAA_AAAA_AAAA_AAA; Cin = 1'b1; end
                default: begin
                    A   = {$random, $random} & {60{1'b1}};
                    B   = {$random, $random} & {60{1'b1}};
                    Cin = $random & 1'b1;
                end
            endcase
        end
        @(negedge clk);
        stim_valid = 1'b0;
        @(negedge clk);
        @(negedge clk);

        if (errors == 0 && checks == 1000) begin
            $display("==== 60-bit registered wrappers: PASS (%0d checks) ====", checks);
        end else begin
            $display("==== 60-bit registered wrappers: FAIL (%0d errors, %0d checks) ====", errors, checks);
            $fatal(1, "tb_top60 failed");
        end
        $finish;
    end

    initial begin
        #1_000_000;
        $fatal(1, "tb_top60 TIMEOUT");
    end

endmodule
