`timescale 1ns/1ps
module constellation_noc_adapter #(
  parameter int X_ID = 1,
  parameter int Y_ID = 1
)(
  input  logic        clk,
  input  logic        rst_n,
  input  logic        in_valid,
  input  logic [3:0]  in_dst_x,
  input  logic [3:0]  in_dst_y,
  input  logic [31:0] in_flit,
  output logic        out_local_valid,
  output logic        out_east_valid,
  output logic        out_west_valid,
  output logic        out_north_valid,
  output logic        out_south_valid,
  output logic [31:0] out_flit
);
  always_ff @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
      out_local_valid <= 0; out_east_valid <= 0; out_west_valid <= 0;
      out_north_valid <= 0; out_south_valid <= 0; out_flit <= 32'd0;
    end else begin
      out_local_valid <= 0; out_east_valid <= 0; out_west_valid <= 0;
      out_north_valid <= 0; out_south_valid <= 0;
      if (in_valid) begin
        out_flit <= in_flit;
        if (in_dst_x > X_ID[3:0]) out_east_valid <= 1;
        else if (in_dst_x < X_ID[3:0]) out_west_valid <= 1;
        else if (in_dst_y > Y_ID[3:0]) out_south_valid <= 1;
        else if (in_dst_y < Y_ID[3:0]) out_north_valid <= 1;
        else out_local_valid <= 1;
      end
    end
  end
endmodule
