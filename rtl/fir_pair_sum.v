
module fir_pair_sum (
    input  wire signed [15:0] sample_a,
    input  wire signed [15:0] sample_b,
    output wire signed [16:0] pair_sum
);

    assign pair_sum =
        {sample_a[15], sample_a} +
        {sample_b[15], sample_b};

endmodule
