`timescale 1ns / 1ps

module tb_dual_ro_temp_engine;
  // Generate clk = 131.072 kHz
  // Generate temp_ro_clk with programmable frequency (e.g., 200 kHz)
  // Instantiate DUT
  // Apply test vectors
  // Monitor ratio_out and compare with expected value using a golden model
  // Measure measurement time using assertion
  // Report pass/fail

  // generate clk
  initial clk = 0;
  always #3810 clk = ~clk;  // 1/131.072kHz = 7.630ms / 2 = 3.815ms = 3810ns

  // declare signals
  reg clk;
  reg rst_n;
  reg temp_ro_clk;
  reg meas_en;
  reg [16:0] gate_width;
  reg [7:0] settle_cycles;
  wire enable_temp_ro;
  wire [19:0] ratio_out;
  wire busy;
  wire valid;

  dual_ro_temp_engine dut (
      .clk(clk),
      .rst_n(rst_n),
      .temp_ro_clk(temp_ro_clk),
      .meas_en(meas_en),
      .gate_width(gate_width),
      .settle_cycles(settle_cycles),
      .enable_temp_ro(enable_temp_ro),
      .ratio_out(ratio_out),
      .busy(busy),
      .valid(valid)
  );

  // Waveform
  initial begin
    $dumpfile("tb_dual_ro_temp_engine.vcd");
    $dumpvars(0, tb_dual_ro_temp_engine);
  end

  // Expected ratio value for comparison (golden model)
  //TODO: Replace with actual expected value based on your design and test conditions
  localparam [19:0] expected_ratio = 20'd123456;  // Example expected value, replace with actual expected value based on your design

  parameter integer NUM_TESTS = 2;

  integer freqs_vector[0:NUM_TESTS-1];
  integer i;

  real half_period_ns;

  // Initialize frequency vector in KHz
  initial begin

    freqs_vector[0] = 200;  // 25 degrees C

    freqs_vector[1] = 50;

  end

  initial begin
    forever begin
      #half_period_ns temp_ro_clk = ~temp_ro_clk;
    end
  end

  initial begin
    // Initialize signals
    rst_n = 1;
    meas_en = 0;
    gate_width = 17'd10000;  // Example gate width
    settle_cycles = 8'd10;  // Example settle cycles

    // Display data before reset
    $display("Before Reset: busy=%b, valid=%b, ratio_out=%d", busy, valid, ratio_out);

    // Apply reset
    #100;
    rst_n = 0;

    // Display data after reset
    #10;
    $display("After Reset: busy=%b, valid=%b, ratio_out=%d", busy, valid, ratio_out);

    // Wait for a few clock cycles
    #1000;

    // Loop through each frequency test
    for (i = 0; i < NUM_TESTS; i = i + 1) begin
      // Set temp_ro_clk frequency
      half_period_ns = 1000000.0 / freqs_vector[i] / 2.0;  // Calculate half period in ns
      #10;  // Wait for a short time before starting measurement

      // Start measurement
      meas_en = 1;
      #10;
      meas_en = 0;

      // Wait for measurement to complete
      wait (valid == 1);

      // Check the output ratio_out against expected value (golden model)
      if (ratio_out == expected_ratio) begin
        $display("Test %d Passed: ratio_out = %d (freq = %d kHz)", i, ratio_out, freqs_vector[i]);
      end else begin
        $display("Test %d Failed: ratio_out = %d, expected = %d (freq = %d kHz)", i, ratio_out,
                 expected_ratio, freqs_vector[i]);
      end

      // Wait before next test
      #1000;
    end

    // Finish simulation
    #100;
    $finish;
  end

endmodule
