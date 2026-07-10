  .section .vectors, "ax"
  .option norvc
  j trap_handler
  .org 0x80

  .globl _start
_start:
  li   s0, 0x80007000
  li   t0, 0
  sw   t0, 0(s0)
  sw   t0, 4(s0)
  sw   t0, 8(s0)
  sw   t0, 12(s0)

  li   t0, 0x11
  sb   t0, 0(s0)
  addi t0, t0, 0x11
  sb   t0, 1(s0)
  addi t0, t0, 0x11
  sb   t0, 2(s0)
  addi t0, t0, 0x11
  sb   t0, 3(s0)
  lw   t1, 0(s0)
  li   t2, 0x44332211
  bne  t1, t2, test_fail

  li   t0, 0x8001
  sh   t0, 4(s0)
  lh   t1, 4(s0)
  li   t2, -32767
  bne  t1, t2, test_fail
  lhu  t1, 4(s0)
  bne  t1, t0, test_fail

  li   t0, 0x7ffe
  sh   t0, 6(s0)
  lh   t1, 6(s0)
  bne  t1, t0, test_fail

  li   t0, 96
latency_loop:
  addi t1, t0, 3
  sw   t1, 8(s0)
  lw   t2, 8(s0)
  add  t3, t2, t1
  sw   t3, 12(s0)
  lw   t4, 12(s0)
  bne  t4, t3, test_fail
  lbu  t5, 8(s0)
  sb   t5, 16(s0)
  lbu  t6, 16(s0)
  bne  t6, t5, test_fail
  addi t0, t0, -1
  bne  t0, zero, latency_loop

  j    test_pass

trap_handler:
  j test_fail

test_pass:
  li   t0, 0x8ffffff8
  li   t1, 0x00000001
  sw   t1, 0(t0)
1:
  j 1b

test_fail:
  li   t0, 0x8ffffff8
  li   t1, 0x00000101
  sw   t1, 0(t0)
2:
  j 2b
