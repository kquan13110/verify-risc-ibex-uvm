  .section .vectors, "ax"
  .option norvc
  j trap_handler
  .org 0x80

  .globl _start
_start:
  li   s0, 0x80003000
  li   t0, 0
  sw   t0, 0(s0)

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
  lbu  t2, 1(s0)
  bne  t2, t1, test_fail
  li   t1, 0xaa
  sb   t1, 2(s0)
  lbu  t2, 2(s0)
  bne  t2, t1, test_fail
  li   t1, 0x55
  sb   t1, 3(s0)
  lbu  t2, 3(s0)
  bne  t2, t1, test_fail

  li   t1, 0x8001
  sh   t1, 0(s0)
  lh   t2, 0(s0)
  li   t3, -32767
  bne  t2, t3, test_fail
  lhu  t2, 0(s0)
  bne  t2, t1, test_fail

  li   t1, 0x1234
  sh   t1, 2(s0)
  lhu  t2, 2(s0)
  bne  t2, t1, test_fail

  li   t1, 0xdeadbeef
  sw   t1, 4(s0)
  lw   t2, 4(s0)
  bne  t2, t1, test_fail

  li   t1, 0x44332211
  sw   t1, 8(s0)
  lbu  t2, 8(s0)
  li   t3, 0x11
  bne  t2, t3, test_fail
  lbu  t2, 9(s0)
  li   t3, 0x22
  bne  t2, t3, test_fail
  lbu  t2, 10(s0)
  li   t3, 0x33
  bne  t2, t3, test_fail
  lbu  t2, 11(s0)
  li   t3, 0x44
  bne  t2, t3, test_fail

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
