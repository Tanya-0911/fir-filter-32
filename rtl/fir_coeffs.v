
module fir_coeff_rom (
    input  wire [1:0] mode,
    input  wire [3:0] index,
    output reg signed [15:0] coeff
);

    always @(*) begin

        case (mode)

            // LPF 5 kHz
            2'b00: begin
                case (index)
                    0:  coeff = 16'sd148;
                    1:  coeff = 16'sd265;
                    2:  coeff = 16'sd498;
                    3:  coeff = 16'sd892;
                    4:  coeff = 16'sd1467;
                    5:  coeff = 16'sd2214;
                    6:  coeff = 16'sd3076;
                    7:  coeff = 16'sd3964;
                    8:  coeff = 16'sd4765;
                    9:  coeff = 16'sd5350;
                    10: coeff = 16'sd5607;
                    11: coeff = 16'sd5450;
                    12: coeff = 16'sd4835;
                    13: coeff = 16'sd3765;
                    14: coeff = 16'sd2296;
                    15: coeff = 16'sd552;
                endcase
            end

            // HPF 5 kHz
            2'b01: begin
                case (index)
                    0:  coeff = -16'sd148;
                    1:  coeff = -16'sd265;
                    2:  coeff = -16'sd498;
                    3:  coeff = -16'sd892;
                    4:  coeff = -16'sd1467;
                    5:  coeff = -16'sd2214;
                    6:  coeff = -16'sd3076;
                    7:  coeff = -16'sd3964;
                    8:  coeff = -16'sd4765;
                    9:  coeff = -16'sd5350;
                    10: coeff = 16'sd27261;
                    11: coeff = -16'sd5450;
                    12: coeff = -16'sd4835;
                    13: coeff = -16'sd3765;
                    14: coeff = -16'sd2296;
                    15: coeff = -16'sd552;
                endcase
            end

            // BPF 4–8 kHz
            2'b10: begin
                case (index)
                    0:  coeff = -16'sd95;
                    1:  coeff = -16'sd180;
                    2:  coeff = -16'sd320;
                    3:  coeff = -16'sd480;
                    4:  coeff = -16'sd550;
                    5:  coeff = -16'sd420;
                    6:  coeff = 16'sd0;
                    7:  coeff = 16'sd780;
                    8:  coeff = 16'sd1850;
                    9:  coeff = 16'sd3050;
                    10: coeff = 16'sd4150;
                    11: coeff = 16'sd4800;
                    12: coeff = 16'sd4700;
                    13: coeff = 16'sd3650;
                    14: coeff = 16'sd1700;
                    15: coeff = 16'sd200;
                endcase
            end

            // Default: LPF
            default: begin
                case (index)
                    0:  coeff = 16'sd148;
                    1:  coeff = 16'sd265;
                    2:  coeff = 16'sd498;
                    3:  coeff = 16'sd892;
                    4:  coeff = 16'sd1467;
                    5:  coeff = 16'sd2214;
                    6:  coeff = 16'sd3076;
                    7:  coeff = 16'sd3964;
                    8:  coeff = 16'sd4765;
                    9:  coeff = 16'sd5350;
                    10: coeff = 16'sd5607;
                    11: coeff = 16'sd5450;
                    12: coeff = 16'sd4835;
                    13: coeff = 16'sd3765;
                    14: coeff = 16'sd2296;
                    15: coeff = 16'sd552;
                endcase
            end

        endcase
    end

endmodule
