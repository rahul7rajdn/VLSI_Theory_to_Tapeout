/* |======================================================================= */
/* | */  
/* | Created by         :PSyLab */                                           
/* | Filename           :tb_fsm.sv */                                  
/* | Author             :sathe(GT) */                                    
/* | Created On         :2022-08-31 09:54 */                   
/* | Last Modified      : */                                                 
/* | Update Count       :2022-08-31 09:54 */                   
/* | Description        : Basic testbench file for verilog simulation of synthesized netlists. Tasks have been introduced. No signal logging*/
/* | */                                                                      
/* | */                                                                      
/* |======================================================================= */

module tb_dut;

    logic rst_i;
    logic clk_i;
    logic go_i;
    logic wb_i;


    logic rd_o;
    logic ds_o;

    supply1 VDD;
    supply0 VSS;

    logic [1000:0] testname;
    integer returnval;
    string filename;
    integer f;
 
    parameter CLK_PERIOD = 10;
    parameter real DUTY_CYCLE = 0.5;
    parameter real OFFSET_SAMPLE = 0;
    parameter real OFFSET = 0.1*CLK_PERIOD;




    initial begin
    #OFFSET;
    forever
    begin
        clk_i = 1'b0;
        #(CLK_PERIOD-(CLK_PERIOD*DUTY_CYCLE)) clk_i = 1'b1;
        #(CLK_PERIOD*DUTY_CYCLE);
        end
    end
    

    parameter DLL_N_DELAY_CELL = 30;

    fsm fsm0 (
        .clk_i(clk_i)
        ,.*); //Why does this work?

    // tests
    initial begin : TEST_CASE
        $fsdbDumpfile("fsm_default.fsdb");
        $fsdbDumpon;            //What is this for? Look this up online.
        $fsdbDumpvars(0, fsm0); //What is this for? Do I need this now? Look this up online.
        `ifdef SDF 
            $sdf_annotate("./fsm.wc.sdf", fsm0, "./sdf.max.cfg"); 
        `endif
        returnval= $value$plusargs("testname=%s", testname);
        filename= {"./golden_log/", string'(testname), ".log"};
        f = $fopen(filename);
        /* $fmonitor(f, "time=%5d, State=%3b, count=%3b, rst_i=%b, go_i=%b, wb_i=%b, rd_o=%b, ds_o=%b ", */ 
                     /* $time, fsm0.state_r, fsm0.wait_cycle_count_r, rst_i, go_i, wb_i, rd_o, ds_o); */
        
        initialize_signals();
 	    repeat (10) @(posedge clk_i);	
        
	    case(testname)
	    	"toggle_go_i":          toggle_go_i();
	    	"toggle_wb_i":          toggle_wb_i();
            "all_transition_wait":  all_transition_wait();
            "all_transition_wb":    all_transition_wb();
            "reset_state_reset_go": reset_state_reset_go();
            "read_state_reset":     read_state_reset();
            "wait_state_reset":     wait_state_reset();
            "wait_state_late_reset":wait_state_late_reset();
            "all_transition":       all_transition();
            "all_state_reset":      all_state_reset();
            "all_test":             all_test();
	    	default:                all_test();
	    endcase
        #1000 
        $fclose(f);
        $finish;
    end
    
    initial begin
        forever  @(posedge clk_i) 
        //$fwrite(f, "time=%5d, State=%3b, count=%3b, rst_i=%b, go_i=%b, wb_i=%b, rd_o=%b, ds_o=%b \n", 
        //             $time, fsm0.state_r, fsm0.wait_cycle_count_r, rst_i, go_i, wb_i, rd_o, ds_o);
        $fwrite(f, "time=%5d, rst_i=%b, go_i=%b, wb_i=%b, rd_o=%b, ds_o=%b \n", 
                     $time, rst_i, go_i, wb_i, rd_o, ds_o);
    end


//Include scan tasks within the testbench module to be able to access 
//all of the variables within the module without having to pass them
//as arguments.
`include "./tasks.sv"


endmodule 

/********************* NOTES **************************/
//1. SDF is Standard Delay Format. Run a simulation with it enabled and with it disabled (use the makefile SDF variable.
