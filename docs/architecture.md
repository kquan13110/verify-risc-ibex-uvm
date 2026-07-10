# Kiến trúc UVM cho lowRISC Ibex

## Phạm vi

Target ban đầu là cấu hình Ibex `small`: RV32IMC, register file FF, không ICache,
không PMP và không SecureIbex. RTL được lấy từ revision `022f0840` trong
`../ibex_verify/ibex`. Testbench không phụ thuộc các UVM package dưới
`ibex/dv/uvm/core_ibex`.

## Hierarchy

```text
ibex_base_test
└── ibex_env
    ├── imem_agent (active)
    │   ├── ibex_mem_sequencer
    │   ├── ibex_mem_driver
    │   └── ibex_mem_monitor
    ├── dmem_agent (active)
    │   ├── ibex_mem_sequencer
    │   ├── ibex_mem_driver
    │   └── ibex_mem_monitor
    ├── ctrl_agent (active)
    │   ├── ibex_ctrl_sequencer
    │   ├── ibex_ctrl_driver
    │   └── ibex_ctrl_monitor
    ├── irq_agent (active)
    │   ├── ibex_irq_sequencer
    │   ├── ibex_irq_driver
    │   └── ibex_irq_monitor
    ├── rvfi_agent (passive)
    │   └── ibex_rvfi_monitor
    ├── ibex_virtual_sequencer
    ├── ibex_spike_scoreboard
    └── ibex_coverage_collector
```

## Luồng kiểm tra

```text
RISC-V DV -> assembly -> GCC/objcopy -> flat binary
                                             |
                          +------------------+------------------+
                          |                                     |
                    sparse memory                         Spike memory
                          |                                     |
                Ibex imem/dmem agents              lowRISC Spike cosim API
                          |                                     ^
                          +-> completed dmem transactions ------+
Ibex RVFI -> RVFI monitor -> per-retired-instruction scoreboard-+
```

Scoreboard thông báo data access đã hoàn tất cho Spike trước khi xử lý RVFI retire.
RVFI monitor lấy mẫu trễ hơn memory monitor một delta ổn định để tránh race trong
cùng chu kỳ. Binary được nạp độc lập vào sparse memory và Spike memory từ cùng một
file, tại `boot_addr` cấu hình qua `uvm_config_db`.

## Interface-to-agent mapping

| DUT interface | UVM agent | Mode | Trách nhiệm |
|---|---|---|---|
| Instruction req/gnt/rvalid | `imem_agent` | Active/reactive | Grant, response latency, instruction data, bus errors |
| Data req/gnt/rvalid/write | `dmem_agent` | Active/reactive | Load/store response, byte enables, shared-memory coherence |
| Reset/fetch/debug/scramble control | `ctrl_agent` | Active | Power-on reset, in-operation reset, debug/control defaults |
| IRQ software/timer/external/fast/NMI | `irq_agent` | Active | Directed và randomized interrupt pulses |
| RVFI + Ibex RVFI extensions | `rvfi_agent` | Passive | Capture architectural retirement stream for Spike/checking |

## Reference model và scoreboard

`ibex_spike_scoreboard` dùng C++ `SpikeCosim` API của lowRISC thay vì so sánh text
trace sau mô phỏng. Mỗi RVFI item cung cấp PC, destination register, trap và extended
interrupt/cycle state. Mỗi data-memory item cung cấp address, data, byte-enable và
error. Mismatch tạo `UVM_FATAL` kèm toàn bộ lỗi từ Spike.

## Cấu hình

Không component nào chứa đường dẫn test hay timing cố định. `ibex_env_cfg` và các
agent config nhận từ `uvm_config_db`; plusarg chỉ được đọc tại base test rồi chuyển
thành config object. Các giá trị mặc định có thể override gồm binary, boot address,
signature address, timeout, grant delay, response delay, Spike ISA và log path.

