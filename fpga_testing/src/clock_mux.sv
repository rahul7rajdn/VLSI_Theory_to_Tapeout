module clock_mux (
    input logic ro0_clk_i
    ,input logic nreset_i_async
    ,input logic ro1_clk_i
    ,input logic pad0_clk_i
    ,input logic pad1_clk_i
    ,input logic [3:0] scan_clk_sel
    ,input logic [3:0] scan_clk_out_sel

    ,output logic cpu_clk_o
    ,output logic tile_clk_o
    ,output logic reset_i_async
    ,output logic scan_pad_clk_test_o
    ,input  logic scan_pad_clk_test_en_i
);

    wire scan_pad_clk_test;
    wire nreset_i_sync;

    assign reset_i_async = ~nreset_i_async;

    // Synchronize the reset for async divider.
    reset_synchronizer reset_sync0(
         .clk_i   (cpu_clk_o)
        ,.rstna_i (nreset_i_async)
        ,.rstn_o  (nreset_i_sync)
    );

    // Select the cpu clock. 
    clk_selection clk_sel0 (
        .clk0_i(ro0_clk_i),
        .clk1_i(ro1_clk_i),
        .clk2_i(pad0_clk_i),
        .clk3_i(pad1_clk_i),
        .sel(scan_clk_sel[1:0]),
        .clk_o(cpu_clk_o)
    );

    // Select the tile clock.
    clk_selection clk_sel1 (
        .clk0_i(ro0_clk_i),
        .clk1_i(ro1_clk_i),
        .clk2_i(pad0_clk_i),
        .clk3_i(pad1_clk_i),
        .sel(scan_clk_sel[3:2]),
        .clk_o(tile_clk_o)
    );

    // Asynchronous clock divider for pad out.
    clk_div_ring div0 (
        .clk_i(cpu_clk_o),
        .nreset_i(nreset_i_sync),
        .clk_sel_i(scan_clk_out_sel),
        .div_clk_o(scan_pad_clk_test)
    );

    assign scan_pad_clk_test_o = scan_pad_clk_test & ~scan_pad_clk_test_en_i;

endmodule
