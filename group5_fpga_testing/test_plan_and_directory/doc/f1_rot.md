Functional Test 1 -  Rotation Mode Test
=======================================

Author: Jacob Dudik

## Objective

Verify the correct operation of CORDIC module using several roation mode tests.

## Description

This test can be performed by running the `f1_rot.py` in the test_plan_and_directory/script folder. This test currently tests 4 sets of input values, all of whose initial vectors are on the unit circle. These inputs inlcude:

1. A vector at 45 degrees on the unit circle rotated by 45 degrees
2. A vector at 135 degrees on the unit circle rotated by 45 degrees
3. A vector at 225 degrees on the unit circle rotated by 45 degrees
4. A vector at 315 degrees on the unit circle rotated by 45 degrees

These vectors cover all quadrants and the results are easily verifiable by inspection (while the automated testing script is in production). The logical outputs of each test vector are:

1. A vector at 90 degrees on the unit circle (x=0, y=1, z= 0)
2. A vector at 180 degrees on the unit circle (x=-1, y=0, z= 0)
3. A vector at 270 degrees on the unit circle (x=0, y=-1, z= 0)
4. A vector at 360 degrees on the unit circle (x=1, y=0, z= 0)

## Links

1. [Scan_Config](../test_code/f1_rot/f1_rot_config.txt)
2. [Scan_Seq](../test_code/f1_rot/f1_rot_seq.txt)
3. [Script](../script/f1_rot.py)
4. [Results](../result/fpga/f1_rot/f1_rot.txt)

<!-- <p align="center"> -->

<!-- <p>
<img src="../result/chip/chip_0/f1_ro0/f1_ro0.png" alt="" width="300"/>
</p> -->
