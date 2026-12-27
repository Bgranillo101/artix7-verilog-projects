`timescale 1ns / 1ps

module tb_rca_4bit;

    reg  [3:0] A, B;
    reg        Cin;
    wire [3:0] Sum;
    wire       Cout;

    rca_4bit dut (
        .A(A),
        .B(B),
        .Cin(Cin),
        .Sum(Sum),
        .Cout(Cout)
    );

    integer i;
    integer errors;
    reg [4:0] expected;

    initial begin
        errors = 0;
        for (i = 0; i < 512; i = i + 1) begin
            {A, B, Cin} = i[8:0];
            #5;
            expected = {1'b0, A} + {1'b0, B} + {4'b0, Cin};
            if ({Cout, Sum} !== expected) begin
                $display("FAIL A=%0d B=%0d Cin=%b: got {Cout,Sum}=%b_%b, expected %b",
                         A, B, Cin, Cout, Sum, expected);
                errors = errors + 1;
            end
        end

        if (errors == 0)
            $display("PASS: tb_rca_4bit (512/512 vectors passed)");
        else begin
            $display("FAIL: tb_rca_4bit (%0d errors)", errors);
            $fatal(1);
        end
        $finish;
    end

`ifdef DUMP_VCD
    initial begin
        $dumpfile("tb_rca_4bit.vcd");
        $dumpvars(0, tb_rca_4bit);
    end
`endif

    initial begin
        #100_000;
        $fatal(1, "tb_rca_4bit TIMEOUT");
    end

endmodule
