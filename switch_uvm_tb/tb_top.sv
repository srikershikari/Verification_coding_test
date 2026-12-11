`timescale 1ns/1ns

module tb_top;

  import uvm_pkg::*;
  import switch_pkg::*;

  logic clk = 0;
  always #5 clk = ~clk;

  switch_if #(.ADDR_WIDTH(ADDR_WIDTH),
              .DATA_WIDTH(DATA_WIDTH),
              .ADDR_DIV  (ADDR_DIV)) vif (clk);

  switch #(.ADDR_WIDTH(ADDR_WIDTH),
           .DATA_WIDTH(DATA_WIDTH),
           .ADDR_DIV  (ADDR_DIV)) dut (
    .clk    (clk),
    .rst    (vif.rst),
    .vld    (vif.vld),
    .addr   (vif.addr),
    .data   (vif.data),
    .addr_a (vif.addr_a),
    .data_a (vif.data_a),
    .addr_b (vif.addr_b),
    .data_b (vif.data_b)
  );

  // Known values before the driver starts
  initial begin
    vif.rst  = 1'b1;
    vif.vld  = 1'b0;
    vif.addr = '0;
    vif.data = '0;
  end

  initial begin
    uvm_config_db#(switch_drv_vif_t)::set(null, "uvm_test_top.env.agt.drv", "vif", vif);
    uvm_config_db#(switch_mon_vif_t)::set(null, "uvm_test_top.env.agt.mon", "vif", vif);
    run_test();   // select with +UVM_TESTNAME=<test>
  end

  // Waveform dump for Verdi (file name comes from +fsdbfile+)
`ifdef DUMP_FSDB
  initial $fsdbDumpvars(0, tb_top);
`endif

endmodule
