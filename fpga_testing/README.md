# FPGA Testing

In this assignment you will modify, compile, and program the given HiveSoC Emulation RTL. You will then execute functional tests through the scan chain utility and validate your module's behavior.

This year we have decided to make this assignment an individual effort. Please allocate sufficient time as this is expected to be one of the most time consuming assignments of the semester.

## Prerequisites

1. Complete [FPGA Setup](https://github.gatech.edu/ECE-4804-F22/fpga_setup)
2. Fully verified Matrix Mult Wrapper source RTL (systolic project submission)

## Hive SoC Emulation Setup

We have prepared a Quartus Project that emulates the Hive SOC without a RISC-V CPU, so that you can set up the verification flow using scan and expand the given test cases.

In this repository you will find the following directory structure:
```bash
.
├── archive
├── matrix_mult
├── quartus
├── README.md
├── src
```
- **archive:** contains previous year's hive SoC RTL
- **matrix_mult:** contains your systolic project RTL source files (you must add these yourself)
- **quartus:** contains the quartus project files (.qpf, etc)
- **src:** contains all of the RTL files for the HiveSoC and also the [top level](./src/fpga_top.sv) file

Complete the following steps before compiling and programming the FPGA:

0. Read through the given source files `./src` to get an idea of what you are programming on your FPGA. Pay close attention to `clock_mux`, `tiles_array`, and `tiles_mem`
1. Add all of your necessary source files into the `./matrix_mult` directory
2. Open the project in Quartus `./quartus/hive_soc_fpga_s26.qpf`
3. Add your matrix mult source files to the Quartus project
4. Open [tiles_array.sv](./src/tiles_array.sv). Find the section that instantiates your group's matrix_mult_wrapper and uncomment it. Next, comment the assign statements located right under your module. It should look like this:
```
    matrix_mult_wrapper_00 tile_00 (
        .clk_i                ( clk_i                     ),
        .rstn_async_i         ( rstn_async_i              ),
        .en_i                 ( tiles_clk_en       [0]    ),
        .start_i              ( start_i                   ),
        .test_config_i        ( test_config_i             ),
        .data_config_i        ( data_config_i             ),
        ...
    );

    // assign ob_mem_cenb_o_tiles[0]  = '1;
    // assign ob_mem_wenb_o_tiles[0]  = '1;
    ...
```

Note: Some module's partial sum memory connections have been commented out (ps_mem_*) as well as the sample_clk_o connection

5. Double check your pin assignments. They should match the following image:

<p align="center">
<img src="./imgs/pin_assign_0.png" alt="" width="700"/>
<img src="./imgs/pin_assign_1.png" alt="" width="700"/>
</p>

6. Compile and program your FPGA (Note that the compilation will take ~1 hour. Make sure to store the generated binary in a known location so that you can reuse it)

Note: You are allowed to share the FPGA binary with your group members, but make sure to go over the emulation RTL yourself :)

## Testing Environment

Now, it is time to begin writing the tests that will be used to verify and characterize your chip. As we do not yet have the chip at this time, you will instead design these tests using the FPGA as a substitute. Then, once the chips arrive, you will be able to use these same tests to validate the chip.

You likely have already performed many of these tests in RTL- the goal here is to be able to configure your module and see the same behavior in hardware.

### Scan Chain Signals

Below is a list of relevant scan signals that you need to configure in order to succesfully test your design:

| Signal                              | Description                      |
|-------------------------------------|----------------------------------|
| `scan_clk_sel` | Selects from four clock sources (ro0, ro1, pad0, and pad1) |
| `ext_[ib/wb/ob/ps]_cenb_o` | Top level memory chip enable (Active Low) |
| `ext_[ib/wb/ob/ps]_wenb_o` | Top level memory write enable (Active Low) |
| `ext_[ib/wb/ob/ps]_addr_o` | Top level memory address |
| `ext_[ib/wb/ob/ps]_data_[i/o]` | Top level memory data IO |
| `scan_tiles_block_sel` | Selects one out of 16 `matrix_mult_wrapper` modules
| `scan_tiles_clk_en` | Enables the clock signal for the selected tile (global clock gating) |
| `tiles_start_i` | Start signal for the selected tile |
| `tiles_ext_en_i` | External enable signal for the selected tile |
| `tiles_test_config_i` | Test configration for selected tile (test_config_struct) |
| `tiles_data_config_i` | Data configration for selected tile (data_config_struct) |
| `tiles_external_inputs_i` | External input signals for selected tile (external_inputs_struct) |
| `tiles_external_result_o` | Output results signal for the selected tile |
| `tiles_external_valid_o` | Output valid signal for the selected tile |
| `tiles_done_o` | Output done signal for the selected tile |
| `tiles_to_mem_en` | Enables tile to memory communication |
| `cpu_ctl_en` | Enables the RISC-V CPU to control the memories and the selected tile |

### Test Plan: Validation

The first step is validating that your chip is functional. Use your knowledge from the testcases that you created to verify your design in the Fall semester to create functional tests for the following conditions:

1. External Mode: Weight Loading
2. External Mode: Matrix Multiplication
3. BiST Mode: Driver Bypass (DUT & Signature Analyzer enabled)
4. BiST Mode: Monitor Bypass (LSFR & DUT enabled)
5. BiST Mode: No Bypass (LSFR, DUT, and Signature Analyzer enabled)
6. Memory Mode: Matrix Multiplication
7. Memory Mode: Matrix Multiplication with Negative Matrices
8. Memory Mode: Matrix Multiplication with Saturation

Each test case and result should follow the format specified in the [Test Directory](https://github.gatech.edu/ECE-4804-F22/test_plan_and_directory) repository.

### Test Plan: Characterization

After the chip is validated to be functional, we will then want to characterize the chip. Due to the limitations of emulation we will leave the Characterization tests for the upcoming testing assignment (Chip-I Testing), which will focus on Characterization tests. Here's a list of some of the tasks you will be performing:
1. Ring Oscillator Characterization (VDD vs Freqeuncy)
2. Dynamic Current Measurement
3. Leakage Current Measurement

## Apendix A - Quartus project creation

Create a new empty project in Quartus.

<p align="center">
<img src="./imgs/1_new_project.png" alt="" width="700"/>
</p>

Add all files from folder src, fpga_top.sdc from quartus folder and your matrix mult verilog files.

<p align="center">
<img src="./imgs/4_files.png" alt="" width="700"/>
</p>

Select your device.

<p align="center">
<img src="./imgs/2_device_selection.png" alt="" width="700"/>
</p>

Select EDA tool settings

<p align="center">
<img src="./imgs/3_eda_tool_settings.png" alt="" width="700"/>
</p>

Summary should look like this

<p align="center">
<img src="./imgs/6_summary.png" alt="" width="700"/>
</p>

Go to Assignments / Settings / Compiler Settings / Verilog HDL Input and select Verilog-2001

<p align="center">
<img src="./imgs/5_verilog_input.png" alt="" width="700"/>
</p>

You can also select Smart compilation under Compilation Process Settings. This helps compilation run faster after the first one.

<p align="center">
<img src="./imgs/7_smart_comp.png" alt="" width="700"/>
</p>

Go to View / Utility Windows / Tcl Console, and copy and paste the following instructions in the Tcl console that just opened. This will configure all your pins.

```
# ============== PIN ASSIGNMENTS ===============
# ---------------- GPIO Header -----------------
set_location_assignment PIN_AD11 -to capture
set_location_assignment PIN_AE12 -to nreset_i_async
set_location_assignment PIN_AD9 -to pad0_clk_i
set_location_assignment PIN_AD10 -to pad1_clk_i
set_location_assignment PIN_AD12 -to phi
set_location_assignment PIN_AC9 -to phi_bar
set_location_assignment PIN_AC12 -to scan_in
set_location_assignment PIN_AB12 -to scan_out
set_location_assignment PIN_AA12 -to update
set_location_assignment PIN_AG1 -to riscv_en_i_async
set_location_assignment PIN_AG3 -to riscv_gpio0_i
set_location_assignment PIN_AG5 -to riscv_gpio0_o
set_location_assignment PIN_AG6 -to riscv_gpio1_i
set_location_assignment PIN_AG7 -to riscv_gpio1_o
set_location_assignment PIN_AJ1 -to spi_master_miso_o
set_location_assignment PIN_AJ2 -to spi_master_mosi_i
set_location_assignment PIN_AH2 -to spi_master_sck_i
set_location_assignment PIN_AH3 -to spi_master_ss_i
set_location_assignment PIN_AH4 -to uart0_rxd
set_location_assignment PIN_AH5 -to uart0_txd
# ------------------- LEDs ---------------------
# LED[0]
set_location_assignment PIN_AA24 -to test_clk_o
# LED[1]
# set_location_assignment PIN_AB23 -to tiles_clk_o
# LED[2]
set_location_assignment PIN_AC23 -to tiles_clk_en_o
# LED[3]
set_location_assignment PIN_AD24 -to tiles_ext_valid_o
# LED[4]
set_location_assignment PIN_AG25 -to tiles_done_o
# LED[5]
set_location_assignment PIN_AF25 -to nreset_i_async_o
# LED[6]
set_location_assignment PIN_AE24 -to test_clk_en_o
# LED[7]
set_location_assignment PIN_AF24 -to tiles_done_o
# LED[8]
set_location_assignment PIN_AB22 -to cpu_clk_o
# LED[9]
set_location_assignment PIN_AC22 -to tiles_clk_o
# ------------------ CLOCKS -------------------
# CLOCK_50
set_location_assignment PIN_AF14 -to ro0_clk_i
# CLOCK2_50
set_location_assignment PIN_AA16 -to ro1_clk_i
# ------------- 7-SEGMENT DISPLAYS ------------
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

```

If you go to Project / Generate Tcl File for Project, Quartus will generate a tcl file with the description of your project and it should look like [hive_soc_fpga_s26.tcl](./quartus/hive_soc_fpga_s26.tcl). You can compare both files and also copy paste commands into the tcl console if needed.