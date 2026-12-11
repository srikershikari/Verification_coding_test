class switch_driver extends uvm_driver #(switch_seq_item);
  `uvm_component_utils(switch_driver)

  switch_drv_vif_t vif;

  function new(string name, uvm_component parent);
    super.new(name, parent);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    if (!uvm_config_db#(switch_drv_vif_t)::get(this, "", "vif", vif))
      `uvm_fatal("NOVIF", "Virtual interface not set for driver")
  endfunction

  task run_phase(uvm_phase phase);
    forever begin
      seq_item_port.get_next_item(req);
      @(vif.drv_cb);
      vif.drv_cb.rst  <= req.rst;
      vif.drv_cb.vld  <= req.vld;
      vif.drv_cb.addr <= req.addr;
      vif.drv_cb.data <= req.data;
      `uvm_info("DRV", $sformatf("rst=%0b vld=%0b addr=%0d data=0x%0h",
                req.rst, req.vld, req.addr, req.data), UVM_HIGH)
      seq_item_port.item_done();
    end
  endtask
endclass
