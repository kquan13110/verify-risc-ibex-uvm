  .section .vectors, "ax"
  .option norvc
  j trap_handler
  .org 0x80

  .globl _start
_start:
  la   t0, trap_handler
  csrw mtvec, t0

  li   t0, 0x8
  csrrw t1, mscratch, t0
  csrr  t2, mscratch
  bne   t2, t0, test_fail
  li    t0, 0x3
  csrrs t1, mscratch, t0
  csrr  t2, mscratch
  li    t3, 0xb
  bne   t2, t3, test_fail
  li    t0, 0x2
  csrrc t1, mscratch, t0
  csrr  t2, mscratch
  li    t3, 0x9
  bne   t2, t3, test_fail
  csrrwi t1, mscratch, 4
  csrr   t2, mscratch
  li     t3, 4
  bne    t2, t3, test_fail
  csrrsi t1, mscratch, 1
  csrr   t2, mscratch
  li     t3, 5
  bne    t2, t3, test_fail
  csrrci t1, mscratch, 4
  csrr   t2, mscratch
  li     t3, 1
  bne    t2, t3, test_fail

  csrr t0, mcycle
  csrr t1, minstret

  la   t0, after_mret
  csrw mepc, t0
  mret
  j    test_fail
after_mret:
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
