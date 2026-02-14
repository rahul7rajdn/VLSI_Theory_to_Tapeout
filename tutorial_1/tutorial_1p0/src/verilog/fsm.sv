/* |======================================================================= */
/* | */  
/* | Created by         :PSyLab */                                           
/* | Filename           :fsm.sv */                                  
/* | Author             :sathe(GT) */                                    
/* | Created On         :2022-07-14 07:38 */                   
/* | Last Modified      : */                                                 
/* | Update Count       :2022-07-14 07:38 */                   
/* | Description        :Level-0 FSM description*/                                            
/* |                    Hard coded states (which are annoying to read during debug)*/         
/* |                    No parameters used. Making changes becomes cumbersome*/
/* |                    Otherwise a perfectly synthesizeable piece of code*/
/* |======================================================================= */

module fsm 
    (
        input logic rst_i, //reset
        input logic clk_i,   //clock
        input logic go_i,    //go signal
        input logic wb_i,    //wait_bypass
        output logic rd_o,   //read output signal
        output logic ds_o    //done output signal
    );

    //States have to be given some encoding. We're using hard coded states here
    //RESET=2'b00;
    //READ = 2'b01;
    //WAIT = 2'b10;
    //DONE = 2'b11;
   
    //We have hardcoded wait cycles to be 3 cycles, so we need 2 bits to encode the wait cycle counters
    logic [1:0] wait_cycle_count_r, count_next_state_r;
    logic [1:0] state_r, next_state_r;
    
    //always statement for defining FSM state related update
    //Why did i do postedge clk_i or posedge rst_i? Why not exclude rst_i? 
    //Why not posedge clk_i or rst_i? What do those alternatives do?
	always_ff @(posedge clk_i or posedge rst_i) 
        if(rst_i) begin
            state_r <= 2'b00;
            wait_cycle_count_r <= 2'b00;
        end
        else begin
            state_r <= next_state_r;
            wait_cycle_count_r <= count_next_state_r;
        end

    //always statement for defining next_state_r state. Logic output assignments are also done here.
    //Notice how output logic assignments are made based on current state (moore machine)
	always_comb begin
		next_state_r = 2'bxx;  
        ds_o = 1'b0;
        rd_o = 1'b0;
        count_next_state_r=2'b00;
        case (state_r)
		    2'b00: next_state_r=(go_i)? 2'b01:2'b00;
            2'b01: begin 
                next_state_r=2'b10; //after read state, automatically go into wait state 
                rd_o=1'b1;
            end
            2'b10: begin 
                    next_state_r=(wait_cycle_count_r==2 || wb_i==1'b1)? 2'b11:2'b10; //Recall that wait_cycle has been hardcoded to 3. Having this set as a parameter would have been nicer.
                    count_next_state_r = (wait_cycle_count_r == 2)? 1'b0 : wait_cycle_count_r+1'b1;
                rd_o=1'b1;
                end
            2'b11: begin
                next_state_r = 2'b00;   
                ds_o=1'b1;
            end
            default: next_state_r=2'bxx;
        endcase
    end

endmodule

////////////////////Some points to ponder about, experiment and try out////////////
//
// 1. Please name variables meaningfully. They should be short, but descriptive. 
//       Poorly named variables are painful to figure out when you get back to the code even a few days later. 
//       Your teammates won't know what's going on either! Long variables are very annoying to write down and read.
//       The time you invest in having good variables will pay off in spades
//
// 2. Why do I need a default case? What's the benefit of assigning outputs to 'x under default? 
//
// 3. Why do I use suffixes like _i, _o and _r ? What do they mean?
//
// 4. Why so i need @(posedge clk or posedge rst_i) why not just leave reset out of
//    the excitation list and poll reset in a simple @posedge(clk) statement?
//
// 5. Why not just do @(posedge clk or rst_i) in that case?
//
// 6. Notice that case polls next_state_r, not state. What happens if i redo that always block
//    as an always_comb block and poll state instead? Don't i get the same function? 
//
// 7. Why define a default state for next_state_r? Why default to STATEX instead of, say, something like '0 ? 
//    Is that a debug or hw optimization?
//
// 8. On a related note, what if I default next_state_r to RESET? Does it buy my anything? What does it cost me?
//
// 9. Why do I need a default statement in my case statement when I already have a default 
//    STATEX assignment in place?
//10. What happens if I forget to assign an output for the WAIT state in the case statement for the outputs?
//
////////////////////////////////////////////////////////////////////////////////////////
