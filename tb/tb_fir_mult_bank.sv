
`timescale 1ns/1ps

module tb_fir_mult_bank;

    reg signed [16:0] pair_sum [0:15];
    reg signed [15:0] coeff [0:15];

    wire signed [39:0] product [0:15];

    integer i;

    fir_mult_bank dut (
        .pair_sum(pair_sum),
        .coeff(coeff),
        .product(product)
    );

    initial begin

        $dumpfile("sim/fir_mult_bank.vcd");
        $dumpvars(0, tb_fir_mult_bank);

        for (i = 0; i < 16; i = i + 1) begin
            pair_sum[i] = (i + 1) * 100;
            coeff[i] = (i + 1) * 2;
        end

        #10;

        for (i = 0; i < 16; i = i + 1) begin

            if (product[i] !==
                $signed(pair_sum[i]) * $signed(coeff[i])) begin

                $display("FAIL: Multiplier %0d", i);
                $display("Actual   = %0d", product[i]);
                $display("Expected = %0d",
                         pair_sum[i] * coeff[i]);

                $fatal(1);
            end

        end

        $display("--------------------------------");
        $display("ALL 16 MULTIPLIERS PASSED");
        $display("--------------------------------");

        $finish;

    end

endmodule
