Functional Test 2 -  Rotation Mode with Z input > 1.8
=====================================================
Author: Jacob Dudik

## Objective

Verify the correct operation of CORDIC module when the Z input is greater than the max input (1.8) or less than the min input (-1.8).

## Description

This test can be performed by running the `f2_rot_Z_greater_1.8.py` in the test_plan_and_directory/script folder. This test currently tests 2 sets of input values, all of whose initial vectors are on the unit circle. These inputs inlcude:

1. A vector at 0 degrees on the unit circle rotated by 180 degrees (3.14 radians)
2. A vector at 90 degrees on the unit circle rotated by 180 degrees (3.14 radians)

The logical outputs of each test vector are:

1. A vector at 180 degrees on the unit circle (x=-1, y=0, z= 0)
2. A vector at 270 degrees on the unit circle (x=0, y=-1, z= 0)

## Links

1. [Scan_Config](../test_code/f2_rot_Z_greater_1.8/f2_rot_Z_greater_1.8_config.txt)
2. [Scan_Seq](../test_code/f2_rot_Z_greater_1.8/f2_rot_Z_greater_1.8_seq.txt)
3. [Script](../script/f2_rot_Z_greater_1.8.py)
4. [Results](../result/fpga/f2_rot_Z_greater_1.8/f2_rot_Z_greater_1.8.txt)
