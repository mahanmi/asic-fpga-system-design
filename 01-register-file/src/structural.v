module reg_4bit (
    input wire clk,
    input wire rst,
    input wire en,
    input wire [3:0] data_in,
    output reg [3:0] data_out
);

  always @(posedge clk or posedge rst) begin
    if (rst) begin
      data_out <= 4'b0;
    end else if (en) begin
      data_out <= data_in;
    end
  end

endmodule

module tri_buf_4bit (
    input wire [3:0] data_in,
    input wire en,
    output wire [3:0] data_out
);

  assign data_out = en ? data_in : 4'bz;

endmodule


module mux4_4bit (
    input  wire [1:0] select,
    input  wire [3:0] in1,
    input  wire [3:0] in2,
    input  wire [3:0] in3,
    input  wire [3:0] in4,
    output reg  [3:0] y
);

  always @(*) begin
    case (select)
      2'b00:   y = in1;
      2'b01:   y = in2;
      2'b10:   y = in3;
      2'b11:   y = in4;
      default: y = 4'bxxxx;
    endcase
  end

endmodule

module decoder_2_to_4 (
    input  wire [1:0] d_in,
    output reg  [3:0] d_out
);
  always @(*) begin
    case (d_in)
      2'b00:   d_out = 4'b0001;
      2'b01:   d_out = 4'b0010;
      2'b10:   d_out = 4'b0100;
      2'b11:   d_out = 4'b1000;
      default: d_out = 4'bxxxx;
    endcase
  end
endmodule

module top_module (
    input wire clk,
    input wire rst_n,
    input wire [1:0] addr,
    input wire rw,
    inout wire [3:0] data
);

  wire rst;
  wire [3:0] write_enable;
  wire [3:0] reg0_out;
  wire [3:0] reg1_out;
  wire [3:0] reg2_out;
  wire [3:0] reg3_out;
  wire [3:0] read_data;
  wire addr_invalid;
  wire [3:0] bus_data_in;

  assign rst = ~rst_n;

  decoder_2_to_4 decoder (
      .d_in (addr),
      .d_out(write_enable)
  );

  reg_4bit reg0 (
      .clk(clk),
      .rst(rst),
      .en(write_enable[0] & rw),
      .data_in(data),
      .data_out(reg0_out)
  );

  reg_4bit reg1 (
      .clk(clk),
      .rst(rst),
      .en(write_enable[1] & rw),
      .data_in(data),
      .data_out(reg1_out)
  );

  reg_4bit reg2 (
      .clk(clk),
      .rst(rst),
      .en(write_enable[2] & rw),
      .data_in(data),
      .data_out(reg2_out)
  );

  reg_4bit reg3 (
      .clk(clk),
      .rst(rst),
      .en(write_enable[3] & rw),
      .data_in(data),
      .data_out(reg3_out)
  );

  mux4_4bit read_mux (
      .select(addr),
      .in1(reg0_out),
      .in2(reg1_out),
      .in3(reg2_out),
      .in4(reg3_out),
      .y(read_data)
  );

  tri_buf_4bit bus_driver (
      .data_in(read_data),
      .en(~rw & ~rst),
      .data_out(data)
  );

endmodule
