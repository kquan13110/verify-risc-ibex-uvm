  .section .vectors, "ax"
  .option norvc
  j trap_handler
  .org 0x80

  .globl _start
_start:
  la   t0, trap_handler
  csrw mtvec, t0
  la   s0, expected_causes
  la   s1, expected_pcs
  li   s2, 0
  li   s3, 0x80004500

illegal_zero:
  .word 0x00000000
after_illegal_zero:
illegal_ones:
  .word 0xffffffff
after_illegal_ones:
illegal_csr:
  csrr t0, 0xfff
after_illegal_csr:
ecall_case:
  ecall
after_ecall:
ebreak_case:
  ebreak
after_ebreak:
  li   t0, 5
  bne  s2, t0, test_fail
  j    test_pass

trap_handler:
  csrr t0, mcause
  lw   t1, 0(s0)
  bne  t0, t1, test_fail

  csrr t2, mepc
  lw   t3, 0(s1)
  bne  t2, t3, test_fail

  csrr t4, mtval
  sw   t4, 0(s3)
  addi s3, s3, 4

  addi t2, t2, 4
  csrw mepc, t2
  addi s0, s0, 4
  addi s1, s1, 4
  addi s2, s2, 1
  mret

  .align 2
expected_causes:
  .word 2
  .word 2
  .word 2
  .word 11
  .word 3

expected_pcs:
  .word illegal_zero
  .word illegal_ones
  .word illegal_csr
  .word ecall_case
  .word ebreak_case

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
