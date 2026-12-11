class switch_monitor extends uvm_monitor;
  `uvm_component_utils(switch_monitor)

  switch_mon_vif_t vif;
  uvm_analysis_port #(switch_seq_item) ap;

  function new(string name, uvm_component parent);
    super.new(name, parent);
    ap = new("ap", this);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    if (!uvm_config_db#(switch_mon_vif_t)::get(this, "", "vif", vif))
      `uvm_fatal("NOVIF", "Virtual interface not set for monitor")
  endfunction

  // The DUT has one cycle latency: outputs seen at this edge belong
  // to the inputs captured at the previous edge.
  task run_phase(uvm_phase phase);
    switch_seq_item prev;
    forever begin
      @(vif.mon_cb);
      if (prev != null) begin
        prev.addr_a = vif.mon_cb.addr_a;
        prev.data_a = vif.mon_cb.data_a;
        prev.addr_b = vif.mon_cb.addr_b;
        prev.data_b = vif.mon_cb.data_b;
        ap.write(prev);
      end
      prev = switch_seq_item::type_id::create("prev");
      prev.rst  = vif.mon_cb.rst;
      prev.vld  = vif.mon_cb.vld;
      prev.addr = vif.mon_cb.addr;
      prev.data = vif.mon_cb.data;
    end
  endtask
endclass
