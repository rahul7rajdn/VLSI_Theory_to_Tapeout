module mem_emulator #(parameter WIDTH=32, SIZE=256) (
    // Port A
	input  logic                    pa_clk_i,
	input  logic                    pa_cenb_i,	// memory enable, active low
	input  logic                    pa_wenb_i,	// write enable, active low
	input  logic [$clog2(SIZE)-1:0] pa_addr_i,	// address
	input  logic [WIDTH-1:0]        pa_d_i,	    // input data
	output logic [WIDTH-1:0]        pa_q_o,	    // output data
    // Port B
	input  logic                    pb_clk_i,
	input  logic                    pb_cenb_i,	// memory enable, active low
	input  logic                    pb_wenb_i,	// write enable, active low
	input  logic [$clog2(SIZE)-1:0] pb_addr_i,	// address
	input  logic [WIDTH-1:0]        pb_d_i,	    // input data
	output logic [WIDTH-1:0]        pb_q_o		// output data
);
    // registers
	logic [WIDTH-1:0] data [SIZE-1:0];
	
    // Read Port A
	always @(posedge pa_clk_i) begin
		if (~pa_cenb_i) begin
			if (pa_wenb_i) begin // read
				pa_q_o <= data[pa_addr_i];			
			end else begin	// write
				data[pa_addr_i] <= pa_d_i;			
			end
		end
	end

    // Read Port B
	always @(posedge pb_clk_i) begin
		if (~pb_cenb_i) begin
			if (pb_wenb_i) begin // read
				pb_q_o <= data[pb_addr_i];			
			end else begin	// write
				data[pb_addr_i] <= pb_d_i;			
			end
		end
	end

endmodule //mem_emulator