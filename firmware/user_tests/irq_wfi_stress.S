  .section .vectors, "ax"
  .option norvc
  j trap_handler
  .org 0x0c
  j trap_handler
  .org 0x80

  .globl _start
_start:
  la   t0, trap_handler
  csrw mtvec, t0
  li   t0, 0x8
  csrs mstatus, t0
  li   t0, 0x8
  csrs mie, t0
  li   s0, 0
  li   s1, 10000

wait_irq:
  wfi
  bne  s0, zero, irq_done
  addi s1, s1, -1
  bne  s1, zero, wait_irq
  j    test_fail

irq_done:
  li   t0, 1
  bne  s0, t0, test_fail
  j    test_pass

trap_handler:
  csrr t0, mcause
  li   t1, 0x80000003
  bne  t0, t1, test_fail
  addi s0, s0, 1
  li   t2, 0x8
  csrc mie, t2
  csrr t3, mepc
  csrw mepc, t3
  mret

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
