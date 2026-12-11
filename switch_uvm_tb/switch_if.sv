interface switch_if #(parameter int ADDR_WIDTH = 8,
                      parameter int DATA_WIDTH = 16,
                      parameter bit [ADDR_WIDTH-1:0] ADDR_DIV = 100)
                     (input logic clk);

  import uvm_pkg::*;
  `include "uvm_macros.svh"

  logic                  rst;
  logic                  vld;
  logic [ADDR_WIDTH-1:0] addr;
  logic [DATA_WIDTH-1:0] data;
  logic [ADDR_WIDTH-1:0] addr_a;
  logic [DATA_WIDTH-1:0] data_a;
  logic [ADDR_WIDTH-1:0] addr_b;
  logic [DATA_WIDTH-1:0] data_b;

  // Drive on negedge so inputs are stable at the DUT's sampling edge
  clocking drv_cb @(negedge clk);
    output rst, vld, addr, data;
  endclocking

  // Sample just before the posedge
  clocking mon_cb @(posedge clk);
    default input #1step;
    input rst, vld, addr, data;
    input addr_a, data_a, addr_b, data_b;
  endclocking

  modport DRV (clocking drv_cb);
  modport MON (clocking mon_cb);

  //----------------------------------------------------------------
  // Assertions (written from the spec)
  //----------------------------------------------------------------

  // Control inputs must never be X/Z
  a_known_ctrl : assert property (@(posedge clk) !$isunknown({rst, vld}))
    else `uvm_error("SVA", "rst or vld is X/Z")

  // rst high or vld low -> all outputs cleared on the next cycle
  a_clear : assert property (@(posedge clk)
      (rst || !vld) |=> (addr_a == 0 && data_a == 0 &&
                         addr_b == 0 && data_b == 0))
    else `uvm_error("SVA", "a_clear: outputs not cleared")

  // addr below ADDR_DIV -> port A, port B cleared
  a_route_a : assert property (@(posedge clk)
      (!rst && vld && addr < ADDR_DIV) |=>
        (addr_a == $past(addr) && data_a == $past(data) &&
         addr_b == 0 && data_b == 0))
    else `uvm_error("SVA", "a_route_a: wrong routing to port A")

  // addr at or above ADDR_DIV -> port B, port A cleared
  a_route_b : assert property (@(posedge clk)
      (!rst && vld && addr >= ADDR_DIV) |=>
        (addr_b == $past(addr) && data_b == $past(data) &&
         addr_a == 0 && data_a == 0))
    else `uvm_error("SVA", "a_route_b: wrong routing to port B")

endinterface
