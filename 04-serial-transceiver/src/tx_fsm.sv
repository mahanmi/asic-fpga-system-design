`timescale 1ns/1ps

module tx_fsm #(parameter DATA_WIDTH = 4) (
    input  logic                         clk,
    input  logic                         reset_n,
    input  logic                         start,
    input  logic signed [DATA_WIDTH-1:0] data_in,
    output logic                         serial_out
);

    typedef enum logic [2:0] {
        IDLE  = 3'd0,
        START = 3'd1,
        BIT0  = 3'd2,
        BIT1  = 3'd3,
        BIT2  = 3'd4,
        BIT3  = 3'd5,
        STOP  = 3'd6
    } state_t;

    state_t current_state, next_state;

    // Stored as unsigned bits; signed interpretation belongs to the port only.
    // Note: iverilog -g2012 warns about constant bit-selects in always_comb but
    // still simulates correctly (sensitivity list becomes all-of-tx_data, which
    // is over-inclusive but functionally correct).
    logic [DATA_WIDTH-1:0] tx_data;

    // -----------------------------------------------------------------
    // Block 1 – Sequential: state register (async active-low reset)
    // -----------------------------------------------------------------
    always_ff @(posedge clk or negedge reset_n) begin
        if (!reset_n)
            current_state <= IDLE;
        else
            current_state <= next_state;
    end

    // Extra sequential block: latch data_in when leaving IDLE so the frame
    // remains stable even if the testbench changes data_in mid-transmission.
    always_ff @(posedge clk or negedge reset_n) begin
        if (!reset_n)
            tx_data <= 4'b0;                  // concrete reset value (DATA_WIDTH=4)
        else if (current_state == IDLE && start)
            tx_data <= $unsigned(data_in);    // preserve bit-pattern, strip signed tag
    end

    // -----------------------------------------------------------------
    // Block 2 – Combinational: next-state logic
    // Avoid enum ternaries: iverilog -g2012 requires explicit casts for those.
    // -----------------------------------------------------------------
    always_comb begin
        next_state = IDLE; // default prevents latches
        case (current_state)
            IDLE: begin
                if (start) next_state = START;
                else        next_state = IDLE;
            end
            START:   next_state = BIT0;
            BIT0:    next_state = BIT1;
            BIT1:    next_state = BIT2;
            BIT2:    next_state = BIT3;
            BIT3:    next_state = STOP;
            STOP:    next_state = IDLE;
            default: next_state = IDLE;
        endcase
    end

    // -----------------------------------------------------------------
    // Block 3 – Combinational: output logic (Moore – state only)
    // -----------------------------------------------------------------
    always_comb begin
        case (current_state)
            IDLE:    serial_out = 1'b1;
            START:   serial_out = 1'b0;
            BIT0:    serial_out = tx_data[0];
            BIT1:    serial_out = tx_data[1];
            BIT2:    serial_out = tx_data[2];
            BIT3:    serial_out = tx_data[3];
            STOP:    serial_out = 1'b1;
            default: serial_out = 1'b1;
        endcase
    end

endmodule
