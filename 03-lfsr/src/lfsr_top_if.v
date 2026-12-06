// lfsr_top using generate if
module lfsr_top #(
    parameter LFSR_TYPE = 0
) (
    input  wire        clk, rst_n, en, load,
    input  wire [15:0] init_state,
    output wire [15:0] random_out
);

    generate
        if (LFSR_TYPE == 0) begin : gen_4bit
            wire [3:0] out4;
            lfsr #(.WIDTH(4), .TAPS(4'b1100)) u_lfsr (
                .clk(clk), .rst_n(rst_n), .en(en), .load(load),
                .init_state(init_state[3:0]),
                .state(), .random_out(out4)
            );
            assign random_out = {12'b0, out4};
        end
        else if (LFSR_TYPE == 1) begin : gen_8bit
            wire [7:0] out8;
            lfsr #(.WIDTH(8), .TAPS(8'b10111000)) u_lfsr (
                .clk(clk), .rst_n(rst_n), .en(en), .load(load),
                .init_state(init_state[7:0]),
                .state(), .random_out(out8)
            );
            assign random_out = {8'b0, out8};
        end
        else begin : gen_16bit
            wire [15:0] out16;
            lfsr #(.WIDTH(16), .TAPS(16'b1011010000000000)) u_lfsr (
                .clk(clk), .rst_n(rst_n), .en(en), .load(load),
                .init_state(init_state),
                .state(), .random_out(out16)
            );
            assign random_out = out16;
        end
    endgenerate

endmodule
