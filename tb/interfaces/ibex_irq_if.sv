interface ibex_irq_if(input logic clk);
  timeunit 1ns;
  timeprecision 1ps;

  logic rst_n;
  logic irq_software;
  logic irq_timer;
  logic irq_external;
  logic [14:0] irq_fast;
  logic irq_nm;

  clocking drv_cb @(posedge clk);
    default input #1step output #0;
    input rst_n;
    output irq_software, irq_timer, irq_external, irq_fast, irq_nm;
  endclocking

  clocking mon_cb @(posedge clk);
    default input #1step output #0;
    input rst_n, irq_software, irq_timer, irq_external, irq_fast, irq_nm;
  endclocking
endinterface

