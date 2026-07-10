  .section .vectors, "ax"
  .option norvc
  j trap_handler
  .org 0x80

  .globl _start
_start:
  li   s0, 0
  li   t0, 5
  li   t1, 5
  beq  t0, t1, beq_taken
  addi s0, s0, 99
beq_taken:
  bne  t0, t1, test_fail
  li   t1, 7
  bne  t0, t1, bne_taken
  j    test_fail
bne_taken:
  blt  t0, t1, blt_taken
  j    test_fail
blt_taken:
  bge  t1, t0, bge_taken
  j    test_fail
bge_taken:
  bltu t0, t1, bltu_taken
  j    test_fail
bltu_taken:
  bgeu t1, t0, bgeu_taken
  j    test_fail
bgeu_taken:
  li   t2, 4
loop:
  addi t2, t2, -1
  bne  t2, zero, loop

  jal  ra, jal_target
  j    test_fail
jal_return:
  la   t0, jalr_target
  ori  t0, t0, 1
  jalr ra, 0(t0)
  j    test_fail

jal_target:
  addi s0, s0, 1
  j    jal_return

jalr_target:
  addi s0, s0, 1
  li   t0, 2
  bne  s0, t0, test_fail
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
