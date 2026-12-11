
`timescale 1ns/1ps

module tb_fir_coeffs;

    reg [1:0] mode;
    reg [3:0] index;
    wire signed [15:0] coeff;

    integer i;

    fir_coeff_rom dut (
        .mode(mode),
        .index(index),
        .coeff(coeff)
    );

    initial begin
        $dumpfile("sim/fir_coeffs.vcd");
        $dumpvars(0, tb_fir_coeffs);

        for (mode = 0; mode < 3; mode = mode + 1) begin
            for (i = 0; i < 16; i = i + 1) begin
                index = i;
                #1;

                $display(
                    "Mode=%b Index=%0d Coefficient=%0d",
                    mode, index, coeff
                );

                if (^coeff === 1'bx) begin
                    $display("FAIL: Unknown coefficient");
                    $fatal(1);
                end
            end
        end

        $display("--------------------------------");
        $display("ALL COEFFICIENT ROM TESTS PASSED");
        $display("--------------------------------");

        $finish;
    end

endmodule
