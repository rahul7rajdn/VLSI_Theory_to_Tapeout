Functional Test 8 -  Driver and Monitor Bypass Enabled
======================================================

## Objective

Author: Joshua

Verify the correct operation of CORDIC module when both driver and monitor are bypassed.

## Description
To test the monitor and driver bypass when both are activated, The monitor bypass, driver bypass, LFSR, and SA are enabled. The test python is the same as f1. If the bypass is enabled properly, the output should not be effect by the SA or LFSR being turned on and should match f1's output. 

The Output matches f1, which confirms it works properly.


<!-- <p align="center"> -->

<!-- <p>
<img src="../result/chip/chip_0/f1_ro0/f1_ro0.png" alt="" width="300"/>
</p> -->
