//------------------------------------------------------------------
// Base test: builds the env and reports PASS/FAIL
//------------------------------------------------------------------
class switch_base_test extends uvm_test;
  `uvm_component_utils(switch_base_test)

  switch_env env;

  function new(string name, uvm_component parent);
    super.new(name, parent);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    env = switch_env::type_id::create("env", this);
  endfunction

  function void end_of_elaboration_phase(uvm_phase phase);
    super.end_of_elaboration_phase(phase);
    uvm_top.print_topology();
  endfunction

  function void report_phase(uvm_phase phase);
    uvm_report_server srv;
    super.report_phase(phase);
    srv = uvm_report_server::get_server();
    if (srv.get_severity_count(UVM_ERROR) +
        srv.get_severity_count(UVM_FATAL) == 0)
      `uvm_info("TEST", {get_type_name(), " : PASSED"}, UVM_NONE)
    else
      `uvm_info("TEST", {get_type_name(), " : FAILED"}, UVM_NONE)
  endfunction
endclass

//------------------------------------------------------------------
// Positive test
//------------------------------------------------------------------
class switch_positive_test extends switch_base_test;
  `uvm_component_utils(switch_positive_test)

  function new(string name, uvm_component parent);
    super.new(name, parent);
  endfunction

  task run_phase(uvm_phase phase);
    switch_positive_seq seq;
    seq = switch_positive_seq::type_id::create("seq");
    phase.raise_objection(this);
    seq.start(env.agt.sqr);
    #50;
    phase.drop_objection(this);
  endtask
endclass

//------------------------------------------------------------------
// Negative test
//------------------------------------------------------------------
class switch_negative_test extends switch_base_test;
  `uvm_component_utils(switch_negative_test)

  function new(string name, uvm_component parent);
    super.new(name, parent);
  endfunction

  task run_phase(uvm_phase phase);
    switch_negative_seq seq;
    seq = switch_negative_seq::type_id::create("seq");
    phase.raise_objection(this);
    seq.start(env.agt.sqr);
    #50;
    phase.drop_objection(this);
  endtask
endclass

//------------------------------------------------------------------
// Corner test
//------------------------------------------------------------------
class switch_corner_test extends switch_base_test;
  `uvm_component_utils(switch_corner_test)

  function new(string name, uvm_component parent);
    super.new(name, parent);
  endfunction

  task run_phase(uvm_phase phase);
    switch_corner_seq seq;
    seq = switch_corner_seq::type_id::create("seq");
    phase.raise_objection(this);
    seq.start(env.agt.sqr);
    #50;
    phase.drop_objection(this);
  endtask
endclass