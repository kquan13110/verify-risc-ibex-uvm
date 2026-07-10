  .section .vectors, "ax"
  .option norvc
  j trap_handler
  .org 0x80

  .globl _start
_start:
  li   s0, 0x80004000
  li   t0, 0
  sw   t0, 0(s0)
  sw   t0, 4(s0)
  sw   t0, 8(s0)
  sw   t0, 12(s0)

  li   t1, 0x80
  sb   t1, 0(s0)
  lb   t2, 0(s0)
  li   t3, -128
  bne  t2, t3, test_fail
  lbu  t2, 0(s0)
  li   t3, 0x80
  bne  t2, t3, test_fail

  li   t1, 0x7f
  sb   t1, 1(s0)
  lb   t2, 1(s0)
  bne  t2, t1, test_fail

  li   t1, 0xff
  sb   t1, 2(s0)
  lb   t2, 2(s0)
  li   t3, -1
  bne  t2, t3, test_fail
  lbu  t2, 2(s0)
  li   t3, 0xff
  bne  t2, t3, test_fail

  li   t1, 0x01
  sb   t1, 3(s0)
  lbu  t2, 3(s0)
  bne  t2, t1, test_fail

  li   t1, 0x8001
  sh   t1, 4(s0)
  lh   t2, 4(s0)
  li   t3, -32767
  bne  t2, t3, test_fail
  lhu  t2, 4(s0)
  bne  t2, t1, test_fail

  li   t1, 0x7ffe
  sh   t1, 6(s0)
  lh   t2, 6(s0)
  bne  t2, t1, test_fail

  li   t1, 0x11223344
  sw   t1, 8(s0)
  lw   t2, 8(s0)
  bne  t2, t1, test_fail

  li   t1, 0xa5a5a5a5
  li   t2, 0x5a5a5a5a
  sw   t1, 12(s0)
  sw   t2, 16(s0)
  lw   t3, 12(s0)
  bne  t3, t1, test_fail
  lw   t3, 16(s0)
  bne  t3, t2, test_fail

  lw   t4, 8(s0)
  addi t4, t4, 1
  sw   t4, 20(s0)
  lw   t5, 20(s0)
  bne  t5, t4, test_fail

  li   t6, 0
  addi t6, t6, 0x11
  sb   t6, 24(s0)
  addi t6, t6, 0x11
  sb   t6, 25(s0)
  addi t6, t6, 0x11
  sb   t6, 26(s0)
  addi t6, t6, 0x11
  sb   t6, 27(s0)
  lw   t0, 24(s0)
  li   t1, 0x44332211
  bne  t0, t1, test_fail

  li   t0, 16
load_store_loop:
  lw   t1, 8(s0)
  add  t2, t1, t0
  sw   t2, 28(s0)
  lw   t3, 28(s0)
  bne  t3, t2, test_fail
  addi t0, t0, -1
  bne  t0, zero, load_store_loop

  j test_pass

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
