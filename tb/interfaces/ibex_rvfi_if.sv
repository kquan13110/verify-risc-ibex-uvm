interface ibex_rvfi_if(input logic clk);
  timeunit 1ns;
  timeprecision 1ps;

  logic rst_n;
  logic valid;
  logic [63:0] order;
  logic [31:0] insn;
  logic trap;
  logic halt;
  logic intr;
  logic [1:0] mode;
  logic [1:0] ixl;
  logic [4:0] rs1_addr, rs2_addr, rs3_addr, rd_addr;
  logic [31:0] rs1_rdata, rs2_rdata, rs3_rdata, rd_wdata;
  logic [31:0] pc_rdata, pc_wdata;
  logic [31:0] mem_addr;
  logic [3:0] mem_rmask, mem_wmask;
  logic [31:0] mem_rdata, mem_wdata;
  logic [31:0] ext_pre_mip, ext_post_mip;
  logic ext_nmi, ext_nmi_int, ext_debug_req, ext_debug_mode;
  logic ext_rf_wr_suppress;
  logic [63:0] ext_mcycle;
  logic [31:0] ext_mhpmcounters [10];
  logic [31:0] ext_mhpmcountersh [10];
  logic ext_ic_scr_key_valid;
  logic ext_irq_valid;

  clocking mon_cb @(posedge clk);
    default input #1step output #0;
    input rst_n, valid, order, insn, trap, halt, intr, mode, ixl;
    input rs1_addr, rs2_addr, rs3_addr, rd_addr;
    input rs1_rdata, rs2_rdata, rs3_rdata, rd_wdata;
    input pc_rdata, pc_wdata, mem_addr, mem_rmask, mem_wmask, mem_rdata, mem_wdata;
    input ext_pre_mip, ext_post_mip, ext_nmi, ext_nmi_int;
    input ext_debug_req, ext_debug_mode, ext_rf_wr_suppress, ext_mcycle;
    input ext_mhpmcounters, ext_mhpmcountersh;
    input ext_ic_scr_key_valid, ext_irq_valid;
  endclocking
endinterface

