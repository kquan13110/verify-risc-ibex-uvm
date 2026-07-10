  .section .vectors, "ax"
  .option norvc
  j trap_handler
  .org 0x80

  .globl _start
_start:
  li   s0, 0x80008000
  li   s1, 128
  li   s2, 0

reset_activity_loop:
  add  t0, s1, s2
  sw   t0, 0(s0)
  lw   t1, 0(s0)
  bne  t1, t0, test_fail
  addi s2, s2, 1
  addi s1, s1, -1
  bne  s1, zero, reset_activity_loop

  li   t0, 0x11223344
  sw   t0, 4(s0)
  lw   t1, 4(s0)
  bne  t1, t0, test_fail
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
