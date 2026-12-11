
module fir_delay_line_31 (
    input  wire              clk,
    input  wire              rst,
    input  wire signed [15:0] x_in
);

    reg signed [15:0] x_reg [0:30];

    integer i;

    always @(posedge clk or posedge rst) begin
        if (rst) begin
            for (i = 0; i < 31; i = i + 1)
                x_reg[i] <= 16'sd0;
        end
        else begin
            x_reg[0] <= x_in;

            for (i = 1; i < 31; i = i + 1)
                x_reg[i] <= x_reg[i-1];
        end
    end

endmodule
