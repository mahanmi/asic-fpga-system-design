// STUDENT DELIVERABLE (Assignment No.5)
// Testbench for static timing analysis of the provided 4-bit shift register.
// PERIOD/SKEW are overridable from the command line via -P, e.g.
//   iverilog -Ptb_timing_analysis.PERIOD=1.8 -Ptb_timing_analysis.SKEW=-0.5 ...
`timescale 1ns/1ps

module tb_timing_analysis;

    parameter PERIOD = 10.0;   // clk_master / clk_early period, ns
    parameter SKEW   = 0.0;    // clk_late skew relative to clk_early, ns

    reg  in;
    reg  reset_n;
    wire clk_master, clk_early, clk_late;
    wire [3:0] Q;

    clk_gen #(.PERIOD(PERIOD), .SKEW(SKEW)) u_clk_gen (
        .clk_master (clk_master),
        .clk_early  (clk_early),
        .clk_late   (clk_late)
    );

    shift_register dut (
        .clk_early (clk_early),
        .clk_late  (clk_late),
        .in        (in),
        .reset_n   (reset_n),
        .Q         (Q)
    );

    initial begin
        $dumpfile("wave.vcd");
        $dumpvars(0, tb_timing_analysis);
    end

    initial begin
        $display("tb_timing_analysis: PERIOD=%0.3f ns  SKEW=%0.3f ns", PERIOD, SKEW);
        $monitor("t=%8.3f  reset_n=%b in=%b clk_early=%b clk_late=%b  Q=%b",
                 $realtime, reset_n, in, clk_early, clk_late, Q);
    end

    // Edge-indexed snapshot of Q, sampled just before each clk_early posedge.
    // Used to detect timing failures functionally: $setup/$hold checks in
    // dff_timing's specify block are not evaluated by Icarus Verilog
    // ("Timing checks are not supported"), so a frequency sweep instead
    // compares this EDGE sequence against the golden (large-PERIOD) run.
    integer edge_count;
    initial edge_count = 0;
    always @(posedge clk_early) begin
        $display("EDGE %0d Q=%b", edge_count, Q);
        edge_count = edge_count + 1;
    end

    initial begin
        reset_n = 1'b0;
        in      = 1'b0;
        #12;
        reset_n = 1'b1;

        @(posedge clk_early); #0.45 in = 1'b1;
        @(posedge clk_early); #0.45 in = 1'b0;
        @(posedge clk_early); #0.45 in = 1'b1;
        @(posedge clk_early); #0.45 in = 1'b1;
        @(posedge clk_early); #0.45 in = 1'b0;
        @(posedge clk_early); #0.45 in = 1'b0;
        @(posedge clk_early); #0.45 in = 1'b1;

        repeat (10) @(posedge clk_early);
        $finish;
    end

endmodule
