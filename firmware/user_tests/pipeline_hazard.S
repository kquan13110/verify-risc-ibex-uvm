  .section .vectors, "ax"
  .option norvc
  j trap_handler
  .org 0x80

  .globl _start
_start:
  li   s0, 0x80004000
  addi t0, zero, 1
  addi t1, t0, 2
  add  t2, t1, t0
  li   t3, 4
  bne  t2, t3, test_fail

  li   t4, 0x12345678
  sw   t4, 0(s0)
  lw   t5, 0(s0)
  addi t6, t5, 1
  li   t3, 0x12345679
  bne  t6, t3, test_fail

  addi t0, zero, 3
  addi t0, t0, 4
  addi t0, t0, 5
  li   t1, 12
  bne  t0, t1, test_fail

  sw   t0, 4(s0)
  lw   t2, 4(s0)
  bne  t2, t0, test_fail
  addi t3, t2, -12
  beq  t3, zero, branch_ok
  sw   t3, 8(s0)
  j    test_fail
branch_ok:
  lw   t4, 8(s0)
  bne  t4, zero, test_fail
  li   t5, 3
loop:
  addi t5, t5, -1
  bne  t5, zero, loop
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
