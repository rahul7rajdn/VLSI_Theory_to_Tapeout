Functional Test 5 -  Vectoring Mode with Non-zero Z input
Author: Rahul Raj D N
=========================================================

## Objective

Verify the correct operation of CORDIC module when the Z input is not equal to 0.

## Description
`python test_plan_and_directory/script/f5_vect_non0_Z.py` is the command to run this test

Below are the test cases:

1. Test 3a:
    * (x,y) = (1,1) with z = 45deg; 
    * expected output = decimal(1.414, 0, 1.57) = hexa(x = 2d47, y = 0, z = 3245)

2. Test 3b:
    * (x,y) = (-1,1) with z = 45deg; 
    * expected output = decimal(1.414, 0, 3.14) = hexa(x = 2d47, y = 0, z = 6489)


3. Test 3c:
    * (x,y) = (-1,-1) with z = 45deg; 
    * expected output = decimal(1.414, 0, 4.71) = hexa(x = 2d47, y = 0, z = 96cd)

4. Test 3d:
    * (x,y) = (1,-1) with z = 45deg; 
    * expected output = decimal(1.414, 0, 6.28) = hexa(x = 2d47, y = 0, z = c911)

## Links

1. [Scan_Config](../test_code/f5_vect_non0_Z/f5_vect_non0_Z_config.txt)
2. [Scan_Seq](../test_code/f5_vect_non0_Z/f5_vect_non0_Z_seq.txt)
3. [Script](../script/f5_vect_non0_Z.py)
4. [Results](../result/fpga/f5_vect_non0_Z/f5_vect_non0_Z.txt)