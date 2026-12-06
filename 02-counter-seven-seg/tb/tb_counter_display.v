`timescale 1ns / 1ps

module tb_counter_display;

  reg clk;
  reg rst_n;
  reg up_down;
  reg en;
  reg load;
  reg [3:0] load_value;
  wire [6:0] seven_seg;

  top_module dut (
      .clk(clk),
      .rst_n(rst_n),
      .up_down(up_down),
      .en(en),
      .load(load),
      .load_value(load_value),
      .seven_seg(seven_seg)
  );

  initial clk = 1'b0;
  always #5 clk = ~clk;

  initial begin
    $dumpfile("counter_display.vcd");
    $dumpvars(0, tb_counter_display);
  end

  task count_up;
    output [6:0] seg;
    begin
      rst_n   = 1;
      up_down = 1;
      en      = 1;
      load    = 0;
      @(posedge clk);
      #1;
      seg = seven_seg;
    end
  endtask

  task count_down;
    output [6:0] seg;
    begin
      rst_n   = 1;
      up_down = 0;
      en      = 1;
      load    = 0;
      @(posedge clk);
      #1;
      seg = seven_seg;
    end
  endtask

  integer i, number;
  reg [6:0] out;


  // main intial block

  initial begin
    rst_n = 1'b0;
    up_down = 1'b0;
    en = 1'b0;
    load = 1'b0;
    load_value = 4'b0000;

    repeat (2) @(posedge clk);
    #1 rst_n = 1'b1;

    number = 0;

    $display("\nSimulation started.");
    $display("number=%d, seven_seg=%b", number, seven_seg);

    $display("\n COUNTING UP");
    for (i = 0; i < 8; i = i + 1) begin
      number = number + 1;
      count_up(out);
      $display("number=%d, seven_seg=%b", number, seven_seg);
    end

    $display("\n TURNING EN to 0");

    en = 1'b0;

    repeat (3) begin
        @(posedge clk);
        $display("number=%d, seven_seg=%b", number, seven_seg);
    end


    $display("\n COUNTING DOWN");
    for (i = 0; i < 4; i = i + 1) begin
      count_down(out);
      number = number - 1;
      $display("number=%d, seven_seg=%b", number, seven_seg);
    end

    $display("\n Resetting...");
    @(negedge clk);
    rst_n = 1'b0;
    @(posedge clk);
    #1 rst_n = 1'b1;
    number = 0;
    $display("\n Reset complete.  \nnumber=%d, seven_seg=%b", number, seven_seg);

    $display("\n Loading value 5... and counting up");
    load = 1'b1;
    load_value = 4'b0101;
    #20;
    number = 5;
    $display("\n Loaded value.  \nnumber=%d, seven_seg=%b", number, seven_seg);
    for (i = 0; i < 4; i = i + 1) begin
      number = number + 1;
      count_up(out);
      $display("number=%d, seven_seg=%b", number, seven_seg);
    end

    #20;
    $display("\nSimulation complete.");
    $finish;
  end


endmodule
