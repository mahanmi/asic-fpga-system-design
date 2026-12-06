`timescale 1ns/1ps

module lfsr_tb;

    // -----------------------------------------------------------------------
    // DUT signals
    // -----------------------------------------------------------------------
    reg        clk, rst_n, en, load;
    reg [15:0] init_state;
    wire [15:0] random_out;

    // Instantiate 8-bit LFSR (LFSR_TYPE = 1)
    lfsr_top #(.LFSR_TYPE(1)) dut (
        .clk(clk), .rst_n(rst_n), .en(en), .load(load),
        .init_state(init_state),
        .random_out(random_out)
    );

    // -----------------------------------------------------------------------
    // is_valid_state function (mirrors the one in lfsr module)
    // -----------------------------------------------------------------------
    function is_valid_state;
        input [15:0] s;
        begin
            is_valid_state = |s;
        end
    endfunction

    // -----------------------------------------------------------------------
    // Clock: 10 ns period
    // -----------------------------------------------------------------------
    initial clk = 0;
    always #5 clk = ~clk;

    // -----------------------------------------------------------------------
    // Error counter
    // -----------------------------------------------------------------------
    integer error_count;

    // -----------------------------------------------------------------------
    // Golden sequence for 8-bit LFSR, init = 8'b10101010
    // Polynomial x^8+x^6+x^5+x^4+1, TAPS = bits {7,5,4,3}
    // Verified by manual simulation: feedback = s[7]^s[5]^s[4]^s[3]
    //                                next     = {feedback, s[7:1]}
    // NOTE: The sequence listed in the assignment spec contains errors
    //       from step 3 onward; this table is the correct sequence.
    // -----------------------------------------------------------------------
    reg [7:0] golden [0:20];
    initial begin
        golden[ 0] = 8'b10101010;  // 170 – after load
        golden[ 1] = 8'b11010101;  // 213
        golden[ 2] = 8'b01101010;  // 106
        golden[ 3] = 8'b00110101;  //  53
        golden[ 4] = 8'b00011010;  //  26
        golden[ 5] = 8'b00001101;  //  13
        golden[ 6] = 8'b10000110;  // 134
        golden[ 7] = 8'b11000011;  // 195
        golden[ 8] = 8'b11100001;  // 225
        golden[ 9] = 8'b01110000;  // 112
        golden[10] = 8'b00111000;  //  56
        golden[11] = 8'b10011100;  // 156
        golden[12] = 8'b11001110;  // 206
        golden[13] = 8'b01100111;  // 103
        golden[14] = 8'b10110011;  // 179
        golden[15] = 8'b11011001;  // 217
        golden[16] = 8'b11101100;  // 236
        golden[17] = 8'b11110110;  // 246
        golden[18] = 8'b11111011;  // 251
        golden[19] = 8'b01111101;  // 125
        golden[20] = 8'b10111110;  // 190
    end

    // -----------------------------------------------------------------------
    // Task: check_lfsr_sequence
    //   Clocks the DUT for num_steps cycles, comparing random_out[7:0]
    //   against expected_sequence[] at each positive edge (after sampling).
    //   step_offset = index in golden[] that corresponds to the first cycle.
    // -----------------------------------------------------------------------
    task check_lfsr_sequence;
        input integer step_offset;
        input integer num_steps;
        integer k;
        begin
            for (k = 0; k < num_steps; k = k + 1) begin
                @(posedge clk);
                #1; // sample after clock edge

                // valid-state assertion
                if (!is_valid_state({8'b0, random_out[7:0]})) begin
                    $display("ERROR at step %0d: LFSR entered all-zero lock-up state!",
                             step_offset + k);
                    error_count = error_count + 1;
                end

                // value check
                if (random_out[7:0] !== golden[step_offset + k]) begin
                    $display("MISMATCH at step %0d: got %b, expected %b",
                             step_offset + k,
                             random_out[7:0],
                             golden[step_offset + k]);
                    error_count = error_count + 1;
                end else begin
                    $display("OK step %0d: %b", step_offset + k, random_out[7:0]);
                end
            end
        end
    endtask

    // -----------------------------------------------------------------------
    // Task: run_lfsr_test
    //   Resets, loads a known state, then checks against the golden sequence.
    // -----------------------------------------------------------------------
    task run_lfsr_test;
        begin
            // --- Reset ---
            rst_n = 0; en = 0; load = 0; init_state = 16'b0;
            @(posedge clk); #1;
            rst_n = 1;

            // --- Load initial state 8'b10101010 ---
            init_state = 16'h00AA;  // 8'b10101010
            load = 1; en = 0;
            @(posedge clk); #1;
            load = 0;

            // Step 0: check the loaded state immediately
            if (random_out[7:0] !== golden[0]) begin
                $display("MISMATCH at step 0 (after load): got %b, expected %b",
                         random_out[7:0], golden[0]);
                error_count = error_count + 1;
            end else begin
                $display("OK step 0 (after load): %b", random_out[7:0]);
            end

            // Steps 1–20: enable LFSR and compare
            en = 1;
            check_lfsr_sequence(1, 20);
            en = 0;
        end
    endtask

    // -----------------------------------------------------------------------
    // Main test flow
    // -----------------------------------------------------------------------
    initial begin
        error_count = 0;

        $display("=== LFSR Testbench Start ===");
        run_lfsr_test;

        // ---- Additional: try all-zero init_state (should be forced to all-ones) ----
        $display("--- Testing zero init_state guard ---");
        rst_n = 0; en = 0; load = 0;
        @(posedge clk); #1;
        rst_n = 1;

        init_state = 16'h0000;
        load = 1;
        @(posedge clk); #1;
        load = 0;

        if (random_out[7:0] !== 8'hFF) begin
            $display("ERROR: zero init_state not forced to 0xFF, got %b", random_out[7:0]);
            error_count = error_count + 1;
        end else begin
            $display("OK: zero init_state correctly forced to 0xFF");
        end

        // ---- Summary ----
        $display("=== Test complete: %0d error(s) ===", error_count);
        if (error_count == 0)
            $display("ALL TESTS PASSED");
        else
            $display("FAILURES DETECTED");

        $finish;
    end

endmodule
