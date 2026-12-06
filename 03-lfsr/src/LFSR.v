module lfsr #(
    parameter WIDTH = 8,
    parameter [WIDTH-1:0] TAPS = 0  // tap mask: 1 = include in XOR feedback
) (
    input wire clk,
    input wire rst_n,
    input wire en,          // enable shifting
    input wire load,        // load initial state
    input wire [WIDTH-1:0] init_state,  // initial value (must be non-zero)
    output reg [WIDTH-1:0] state,
    output wire [WIDTH-1:0] random_out
);

    // Returns 1 if state is non-zero (LFSR not stuck at all-zero lock-up state)
    function is_valid_state;
        input [WIDTH-1:0] s;
        begin
            is_valid_state = |s;
        end
    endfunction

    wire [WIDTH-1:0] tapped_bits;
    wire             feedback;

    genvar i;
    generate
        for (i = 0; i < WIDTH; i = i + 1) begin : gen_taps
            assign tapped_bits[i] = TAPS[i] & state[i];
        end
    endgenerate

    assign feedback = ^tapped_bits;

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            state <= {WIDTH{1'b1}};
        end else if (load) begin
            state <= (|init_state) ? init_state : {WIDTH{1'b1}};
        end else if (en) begin
            state <= {feedback, state[WIDTH-1:1]};
        end
    end

    assign random_out = state;

endmodule
