`timescale 1ns/1ps

module rx_fsm #(parameter DATA_WIDTH = 4) (
    input  logic                          clk,
    input  logic                          reset_n,
    input  logic                          serial_in,
    output logic signed [DATA_WIDTH-1:0]  data_out,
    output logic                          data_valid
);

    typedef enum logic [2:0] {
        IDLE  = 3'd0,
        START = 3'd1,
        BIT0  = 3'd2,
        BIT1  = 3'd3,
        BIT2  = 3'd4,
        BIT3  = 3'd5,
        STOP  = 3'd6,
        DONE  = 3'd7
    } state_t;

    state_t current_state, next_state;
    logic   serial_in_prev;

    // *** One-cycle TX/RX timing offset (both clocked on same edge) ***
    // TX:  IDLE  START  BIT0(d0) BIT1(d1) BIT2(d2) BIT3(d3) STOP(1) IDLE
    // RX:  IDLE   IDLE   START    BIT0     BIT1     BIT2     BIT3    STOP  DONE
    // Wire while RX is in START = d0; BIT0 = d1; BIT1 = d2; BIT2 = d3.
    // Therefore shift during {START, BIT0, BIT1, BIT2}.
    logic [DATA_WIDTH-1:0] shift_reg;

    // -----------------------------------------------------------------
    // Block 1 – Sequential: state register + prev-sample (async reset)
    // -----------------------------------------------------------------
    always_ff @(posedge clk or negedge reset_n) begin
        if (!reset_n) begin
            current_state  <= IDLE;
            serial_in_prev <= 1'b1;   // idle line is high
        end else begin
            current_state  <= next_state;
            serial_in_prev <= serial_in;
        end
    end

    // Extra sequential block: shift register (separate from 3-block FSM).
    // Right-shift: new bit at MSB → after 4 shifts: shift_reg = {d3,d2,d1,d0}.
    always_ff @(posedge clk or negedge reset_n) begin
        if (!reset_n)
            shift_reg <= 4'b0;                           // concrete for DATA_WIDTH=4
        else if (current_state == START ||
                 current_state == BIT0  ||
                 current_state == BIT1  ||
                 current_state == BIT2)
            shift_reg <= {serial_in, shift_reg[3:1]};   // concrete for DATA_WIDTH=4
    end

    // -----------------------------------------------------------------
    // Block 2 – Combinational: next-state logic
    // Use if/else instead of enum ternary (iverilog -g2012 requires cast otherwise).
    // -----------------------------------------------------------------
    always_comb begin
        next_state = current_state; // default: hold (prevents latches)
        case (current_state)
            IDLE: begin
                if (!serial_in && serial_in_prev)
                    next_state = START;        // falling-edge start detection
                // else: hold IDLE (from default above)
            end
            START: next_state = BIT0;
            BIT0:  next_state = BIT1;
            BIT1:  next_state = BIT2;
            BIT2:  next_state = BIT3;
            BIT3: begin
                // Wire carries TX's STOP bit while RX is in BIT3 (one-cycle offset)
                if (serial_in) next_state = STOP;
                else           next_state = IDLE; // framing error
            end
            STOP:    next_state = DONE;
            DONE:    next_state = IDLE;
            default: next_state = IDLE;
        endcase
    end

    // -----------------------------------------------------------------
    // Block 3 – Combinational: output logic (Moore – state only)
    // -----------------------------------------------------------------
    always_comb begin
        data_valid = (current_state == DONE);
        data_out   = $signed(shift_reg);  // reinterpret bits as two's-complement
    end

endmodule
