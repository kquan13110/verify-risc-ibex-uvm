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
  la   s3, trap_signature

illegal_zero:
  .word 0x00000000
after_illegal_zero:
other_system:
  .word 0x7b100073
after_other_system:
illegal_csr:
  csrr t0, 0xfff
after_illegal_csr:
ecall_case:
  ecall
after_ecall:
ebreak_case:
  ebreak
after_ebreak:
  j    verify_after_traps

  .org 0x100
trap_handler:
  csrr t0, mcause
  lw   t1, 0(s0)
  bne  t0, t1, test_fail
  sw   t0, 0(s3)

  csrr t2, mepc
  lw   t3, 0(s1)
  bne  t2, t3, test_fail
  sw   t2, 4(s3)

  csrr t4, mtval
  sw   t4, 8(s3)

  addi t2, t2, 4
  csrw mepc, t2
  addi s0, s0, 4
  addi s1, s1, 4
  addi s2, s2, 1
  addi s3, s3, 12
  mret

verify_after_traps:
  li   t0, 5
  bne  s2, t0, test_fail

  la   t0, trap_signature
  lw   t1, 0(t0)
  li   t2, 2
  bne  t1, t2, test_fail
  lw   t1, 12(t0)
  li   t2, 2
  bne  t1, t2, test_fail
  lw   t1, 36(t0)
  li   t2, 11
  bne  t1, t2, test_fail
  lw   t1, 48(t0)
  li   t2, 3
  bne  t1, t2, test_fail

  j    test_pass

  .align 2
expected_causes:
  .word 2
  .word 2
  .word 2
  .word 11
  .word 3

expected_pcs:
  .word illegal_zero
  .word other_system
  .word illegal_csr
  .word ecall_case
  .word ebreak_case

  .section .bss, "aw", @nobits
  .align 2
trap_signature:
  .space 64

  .section .text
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
