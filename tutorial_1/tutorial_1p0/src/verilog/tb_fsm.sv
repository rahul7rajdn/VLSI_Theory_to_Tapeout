module tb_dut;

    logic rst_i;
    logic clk_i;
    logic go_i;
    logic wb_i;

    logic rd_o;
    logic ds_o;
   
    //Parameters used to set clock waveform, and time-shifts
    parameter PERIODCLK2 = 10;
    parameter real DUTY_CYCLE = 0.5;
    parameter real OFFSET_SAMPLE = 0;
    parameter real OFFSET = 2.5;

    initial begin
    #OFFSET;
    forever
    begin
        clk_i = 1'b0;
        #(PERIODCLK2-(PERIODCLK2*DUTY_CYCLE)) clk_i = 1'b1;
        #(PERIODCLK2*DUTY_CYCLE);
        end
    end
    

//Instantiate the fsm
    fsm fsm0 (
        .clk_i(clk_i)
        ,.*); //Why does this work? Did I even need to explicitly declare clk_i?

    // tests
    initial begin : TEST_PATTERN
        $fsdbDumpon;            //What is this for? Look this up online.
        $fsdbDumpvars(0, fsm0); //What is this for? Do I need this now? Look this up online.
        rst_i = 1'b0;
        go_i=1'b0;
        wb_i=1'b0;
        #30 rst_i = 1'b1;
        #30 rst_i = 1'b0;
        #30 go_i = 1'b1;
        #1000 wb_i=1'b1;
        #1000 $finish;
    end



endmodule


/***************** QUESTIONS ***************************/

//1. Can you have two initial-begin statements in a testbench? What does the simulator do to them?
//What does $finish do?
//Try commenting out fsdbDumpon and running the simulation. What file is produced by the simulation instead of novas.fsdb?

