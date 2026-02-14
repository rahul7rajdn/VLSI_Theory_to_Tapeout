Functional Test 3 -  Rotation Mode with Negative X, Y, and Z Inputs
Author: Rahul Raj D N
===================================================================

## Objective

Verify the correct operation of CORDIC module when X, Y, and Z inputs are negative;
Also test the combinations with different inputs being negative.

## Description
`python test_plan_and_directory/script/f3_rot_neg_xyz.py` is the command to run this test

Below are the test cases:
1. Test 3a:
    * (x,y) = (-1,-1), rotated by z = -45deg; (all values are negative)
    * expected output = decimal(-1.414, 0, 0) = hexa(x = 3d2bc, y = 0, z = 0)

2. Test 3b:
    * (x,y) = (1,1), rotated by z = -45deg; 
    * expected output = decimal(1.414, 0, 0) = hexa(x = 2d47, y = 0, z = 0)


3. Test 3c:
    * (x,y) = (-1,1), rotated by z = -45deg; 
    * expected output = decimal(0, 1.414, 0) = hexa( x = 0, y = 2d44, z = 0)

4. Test 3d:
    * (x,y) = (1,-1), rotated by z = -45deg; 
    * expected output = decimal(0, -1.414, 0) = hexa( x = 0, y = 3d2b9, z = 0)

5. Test 3e:
    * (x,y) = (1,1), rotated by z = -135deg; 
    * expected output = decimal(0, -1.414, 0) = hexa( x = 0, y = 3d2bc, z = 0)

6. Test 3f:
    * (x,y) = (-1,1), rotated by z = -135deg; 
    * expected output = decimal(1.414, 0, 0) = hexa( x = 2d44, y = 0, z = 0)    

7. Test 3g:
    * (x,y) = (-1,-1), rotated by z = -135deg;  (all values are negative)
    * expected output = decimal(0, 1.414, 0) = hexa( x = 0, y = 2d47, z = 0)  

8. Test 3h:
    * (x,y) = (1,-1), rotated by z = -135deg; 
    * expected output = decimal(-1.414, 0, 0) = hexa( x = 3d2b9, y = 0, z = 0)  
    
## Links

1. [Scan_Config](../test_code/f3_rot_neg_xyz/f3_rot_neg_xyz_config.txt)
2. [Scan_Seq](../test_code/f3_rot_neg_xyz/f3_rot_neg_xyz_seq.txt)
3. [Script](../script/f3_rot_neg_xyz.py)
4. [Results](../result/fpga/f3_rot_neg_xyz/f3_rot_neg_xyz.txt)

