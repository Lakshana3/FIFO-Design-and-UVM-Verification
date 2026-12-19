`timescale 1ns/1ps
module fifo_corner #(parameter W=8,D=3)(output reg done=0);
 localparam CW=$clog2(D+1);
 reg clk=0,rst_n=0,wr_en=0,rd_en=0;
 reg [W-1:0] wr_data=0;
 wire [W-1:0] rd_data;
 wire rd_valid,full,empty,overflow,underflow;
 wire [CW-1:0] count;
 sync_fifo #(.WIDTH(W),.DEPTH(D)) dut(.*);
 always #5 clk=~clk;
 reg [W-1:0] q[0:D-1];
 integer size=0,checks=0,seed=42+D+W;
 task op(input bit w,r,reset,input [W-1:0] x);
   bit pop,push;
   reg [W-1:0] expected;
   integer j;
   begin
     @(negedge clk);wr_en=w;rd_en=r;rst_n=!reset;wr_data=x;
     pop=r&&size>0;push=w&&(size<D||pop);
     if(reset) size=0;
     else begin
       if(pop) begin expected=q[0];for(j=0;j<D-1;j=j+1) q[j]=q[j+1];size=size-1;end
       if(push) begin q[size]=x;size=size+1;end
     end
     @(posedge clk);#1;
     if(count!==size[CW-1:0]||full!==(size==D)||empty!==(size==0)) $fatal(1,"flags D=%0d W=%0d",D,W);
     if(reset) begin
       if(rd_valid!==0||overflow!==0||underflow!==0||rd_data!==0) $fatal(1,"reset D=%0d W=%0d",D,W);
     end else begin
       if(rd_valid!==pop||overflow!==(w&&!push)||underflow!==(r&&!pop)) $fatal(1,"status D=%0d W=%0d",D,W);
       if(pop&&rd_data!==expected) $fatal(1,"data D=%0d W=%0d",D,W);
     end
     checks++;
   end
 endtask
 integer i;reg [31:0] random_value;
 initial begin
    op(0,0,1,0);
    op(1,1,0,1);
    for(i=0;i<D+3;i++) op(1,0,0,i);
    for(i=0;i<3*D;i++) op(1,1,0,i+3);
    for(i=0;i<D+3;i++) op(0,1,0,0);
    for(i=0;i<5000;i++) begin
       random_value=$random(seed);op(random_value[0],random_value[1],i%257==0,random_value[31:2]);
    end
    $display("FIFO PARAM PASS width=%0d depth=%0d checks=%0d",W,D,checks);done=1;
 end
endmodule
module tb_parameterized;
 wire [4:0] done;
 fifo_corner #(1,1) c0(done[0]);
 fifo_corner #(8,3) c1(done[1]);
 fifo_corner #(13,5) c2(done[2]);
 fifo_corner #(16,8) c3(done[3]);
 fifo_corner #(32,16) c4(done[4]);
 initial begin wait(&done);$display("FIFO PARAMETER REGRESSION PASS");$finish;end
 initial begin #100000;$fatal(1,"timeout");end
endmodule
