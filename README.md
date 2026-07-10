# Standalone Ibex UVM verification environment

Môi trường này kiểm chứng RTL `lowRISC/ibex` bằng UVM SystemVerilog tự xây dựng. Cây
`../ibex_verify/ibex` chỉ được dùng làm nguồn RTL, RISC-V DV target và lowRISC Spike
co-simulation C++ API; không sử dụng lại UVM environment/agent/test của Ibex.

Các thành phần chính:

- UVM 1.2 chạy trên Questa 2021.2.
- Hai reactive memory agent cho instruction/data bus, dùng chung sparse memory model.
- Control/reset agent, IRQ agent và RVFI passive agent.
- Scoreboard lockstep với Spike ISS qua DPI-C.
- RISC-V DV tạo constrained-random assembly; GNU RISC-V GCC tạo flat binary.
- SVA protocol checkers và functional/code coverage.

Xem `docs/architecture.md`, `docs/vplan.md`, `docs/functional_coverage_guide.md`
và `make help` để biết cấu trúc, coverage và cách chạy.
