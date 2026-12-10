
module han_carlson_40 (
    input  wire [39:0] A,
    input  wire [39:0] B,
    input  wire        Cin,
    output wire [39:0] Sum,
    output wire        Cout
);

    wire [39:0] G, P;

    // Initial generate and propagate
    assign G = A & B;
    assign P = A ^ B;

    wire [39:0] G1, P1;
    wire [39:0] G2, P2;
    wire [39:0] G3, P3;

    genvar i;

    // Level 1: distance 1
    generate
        for (i = 0; i < 40; i = i + 1) begin : LEVEL1
            if (i == 0) begin
                assign G1[i] = G[i];
                assign P1[i] = P[i];
            end
            else if (i % 2 == 1) begin
                black_cell bc (
                    .Gk(G[i]),
                    .Pk(P[i]),
                    .Gj(G[i-1]),
                    .Pj(P[i-1]),
                    .Gout(G1[i]),
                    .Pout(P1[i])
                );
            end
            else begin
                assign G1[i] = G[i];
                assign P1[i] = P[i];
            end
        end
    endgenerate

    // Level 2: distance 2
    generate
        for (i = 0; i < 40; i = i + 1) begin : LEVEL2
            if (i >= 2 && i % 4 == 3) begin
                black_cell bc (
                    .Gk(G1[i]),
                    .Pk(P1[i]),
                    .Gj(G1[i-2]),
                    .Pj(P1[i-2]),
                    .Gout(G2[i]),
                    .Pout(P2[i])
                );
            end
            else begin
                assign G2[i] = G1[i];
                assign P2[i] = P1[i];
            end
        end
    endgenerate

    // Level 3: distance 4
    generate
        for (i = 0; i < 40; i = i + 1) begin : LEVEL3
            if (i >= 4 && i % 8 == 7) begin
                black_cell bc (
                    .Gk(G2[i]),
                    .Pk(P2[i]),
                    .Gj(G2[i-4]),
                    .Pj(P2[i-4]),
                    .Gout(G3[i]),
                    .Pout(P3[i])
                );
            end
            else begin
                assign G3[i] = G2[i];
                assign P3[i] = P2[i];
            end
        end
    endgenerate

    // Carry generation
    wire [40:0] C;
    assign C[0] = Cin;

    generate
        for (i = 0; i < 40; i = i + 1) begin : CARRY_GEN
            gray_cell gc (
                .Gk(G3[i]),
                .Pk(P3[i]),
                .Gj(C[i]),
                .Gout(C[i+1])
            );
        end
    endgenerate

    // Final sum
    assign Sum = P ^ C[39:0];
    assign Cout = C[40];

endmodule
