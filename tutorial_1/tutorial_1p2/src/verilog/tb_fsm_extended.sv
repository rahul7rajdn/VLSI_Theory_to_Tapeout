/* |======================================================================= */
/* | */  
/* | Created by         :PSyLab */                                           
/* | Filename           :tb_fsm.sv */                                  
/* | Author             :sathe(UW) */                                    
/* | Created On         :2022-08-31 09:54 */                   
/* | Last Modified      : */                                                 
/* | Update Count       :2022-08-31 09:54 */                   
/* | Description        : Basic testbench file for verilog simulation. Tasks have been introduced. No signal logging*/
/* | */                                                                      
/* | */                                                                      
/* |======================================================================= */

module tb_dut;

    // test misc
    logic [1000:0] testname;
    integer returnval;
    string filename;
    integer f;
 
    // testbench parameters
    parameter PERIODCLK2 = 10;
    parameter real DUTY_CYCLE = 0.5;
    parameter real OFFSET_SAMPLE = 0;
    parameter real OFFSET = 2.5;

    // DUT parameters
    parameter WAIT_CYCLES = 3;

    // Init Clock
    bit clk_i; // bit vs logic
    initial begin
        #OFFSET;
        forever begin
            clk_i = 1'b0;
            #(PERIODCLK2-(PERIODCLK2*DUTY_CYCLE)) clk_i = 1'b1;
            #(PERIODCLK2*DUTY_CYCLE);
        end
    end

    // DUT Interface
    fsm_if dut_if (clk_i);
    
    // DUT instance
    fsm #(
        .wait_cycle(WAIT_CYCLES)
    ) dut0 (
        .clk_i(clk_i),
        .rst_i(dut_if.rst),
        .go_i(dut_if.go),
        .wb_i(dut_if.wb),
        .rd_o(dut_if.rd),
        .ds_o(dut_if.ds)
    );

    // Init Driver and Monitor
    fsm_driver  dut_drv = new(dut_if);
    fsm_monitor dut_mon = new(dut_if);

    // run test
    initial begin : TEST_CASE
        // FSDB
        $fsdbDumpfile("fsm_default.fsdb");
        $fsdbDumpon;            //What is this for? Look this up online.
        $fsdbDumpvars(0, dut0); //What is this for? Do I need this now? Look this up online.

        `ifdef SDF //Why is this compiler directive here? See below 
            $sdf_annotate("./syn_dll.sdf", dll0);
        `endif

        // Parse plusargs
        returnval= $value$plusargs("testname=%s", testname);

        // Open output log file
        filename= {"./dut_log/", string'(testname), ".log"};
        f = $fopen(filename);

        fork // What is fork? Why is fork needed here?
            dut_mon.run(f); // pass in file descriptor
        join_none
        
        dut_drv.initialize_signals();

 	    repeat (10) @(posedge clk_i); // what is this line doing?
        
        // swtich for each testcase
        // - where is testname coming from?
        $display("Running Test: %0s", testname);
	    case(testname)
	    	"toggle_go_i":           dut_drv.toggle_go_i();
	    	"toggle_wb_i":           dut_drv.toggle_wb_i();
            "all_transition_wait":   dut_drv.all_transition_wait();
            "all_transition_wb":     dut_drv.all_transition_wb();
            "reset_state_reset_go":  dut_drv.reset_state_reset_go();
            "read_state_reset":      dut_drv.read_state_reset();
            "wait_state_reset":      dut_drv.wait_state_reset();
            "wait_state_late_reset": dut_drv.wait_state_late_reset();
            "all_transition":        dut_drv.all_transition();
            "all_state_reset":       dut_drv.all_state_reset();
            "all_test":              dut_drv.all_test();
            "random_test":           dut_drv.random_test();
	    	default:                 dut_drv.all_test();
	    endcase
        #100 
        $fclose(f);
        $finish;
    end
    

//Include scan tasks within the testbench module to be able to access 
//all of the variables within the module without having to pass them
//as arguments.
// `include "./tasks.sv


endmodule 

/********************* NOTES **************************/
//Q: What is SDF and what is the file doing? 
//A: SDF is Standard Delay Format. Why do I need it? At some point, you'll proceed  
//past behavioural simulation and rely on a tool to convert that behavioural
//verilog into a synthesized netlist. This netlist is designed by the tool with complete awareness of timing 
//targets, fanout, and even estimated wire loading that will be encountered. As such, with an SDF file to accompany
//(not replace) your structural verilog file, you can annotate a delay to each gate
//(actually each input-output timing arc of a gate). Thing of it as the output 
//of the gate being assigned a #DELAY value assignment to it so that input signal transitions cause an output 
//transition after a determine delay. Now, you can simulate your *structural* verilog netlist (cmos 
//gates and flip-flops and latches and all) with these delays so you have a sense of how fast your system can run. 
//In behavioural simulations, you can pick pretty much any cycle time you want, but with post-synthesis or post 
//APR netlists, with SDF, you're modeling delays and the SDF contains syntax on setup and hold time checks for 
//flip flops. If you fail to meet timing, your simulation will reflect that (more on this in a couple of weeks) 
