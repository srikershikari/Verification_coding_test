class switch_scoreboard extends uvm_scoreboard;
  `uvm_component_utils(switch_scoreboard)

  uvm_analysis_imp #(switch_seq_item, switch_scoreboard) imp;

  int unsigned pass_cnt;
  int unsigned fail_cnt;

  switch_seq_item tr;   // item being sampled by the covergroup

  covergroup switch_cg;
    option.per_instance = 1;

    cp_rst : coverpoint tr.rst;
    cp_vld : coverpoint tr.vld;
    x_rst_vld : cross cp_rst, cp_vld;

    cp_addr : coverpoint tr.addr iff (!tr.rst && tr.vld) {
      bins zero      = {0};
      bins below     = {[1 : ADDR_DIV-2]};
      bins div_m1    = {ADDR_DIV-1};
      bins div       = {ADDR_DIV};
      bins div_p1    = {ADDR_DIV+1};
      bins above     = {[ADDR_DIV+2 : ADDR_MAX-1]};
      bins max       = {ADDR_MAX};
    }

    cp_data : coverpoint tr.data iff (!tr.rst && tr.vld) {
      bins zero   = {16'h0000};
      bins ones   = {16'hFFFF};
      bins alt_a  = {16'hAAAA};
      bins alt_5  = {16'h5555};
      bins others = default;
    }

    // Back-to-back route changes
    cp_route : coverpoint {tr.rst || !tr.vld, tr.addr >= ADDR_DIV} {
      wildcard bins idle   = {2'b1?};
      bins port_a          = {2'b00};
      bins port_b          = {2'b01};
      bins a_to_b          = (2'b00 => 2'b01);
      bins b_to_a          = (2'b01 => 2'b00);
    }
  endgroup

  function new(string name, uvm_component parent);
    super.new(name, parent);
    imp = new("imp", this);
    switch_cg = new();
  endfunction

  // Reference model written from the SPEC, not from the RTL
  function void write(switch_seq_item t);
    logic [ADDR_WIDTH-1:0] exp_addr_a, exp_addr_b;
    logic [DATA_WIDTH-1:0] exp_data_a, exp_data_b;

    tr = t;
    switch_cg.sample();

    exp_addr_a = '0;  exp_data_a = '0;
    exp_addr_b = '0;  exp_data_b = '0;

    if (!t.rst && t.vld) begin
      if (t.addr < ADDR_DIV) begin
        exp_addr_a = t.addr;
        exp_data_a = t.data;
      end
      else begin
        exp_addr_b = t.addr;
        exp_data_b = t.data;
      end
    end

    if (t.addr_a === exp_addr_a && t.data_a === exp_data_a &&
        t.addr_b === exp_addr_b && t.data_b === exp_data_b) begin
      pass_cnt++;
      `uvm_info("SCB", $sformatf("PASS rst=%0b vld=%0b addr=%0d data=0x%0h",
                t.rst, t.vld, t.addr, t.data), UVM_HIGH)
    end
    else begin
      fail_cnt++;
      `uvm_error("SCB", $sformatf(
        {"MISMATCH rst=%0b vld=%0b addr=%0d data=0x%0h\n",
         "  expected: A(%0d,0x%0h) B(%0d,0x%0h)\n",
         "  actual  : A(%0d,0x%0h) B(%0d,0x%0h)"},
        t.rst, t.vld, t.addr, t.data,
        exp_addr_a, exp_data_a, exp_addr_b, exp_data_b,
        t.addr_a, t.data_a, t.addr_b, t.data_b))
    end
  endfunction

  function void report_phase(uvm_phase phase);
    super.report_phase(phase);
    `uvm_info("SCB", $sformatf("Checks passed=%0d failed=%0d  Coverage=%0.2f%%",
              pass_cnt, fail_cnt, switch_cg.get_inst_coverage()), UVM_LOW)
    if (pass_cnt + fail_cnt == 0)
      `uvm_error("SCB", "No transactions were checked")
  endfunction
endclass
