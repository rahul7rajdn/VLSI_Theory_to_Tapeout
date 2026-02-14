/*
 * Filename: scan_test_top.v
 *
 * Description: This module emulates the Hive SoC's scan chain. It is intended to provide a simple
 *              example to understand the behavior of the scan chain. It also provides a platform
 *              to test and familiarize yourself with the scan chain scripts.
 *
 *              It basically consists of a scan chain connected to FPGA board perihperals:
 *                  - Scan signals are connected through the 2x20 GPIO header (you will jumper these to your PI)
 *                  - SW_input are used to demonstrate how your module drives bits in the scan chain
 *                  - LEDs are used to demonstrate how bits from the scan chain can drive inputs to your module
 */
module scan_test_top
(
	//  input CLK     // 100 MHz clock from the board

    // Scan signals (Connected to GPIOs in the FPGA board. Check Pin Assignement on Quartus)
    input               GPIO_phi,
    input               GPIO_phi_bar,
    input               GPIO_update,
    input               GPIO_capture,
    input               GPIO_scan_in,
    output              GPIO_scan_out,

    // Input signal coming from the toggle switches in the FPGA board
	input logic [9:0]   SW_input,

    // LEDs to display Scan Configurations
    output logic [9:0]  LED_output
);

// Declare scan IO wires
logic       phi_bar_w;
logic       phi_w;
logic       capture_w;
logic       update_w;
logic       scan_out_w;
logic       scan_in_w;

// Connect Scan Signals to the GPIO port signals
assign phi_bar_w        = GPIO_phi_bar;
assign phi_w            = GPIO_phi;
assign capture_w        = GPIO_capture;
assign update_w         = GPIO_update;
assign scan_in_w        = GPIO_scan_in;
assign GPIO_scan_out    = scan_out_w;

//-------------------------------------//
//--- Visualizing the Scan Chain In ---//
//-------------------------------------//
// Objective: Understand how scan in writes values to the scan chain which drive inputs to your module.
// In this case the LEDs represent input ports of your module. Observe how they change as the input scan
// configuration changes on your script.

// Here we are connecting scan chain bits (set as OUTPUT) to the board LEDs. Essentially driving the LEDs
// with the scan configuration bits.

// Q: How do we know which scan bits correspond to outputs from the scan chain? (Hint: scan_module.v)

logic [3:0] scan_clk_sel_w;
logic [3:0] scan_clk_out_sel_w;
assign LED_output[3:0] = scan_clk_sel_w;        // 4 lower LEDs show scan_clk_sel
assign LED_output[7:4] = scan_clk_out_sel_w;    // Next 4 LEDs show scan_clk_out_sel

//-------------------------------------//
//--- Writing to the Scan Chain Out ---//
//-------------------------------------//
// Objective: Understand how to read values that are driven by your module through the scan chain.
// In this case the toggle switches represent output ports of your module. Observe how the scan out
// data changes as you toggle the board's switches.

// Here we connect toggle switches to drive the inputs to the scan chain bits (set as INPUT)
// These values will be reflected in the output after a scan out operation

logic [63:0] tiles_ext_result_o_w;
assign tiles_ext_result_o_w[3:0] = SW_input[3:0];  // Using only 4 lower bits for simplicity

//-------------------------//
//--- PLEASE READ BELOW ---//
//-------------------------//

// YOU ARE ALLOWED TO MODIFY ANYTHING IN THIS FILE :)

//----------------------------//
//--- Scan Module Instance ---//
//----------------------------//
// Q: Where is this module defined?
scan_module sm0 (
        // Scan Interface
        .scan_in(scan_in_w),
        .scan_out(scan_out_w),
        .update(update_w),
        .capture(capture_w),
        .phi(phi_w),
        .phi_bar(phi_bar_w),

        // Clock Configuration Scan Bits
        .scan_clk_sel(scan_clk_sel_w),
        .scan_clk_out_sel(scan_clk_out_sel_w),

        // Additional configuration bits
        .scan_clk_out_en(0),
        .scan_ro0_en(0),
        .scan_ro0_s(0),
        .scan_ro0_fine(0),
        .scan_ro1_en(0),
        .scan_ro1_s(0),
        .scan_ro1_fine(0),
        .scan_ro0_syn_en(0),
        .scan_ro0_syn_fine(0),
        .scan_ro0_syn_div(0),
        .scan_ro1_syn_en(0),
        .scan_ro1_syn_fine(0),
        .scan_ro1_syn_div(0),
        .scan_clk_sel_syn(0),

        .scan_test_wb_sel(0),
        .scan_wb_data_o(0),
        .scan_wb_addr_i(0),
        .scan_wb_we(0),
        .scan_wb_data_i(0),

        // Memory Interface and Config Bits
        .ext_ib_cenb_o(0),
        .ext_ib_wenb_o(0),
        .ext_ib_addr_o(0),
        .ext_ib_data_o(0),
        .ext_ib_data_i(0),
        .ext_wb_cenb_o(0),
        .ext_wb_wenb_o(0),
        .ext_wb_addr_o(0),
        .ext_wb_data_o(0),
        .ext_wb_data_i(0),
        .ext_ob_cenb_o(0),
        .ext_ob_wenb_o(0),
        .ext_ob_addr_o(0),
        .ext_ob_data_o(0),
        .ext_ob_data_i(0),
        .ext_ps_cenb_o(0),
        .ext_ps_wenb_o(0),
        .ext_ps_addr_o(0),
        .ext_ps_data_o(0),
        .ext_ps_data_i(0),

        // Tile Config Bits
        .scan_tiles_block_sel(0),
        .scan_tiles_clk_en(0),
        .tiles_start_i(0),
        .tiles_ext_en_i(0),
        .tiles_test_config_i(0),
        .tiles_data_config_i(0),
        .tiles_ext_inputs_i(0),
        .tiles_ext_result_o(tiles_ext_result_o_w),
        .tiles_ext_valid_o(0),
        .tiles_done_o(0),

        // DLL Config Bits
        .dll0_closed_loop_en(0),
        .dll0_open_loop_ctl(0),
        .dll0_cpol_ctl(0),
        .dll0_bypass(0),
        .dll0_sample_bypass_i(0),
        .dll0_sample_ctl_i(0),
        .dll0_scan_register(0),
        .dll0_stable(0),
        .dll0_lagging(0),
        .dll0_leading(0),
        .dll0_scan_cpol(0),
        .dll0_scan_cpol_bypass(0),
        .tile_to_mem_en(0),

        // CPU Config Bits
        .cpu_ctl_en(0),
        .mem_cpu_unused_i_WENA(0),
        .mem_cpu_unused_i_DA(0),
        .mem_cpu_unused_i_EMAA(0),
        .mem_cpu_unused_i_EMAB(0),
        .mem_cpu_unused_i_TENA(0),
        .mem_cpu_unused_i_BENA(0),
        .mem_cpu_unused_i_TCENA(0),
        .mem_cpu_unused_i_TWENA(0),
        .mem_cpu_unused_i_TAA(0),
        .mem_cpu_unused_i_TDA(0),
        .mem_cpu_unused_i_TQA(0),
        .mem_cpu_unused_i_TENB(0),
        .mem_cpu_unused_i_BENB(0),
        .mem_cpu_unused_i_TCENB(0),
        .mem_cpu_unused_i_TWENB(0),
        .mem_cpu_unused_i_TAB(0),
        .mem_cpu_unused_i_TDB(0),
        .mem_cpu_unused_i_TQB(0),
        .mem_cpu_unused_i_GWENA(0),
        .mem_cpu_unused_i_TGWENA(0),
        .mem_cpu_unused_i_TGWENB(0),
        .mem_cpu_unused_i_RETN(0),
        .mem_cpu_unused_o_CENYA(0),
        .mem_cpu_unused_o_WENYA(0),
        .mem_cpu_unused_o_AYA(0),
        .mem_cpu_unused_o_DYA(0),
        .mem_cpu_unused_o_CENYB(0),
        .mem_cpu_unused_o_WENYB(0),
        .mem_cpu_unused_o_AYB(0),
        .mem_cpu_unused_o_DYB(0),
        .mem_cpu_unused_o_GWENYA(0),
        .mem_cpu_unused_o_GWENYB(0),
        .mem_ib_unused_i_o(0),
        .mem_ib_unused_o_i(0),
        .mem_wb_unused_i_o(0),
        .mem_wb_unused_o_i(0),
        .mem_ob_unused_i_o(0),
        .mem_ob_unused_o_i(0),
        .mem_ps_unused_i_o(0),
        .mem_ps_unused_o_i(0),
        .mem_dummy_dll(0)
);

endmodule

