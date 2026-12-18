`timescale 1ns/1ps
interface fifo_if(input logic clk);
 logic rst_n,wr_en,rd_en; logic [7:0] wr_data,rd_data;
 logic rd_valid,full,empty,overflow,underflow; logic [3:0] count;
 assert property (@(posedge clk) disable iff(!rst_n) count<=8);
 assert property (@(posedge clk) disable iff(!rst_n) full==(count==8) && empty==(count==0));
endinterface
