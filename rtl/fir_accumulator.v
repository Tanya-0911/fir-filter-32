module fir_accumulator (
    input wire signed [39:0] product [0:15],
    output wire signed [39:0] result
);

    wire [39:0] s1,c1,s2,c2,s3,c3,s4,c4,s5,c5;
    wire [39:0] s6,c6,s7,c7,s8,c8;
    wire [39:0] s9,c9,s10,c10;
    wire [39:0] s11,c11;
    wire [39:0] s12,c12;
    wire [39:0] s13,c13;
    wire [39:0] s14,c14;

    // Stage 1: 16 -> 11 operands
    csa a1(product[0], product[1], product[2], s1, c1);
    csa a2(product[3], product[4], product[5], s2, c2);
    csa a3(product[6], product[7], product[8], s3, c3);
    csa a4(product[9], product[10], product[11], s4, c4);
    csa a5(product[12], product[13], product[14], s5, c5);

    // Stage 2: 11 -> 8 operands
    csa a6(s1, c1, s2, s6, c6);
    csa a7(c2, s3, c3, s7, c7);
    csa a8(s4, c4, s5, s8, c8);

    // Stage 3: 8 -> 6 operands
    csa a9(s6, c6, s7, s9, c9);
    csa a10(c7, s8, c8, s10, c10);

    // Stage 4: 6 -> 5 operands
    csa a11(s9, c9, s10, s11, c11);

    // Stage 5: 5 -> 4 operands
    csa a12(s11, c11, c10, s12, c12);

    // Stage 6: 4 -> 3 operands
    csa a13(s12, c12, c5, s13, c13);

    // Stage 7: 3 -> 2 operands
    csa a14(s13, c13, product[15], s14, c14);

    // Final carry-propagate addition
    wire [39:0] final_sum;
    wire final_cout;

    han_carlson_40 final_adder (
        .A(s14),
        .B(c14),
        .Cin(1'b0),
        .Sum(final_sum),
        .Cout(final_cout)
    );

    assign result = final_sum;

endmodule
