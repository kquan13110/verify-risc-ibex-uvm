interface ibex_ctrl_if #(
  parameter int SCRAMBLE_KEY_W   = 128,
  parameter int SCRAMBLE_NONCE_W = 64
) (input logic clk);
  timeunit 1ns;
  timeprecision 1ps;

  logic rst_n;
  logic debug_req;
  logic [3:0] fetch_enable;
  logic [3:0] mcounteren_writable;
  logic scramble_key_valid;
  logic [SCRAMBLE_KEY_W-1:0] scramble_key;
  logic [SCRAMBLE_NONCE_W-1:0] scramble_nonce;
  logic scramble_req;

  clocking drv_cb @(posedge clk);
    default input #1step output #0;
    output rst_n, debug_req, fetch_enable, mcounteren_writable;
    output scramble_key_valid, scramble_key, scramble_nonce;
    input scramble_req;
  endclocking

  clocking mon_cb @(posedge clk);
    default input #1step output #0;
    input rst_n, debug_req, fetch_enable, mcounteren_writable;
    input scramble_key_valid, scramble_key, scramble_nonce, scramble_req;
  endclocking
endinterface

