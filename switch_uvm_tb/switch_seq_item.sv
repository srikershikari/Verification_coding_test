class switch_seq_item extends uvm_sequence_item;

  // Inputs
  rand bit                  rst;
  rand bit                  vld;
  rand bit [ADDR_WIDTH-1:0] addr;
  rand bit [DATA_WIDTH-1:0] data;

  // Outputs (filled by the monitor; logic so that X/Z is not hidden)
  logic [ADDR_WIDTH-1:0] addr_a;
  logic [DATA_WIDTH-1:0] data_a;
  logic [ADDR_WIDTH-1:0] addr_b;
  logic [DATA_WIDTH-1:0] data_b;

  `uvm_object_utils_begin(switch_seq_item)
    `uvm_field_int(rst,    UVM_ALL_ON)
    `uvm_field_int(vld,    UVM_ALL_ON)
    `uvm_field_int(addr,   UVM_ALL_ON)
    `uvm_field_int(data,   UVM_ALL_ON)
    `uvm_field_int(addr_a, UVM_ALL_ON)
    `uvm_field_int(data_a, UVM_ALL_ON)
    `uvm_field_int(addr_b, UVM_ALL_ON)
    `uvm_field_int(data_b, UVM_ALL_ON)
  `uvm_object_utils_end

  function new(string name = "switch_seq_item");
    super.new(name);
  endfunction

endclass
