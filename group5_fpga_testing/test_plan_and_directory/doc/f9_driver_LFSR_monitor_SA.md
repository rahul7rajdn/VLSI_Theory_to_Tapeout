Functional Test 9 -  Driver in LFSR Mode and Monitor in SA Mode
===============================================================

## Objective
Author: Joshua
Verify the correct operation of CORDIC module when using the LFSR and SA are used to generate psudo random inputs.

## Description
To confirm the LFSR and SA, we enabled both of them and turned off all bypasses besides the Cordic bypass. If the input was pseudorandom and not what we input, this would confirm that the LFSR was working. Additionally, with Cordic Bypassed, if the output doesn't match the input, this would show that the SA was working. 




<!-- <p align="center"> -->

<!-- <p>
<img src="../result/chip/chip_0/f1_ro0/f1_ro0.png" alt="" width="300"/>
</p> -->
