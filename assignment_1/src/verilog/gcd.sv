/******************************************************************************
 Module Name : gcd
 Description :
	 Great Common Division
	 ! gcd( 6, 2) = 2
	 ! gcd( 9,12) = 3
	 ! gcd(18,12) = 6
*******************************************************************************/

module gcd 
    #(
        parameter    WIDTH = 8
    )
    (
	    input  logic            clk_i, rst_i,   // global
	    input  logic            valid_i,        // start
	    input  logic [WIDTH-1:0]a_i, b_i,       // operands
	    output logic [WIDTH-1:0]gcd_o,          // gcd output
	    output logic            valid_o         // valid_o
    );
    
    //=========================================================================//
    //   Start of Your Code                                                    //
    //=========================================================================//



    //=========================================================================//
    //   End of Your Code                                                      //
    //=========================================================================//

endmodule
