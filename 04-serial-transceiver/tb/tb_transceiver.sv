`timescale 1ns/1ps

module tb_transceiver;

    // ----------------------------------------------------------------
    // Signal declarations
    // ----------------------------------------------------------------
    logic        clk;
    logic        reset_n;
    logic        start;
    logic signed [3:0] data_in;
    logic        serial_wire;          // TX serial_out → RX serial_in
    logic signed [3:0] data_out;
    logic        data_valid;

    // ----------------------------------------------------------------
    // DUT instantiation
    // ----------------------------------------------------------------
    tx_fsm #(.DATA_WIDTH(4)) u_tx (
        .clk       (clk),
        .reset_n   (reset_n),
        .start     (start),
        .data_in   (data_in),
        .serial_out(serial_wire)
    );

    rx_fsm #(.DATA_WIDTH(4)) u_rx (
        .clk       (clk),
        .reset_n   (reset_n),
        .serial_in (serial_wire),
        .data_out  (data_out),
        .data_valid(data_valid)
    );

    // ----------------------------------------------------------------
    // 50 MHz clock (period = 20 ns)
    // ----------------------------------------------------------------
    initial clk = 1'b0;
    always  #10 clk = ~clk;

    // ----------------------------------------------------------------
    // VCD waveform dump
    // ----------------------------------------------------------------
    initial begin
        $dumpfile("sim/wave.vcd");
        $dumpvars(0, tb_transceiver);
    end

    // ----------------------------------------------------------------
    // Test vectors and bookkeeping
    // ----------------------------------------------------------------
    parameter NUM_TESTS = 6;

    logic signed [3:0] test_vals [0:NUM_TESTS-1];
    integer fail_count;
    integer i, timeout_cnt;
    logic signed [3:0] sent;

    // ----------------------------------------------------------------
    // Main test sequence
    // ----------------------------------------------------------------
    initial begin
        // Populate test vectors: +3, -1, 0, -8, +7, -4
        test_vals[0] =  3;
        test_vals[1] = -1;
        test_vals[2] =  0;
        test_vals[3] = -8;
        test_vals[4] =  7;
        test_vals[5] = -4;

        fail_count = 0;
        reset_n    = 1'b0;
        start      = 1'b0;
        data_in    = '0;

        // Assert reset for 4 clock cycles
        repeat (4) @(posedge clk);
        #1;
        reset_n = 1'b1;
        @(posedge clk); #1;

        $display("=== Serial Transceiver Testbench ===");

        for (i = 0; i < NUM_TESTS; i = i + 1) begin
            sent    = test_vals[i];
            data_in = sent;
            start   = 1'b1;
            @(posedge clk); #1;   // TX latches data_in, enters START
            start = 1'b0;

            // Wait for data_valid (frame takes ~9 cycles; timeout at 25)
            timeout_cnt = 0;
            while (!data_valid && timeout_cnt < 25) begin
                @(posedge clk); #1;
                timeout_cnt = timeout_cnt + 1;
            end

            if (!data_valid) begin
                $display("FAIL: sent %0d, TIMEOUT", $signed(sent));
                fail_count = fail_count + 1;
            end else if (data_out === sent) begin
                $display("PASS: sent %0d, received %0d",
                         $signed(sent), $signed(data_out));
            end else begin
                $display("FAIL: sent %0d, received %0d",
                         $signed(sent), $signed(data_out));
                fail_count = fail_count + 1;
            end

            // Allow RX to return to IDLE (DONE→IDLE) before next frame
            @(posedge clk); #1;
        end

        $display("SUMMARY: %0d/%0d PASS", NUM_TESTS - fail_count, NUM_TESTS);
        #50;
        $finish;
    end

endmodule
