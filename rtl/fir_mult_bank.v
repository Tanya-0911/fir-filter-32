
module fir_mult_bank (
    input  wire signed [16:0] pair_sum [0:15],
    input  wire signed [15:0] coeff    [0:15],
    output wire signed [39:0] product  [0:15]
);

    genvar i;

    generate
        for (i = 0; i < 16; i = i + 1) begin : MULT_BANK

            booth_mul_csa multiplier (
                .A(pair_sum[i]),
                .B(coeff[i]),
                .P(product[i])
            );

        end
    endgenerate

endmodule
