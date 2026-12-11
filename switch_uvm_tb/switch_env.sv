class switch_env extends uvm_env;
  `uvm_component_utils(switch_env)

  switch_agent      agt;
  switch_scoreboard scb;

  function new(string name, uvm_component parent);
    super.new(name, parent);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    agt = switch_agent::type_id::create("agt", this);
    scb = switch_scoreboard::type_id::create("scb", this);
  endfunction

  function void connect_phase(uvm_phase phase);
    super.connect_phase(phase);
    agt.mon.ap.connect(scb.imp);
  endfunction
endclass
