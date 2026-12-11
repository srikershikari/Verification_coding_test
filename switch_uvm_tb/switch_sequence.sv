//------------------------------------------------------------------
// Base sequence
//------------------------------------------------------------------
class switch_base_seq extends uvm_sequence #(switch_seq_item);
  `uvm_object_utils(switch_base_seq)

  function new(string name = "switch_base_seq");
    super.new(name);
  endfunction

  // Send one directed cycle
  task send(bit rst, bit vld,
            bit [ADDR_WIDTH-1:0] addr, bit [DATA_WIDTH-1:0] data);
    req = switch_seq_item::type_id::create("req");
    start_item(req);
    req.rst  = rst;
    req.vld  = vld;
    req.addr = addr;
    req.data = data;
    finish_item(req);
  endtask

  task apply_reset(int cycles = 3);
    repeat (cycles) send(1'b1, 1'b0, '0, '0);
  endtask
endclass

//------------------------------------------------------------------
// Positive: random valid traffic to both ports (boundary excluded)
//------------------------------------------------------------------
class switch_positive_seq extends switch_base_seq;
  `uvm_object_utils(switch_positive_seq)

  int unsigned num_trans = 200;

  function new(string name = "switch_positive_seq");
    super.new(name);
  endfunction

  task body();
    apply_reset();
    repeat (num_trans) begin
      req = switch_seq_item::type_id::create("req");
      start_item(req);
      if (!req.randomize() with {
            rst == 0;
            vld == 1;
            addr dist { [0 : ADDR_DIV-1]        :/ 50,
                        [ADDR_DIV+1 : ADDR_MAX] :/ 50 };
          })
        `uvm_fatal("RAND", "Randomization failed")
      finish_item(req);
    end
  endtask
endclass

//------------------------------------------------------------------
// Negative: rst high and/or vld low must clear every output
//------------------------------------------------------------------
class switch_negative_seq extends switch_base_seq;
  `uvm_object_utils(switch_negative_seq)

  int unsigned num_trans = 100;

  function new(string name = "switch_negative_seq");
    super.new(name);
  endfunction

  task body();
    apply_reset();
    repeat (num_trans) begin
      // First load a port with a valid transfer, so there is something to clear
      req = switch_seq_item::type_id::create("req");
      start_item(req);
      if (!req.randomize() with { rst == 0; vld == 1; addr != ADDR_DIV;
                                  addr != 0; data != 0; })
        `uvm_fatal("RAND", "Randomization failed")
      finish_item(req);

      // Then an illegal cycle with live addr/data on the bus
      req = switch_seq_item::type_id::create("req");
      start_item(req);
      if (!req.randomize() with { (rst == 1) || (vld == 0);
                                  addr != 0; data != 0; })
        `uvm_fatal("RAND", "Randomization failed")
      finish_item(req);
    end
  endtask
endclass

//------------------------------------------------------------------
// Corner: boundary addresses, extreme data, back-to-back switching
//------------------------------------------------------------------
class switch_corner_seq extends switch_base_seq;
  `uvm_object_utils(switch_corner_seq)

  function new(string name = "switch_corner_seq");
    super.new(name);
  endfunction

  task body();
    bit [ADDR_WIDTH-1:0] addrs[$];
    bit [DATA_WIDTH-1:0] datas[$];

    addrs = '{ '0, 8'd1, ADDR_DIV-8'd1, ADDR_DIV, ADDR_DIV+8'd1,
               ADDR_MAX-8'd1, ADDR_MAX };
    datas = '{ 16'h0000, 16'hFFFF, 16'hAAAA, 16'h5555 };

    apply_reset();

    // Every corner address with every corner data pattern
    foreach (addrs[i])
      foreach (datas[j])
        send(1'b0, 1'b1, addrs[i], datas[j]);

    // Toggle A/B every cycle around the boundary
    repeat (5) begin
      send(1'b0, 1'b1, ADDR_DIV-8'd1, 16'h1234);
      send(1'b0, 1'b1, ADDR_DIV+8'd1, 16'hABCD);
    end

    // One-cycle reset and one-cycle vld drop in the middle of traffic
    send(1'b0, 1'b1, 8'd10,  16'h1111);
    send(1'b1, 1'b1, 8'd10,  16'h2222);
    send(1'b0, 1'b1, 8'd200, 16'h3333);
    send(1'b0, 1'b0, 8'd200, 16'h4444);
    send(1'b0, 1'b1, 8'd10,  16'h5555);
  endtask
endclass
