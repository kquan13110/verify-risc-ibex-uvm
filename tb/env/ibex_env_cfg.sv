class ibex_env_cfg extends uvm_object;
  ibex_mem_agent_cfg imem_cfg;
  ibex_mem_agent_cfg dmem_cfg;
  ibex_ctrl_agent_cfg ctrl_cfg;
  ibex_irq_agent_cfg irq_cfg;
  ibex_rvfi_agent_cfg rvfi_cfg;
  ibex_sparse_mem mem;

  string binary_path;
  string cosim_log_path = "spike_cosim.log";
  string isa_string = "rv32imc";
  bit enable_cosim = 1'b1;
  bit [31:0] boot_addr = 32'h8000_0000;
  bit [31:0] start_pc = 32'h8000_0080;
  bit [31:0] start_mtvec = 32'h8000_0001;
  bit [31:0] signature_addr = 32'h8fff_fffc;
  bit [31:0] dm_start_addr = 32'h1a11_0000;
  bit [31:0] dm_end_addr = 32'h1a11_0fff;
  bit [31:0] pmp_num_regions = 0;
  bit [31:0] pmp_granularity = 0;
  bit [31:0] mhpm_counter_num = 0;
  bit secure_ibex = 0;
  bit icache = 0;
  longint unsigned max_cycles = 200000;
  int unsigned drain_cycles = 20;

  `uvm_object_utils_begin(ibex_env_cfg)
    `uvm_field_string(binary_path, UVM_DEFAULT)
    `uvm_field_string(cosim_log_path, UVM_DEFAULT)
    `uvm_field_string(isa_string, UVM_DEFAULT)
    `uvm_field_int(enable_cosim, UVM_DEFAULT)
    `uvm_field_int(boot_addr, UVM_HEX)
    `uvm_field_int(start_pc, UVM_HEX)
    `uvm_field_int(start_mtvec, UVM_HEX)
    `uvm_field_int(signature_addr, UVM_HEX)
    `uvm_field_int(max_cycles, UVM_DEC)
    `uvm_field_int(drain_cycles, UVM_DEC)
  `uvm_object_utils_end

  function new(string name = "ibex_env_cfg");
    super.new(name);
    imem_cfg = ibex_mem_agent_cfg::type_id::create("imem_cfg");
    dmem_cfg = ibex_mem_agent_cfg::type_id::create("dmem_cfg");
    ctrl_cfg = ibex_ctrl_agent_cfg::type_id::create("ctrl_cfg");
    irq_cfg = ibex_irq_agent_cfg::type_id::create("irq_cfg");
    rvfi_cfg = ibex_rvfi_agent_cfg::type_id::create("rvfi_cfg");
    mem = ibex_sparse_mem::type_id::create("shared_mem");
    imem_cfg.mem = mem;
    dmem_cfg.mem = mem;
    imem_cfg.is_instr = 1'b1;
    dmem_cfg.is_instr = 1'b0;
  endfunction
endclass
