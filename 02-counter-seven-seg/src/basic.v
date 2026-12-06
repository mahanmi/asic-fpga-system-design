module seven_seg_decoder (
    input wire [3:0] Hex,
    output wire a,
    b,
    c,
    d,
    e,
    f,
    g
);

  assign {a, b, c, d, e, f, g} = (Hex == 4'b0000) ? 7'b1111110 :  // 0
      (Hex == 4'b0001) ? 7'b0110000 :  // 1
      (Hex == 4'b0010) ? 7'b1101101 :  // 2
      (Hex == 4'b0011) ? 7'b1111001 :  // 3
      (Hex == 4'b0100) ? 7'b0110011 :  // 4
      (Hex == 4'b0101) ? 7'b1011011 :  // 5
      (Hex == 4'b0110) ? 7'b1011111 :  // 6
      (Hex == 4'b0111) ? 7'b1110000 :  // 7
      (Hex == 4'b1000) ? 7'b1111111 :  // 8
      (Hex == 4'b1001) ? 7'b1111011 :  // 9
      (Hex == 4'b1010) ? 7'b1110111 :  // A
      (Hex == 4'b1011) ? 7'b0011111 :  // B
      (Hex == 4'b1100) ? 7'b1001110 :  // C
      (Hex == 4'b1101) ? 7'b0111101 :  // D
      (Hex == 4'b1110) ? 7'b1001111 :  // E
      (Hex == 4'b1111) ? 7'b1000111 :  // F
      7'b0000000;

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

  always @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
      out <= 4'b0000;
    end else if (load) begin
      out <= load_value;
    end else if (en) begin
      if (up_down) begin
        out <= out + 1;
      end else begin
        out <= out - 1;
      end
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
