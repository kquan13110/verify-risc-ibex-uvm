  .section .vectors, "ax"
  .option norvc
  j trap_handler
  .org 0x80

  .globl _start
_start:
  la   t0, trap_handler
  csrw mtvec, t0
  la   s0, expected_causes
  li   s1, 0

illegal_case:
  .word 0x00000000
after_illegal:
  ecall
after_ecall:
  ebreak
after_ebreak:
  li   t0, 3
  bne  s1, t0, test_fail
  j    test_pass

trap_handler:
  csrr t0, mcause
  lw   t1, 0(s0)
  bne  t0, t1, test_fail
  csrr t2, mepc
  addi t2, t2, 4
  csrw mepc, t2
  addi s0, s0, 4
  addi s1, s1, 1
  mret

  .align 2
expected_causes:
  .word 2
  .word 11
  .word 3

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
