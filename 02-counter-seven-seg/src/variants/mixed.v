module seven_seg_decoder (
    input wire [3:0] Hex,
    output reg a,
    b,
    c,
    d,
    e,
    f,
    g
);

  always @(Hex) begin
    case (Hex)
      0:  {a, b, c, d, e, f, g} = (7'b1111110);
      1:  {a, b, c, d, e, f, g} = (7'b0110000);
      2:  {a, b, c, d, e, f, g} = (7'b1101101);
      3:  {a, b, c, d, e, f, g} = (7'b1111001);
      4:  {a, b, c, d, e, f, g} = (7'b0110011);
      5:  {a, b, c, d, e, f, g} = (7'b1011011);
      6:  {a, b, c, d, e, f, g} = (7'b1011111);
      7:  {a, b, c, d, e, f, g} = (7'b1110000);
      8:  {a, b, c, d, e, f, g} = (7'b1111111);
      9:  {a, b, c, d, e, f, g} = (7'b1111011);
      10: {a, b, c, d, e, f, g} = (7'b1110111);  // A
      11: {a, b, c, d, e, f, g} = (7'b0011111);  // B
      12: {a, b, c, d, e, f, g} = (7'b1001110);  // C
      13: {a, b, c, d, e, f, g} = (7'b0111101);  // D
      14: {a, b, c, d, e, f, g} = (7'b1001111);  // E
      15: {a, b, c, d, e, f, g} = (7'b1000111);  // F
    endcase
  end

endmodule

module up_down_counter (
    input wire clk,
    input wire rst_n,
    input wire up_down,  // 1 = count up , 0 = count down
    input wire en,
    input wire load,
    input wire [3:0] load_value,
    output reg [3:0] out
);

  reg [3:0] next_out;

  always @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
      out <= 4'b0000;
    end else if (load) begin
      out <= load_value;
    end else if (en) begin
      if (up_down) begin
        next_out = out + 1;  // blocking
      end else begin
        next_out = out - 1;  // blocking
      end
      out <= next_out;  // non blocking
    end
  end

endmodule

//counter display
module top_module (
    input wire clk,
    input wire rst_n,
    input wire up_down,  // 1 = count up , 0 = count down
    input wire en,
    input wire load,
    input wire [3:0] load_value,
    output wire [6:0] seven_seg
);

  wire [3:0] counter_out;

  up_down_counter counter (
      .clk(clk),
      .rst_n(rst_n),
      .up_down(up_down),
      .en(en),
      .load(load),
      .load_value(load_value),
      .out(counter_out)
  );

  seven_seg_decoder display (
      .Hex(counter_out),
      .a  (seven_seg[6]),
      .b  (seven_seg[5]),
      .c  (seven_seg[4]),
      .d  (seven_seg[3]),
      .e  (seven_seg[2]),
      .f  (seven_seg[1]),
      .g  (seven_seg[0])
  );

endmodule
