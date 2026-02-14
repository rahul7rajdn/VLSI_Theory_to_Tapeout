Characteristic Test 0 -  VDD Tile vs. Ring Oscillator Frequency
===================================
Author: Ivan Mix

## Objective
The primary objective of this test is to measure the power consumption of the CORDIC tile by quantifying two key current components:
1. **Leakage Current** (the current flowing when the tile is idle and clocks are disabled).
2. **Dynamic Current** (the additional current drawn when the tile is actively running, compared to the leakage baseline).

By sweeping `VDD_TILE` from 0.6 V to 1.2 V, the test helps identify how supply voltage influences both leakage and dynamic currents. These measurements can inform power budgeting and design optimizations for low-power or high-performance applications.

## Description
This test can be performed by running the `c1_current.py` in the test_plan_and_directory/script folder. This test currently prioritizes the following:

1. **Leakage Current Measurement**  
   - The test first places the tile into a “leakage mode” by disabling the ring oscillator, clock gating signals and other active modules, essentially getting rid of all switching activity (e.g., LFSR, SA, and CORDIC).  
   - By connecting a multimeter in series with the power supply, you can measure the idle current at each voltage step from 0.6 V to 1.2 V.

2. **Dynamic Current Measurement**  
   - The tile is then placed into an “active mode” by enabling the ring oscillator, LFSR, SA and any other blocks necessary to operate the CORDIC logic.  
   - At each voltage step, the total current is measured and recorded.  
   - The dynamic current is calculated by subtracting the measured leakage current from the active current. This value captures switching and operational power usage for the CORDIC and its supporting logic (SA, LFSR, etc.).

3. **Test Script Overview**  
   - The provided Python script (`c1_current.py`) automates the scan settings, disabling or enabling tile components for leakage/dynamic measurements and prompts the user to enter their measured current values.  
   - It records these current values—along with the calculated dynamic current—in the `c1_current.txt` results file.

## Links
1. [Scan_Config](../test_code/c1_current/c1_current_config.txt)
2. [Scan_Seq](../test_code/c1_current/c1_current_seq.txt)
3. [Script](../script/c1_current.py)
4. [Results](../result/fpga/c1_current/c1_current.txt)