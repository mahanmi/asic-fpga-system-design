`timescale 1ns / 1ps

// Uncomment to test the RTL version
// `define USE_RTL

module tb_register_file;

  reg        clk;
  reg        rst_n;
  reg        rw;
  reg  [1:0] addr;

  reg  [3:0] tb_data;
  reg        tb_drive;

  wire [3:0] data;

  assign data = tb_drive ? tb_data : 4'bz;

`ifdef USE_RTL
  register_file_rtl dut (
      .clk  (clk),
      .rst_n(rst_n),
      .addr (addr),
      .rw   (rw),
      .data (data)
  );
`else
  top_module dut (
      .clk  (clk),
      .rst_n(rst_n),
      .addr (addr),
      .rw   (rw),
      .data (data)
  );
`endif

  reg [3:0] stimulus[0:3][0:1];

  initial clk = 1'b0;
  always #5 clk = ~clk;

  initial begin
    $dumpfile("register_file.vcd");
    $dumpvars(0, tb_register_file);
  end

  initial begin
    $monitor("t=%0t | addr=%b | rw=%b | data=%b | tb_drive=%b", $time, addr, rw, data, tb_drive);
  end

  task write_reg;
    input [1:0] a;
    input [3:0] d;
    begin
      @(negedge clk);
      addr     = a;
      tb_data  = d;
      tb_drive = 1'b1;
      rw       = 1'b1;
      @(posedge clk);
      #1;
      rw       = 1'b0;
      tb_drive = 1'b0;
    end
  endtask

  task read_reg;
    input [1:0] a;
    output [3:0] d;
    begin
      @(negedge clk);
      addr     = a;
      tb_drive = 1'b0;
      rw       = 1'b0;
      #2;
      d = data;
    end
  endtask

  integer i;
  reg [3:0] got;

  initial begin

    rst_n    = 1'b0;
    rw       = 1'b0;
    addr     = 2'b00;
    tb_data  = 4'b0000;
    tb_drive = 1'b0;

    repeat (2) @(posedge clk);
    #1 rst_n = 1'b1;

    stimulus[0][0] = 4'd0;
    stimulus[0][1] = 4'd0;
    stimulus[1][0] = 4'd5;
    stimulus[1][1] = 4'd5;
    stimulus[2][0] = 4'd10;
    stimulus[2][1] = 4'd10;
    stimulus[3][0] = 4'd15;
    stimulus[3][1] = 4'd15;

    $display("\n--- WRITE PHASE ---");
    for (i = 0; i < 4; i = i + 1) begin
      write_reg(i[1:0], stimulus[i][0]);
      $display("  wrote %2d (4'b%04b) -> reg[%0d]", stimulus[i][0], stimulus[i][0], i);
    end

    $display("\n--- READ & COMPARE PHASE ---");
    for (i = 0; i < 4; i = i + 1) begin
      read_reg(i[1:0], got);
      if (got === stimulus[i][1])
        $display("  PASS  reg[%0d]: got=%0d, expected=%0d", i, got, stimulus[i][1]);
      else $display("  FAIL  reg[%0d]: got=%0d, expected=%0d", i, got, stimulus[i][1]);
    end

    $display("\n--- X PROPAGATION TEST ---");
    @(negedge clk);
    addr     = 2'bxx;
    tb_drive = 1'b0;
    rw       = 1'b0;
    #2;
    if (data === 4'bxxxx) $display("  PASS  addr=2'bxx -> data=%b (expected xxxx)", data);
    else $display("  FAIL  addr=2'bxx -> data=%b (expected xxxx)", data);

    $display("\n--- Z BEHAVIOR / CONTENTION AVOIDANCE ---");

    @(negedge clk);
    addr     = 2'b10;
    tb_data  = 4'b1010;
    tb_drive = 1'b1;
    rw       = 1'b1;
    #1;
    $display("  WRITE: tb_drive=1 (testbench owns bus)");
    $display("         tb_data=%b, data bus=%b  (DUT drives Z -> no contention)", tb_data, data);
    @(posedge clk);
    #1;

    rw       = 1'b0;
    tb_drive = 1'b0;
    #2;
    $display("  READ:  tb_drive=0 (testbench drives Z)");
    $display("         data bus=%b  (DUT drives stored value)", data);

    #20;
    $display("\n=== SIMULATION COMPLETE ===");
    $finish;
  end

endmodule
