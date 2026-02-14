# Copyright (C) 2019  Intel Corporation. All rights reserved.
# Your use of Intel Corporation's design tools, logic functions 
# and other software and tools, and any partner logic 
# functions, and any output files from any of the foregoing 
# (including device programming or simulation files), and any 
# associated documentation or information are expressly subject 
# to the terms and conditions of the Intel Program License 
# Subscription Agreement, the Intel Quartus Prime License Agreement,
# the Intel FPGA IP License Agreement, or other applicable license
# agreement, including, without limitation, that your use is for
# the sole purpose of programming logic devices manufactured by
# Intel and sold by Intel or its authorized distributors.  Please
# refer to the applicable agreement for further details, at
# https://fpgasoftware.intel.com/eula.

# Quartus Prime: Generate Tcl File for Project
# File: hive_soc_fpga_s26.tcl
# Generated on: Wed Feb 11 20:26:56 2026

# Load Quartus Prime Tcl Project package
package require ::quartus::project

set need_to_close_project 0
set make_assignments 1

# Check that the right project is open
if {[is_project_open]} {
	if {[string compare $quartus(project) "hive_soc_fpga_s26"]} {
		puts "Project hive_soc_fpga_s26 is not open"
		set make_assignments 0
	}
} else {
	# Only open if not already open
	if {[project_exists hive_soc_fpga_s26]} {
		project_open -revision fpga_top hive_soc_fpga_s26
	} else {
		project_new -revision fpga_top hive_soc_fpga_s26
	}
	set need_to_close_project 1
}

# Make assignments
if {$make_assignments} {
	set_global_assignment -name FAMILY "Cyclone V"
	set_global_assignment -name DEVICE 5CSXFC6D6F31C6
	set_global_assignment -name ORIGINAL_QUARTUS_VERSION 19.1.0
	set_global_assignment -name PROJECT_CREATION_TIME_DATE "19:56:45  FEBRUARY 11, 2026"
	set_global_assignment -name LAST_QUARTUS_VERSION "19.1.0 Lite Edition"
	set_global_assignment -name PROJECT_OUTPUT_DIRECTORY output_files
	set_global_assignment -name MIN_CORE_JUNCTION_TEMP 0
	set_global_assignment -name MAX_CORE_JUNCTION_TEMP 85
	set_global_assignment -name ERROR_CHECK_FREQUENCY_DIVISOR 256
	set_global_assignment -name EDA_SIMULATION_TOOL "ModelSim-Altera (SystemVerilog)"
	set_global_assignment -name EDA_TIME_SCALE "1 ps" -section_id eda_simulation
	set_global_assignment -name EDA_OUTPUT_DATA_FORMAT "SYSTEMVERILOG HDL" -section_id eda_simulation
	set_global_assignment -name EDA_GENERATE_FUNCTIONAL_NETLIST OFF -section_id eda_board_design_timing
	set_global_assignment -name EDA_GENERATE_FUNCTIONAL_NETLIST OFF -section_id eda_board_design_symbol
	set_global_assignment -name EDA_GENERATE_FUNCTIONAL_NETLIST OFF -section_id eda_board_design_signal_integrity
	set_global_assignment -name EDA_GENERATE_FUNCTIONAL_NETLIST OFF -section_id eda_board_design_boundary_scan
	set_global_assignment -name SMART_RECOMPILE ON
	set_global_assignment -name POWER_PRESET_COOLING_SOLUTION "23 MM HEAT SINK WITH 200 LFPM AIRFLOW"
	set_global_assignment -name POWER_BOARD_THERMAL_MODEL "NONE (CONSERVATIVE)"
	set_global_assignment -name VERILOG_INPUT_VERSION VERILOG_2001
	set_global_assignment -name VERILOG_SHOW_LMF_MAPPING_MESSAGES OFF
	set_global_assignment -name PARTITION_NETLIST_TYPE SOURCE -section_id Top
	set_global_assignment -name PARTITION_FITTER_PRESERVATION_LEVEL PLACEMENT_AND_ROUTING -section_id Top
	set_global_assignment -name PARTITION_COLOR 16764057 -section_id Top
	set_global_assignment -name TIMING_ANALYZER_MULTICORNER_ANALYSIS ON
	set_global_assignment -name SDC_FILE fpga_top.sdc
	set_global_assignment -name SYSTEMVERILOG_FILE ../src/global_constants.sv
	set_global_assignment -name SYSTEMVERILOG_FILE ../src/wb_spi_master.sv
	set_global_assignment -name SYSTEMVERILOG_FILE ../src/tiles_mem.sv
	set_global_assignment -name SYSTEMVERILOG_FILE ../src/tiles_array.sv
	set_global_assignment -name SYSTEMVERILOG_FILE ../src/spi_slave.sv
	set_global_assignment -name SYSTEMVERILOG_FILE ../src/signal_sync.sv
	set_global_assignment -name SYSTEMVERILOG_FILE ../src/scan_spi_agent.sv
	set_global_assignment -name VERILOG_FILE ../src/scan_cell.v
	set_global_assignment -name VERILOG_FILE ../src/scan_module_test_scan.v
	set_global_assignment -name SYSTEMVERILOG_FILE ../src/reset_synchronizer.sv
	set_global_assignment -name SYSTEMVERILOG_FILE ../src/mem_emulator.sv
	set_global_assignment -name VERILOG_FILE ../src/drive_6dig_7segs.v
	set_global_assignment -name SYSTEMVERILOG_FILE ../src/clock_mux.sv
	set_global_assignment -name SYSTEMVERILOG_FILE ../src/clock_modules.sv
	set_global_assignment -name SYSTEMVERILOG_FILE ../src/fpga_top.sv
	set_location_assignment PIN_AD11 -to capture
	set_location_assignment PIN_AE12 -to nreset_i_async
	set_location_assignment PIN_AD9 -to pad0_clk_i
	set_location_assignment PIN_AD10 -to pad1_clk_i
	set_location_assignment PIN_AD12 -to phi
	set_location_assignment PIN_AC9 -to phi_bar
	set_location_assignment PIN_AC12 -to scan_in
	set_location_assignment PIN_AB12 -to scan_out
	set_location_assignment PIN_AA12 -to update
	set_location_assignment PIN_W17 -to digit0_o[0]
	set_location_assignment PIN_V18 -to digit0_o[1]
	set_location_assignment PIN_AG17 -to digit0_o[2]
	set_location_assignment PIN_AG16 -to digit0_o[3]
	set_location_assignment PIN_AH17 -to digit0_o[4]
	set_location_assignment PIN_AG18 -to digit0_o[5]
	set_location_assignment PIN_AH18 -to digit0_o[6]
	set_location_assignment PIN_AF16 -to digit1_o[0]
	set_location_assignment PIN_V16 -to digit1_o[1]
	set_location_assignment PIN_AE16 -to digit1_o[2]
	set_location_assignment PIN_AD17 -to digit1_o[3]
	set_location_assignment PIN_AE18 -to digit1_o[4]
	set_location_assignment PIN_AE17 -to digit1_o[5]
	set_location_assignment PIN_V17 -to digit1_o[6]
	set_location_assignment PIN_AA21 -to digit2_o[0]
	set_location_assignment PIN_AB17 -to digit2_o[1]
	set_location_assignment PIN_AA18 -to digit2_o[2]
	set_location_assignment PIN_Y17 -to digit2_o[3]
	set_location_assignment PIN_Y18 -to digit2_o[4]
	set_location_assignment PIN_AF18 -to digit2_o[5]
	set_location_assignment PIN_W16 -to digit2_o[6]
	set_location_assignment PIN_Y19 -to digit3_o[0]
	set_location_assignment PIN_W19 -to digit3_o[1]
	set_location_assignment PIN_AD19 -to digit3_o[2]
	set_location_assignment PIN_AA20 -to digit3_o[3]
	set_location_assignment PIN_AC20 -to digit3_o[4]
	set_location_assignment PIN_AA19 -to digit3_o[5]
	set_location_assignment PIN_AD20 -to digit3_o[6]
	set_location_assignment PIN_AD21 -to digit4_o[0]
	set_location_assignment PIN_AG22 -to digit4_o[1]
	set_location_assignment PIN_AE22 -to digit4_o[2]
	set_location_assignment PIN_AE23 -to digit4_o[3]
	set_location_assignment PIN_AG23 -to digit4_o[4]
	set_location_assignment PIN_AF23 -to digit4_o[5]
	set_location_assignment PIN_AH22 -to digit4_o[6]
	set_location_assignment PIN_AF21 -to digit5_o[0]
	set_location_assignment PIN_AG21 -to digit5_o[1]
	set_location_assignment PIN_AF20 -to digit5_o[2]
	set_location_assignment PIN_AG20 -to digit5_o[3]
	set_location_assignment PIN_AE19 -to digit5_o[4]
	set_location_assignment PIN_AF19 -to digit5_o[5]
	set_location_assignment PIN_AB21 -to digit5_o[6]
	set_location_assignment PIN_AF25 -to nreset_i_async_o
	set_location_assignment PIN_AG1 -to riscv_en_i_async
	set_location_assignment PIN_AG3 -to riscv_gpio0_i
	set_location_assignment PIN_AG5 -to riscv_gpio0_o
	set_location_assignment PIN_AG6 -to riscv_gpio1_i
	set_location_assignment PIN_AG7 -to riscv_gpio1_o
	set_location_assignment PIN_AF14 -to ro0_clk_i
	set_location_assignment PIN_AA16 -to ro1_clk_i
	set_location_assignment PIN_AJ1 -to spi_master_miso_o
	set_location_assignment PIN_AJ2 -to spi_master_mosi_i
	set_location_assignment PIN_AH2 -to spi_master_sck_i
	set_location_assignment PIN_AH3 -to spi_master_ss_i
	set_location_assignment PIN_AA24 -to test_clk_o
	set_location_assignment PIN_AC23 -to tiles_clk_en_o
	set_location_assignment PIN_AF24 -to tiles_done_o
	set_location_assignment PIN_AD24 -to tiles_ext_valid_o
	set_location_assignment PIN_AC22 -to tiles_clk_o
	set_location_assignment PIN_AH4 -to uart0_rxd
	set_location_assignment PIN_AH5 -to uart0_txd
	set_location_assignment PIN_AE24 -to test_clk_en_o
	set_location_assignment PIN_AB22 -to cpu_clk_o
	set_instance_assignment -name PARTITION_HIERARCHY root_partition -to | -section_id Top

	# Commit assignments
	export_assignments

	# Close project
	if {$need_to_close_project} {
		project_close
	}
}
