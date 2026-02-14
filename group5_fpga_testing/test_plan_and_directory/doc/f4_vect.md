Functional Test 4 -  Vectoring Mode
===================================
Author: Ivan Mix and Jacob Dudik 

## Objective

Verify the correct operation of CORDIC module using several vector mode tests.

## Description

This test can be performed by running the `f4_vect.py` in the test_plan_and_directory/script folder. This test currently tests 4 sets of input values, all of whose initial vectors are on the unit circle. These inputs inlcude:

1. A vector at 45 degrees on the unit circle
2. A vector at 135 degrees on the unit circle
3. A vector at 225 degrees on the unit circle
4. A vector at 315 degrees on the unit circle

The logical outputs of each test vector are:

1. A vector at 180 degrees on the unit circle (x=1, y=0, z= 45)
2. A vector at 270 degrees on the unit circle (x=1, y=0, z= 135)
3. A vector at 180 degrees on the unit circle (x=1, y=0, z= 225)
4. A vector at 270 degrees on the unit circle (x=1, y=0, z= 315)

## Links

1. [Scan_Config](../test_code/f4_vect/f4_vect_config.txt)
2. [Scan_Seq](../test_code/f4_vect/f4_vect_seq.txt)
3. [Script](../script/f4_vect.py)
4. [Results](../result/fpga/f4_vect/f4_vect.txt)
