`timescale 1ns / 1ps

module tb_subtractor_4bit;

    reg  [3:0] A, B;
    reg        Bin;
    wire [3:0] Diff;
    wire       Bout;

    subtractor_4bit dut (
        .A(A),
        .B(B),
        .Bin(Bin),
        .Diff(Diff),
        .Bout(Bout)
    );

    integer i;
    integer errors;
    reg [4:0] expected;

    initial begin
        errors = 0;
        for (i = 0; i < 512; i = i + 1) begin
            {A, B, Bin} = i[8:0];
            #5;
            expected = {1'b0, A} - {1'b0, B} - {4'b0, Bin};
            if ({Bout, Diff} !== expected) begin
                $display("FAIL A=%0d B=%0d Bin=%b: got {Bout,Diff}=%b_%b, expected %b",
                         A, B, Bin, Bout, Diff, expected);
                errors = errors + 1;
            end
        end

        if (errors == 0)
            $display("PASS: tb_subtractor_4bit (512/512 vectors passed)");
        else begin
            $display("FAIL: tb_subtractor_4bit (%0d errors)", errors);
            $fatal(1);
        end
        $finish;
    end

`ifdef DUMP_VCD
    initial begin
        $dumpfile("tb_subtractor_4bit.vcd");
        $dumpvars(0, tb_subtractor_4bit);
    end
`endif

    initial begin
        #100_000;
        $fatal(1, "tb_subtractor_4bit TIMEOUT");
    end

endmodule
