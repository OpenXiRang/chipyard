`timescale 1ns/1ps
module tl_xirang_bridge #(
  parameter int AW = 32,
  parameter int DW = 32
)(
  input  logic          clk,
  input  logic          rst_n,
  // TileLink-UL A channel (0=PutFullData, 4=Get)
  input  logic          tl_a_valid,
  output logic          tl_a_ready,
  input  logic [2:0]    tl_a_opcode,
  input  logic [AW-1:0] tl_a_address,
  input  logic [DW-1:0] tl_a_data,
  // TileLink-UL D channel (0=AccessAck, 1=AccessAckData)
  output logic          tl_d_valid,
  input  logic          tl_d_ready,
  output logic [2:0]    tl_d_opcode,
  output logic [DW-1:0] tl_d_data,
  // XiRang RegManager-compatible downstream
  output logic          xr_req_valid,
  input  logic          xr_req_ready,
  output logic          xr_req_write,
  output logic [AW-1:0] xr_req_addr,
  output logic [DW-1:0] xr_req_wdata,
  input  logic          xr_rsp_valid,
  output logic          xr_rsp_ready,
  input  logic [DW-1:0] xr_rsp_rdata
);
  typedef enum logic [1:0] { S_IDLE, S_REQ, S_RSP, S_D } st_t;
  st_t st;
  logic          is_wr;
  logic [AW-1:0] addr_r;
  logic [DW-1:0] wdata_r, rdata_r;

  assign tl_a_ready   = (st == S_IDLE);
  assign xr_req_valid = (st == S_REQ);
  assign xr_req_write = is_wr;
  assign xr_req_addr  = addr_r;
  assign xr_req_wdata = wdata_r;
  assign xr_rsp_ready = (st == S_RSP);
  assign tl_d_valid   = (st == S_D);
  assign tl_d_opcode  = is_wr ? 3'd0 : 3'd1;
  assign tl_d_data    = rdata_r;

  always_ff @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
      st <= S_IDLE;
      is_wr <= 1'b0;
      addr_r <= '0;
      wdata_r <= '0;
      rdata_r <= '0;
    end else begin
      case (st)
        S_IDLE: if (tl_a_valid) begin
          is_wr <= (tl_a_opcode == 3'd0);
          addr_r <= tl_a_address;
          wdata_r <= tl_a_data;
          st <= S_REQ;
        end
        S_REQ: if (xr_req_ready) st <= S_RSP;
        S_RSP: if (xr_rsp_valid) begin
          rdata_r <= xr_rsp_rdata;
          st <= S_D;
        end
        S_D: if (tl_d_ready) st <= S_IDLE;
        default: st <= S_IDLE;
      endcase
    end
  end
endmodule
