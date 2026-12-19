`timescale 1ns/1ps
module tb_smoke;
 localparam D=8;
 logic clk=0,rst_n=0,wr_en=0,rd_en=0;
 logic [7:0] wr_data=0,rd_data;
 logic rd_valid,full,empty,overflow,underflow;
 logic [3:0] count;
 logic [7:0] model[0:D-1];
 integer size=0,checks=0,seed=42;
 always #5 clk=~clk;
 sync_fifo #(.WIDTH(8),.DEPTH(D)) dut(.*);
 task step(input bit w,r,input logic [7:0] x);
   bit pop,push;
   logic [7:0] expected;
   @(negedge clk);
   wr_en=w;rd_en=r;wr_data=x;
   pop=r && size>0;push=w && (size<D || pop);
   if(pop) begin
     expected=model[0];
     for(integer i=0;i<D-1;i=i+1) model[i]=model[i+1];
     size=size-1;
   end
   if(push) begin model[size]=x;size=size+1;end
   @(posedge clk); #1;
   if(rd_valid!==pop || overflow!==(w&&!push) || underflow!==(r&&!pop) ||
      count!==size[3:0] || full!==(size==D) || empty!==(size==0))
      $fatal(1,"FIFO flags/count at check %0d",checks);
   if(pop && rd_data!==expected) $fatal(1,"FIFO order mismatch at check %0d",checks);
   checks++;
 endtask
 initial begin
   repeat(3) @(negedge clk);rst_n=1;
   step(0,1,0);
   for(integer i=0;i<12;i++) step(1,0,i);
   for(integer i=0;i<12;i++) step(1,1,i+16);
   repeat(12) step(0,1,0);
   step(1,1,255);
   repeat(10000) begin
     reg [31:0] v;
     v=$random(seed); step(v[0],v[1],v[15:8]);
   end
   $display("FIFO RTL SMOKE PASS: %0d operations",checks);$finish;
 end
 initial begin #200000; $fatal(1,"timeout");end
endmodule
