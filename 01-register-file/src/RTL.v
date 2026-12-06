module register_file_rtl (
    input wire clk,
    input wire rst_n,
    input wire [1:0] addr,
    input wire rw,
    inout reg [3:0] data
);

  reg [3:0] mem[3:0];

  always @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
      mem[0] <= 4'b0;
      mem[1] <= 4'b0;
      mem[2] <= 4'b0;
      mem[3] <= 4'b0;
    end else if (rw) begin
      mem[addr] <= data;
    end
  end

  assign data = (~rw & rst_n) ? ((^addr === 1'bx) ? 4'bxxxx : mem[addr]) : 4'bz;

endmodule
