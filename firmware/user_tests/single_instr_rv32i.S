  .section .vectors, "ax"
  .option norvc
  j trap_handler
  .org 0x80

  .globl _start
_start:
  li   s0, 0x80002000

  li   t0, 7
  li   t1, 5
  add  t2, t0, t1
  li   t3, 12
  bne  t2, t3, test_fail
  sub  t2, t0, t1
  li   t3, 2
  bne  t2, t3, test_fail
  sll  t2, t1, t3
  li   t4, 20
  bne  t2, t4, test_fail
  slt  t2, t1, t0
  li   t4, 1
  bne  t2, t4, test_fail
  sltu t2, t1, t0
  bne  t2, t4, test_fail
  xor  t2, t0, t1
  li   t4, 2
  bne  t2, t4, test_fail
  srl  t2, t0, t4
  li   t5, 1
  bne  t2, t5, test_fail
  li   t2, -8
  sra  t2, t2, t5
  li   t5, -4
  bne  t2, t5, test_fail
  or   t2, t0, t1
  li   t5, 7
  bne  t2, t5, test_fail
  and  t2, t0, t1
  li   t5, 5
  bne  t2, t5, test_fail

  addi t2, zero, -3
  li   t5, -3
  bne  t2, t5, test_fail
  slti t3, t2, 0
  li   t4, 1
  bne  t3, t4, test_fail
  sltiu t3, t2, 1
  li   t4, 0
  bne  t3, t4, test_fail
  xori t3, t0, 3
  li   t4, 4
  bne  t3, t4, test_fail
  ori  t3, zero, 0x55
  li   t4, 0x55
  bne  t3, t4, test_fail
  andi t3, t4, 0xf
  li   t5, 5
  bne  t3, t5, test_fail
  slli t3, t5, 3
  li   t4, 40
  bne  t3, t4, test_fail
  srli t3, t4, 3
  bne  t3, t5, test_fail
  li   t3, -16
  srai t3, t3, 2
  li   t4, -4
  bne  t3, t4, test_fail

  lui  t0, 0x12345
  li   t1, 0x12345000
  bne  t0, t1, test_fail
1:
  auipc t0, 0
  jal   t1, 2f
2:
  addi  t0, t0, 8
  bne   t0, t1, test_fail

  li   t0, 0x807f40aa
  sw   t0, 0(s0)
  lb   t1, 0(s0)
  li   t2, -86
  bne  t1, t2, test_fail
  lbu  t1, 0(s0)
  li   t2, 0xaa
  bne  t1, t2, test_fail
  lh   t1, 0(s0)
  li   t2, 0x40aa
  bne  t1, t2, test_fail
  lhu  t1, 2(s0)
  li   t2, 0x807f
  bne  t1, t2, test_fail
  lw   t1, 0(s0)
  bne  t1, t0, test_fail
  li   t2, 0x11
  sb   t2, 1(s0)
  lbu  t3, 1(s0)
  bne  t3, t2, test_fail
  li   t2, 0x2233
  sh   t2, 2(s0)
  lhu  t3, 2(s0)
  bne  t3, t2, test_fail

  li   t0, 3
  li   t1, 3
  beq  t0, t1, 3f
  j    test_fail
3:
  bne  t0, t1, test_fail
  li   t1, 4
  blt  t0, t1, 4f
  j    test_fail
4:
  bge  t1, t0, 5f
  j    test_fail
5:
  bltu t0, t1, 6f
  j    test_fail
6:
  bgeu t1, t0, 7f
  j    test_fail
7:
  jal  ra, 8f
  j    test_fail
8:
  la   t0, 9f
  ori  t0, t0, 1
  jalr ra, 0(t0)
  j    test_fail
9:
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
