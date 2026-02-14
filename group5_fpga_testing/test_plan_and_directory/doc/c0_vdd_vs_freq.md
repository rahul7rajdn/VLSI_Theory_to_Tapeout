Characteristic Test 0 -  VDD Tile vs. Ring Oscillator Frequency
===================================
Author: Ivan Mix

## Objective
The primary objective of this test is to determine the operating ranges of the CORDIC module under varying supply voltages (`VDD_tile`) and ring oscillator settings (`scan_ro0_s` and `scan_ro0_fine`). By sweeping `VDD_tile` across specified voltages and adjusting the ring oscillator frequency, the test verifies whether the module can successfully pass the Linear Feedback Shift Register (LFSR) and Sense Amplifier (SA) test cases at each setting. This establishes a correlation between supply voltage, ring oscillator frequency, and functional reliability of the design.

## Description
This test can be performed by running the `c0_vdd_vs_freq.py` in the test_plan_and_directory/script folder. This test currently follows the following procedures:

1. **Test Procedure**  
   - **Voltage Sweep (VDD_tile):**  
     The script instructs the user to manually set `VDD_tile` from 0.6 V to 1.2 V in increments of 0.1 V. The script prompts the user to wait until the supply is stable before proceeding.
   - **Ring Oscillator Frequency Sweep:**  
     - The script scans in two parameters:  
       - `scan_ro0_s` (4-bit coarse frequency control)  
       - `scan_ro0_fine` (2-bit fine frequency control)  
     - These parameters are iterated over their respective ranges (`0x0` through `0xF` for `scan_ro0_s` and `0x0` through `0x3` for `scan_ro0_fine`), giving a comprehensive sweep of frequency settings. Here `scan_ro0_s` offers coarser control the of the frequency and `scan_ro0_fine` provides a finer control fo the ro.
   - **Measurement on Oscilloscope:**  
     - The pin `ro_sample` is enabled by setting `scan_clk_out_en = 1'b0`, allowing the ring oscillator output to be measured externally.  
     - The user measures the output frequency with an oscilloscope and inputs the measured value back into the script.
   - **Validation Through LFSR and SA Tests:**  
     - Each combination of supply voltage and oscillator frequency is validated by running the LFSR and SA tests.  
     - If both tests pass, the combination is considered valid; otherwise, it is flagged as failing.
     - Currently, it is implemented with `True, True`; however, once testing upon the chip begins this will be changed to appropriately test for LFSR.  Also there so that if any issues occur during testing, we can narrow down the problem better.
   - **Logging Results:**  
     - The script captures all inputs, outputs, and test outcomes in a results file (`c0_vdd_vs_freq.txt`).  
     - Information is logged in a tabular format, listing the supply voltage, coarse/fine ring oscillator settings, measured frequency and pass/fail statuses.

2. **Test Script and Configurations**  
   - The Python script `c0_vdd_vs_freq.py` manages the scan settings, prompts the user for manual steps (such as setting the power supply and measuring with an oscilloscope), and records the final results to a log file.  
   - It relies on external configuration (`c0_vdd_vs_freq_config.txt`) and sequence (`c0_vdd_vs_freq_seq.txt`) files, which define the scan chain registers and sequence logic.

3. **Expected Outcome**  
   - This test ensures that the design operates correctly across a range of practical voltage levels and ring oscillator frequencies.  
   - It provides valuable data about the voltage margins and speed capabilities of the CORDIC module within the FPGA or ASIC environment.

## Links
1. [Scan_Config](../test_code/c0_vdd_vs_freq/c0_vdd_vs_freq_config.txt)
2. [Scan_Seq](../test_code/c0_vdd_vs_freq/c0_vdd_vs_freq_seq.txt)
3. [Script](../script/c0_vdd_vs_freq.py)
4. [Results](../result/fpga/c0_vdd_vs_freq/c0_vdd_vs_freq.txt)
