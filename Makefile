ROOT := $(abspath .)
IBEX_ROOT ?= /home/quan/work/ibex
LOWRISC_IP_DIR ?= $(IBEX_ROOT)/vendor/lowrisc_ip
TB_ROOT := $(ROOT)
QUESTA_UVM_HOME ?= /opt/questasim/questasim/uvm-1.2
QUESTA_INC ?= /opt/questasim/questasim/include
RISCV_GCC ?= /usr/bin/riscv64-unknown-elf-gcc
RISCV_OBJCOPY ?= /usr/bin/riscv64-unknown-elf-objcopy
RVDV_PYTHON ?= $(IBEX_ROOT)/.venv/bin/python
PKG_CONFIG_PATH ?= /opt/spike-cosim/lib/pkgconfig
SPIKE_BIN ?= /opt/riscv-spike/bin/spike

BUILD := $(ROOT)/build
WORK := $(BUILD)/work
DPI_BUILD := $(BUILD)/dpi
FW_BUILD := $(BUILD)/firmware
TEST ?= ibex_smoke_test
UVM_TEST ?= $(TEST)
SEED ?= 1
BIN ?= $(FW_BUILD)/smoke.bin
LOG ?= $(BUILD)/logs/$(TEST)_$(SEED).log
UCDB ?= $(BUILD)/coverage/$(TEST)_$(SEED).ucdb

export IBEX_ROOT LOWRISC_IP_DIR TB_ROOT PKG_CONFIG_PATH

.PHONY: help env firmware dpi compile run smoke random random-regression random-regression-20 coverage-report \
	single-instr exception-illegal lsu-corner branch-jump csr-priv interrupt-debug \
	pipeline-hazard user-plan-smoke user-plan-full lsu-stress exception-stress \
	irq-wfi-stress debug-stress reset-active-stress coverage-closure-smoke \
	coverage-closure-full trap-csr-stress mem-error-stress lsu-latency-stress \
	reset-recovery-stress debug-entry-stress coverage-closure-plus \
	coverage-closure-experimental clean

help:
	@echo "make smoke                         Build and run directed smoke + Spike"
	@echo "make run TEST=<uvm_test> BIN=<bin> SEED=<n>"
	@echo "make random RVDV_TEST=<name> SEED=<n>"
	@echo "make random-regression RVDV_TEST=<name> SEED=<first> RVDV_SEEDS=10"
	@echo "make random-regression-20          Run 20 configured RISC-V DV random tests"
	@echo "make compile                       Compile standalone UVM and Ibex RTL"
	@echo "make coverage-report               Merge generated UCDBs and write reports"
	@echo "make single-instr                  Run directed single-instruction firmware"
	@echo "make exception-illegal             Run directed exception/illegal firmware"
	@echo "make lsu-corner                    Run directed LSU corner firmware"
	@echo "make branch-jump                   Run directed branch/jump firmware"
	@echo "make csr-priv                      Run directed CSR/privileged firmware"
	@echo "make interrupt-debug               Run directed interrupt/debug firmware"
	@echo "make pipeline-hazard               Run directed pipeline/hazard firmware"
	@echo "make user-plan-smoke               Run all 7 directed user-plan tests"
	@echo "make lsu-stress                    Run coverage-closure LSU stress firmware"
	@echo "make exception-stress              Run coverage-closure exception stress firmware"
	@echo "make irq-wfi-stress                Run coverage-closure IRQ/WFI stress firmware"
	@echo "make coverage-closure-smoke        Run stable coverage-closure stress tests"
	@echo "make coverage-closure-full         Run user-plan-full plus stable closure stress tests"
	@echo "make trap-csr-stress               Run pass2 trap/CSR exception stress firmware"
	@echo "make mem-error-stress              Run pass2 targeted memory error stress firmware"
	@echo "make lsu-latency-stress            Run pass2 LSU latency stress firmware"
	@echo "make reset-recovery-stress         Run pass2 reset recovery stress firmware"
	@echo "make debug-entry-stress            Run experimental debug entry stress firmware"
	@echo "make coverage-closure-plus         Run full closure plus pass2 stable stress tests"
	@echo "make coverage-closure-experimental Run reset/debug experimental stress tests"

env:
	@test -d "$(IBEX_ROOT)/rtl"
	@command -v vlog >/dev/null
	@command -v vsim >/dev/null
	@test -x "$(RISCV_GCC)"
	@test -x "$(SPIKE_BIN)"

$(FW_BUILD)/smoke.elf: firmware/smoke.S firmware/link.ld
	@mkdir -p $(FW_BUILD)
	$(RISCV_GCC) -march=rv32imc -mabi=ilp32 -nostdlib -nostartfiles \
	  -Wl,--no-relax -T firmware/link.ld -o $@ $<

$(FW_BUILD)/smoke.bin: $(FW_BUILD)/smoke.elf
	$(RISCV_OBJCOPY) -O binary $< $@

firmware: $(FW_BUILD)/smoke.bin

$(FW_BUILD)/%.elf: firmware/user_tests/%.S firmware/link.ld
	@mkdir -p $(FW_BUILD)
	$(RISCV_GCC) -march=rv32imc -mabi=ilp32 -nostdlib -nostartfiles \
	  -Wl,--no-relax -T firmware/link.ld -o $@ $<

$(FW_BUILD)/%.bin: $(FW_BUILD)/%.elf
	$(RISCV_OBJCOPY) -O binary $< $@

$(DPI_BUILD)/libibex_spike.so: tb/dpi/ibex_spike_dpi.cc Makefile
	@mkdir -p $(DPI_BUILD)
	g++ -std=c++17 -fPIC -O2 -I$(QUESTA_INC) -I$(IBEX_ROOT)/dv/cosim \
	  $$(pkg-config --cflags riscv-riscv riscv-disasm riscv-fesvr) \
	  -c tb/dpi/ibex_spike_dpi.cc -o $(DPI_BUILD)/ibex_spike_dpi.o
	g++ -std=c++17 -fPIC -O2 -I$(QUESTA_INC) -I$(IBEX_ROOT)/dv/cosim \
	  $$(pkg-config --cflags riscv-riscv riscv-disasm riscv-fesvr) \
	  -c $(IBEX_ROOT)/dv/cosim/cosim_dpi.cc -o $(DPI_BUILD)/cosim_dpi.o
	g++ -std=c++17 -fPIC -O2 -I$(QUESTA_INC) -I$(IBEX_ROOT)/dv/cosim \
	  $$(pkg-config --cflags riscv-riscv riscv-disasm riscv-fesvr) \
	  -c $(IBEX_ROOT)/dv/cosim/spike_cosim.cc -o $(DPI_BUILD)/spike_cosim.o
	g++ -shared -static-libstdc++ -static-libgcc -o $@ \
	  $(DPI_BUILD)/ibex_spike_dpi.o $(DPI_BUILD)/cosim_dpi.o \
	  $(DPI_BUILD)/spike_cosim.o $$(pkg-config --libs riscv-riscv riscv-disasm riscv-fesvr)

dpi: $(DPI_BUILD)/libibex_spike.so

compile: env dpi
	@mkdir -p $(BUILD)
	@cd $(BUILD) && vmap -c >/dev/null
	@cd $(BUILD) && test -d work || vlib work
	@cd $(BUILD) && vmap mtiUvm $(QUESTA_UVM_HOME) >/dev/null
	cd $(BUILD) && { \
	  vlog -64 -work work -L mtiUvm -sv -mfcu -cuname ibex_uvm_cu \
	    +define+RVFI +define+UVM +define+UVM_REGEX_NO_DPI +cover=sbecft \
	    -suppress 2583,13314,13361 \
	    -timescale 1ns/1ps -f $(ROOT)/filelists/rtl.f -f $(ROOT)/filelists/tb.f \
	    -l $(BUILD)/compile.log; \
	  rc=$$?; \
	  if [ $$rc -ne 0 ] && grep -q "Errors: 0," $(BUILD)/compile.log; then \
	    echo "[WARN] vlog returned $$rc but compile.log reports Errors: 0; continuing"; \
	  else \
	    exit $$rc; \
	  fi; \
	}

run: compile
	@mkdir -p $(dir $(LOG)) $(dir $(UCDB))
	cd $(BUILD) && vsim -64 -c -modelsimini modelsim.ini -L mtiUvm -coverage \
	  -dpicpppath /usr/bin/gcc -suppress 13408 \
	  -sv_lib $(DPI_BUILD)/libibex_spike work.ibex_tb_top \
	  -sv_seed $(SEED) +UVM_TESTNAME=$(UVM_TEST) +UVM_VERBOSITY=UVM_LOW \
	  +bin=$(abspath $(BIN)) +cosim_log=$(BUILD)/logs/spike_$(TEST)_$(SEED).log \
	  -l $(abspath $(LOG)) \
	  -do "coverage save -onexit $(abspath $(UCDB)); run -all; quit -f"
	@! grep -Eq "UVM_(FATAL|ERROR) *: *[1-9]|\\*\\* (Error|Fatal):" $(LOG)

smoke: firmware run

single-instr: $(FW_BUILD)/single_instr_rv32i.bin
	$(MAKE) run TEST=single_instr UVM_TEST=ibex_single_instr_test SEED=$(SEED) \
	  BIN=$(FW_BUILD)/single_instr_rv32i.bin \
	  LOG=$(BUILD)/logs/single_instr_$(SEED).log \
	  UCDB=$(BUILD)/coverage/single_instr_$(SEED).ucdb

exception-illegal: $(FW_BUILD)/exception_illegal.bin
	$(MAKE) run TEST=exception_illegal UVM_TEST=ibex_exception_illegal_test SEED=$(SEED) \
	  BIN=$(FW_BUILD)/exception_illegal.bin \
	  LOG=$(BUILD)/logs/exception_illegal_$(SEED).log \
	  UCDB=$(BUILD)/coverage/exception_illegal_$(SEED).ucdb

lsu-corner: $(FW_BUILD)/lsu_corner.bin
	$(MAKE) run TEST=lsu_corner UVM_TEST=ibex_lsu_corner_test SEED=$(SEED) \
	  BIN=$(FW_BUILD)/lsu_corner.bin \
	  LOG=$(BUILD)/logs/lsu_corner_$(SEED).log \
	  UCDB=$(BUILD)/coverage/lsu_corner_$(SEED).ucdb

branch-jump: $(FW_BUILD)/branch_jump_corner.bin
	$(MAKE) run TEST=branch_jump UVM_TEST=ibex_branch_jump_test SEED=$(SEED) \
	  BIN=$(FW_BUILD)/branch_jump_corner.bin \
	  LOG=$(BUILD)/logs/branch_jump_$(SEED).log \
	  UCDB=$(BUILD)/coverage/branch_jump_$(SEED).ucdb

csr-priv: $(FW_BUILD)/csr_privileged.bin
	$(MAKE) run TEST=csr_priv UVM_TEST=ibex_csr_priv_test SEED=$(SEED) \
	  BIN=$(FW_BUILD)/csr_privileged.bin \
	  LOG=$(BUILD)/logs/csr_priv_$(SEED).log \
	  UCDB=$(BUILD)/coverage/csr_priv_$(SEED).ucdb

interrupt-debug: $(FW_BUILD)/interrupt_debug.bin
	$(MAKE) run TEST=interrupt_debug UVM_TEST=ibex_interrupt_debug_test SEED=$(SEED) \
	  BIN=$(FW_BUILD)/interrupt_debug.bin \
	  LOG=$(BUILD)/logs/interrupt_debug_$(SEED).log \
	  UCDB=$(BUILD)/coverage/interrupt_debug_$(SEED).ucdb

pipeline-hazard: $(FW_BUILD)/pipeline_hazard.bin
	$(MAKE) run TEST=pipeline_hazard UVM_TEST=ibex_pipeline_hazard_test SEED=$(SEED) \
	  BIN=$(FW_BUILD)/pipeline_hazard.bin \
	  LOG=$(BUILD)/logs/pipeline_hazard_$(SEED).log \
	  UCDB=$(BUILD)/coverage/pipeline_hazard_$(SEED).ucdb

lsu-stress: $(FW_BUILD)/lsu_stress.bin
	$(MAKE) run TEST=lsu_stress UVM_TEST=ibex_lsu_stress_test SEED=$(SEED) \
	  BIN=$(FW_BUILD)/lsu_stress.bin \
	  LOG=$(BUILD)/logs/lsu_stress_$(SEED).log \
	  UCDB=$(BUILD)/coverage/lsu_stress_$(SEED).ucdb

exception-stress: $(FW_BUILD)/exception_stress.bin
	$(MAKE) run TEST=exception_stress UVM_TEST=ibex_exception_stress_test SEED=$(SEED) \
	  BIN=$(FW_BUILD)/exception_stress.bin \
	  LOG=$(BUILD)/logs/exception_stress_$(SEED).log \
	  UCDB=$(BUILD)/coverage/exception_stress_$(SEED).ucdb

irq-wfi-stress: $(FW_BUILD)/irq_wfi_stress.bin
	$(MAKE) run TEST=irq_wfi_stress UVM_TEST=ibex_irq_wfi_stress_test SEED=$(SEED) \
	  BIN=$(FW_BUILD)/irq_wfi_stress.bin \
	  LOG=$(BUILD)/logs/irq_wfi_stress_$(SEED).log \
	  UCDB=$(BUILD)/coverage/irq_wfi_stress_$(SEED).ucdb

debug-stress: $(FW_BUILD)/debug_stress.bin
	$(MAKE) run TEST=debug_stress UVM_TEST=ibex_debug_stress_test SEED=$(SEED) \
	  BIN=$(FW_BUILD)/debug_stress.bin \
	  LOG=$(BUILD)/logs/debug_stress_$(SEED).log \
	  UCDB=$(BUILD)/coverage/debug_stress_$(SEED).ucdb

reset-active-stress: $(FW_BUILD)/reset_active_stress.bin
	$(MAKE) run TEST=reset_active_stress UVM_TEST=ibex_reset_active_stress_test SEED=$(SEED) \
	  BIN=$(FW_BUILD)/reset_active_stress.bin \
	  LOG=$(BUILD)/logs/reset_active_stress_$(SEED).log \
	  UCDB=$(BUILD)/coverage/reset_active_stress_$(SEED).ucdb

trap-csr-stress: $(FW_BUILD)/trap_csr_stress.bin
	$(MAKE) run TEST=trap_csr_stress UVM_TEST=ibex_trap_csr_stress_test SEED=$(SEED) \
	  BIN=$(FW_BUILD)/trap_csr_stress.bin \
	  LOG=$(BUILD)/logs/trap_csr_stress_$(SEED).log \
	  UCDB=$(BUILD)/coverage/trap_csr_stress_$(SEED).ucdb

mem-error-stress: $(FW_BUILD)/mem_error_stress.bin
	$(MAKE) run TEST=mem_error_stress UVM_TEST=ibex_mem_error_stress_test SEED=$(SEED) \
	  BIN=$(FW_BUILD)/mem_error_stress.bin \
	  LOG=$(BUILD)/logs/mem_error_stress_$(SEED).log \
	  UCDB=$(BUILD)/coverage/mem_error_stress_$(SEED).ucdb

lsu-latency-stress: $(FW_BUILD)/lsu_latency_stress.bin
	$(MAKE) run TEST=lsu_latency_stress UVM_TEST=ibex_lsu_latency_stress_test SEED=$(SEED) \
	  BIN=$(FW_BUILD)/lsu_latency_stress.bin \
	  LOG=$(BUILD)/logs/lsu_latency_stress_$(SEED).log \
	  UCDB=$(BUILD)/coverage/lsu_latency_stress_$(SEED).ucdb

reset-recovery-stress: $(FW_BUILD)/reset_recovery_stress.bin
	$(MAKE) run TEST=reset_recovery_stress UVM_TEST=ibex_reset_recovery_stress_test SEED=$(SEED) \
	  BIN=$(FW_BUILD)/reset_recovery_stress.bin \
	  LOG=$(BUILD)/logs/reset_recovery_stress_$(SEED).log \
	  UCDB=$(BUILD)/coverage/reset_recovery_stress_$(SEED).ucdb

debug-entry-stress: $(FW_BUILD)/debug_entry_stress.bin
	$(MAKE) run TEST=debug_entry_stress UVM_TEST=ibex_debug_entry_stress_test SEED=$(SEED) \
	  BIN=$(FW_BUILD)/debug_entry_stress.bin \
	  LOG=$(BUILD)/logs/debug_entry_stress_$(SEED).log \
	  UCDB=$(BUILD)/coverage/debug_entry_stress_$(SEED).ucdb

user-plan-smoke:
	$(MAKE) single-instr SEED=11
	$(MAKE) exception-illegal SEED=12
	$(MAKE) lsu-corner SEED=13
	$(MAKE) branch-jump SEED=14
	$(MAKE) csr-priv SEED=15
	$(MAKE) interrupt-debug SEED=16
	$(MAKE) pipeline-hazard SEED=17

user-plan-full: user-plan-smoke random-regression-20
	./scripts/user_plan/merge_user_plan_coverage.sh
	./scripts/user_plan/summarize_user_plan.sh > $(BUILD)/reports/user_plan/user_plan_run_summary.txt

coverage-closure-smoke:
	$(MAKE) lsu-stress SEED=31
	$(MAKE) exception-stress SEED=32
	$(MAKE) irq-wfi-stress SEED=33

coverage-closure-full: user-plan-full coverage-closure-smoke
	./scripts/user_plan/merge_user_plan_coverage.sh
	./scripts/user_plan/summarize_user_plan.sh > $(BUILD)/reports/user_plan/user_plan_run_summary.txt

coverage-closure-plus: coverage-closure-full
	$(MAKE) trap-csr-stress SEED=41
	$(MAKE) mem-error-stress SEED=42
	$(MAKE) lsu-latency-stress SEED=43
	$(MAKE) reset-recovery-stress SEED=44
	./scripts/user_plan/merge_user_plan_coverage.sh
	./scripts/user_plan/summarize_user_plan.sh > $(BUILD)/reports/user_plan/user_plan_run_summary.txt

coverage-closure-experimental:
	$(MAKE) debug-entry-stress SEED=45
	./scripts/user_plan/merge_user_plan_coverage.sh
	./scripts/user_plan/summarize_user_plan.sh > $(BUILD)/reports/user_plan/user_plan_run_summary.txt

RVDV_TEST ?= riscv_arithmetic_basic_test
RVDV_OUT := $(BUILD)/riscv_dv/$(RVDV_TEST)_$(SEED)
RVDV_RANDOM_TESTS ?= riscv_arithmetic_basic_test riscv_rand_instr_test riscv_jump_stress_test riscv_loop_test
RVDV_RANDOM_SEEDS_ARITH ?= 100 101 102 103 104
RVDV_RANDOM_SEEDS_RAND  ?= 200 201 202 203 204
RVDV_RANDOM_SEEDS_JUMP  ?= 300 301 302 303 304
RVDV_RANDOM_SEEDS_LOOP  ?= 400 401 402 403 404
random:
	$(RVDV_PYTHON) scripts/gen_riscv_dv.py --test $(RVDV_TEST) --seed $(SEED) \
	  --output $(RVDV_OUT) --out-bin $(RVDV_OUT)/test.bin --ibex-root $(IBEX_ROOT)
	$(MAKE) run TEST=random_$(RVDV_TEST) UVM_TEST=$(UVM_TEST) SEED=$(SEED) BIN=$(RVDV_OUT)/test.bin \
	  LOG=$(BUILD)/logs/random_$(RVDV_TEST)_$(SEED).log \
	  UCDB=$(BUILD)/coverage/random_$(RVDV_TEST)_$(SEED).ucdb

random-regression-20:
	RVDV_RANDOM_SEEDS_ARITH="$(RVDV_RANDOM_SEEDS_ARITH)" \
	RVDV_RANDOM_SEEDS_RAND="$(RVDV_RANDOM_SEEDS_RAND)" \
	RVDV_RANDOM_SEEDS_JUMP="$(RVDV_RANDOM_SEEDS_JUMP)" \
	RVDV_RANDOM_SEEDS_LOOP="$(RVDV_RANDOM_SEEDS_LOOP)" \
	./scripts/user_plan/run_random_regression.sh

RVDV_SEEDS ?= 10
random-regression: random-regression-20

coverage-report:
	@mkdir -p $(BUILD)/reports
	vcover merge -quiet $(BUILD)/coverage/merged.ucdb \
	  $(BUILD)/coverage/ibex_smoke_test_1.ucdb \
	  $(BUILD)/coverage/ibex_waitstate_test_2.ucdb \
	  $(BUILD)/coverage/ibex_reset_test_3.ucdb \
	  $(BUILD)/coverage/riscv_arithmetic_basic_test_*.ucdb
	vcover report -summary -codeAll -cvg -assert \
	  -output $(BUILD)/reports/coverage_summary.txt $(BUILD)/coverage/merged.ucdb
	vcover report -details -zeros -cvg \
	  -output $(BUILD)/reports/coverage_uncovered.txt $(BUILD)/coverage/merged.ucdb

clean:
	rm -rf $(BUILD)
