package switch_pkg;

  import uvm_pkg::*;
  `include "uvm_macros.svh"

  localparam int ADDR_WIDTH = 8;
  localparam int DATA_WIDTH = 16;
  localparam bit [ADDR_WIDTH-1:0] ADDR_DIV = 8'd100;
  localparam bit [ADDR_WIDTH-1:0] ADDR_MAX = '1;

  typedef virtual switch_if #(.ADDR_WIDTH(ADDR_WIDTH),
                              .DATA_WIDTH(DATA_WIDTH),
                              .ADDR_DIV(ADDR_DIV)).DRV switch_drv_vif_t;
  typedef virtual switch_if #(.ADDR_WIDTH(ADDR_WIDTH),
                              .DATA_WIDTH(DATA_WIDTH),
                              .ADDR_DIV(ADDR_DIV)).MON switch_mon_vif_t;

  `include "switch_seq_item.sv"
  `include "switch_sequence.sv"
  `include "switch_sequencer.sv"
  `include "switch_driver.sv"
  `include "switch_monitor.sv"
  `include "switch_agent.sv"
  `include "switch_scoreboard.sv"
  `include "switch_env.sv"
  `include "switch_test.sv"

endpackage
