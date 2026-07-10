  .section .vectors, "ax"
  .option norvc
  j trap_handler
  .org 0x80

  .globl _start
_start:
  li   s0, 0x80009000
  li   t0, 64
debug_safe_loop:
  addi t1, t0, 9
  sw   t1, 0(s0)
  lw   t2, 0(s0)
  bne  t2, t1, test_fail
  addi t0, t0, -1
  bne  t0, zero, debug_safe_loop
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
