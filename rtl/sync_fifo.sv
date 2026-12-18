`timescale 1ns/1ps
module sync_fifo #(parameter int WIDTH=8, DEPTH=8, AW=(DEPTH>1?$clog2(DEPTH):1), CW=$clog2(DEPTH+1))
(input logic clk, rst_n, wr_en, rd_en, input logic [WIDTH-1:0] wr_data,
 output logic [WIDTH-1:0] rd_data, output logic rd_valid, full, empty, overflow, underflow,
 output logic [CW-1:0] count);
 logic [WIDTH-1:0] mem[0:DEPTH-1];
 logic [AW-1:0] wp,rp;
 logic push,pop;
 assign full=count==DEPTH; assign empty=count==0;
 // No empty bypass. At full, simultaneous read makes room for write.
 assign pop=rd_en&&!empty;
 assign push=wr_en&&(!full||pop);
 function automatic logic [AW-1:0] next_ptr(input logic [AW-1:0] p);
   return p==DEPTH-1 ? '0 : p+1'b1;
 endfunction
 always_ff @(posedge clk) begin
   if(!rst_n) begin wp<='0;rp<='0;count<='0;rd_data<='0;rd_valid<=0;overflow<=0;underflow<=0;end
   else begin
     rd_valid<=pop; overflow<=wr_en&&!push; underflow<=rd_en&&!pop;
     if(pop) begin rd_data<=mem[rp];rp<=next_ptr(rp);end
     if(push) begin mem[wp]<=wr_data;wp<=next_ptr(wp);end
     case({push,pop}) 2'b10: count<=count+1'b1; 2'b01: count<=count-1'b1; default: count<=count;endcase
   end
 end
endmodule
