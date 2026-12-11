
`timescale 1ns/1ps

module tb_fir_top;

    reg clk;
    reg rst;
    reg signed [15:0] x_in;

    integer i;

    fir_delay_line_31 dut (
        .clk(clk),
        .rst(rst),
        .x_in(x_in)
    );

    always #5 clk = ~clk;

    initial begin

        $dumpfile("sim/fir_delay.vcd");
        $dumpvars(0, tb_fir_top);

        clk = 0;
        rst = 1;
        x_in = 0;

        #12;
        rst = 0;

        // Apply five different samples
        for (i = 1; i <= 5; i = i + 1) begin
            @(negedge clk);
            x_in = i * 10;
        end

        @(negedge clk);
        x_in = 0;

        #10;

        // Verify the most recent samples
        if (dut.x_reg[0] !== 16'sd0 ||
            dut.x_reg[1] !== 16'sd50 ||
            dut.x_reg[2] !== 16'sd40 ||
            dut.x_reg[3] !== 16'sd30 ||
            dut.x_reg[4] !== 16'sd20 ||
            dut.x_reg[5] !== 16'sd10) begin

            $display("FAIL: Delay line ordering incorrect");
            $fatal(1);
        end

        $display("PASS: 31-sample delay line verified");

        $finish;

    end

endmodule
