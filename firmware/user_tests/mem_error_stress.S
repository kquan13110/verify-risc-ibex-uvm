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
  la   s2, trap_signature
  la   s4, trap_signature
  li   s3, 0x80002000

store_fault_case:
  li   t0, 0x12345678
  sw   t0, 0(s3)
after_store_fault:
load_fault_case:
  lw   t1, 0(s3)
after_load_fault:
  j    verify_after_traps

  .org 0x100
trap_handler:
  csrr t0, mcause
  lw   t1, 0(s0)
  bne  t0, t1, test_fail
  sw   t0, 0(s2)

  csrr t2, mepc
  sw   t2, 4(s2)
  csrr t3, mtval
  sw   t3, 8(s2)

  addi t2, t2, 4
  csrw mepc, t2
  addi s0, s0, 4
  addi s1, s1, 1
  addi s2, s2, 12
  mret

verify_after_traps:
  li   t2, 0xa5a55a5a
  sw   t2, 4(s3)
  lw   t3, 4(s3)
  bne  t2, t3, test_fail

  li   t0, 2
  bne  s1, t0, test_fail
  lw   t1, 0(s4)
  li   t2, 7
  bne  t1, t2, test_fail
  lw   t1, 12(s4)
  li   t2, 5
  bne  t1, t2, test_fail
  j    test_pass

  .align 2
expected_causes:
  .word 7
  .word 5

  .section .bss, "aw", @nobits
  .align 2
trap_signature:
  .space 32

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
