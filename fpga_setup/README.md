# FPGA Setup

Before we move on to emulating the chip, we want to familiarize ourselves with the scan chain. This is good time to **go back to the Design-For-Test lecture** and **review** the basic operation of our scan chain.

This repository contains the Verilog & SystemVerilog files of the actual scan chain implementation that lives on your chip. This is the infrastructure that you will rely on for most of your testing so it makes a lot of sense to try to understand it now.

## Prerequisites

1. Finish [MCU Setup](https://github.gatech.edu/ECE-4804-F22/mcu_setup)
2. Set Up [Test Directory](https://github.gatech.edu/ECE-4804-F22/test_plan_and_directory) on the MCU

## Objectives

1. Properly set up and configure your emulation platform
2. Familiarizing with the scan chain implementation (hardware) and operation (software)

By the end of this assignment your emulation setup should look like the following:
<p align="center">
<img src="./imgs/overview_fpga.png" alt="" width="700"/>
</p>

## FPGA Setup & Configuration

We are using the DE10-standard for this course, which has an Intel (Altera) FPGA in it. The software used to compile the FPGA is Quartus. You can find a written tutorial providing installation instructions and guidelines for Quartus under [_tutorial_](./tutorial/).

1. Install Quartus on your laptop or use a Windows machine in Klaus 1446 that has Quartus installed already.

2. Connect the machine (with Quartus) and FPGA with the provided USB cable, and power on the FPGA by pressing the red button after connecting power supply.

3. We have already created and set up a Quartus project containing the scan RTL files and some initial Pin Assignments under [_fpga_](./fpga/scan/).

4. Under [_src_](./fpga/scan/src/) directory you will find the scan chain cell (scan_cell.v), scan chain module (scan_module.v), and a top level for the FPGA emulation (scan_test_top.sv). **Carefully review** each file. Pay close attention to the annotated comments and questions.

5. Inside the [_scan_](./fpga/scan/) directory you'll find `Scan.qpf`. You can either double-click this file to open the Quartus project or open the project directly from Quartus.

6. Following the steps in the previous linked tutorial: compile the design, and program the DE10-standard with the design.

## Connecting the MCU

There are a total of 10 physical pin connections between the FPGA and MCU; connect them using the figure below as a guide.

**Warning: Double check the MCU and FPGA aligntment before connecting anything. Make sure that the MCU Ethernet port is facing south and the FPGA toggle switches are facing south**

<p align="center">
<img src="./imgs/pin_mapping.png" alt="" width="300"/>
</p>

<p align="center">
<img src="./imgs/gpio_mapping.png" alt="" width="600"/>
</p>

## Running the scan chain script on the MCU

1. Once you have finished connecting your MCU. Power it on.
2. Go to _/test_plan_and_directory/script/scan_drivers_python/examples/_ from the test directory that you cloned.
3. Read through the `scan_example.py` script. Lines 19 and 20 contain an example of how to initialize the scan controller. Make sure you load **Chip-II scan settings**.
4. Run the scan chain example by executing the `scan_example.py` script.

    ```bash
    python scan_example.py
    ```

5. Observe the LEDs near the bottom side of the FPGA. If you see LED[3:0] and LED[7:4] toggling in a counting pattern (from 0 to 15), the basic scan example is working!

**Note:** If the LEDs do not change, double check your pin connections.

## What is the working example doing?

Take a **careful** look at the script `scan_example.py`.

1. First, the script imports scan drivers and other necessary libraries. Take a few minutes to skim over those drivers to get an idea of what is going on behind the scenes.
2. Second, there is a for loop in line 29 that updates the `scan_clk_sel` and `scan_clk_out_sel` signals with values from 0 to 15. It then performs a **scan_in** and **scan_out** operation.

**Pause for a minute and think about the following questions.**

_Q: Does this match your understanding of how to operate a scan chain?_

_Q: What other signals can I scan in and scan out (Hint: check the scan settings)?_

## What are the LEDs indicating?

The LEDs on the FPGA are being used to observe the values that are set to the `scan_clk_sel` and `scan_clk_out_sel` signals that are part of your chip's scan chain module (scan_module.v). This is achieved by connecting the signals from the scan chain module directly to the board's LEDs.

For now, you don't need to understand what they are precisely configuring. Instead think of them as configuration registers that are driving some internal control signals, in this case, the LEDs.

Since the script `scan_example.py` is scanning in multiple times with the value increasing from 0 to 15, the two sets of LEDs [3:0] and [7:4] will blink in a specific pattern.

## Pin Assignments

If you open the pin planner in Quartus, you can see the pin assignments like this (some signal names might differ, check the given pin assignment instead):

<p align="center">
<img src="./imgs/pin_planner.png" alt="" width="1000"/>
</p>

The location column is where we can assign signals from the top level portlist to pins, switches, or LEDs.

You can find the pin numbers that are associated with LEDs and others starting on page 25 of the [DE10 Standard Manual](https://ftp.intel.com/Public/Pub/fpgaup/pub/Intel_Material/Boards/DE10-Standard/DE10_Standard_User_Manual.pdf). You will need to reference this manual for the upcoming exercises.

## Exercises

Exercises 1 and 2 require only require you to modify the python test files on the MCU. Exercises 3 and 4 require you to modify the scan chain RTL files, recompile, update pin placement, reconfigure the FPGA, and update the python test file to show the correct result. Each exercise is meant to be increasingly more difficult.

### Exercise 1: Modified LED Sequence

1. Change the **initial values** of `scan_clk_sel` and `scan_clk_out_sel` so that the LEDs count up starting from 15 and 14, respectively.
2. Next, limit the number of values that are cycled for `scan_clk_sel` to 1, 3, 7, 15, and for `scan_clk_out_sel` to  14, 13, 11, 2.

### Exercise 2: Printing Scan Values

1. Go into the scan_test_top.sv file and find the scan signal that is connected to `SW_input[3:0]` (Note: SW_input is assgined to the toggle switches on the board).
2. Update your test sequence so that you can print the value from the scan signal that you found on step 1.
3. Show that the printed values change as you toggle the switches on the board.

### Exercise 3: Additional Scan Chain Signals

We will connect more signals from our scan chain module to multiple peripherals on the FPGA board. Modify the `scan_test_top.sv` top level file as follows:

1. Add a MUX with 7 inputs: `scan_clk_sel`, `scan_clk_out_sel`, `scan_ro0_s`, `scan_ro1_s`, `scan_ro0_syn_fine`, `scan_ro1_syn_fine`, `scan_tiles_block_sel`. Note that these are all 4-bit signals.
2. Add a 3-bit select signal for the mux to select between the 7 inputs. Assign this select signal to any three toggle switches on the board.
3. Connect the 4-bit output of the MUX to LED[3:0] on the board.
4. Assign LED[9:4] (on the board) to the six single-bit outputs: `scan_clk_out_en`, `scan_ro0_en`, `scan_ro1_en`, `scan_tiles_clk_en`, `tiles_start_i`, `tiles_ext_en_i`.
5. Show how the LEDs change based on the **scan in** values and the toggle switch positions.

The diagram below shows the required modifications:

<p align="center">
<img src="./imgs/ex3_diagram.png" alt="" width="500"/>
</p>

### Exercise 4: Multiply-Accumulate Emulation with Scan

In this exercise we will use the FPGA to emulate a multiply and accumulate (MAC) operation. Recall that your matrix multiplication modules consist of multiple sequential MAC operations. Therefore, think of this MAC unit as a "matrix_mult_simple" module. We will then use scan chain signals to interface your new module.

1. Modify `scan_test_top.sv` to emulate the following MAC operation:

```bash
    ext_ob_data_i[7:0] = (ext_ib_data_o[7:0] * ext_wb_data_o[7:0]) + ext_ps_data_o[7:0]
```

2. Show that your MAC module is correctly computing a multiply and accumulate operation by printing the **scan out** values and passing in the appropriate **scan in** values.

The diagram below shows the expected MAC unit:

<p align="center">
<img src="./imgs/ex4_diagram.png" alt="" width="600"/>
</p>

**Optional:** Assign `ext_ob_data_i[7:0]` to the LEDs on the FPGA board to visualize the MAC output data.
