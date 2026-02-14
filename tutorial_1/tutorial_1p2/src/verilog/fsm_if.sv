// Interface for FSM
//   Used to allow driver class to access FSM signals
interface fsm_if
(
    // is this clock used for clocking blocks or something?
    input logic clk
);
    // FSM module signals
    // Do these signals match FSM? Do they need to be named strictly the same?
    logic rst;  // reset
    logic go;   // go signal
    logic wb;   // wiat bypass signal
    logic rd;   // read signal
    logic ds;   // done signal

endinterface //fsm_if