`timescale 1ns/1ps
module tl_bridge_tb;
  logic clk = 0, rst_n = 0;
  always #5 clk <= ~clk;

  logic tl_a_valid = 0, tl_a_ready, tl_d_valid, tl_d_ready = 1;
  logic [2:0] tl_a_opcode = 0, tl_d_opcode;
  logic [31:0] tl_a_address = 0, tl_a_data = 0, tl_d_data;
  logic xr_req_valid, xr_req_ready = 1, xr_req_write, xr_rsp_valid = 0, xr_rsp_ready;
  logic [31:0] xr_req_addr, xr_req_wdata, xr_rsp_rdata = 0;
  logic [31:0] reg_mem [0:15];

  tl_xirang_bridge dut (.*);

  always_ff @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
      xr_rsp_valid <= 0; xr_rsp_rdata <= 0;
      for (int i = 0; i < 16; i++) reg_mem[i] <= 32'd0;
    end else begin
      xr_rsp_valid <= 0;
      if (xr_req_valid && xr_req_ready) begin
        if (xr_req_write) reg_mem[xr_req_addr[5:2]] <= xr_req_wdata;
        xr_rsp_rdata <= reg_mem[xr_req_addr[5:2]];
        xr_rsp_valid <= 1;
      end
    end
  end

  initial begin
    @(negedge clk); rst_n = 1;
    // PutFullData 0xCAFE_BEEF -> 0x04
    @(negedge clk); tl_a_valid = 1; tl_a_opcode = 3'd0; tl_a_address = 32'h04; tl_a_data = 32'hCAFE_BEEF;
    @(posedge clk);
    @(negedge clk); tl_a_valid = 0;
    while (!tl_d_valid) @(posedge clk);
    if (tl_d_opcode !== 3'd0) $finish(1);
    // Get 0x04
    @(negedge clk); tl_a_valid = 1; tl_a_opcode = 3'd4; tl_a_address = 32'h04;
    @(posedge clk);
    @(negedge clk); tl_a_valid = 0;
    while (!tl_d_valid) @(posedge clk);
    if (tl_d_opcode !== 3'd1 || tl_d_data !== 32'hCAFE_BEEF) $finish(1);
    $display("PASS chipyard: TileLink-UL <-> XiRang bridge 0x%08x verified", tl_d_data);
    $finish(0);
  end
endmodule
