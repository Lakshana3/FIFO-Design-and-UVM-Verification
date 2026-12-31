package fifo_pkg;
 import uvm_pkg::*; `include "uvm_macros.svh"
 class fifo_item extends uvm_sequence_item;
   rand bit wr,rd; rand bit [7:0] data; bit reset;
   bit valid,full,empty,overflow,underflow; bit [7:0] out_data; int count;
   `uvm_object_utils(fifo_item)
   function new(string name="fifo_item"); super.new(name);endfunction
 endclass
 class fifo_sequence extends uvm_sequence #(fifo_item);
   `uvm_object_utils(fifo_sequence)
   function new(string name="fifo_sequence");super.new(name);endfunction
   task send(bit w,bit r,bit [7:0] d,bit reset=0);
     fifo_item t=fifo_item::type_id::create("t");
     start_item(t); t.wr=w;t.rd=r;t.data=d;t.reset=reset;finish_item(t);
   endtask
   task body();
     send(0,0,0,1);send(0,1,0);
     repeat(9) send(1,0,8'hA5);
     repeat(10) send(1,1,8'h3C);
     repeat(10) send(0,1,0);
     send(1,1,8'hFF); send(0,1,0);
     // Deterministically visit every request combination at every exact occupancy.
     for(int n=0;n<=8;n++) begin
       for(int op=0;op<4;op++) begin
         send(0,0,0,1);
         for(int k=0;k<n;k++) send(1,0,8'(k+n*16));
         send(op[1],op[0],8'h5A);
       end
     end
     // Each byte is accepted on write and subsequently checked on read.
     send(0,0,0,1);
     for(int b=0;b<256;b++) begin send(1,0,8'(b));send(0,1,0);end
     repeat(1000) begin
       fifo_item t=fifo_item::type_id::create("random");
       start_item(t);if(!t.randomize()) `uvm_fatal("RAND","randomize failed")
       finish_item(t);
     end
     send(0,0,0,1);send(0,1,0);send(0,0,0);
   endtask
 endclass
 class fifo_driver extends uvm_driver #(fifo_item);
   `uvm_component_utils(fifo_driver)
   virtual fifo_if vif;
   function new(string n,uvm_component p);super.new(n,p);endfunction
   function void build_phase(uvm_phase p);super.build_phase(p);if(!uvm_config_db#(virtual fifo_if)::get(this,"","vif",vif)) `uvm_fatal("VIF","missing interface") endfunction
   task run_phase(uvm_phase p);
     vif.rst_n=0;vif.wr_en=0;vif.rd_en=0;vif.wr_data=0;
     forever begin
       seq_item_port.get_next_item(req);
       @(negedge vif.clk);vif.rst_n=!req.reset;vif.wr_en=req.wr;vif.rd_en=req.rd;vif.wr_data=req.data;
       @(posedge vif.clk);#2;seq_item_port.item_done();
     end
   endtask
 endclass
 class fifo_monitor extends uvm_monitor;
   `uvm_component_utils(fifo_monitor)
   virtual fifo_if vif;uvm_analysis_port #(fifo_item) ap;
   function new(string n,uvm_component p);super.new(n,p);ap=new("ap",this);endfunction
   function void build_phase(uvm_phase p);super.build_phase(p);if(!uvm_config_db#(virtual fifo_if)::get(this,"","vif",vif)) `uvm_fatal("VIF","missing interface") endfunction
   task run_phase(uvm_phase p);
     forever begin
       fifo_item t;
       @(posedge vif.clk);t=fifo_item::type_id::create("sample");
       t.reset=!vif.rst_n;t.wr=vif.wr_en;t.rd=vif.rd_en;t.data=vif.wr_data;
       #1;t.valid=vif.rd_valid;t.out_data=vif.rd_data;t.full=vif.full;t.empty=vif.empty;
       t.overflow=vif.overflow;t.underflow=vif.underflow;t.count=vif.count;ap.write(t);
     end
   endtask
 endclass
 class fifo_scoreboard extends uvm_subscriber #(fifo_item);
   `uvm_component_utils(fifo_scoreboard)
   bit [7:0] q[$];int checks,errors;bit [7:0] expected;
   bit [35:0] op_occ_hits;
   bit [255:0] write_hits,read_hits;
   bit [2:0] reset_hits;
   covergroup cg with function sample(bit w,bit r,int size,bit over,bit under);
     option.per_instance=1;
     cp_op: coverpoint {w,r};
     cp_size: coverpoint size {bins each_depth[]={[0:8]};}
     coverpoint over;coverpoint under;
     cx_op_size: cross cp_op,cp_size;
   endgroup
   covergroup cg_data with function sample(bit rd,bit [7:0] d);
     option.per_instance=1;
     cp_dir: coverpoint rd;
     cp_data: coverpoint d {bins each_byte[]={[0:255]};}
     cx_dir_byte: cross cp_dir,cp_data;
   endgroup
   covergroup cg_reset with function sample(int size);
     option.per_instance=1;
     cp_reset_size: coverpoint size {bins empty={0};bins partial={[1:7]};bins full={8};}
   endgroup
   function new(string n,uvm_component p);super.new(n,p);cg=new;cg_data=new;cg_reset=new;endfunction
   function void write(fifo_item t);
     bit pop,push;int size;
     size=q.size();
     if(t.reset) begin
       q.delete();
       if(t.count!=0||t.valid||!t.empty||t.full||t.overflow||t.underflow) begin
         errors++; `uvm_error("RESET","reset outputs incorrect")
       end else begin
         reset_hits[size==0?0:(size==8?2:1)]=1;cg_reset.sample(size);
       end
       return;
     end
     pop=t.rd&&size>0;push=t.wr&&(size<8||pop);
     if(pop) expected=q.pop_front();
     if(push) q.push_back(t.data);
     checks++;
     if(t.count!=q.size()||t.full!=(q.size()==8)||t.empty!=(q.size()==0)||t.valid!=pop||t.overflow!=(t.wr&&!push)||t.underflow!=(t.rd&&!pop)||(pop&&t.out_data!==expected)) begin
       errors++; `uvm_error("FIFO",$sformatf("check %0d expected count %0d actual %0d",checks,q.size(),t.count))
     end else begin
       // Reference occupancy BEFORE the operation; actual outputs checked above.
       op_occ_hits[size*4+int'({t.wr,t.rd})]=1;
       cg.sample(t.wr,t.rd,size,t.overflow,t.underflow);
       if(push) begin write_hits[t.data]=1;cg_data.sample(0,t.data);end
       if(pop) begin read_hits[t.out_data]=1;cg_data.sample(1,t.out_data);end
     end
   endfunction
   function void report_phase(uvm_phase p);
     `uvm_info("SUMMARY",$sformatf("checks=%0d errors=%0d coverage=%0.2f%%",checks,errors,cg.get_inst_coverage()),UVM_LOW)
     `uvm_info("COVERAGE_CLOSURE",$sformatf("op_occupancy=%0d/36 accepted_write_bytes=%0d/256 accepted_read_bytes=%0d/256 reset_states=%0d/3 data_cg=%0.2f%% reset_cg=%0.2f%%",$countones(op_occ_hits),$countones(write_hits),$countones(read_hits),$countones(reset_hits),cg_data.get_inst_coverage(),cg_reset.get_inst_coverage()),UVM_LOW)
     if(!((&op_occ_hits) && (&write_hits) && (&read_hits) && (&reset_hits)) || checks==0 || errors) begin
       for(int n=0;n<=8;n++) for(int op=0;op<4;op++)
         if(!op_occ_hits[n*4+op]) `uvm_info("COVERAGE_HOLE",$sformatf("occupancy=%0d wr=%0b rd=%0b",n,op[1],op[0]),UVM_LOW)
       for(int b=0;b<256;b++) begin
         if(!write_hits[b]) `uvm_info("COVERAGE_HOLE",$sformatf("accepted write byte %02h",b),UVM_LOW)
         if(!read_hits[b]) `uvm_info("COVERAGE_HOLE",$sformatf("accepted read byte %02h",b),UVM_LOW)
       end
       for(int r=0;r<3;r++) if(!reset_hits[r]) `uvm_info("COVERAGE_HOLE",$sformatf("pre-reset occupancy class %0d",r),UVM_LOW)
       `uvm_error("RESULT","FIFO checks or coverage closure failed")
     end
   endfunction
 endclass
 class fifo_agent extends uvm_agent;
   `uvm_component_utils(fifo_agent)
   uvm_sequencer #(fifo_item) sq;fifo_driver drv;fifo_monitor mon;
   function new(string n,uvm_component p);super.new(n,p);endfunction
   function void build_phase(uvm_phase p);super.build_phase(p);sq=new("sq",this);drv=fifo_driver::type_id::create("drv",this);mon=fifo_monitor::type_id::create("mon",this);endfunction
   function void connect_phase(uvm_phase p);drv.seq_item_port.connect(sq.seq_item_export);endfunction
 endclass
 class fifo_env extends uvm_env;
   `uvm_component_utils(fifo_env)
   fifo_agent ag;fifo_scoreboard sb;
   function new(string n,uvm_component p);super.new(n,p);endfunction
   function void build_phase(uvm_phase p);super.build_phase(p);ag=fifo_agent::type_id::create("ag",this);sb=fifo_scoreboard::type_id::create("sb",this);endfunction
   function void connect_phase(uvm_phase p);ag.mon.ap.connect(sb.analysis_export);endfunction
 endclass
 class fifo_test extends uvm_test;
   `uvm_component_utils(fifo_test)
   fifo_env env;
   function new(string n,uvm_component p);super.new(n,p);endfunction
   function void build_phase(uvm_phase p);super.build_phase(p);env=fifo_env::type_id::create("env",this);endfunction
   task run_phase(uvm_phase p);fifo_sequence s=fifo_sequence::type_id::create("seq");p.raise_objection(this);s.start(env.ag.sq);p.drop_objection(this);endtask
 endclass
endpackage
