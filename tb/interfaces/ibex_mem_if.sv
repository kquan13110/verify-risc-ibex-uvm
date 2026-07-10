interface ibex_mem_if(input logic clk);
  timeunit 1ns;
  timeprecision 1ps;

  logic        rst_n;
  logic        req;
  logic        gnt;
  logic [31:0] addr;
  logic        we;
  logic [3:0]  be;
  logic [31:0] wdata;
  logic [6:0]  wintg;
  logic        rvalid;
  logic [31:0] rdata;
  logic [6:0]  rintg;
  logic        error;

  // Ibex-specific metadata required by the Spike data-access checker.
  logic misaligned_first;
  logic misaligned_second;
  logic misaligned_first_saw_error;
  logic m_mode_access;

  clocking drv_cb @(posedge clk);
    default input #1step output #0;
    input  rst_n, req, addr, we, be, wdata, wintg;
    output gnt, rvalid, rdata, rintg, error;
  endclocking

  clocking mon_cb @(posedge clk);
    default input #1step output #0;
    input rst_n, req, gnt, addr, we, be, wdata, wintg;
    input rvalid, rdata, rintg, error;
    input misaligned_first, misaligned_second;
    input misaligned_first_saw_error, m_mode_access;
  endclocking
endinterface

