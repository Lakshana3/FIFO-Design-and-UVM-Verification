`timescale 1ns/1ps
module top;
 import uvm_pkg::*;import fifo_pkg::*;
 bit clk=0;always #5 clk=~clk;
 fifo_if vif(clk);
 sync_fifo dut(.clk(clk),.rst_n(vif.rst_n),.wr_en(vif.wr_en),.rd_en(vif.rd_en),.wr_data(vif.wr_data),.rd_data(vif.rd_data),.rd_valid(vif.rd_valid),.full(vif.full),.empty(vif.empty),.overflow(vif.overflow),.underflow(vif.underflow),.count(vif.count));
 initial begin uvm_config_db#(virtual fifo_if)::set(null,"*","vif",vif);run_test("fifo_test");end
 initial begin #200000; $fatal(1,"watchdog timeout");end
endmodule
