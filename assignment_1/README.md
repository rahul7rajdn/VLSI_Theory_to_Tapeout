Assignment 1
============
In this assignment, you will design a module to perform GCD(Great Common Division), and verify it. You will leverage the learning from [tutoral_0](https://github.gatech.edu/ECE-4804-F22/tutorial_0.git) and [tutorial_1](https://github.gatech.edu/ECE-4804-F22/tutorial_1.git) and go through the same design and verification cycle with minimum files provided.

## Objectives
1. Practice _efficiently_ and _elegantly_ mapping a function to a digital circuit
2. Polish the learnt verilog design techniques
3. Implement a test framework to verify the design
4. Come up with test cases to verify the design
5. Be familiar with the design and verification frame work
6. Understand and modify makefile to function corrrectly

## Greatest Common Divider
Given two integers `a` and `b`, the greatest common divisor `gcd(a, b)` is the largest number which divides both numbers with a remainder of zero. For example: 
```
gcd(15, 9) = 3
gcd(60, 84) = 12
```

## Directory & Files
The provided files are organized as follow:
```bash
|
|-assignment_1-|
               |-src-|
               |     |-verilog---|
               |     |           |-gcd.sv
               |     |           |-tb_gcd.sv
               |     |           |-task.sv
               |     |
               |     |-Makefiles-|
               |     |           |-Makefile_sim_presyn
               |
               |-sim-|
               |     |-behav
               |
               |-scripts-
               |-include.json-      (autograder)
               |-submit.sh-         (autograder)
```
1. `gcd.sv` is a skeleton with pre-defined inputs, outputs and parameters. **Do not change these port names**
2. `tb_gcd.sv` is a place holder for your own tb.
3. `task.sv` has the initiate, reset sequences and one test case.
4. `Makefile_sim_presyn` is a place holder for your own makefile.
5. `scripts` directory contains utility scripts.
6. `include.json` is a configuration file passed as input to the autograder.
7. `submit.sh` utility script to submit your assignment to the autograder.

## Instructions
### GCD module behavior
If we take the provided test case **gcd_15_9** in `task.sv` as an example.
1. The module is reset before giving any test case.
```
rst_i=1, valid_i=0, a_i=  0, b_i=  0, valid_o=0, gcd_o=  0 
```
2. Inputs are set to the desired value for one cycle. `valid_i` informs the module to start calculating the GCD of the two given integers `a_i` and `b_i`.
```
rst_i=0, valid_i=1, a_i= 15, b_i=  9, valid_o=0, gcd_o=  0 
```
3. After some cycles, `valid_o` should be set to 1 to indicate that the calculation is done and the GCD is presented on `gcd_o`. 'gcd_o' should not change while 'valid_o' is set to 1.
```
rst_i=0, valid_i=0, a_i=  0, b_i=  0, valid_o=1, gcd_o=  3 
```

### GCD algorithm
1. There are several algorithms for computing the greatest common divisor and any algorithm is welcomed. The performance of your GCD is not graded.
2. The two integers `a` and `b` are limited to positive integers in this assignment, so combinations involving negative integers and zero are not a concern.

### Files
1. Please do not touch the module name **gcd**, inputs, outputs and params in `gcd.sv` as those are required to properly test your submission. In addition, do not modify sections in the autograder related files (`submit.sh`) that specify so.
2. You can instantiate more modules within `gcd.sv` if you see fit. Remember to make sure your makefile handles those additional modules by adding them appropriately on your `.include` filelist as well as updating `include.json` for the autograder submission.
3. Minimal test cases are provided in `task.sv`, and there are hidden test cases to verify your submission.

## Rubric
Due to the increase in the class capacity, we have had to resort to a different grading methodology for this assignment. Ideally, we would follow the grading rubric presented below. However, it is not possible to hand grade 50+ verilog assignments and provide useful feedback in a timely manner. Instead we have switched to an autograder which will run tests on your submitted verilog and grade it based on number passing tests (correctness). In other words, your grade is purely defined by the number of tests that it passes on the autograder. This will be a score out of 100%.

We still highly encourage you to follow the rubric specified below, as it provides a set of useful design practices to look out for when writing verilog. Although you won't be graded for it in this assignment, it will be extremely helpful for you to write good verilog. We cannot stress how important this will be for future assignments (including the project). So please take the time and effort to learn how to write verilog properly. 

### Old Rubric

1. ( **3 points) Correctness** -
The GCD should be calculated correctly and should be output within *n^2 + 4* cycles where *n=log_2(a_i) + log_2(b_i)*. This is measured from the start of the calculation to when 'valid_o' is set to 1.

2. **( 3 points) Test Framework** -
Test framework speeds up the verification process and allows more iteration. Tests that stimulate design corner cases are also important.

3. **( 2 points) Configurability and Good Practices** -
The use of structs, parameters, typedefs, and modules as well as the good practices from the required reading to support the development of a clear, configurable and scalable design.

4. **( 1 points) Readability** -
The purpose of logics, modules... should be easily understood by their name, and comments that help user follow the code.

5. **( 1 points) Readme** -
A good readme is brief and precise and allows user to understand the project and how to use it.

## Comments
Like any design/programming activity, spending a good amount of time on arriving at a _simple_, _clean_ and _concise_ FSM state diagram is the key. 
The first diagram you come up with (at least initially) is rarely the one you end up with if you look hard enough. A very common mistake among beginner designers is what we call "state-inflation". While we will not grade you for the least number of states in your design, do consider minimizing the number of states and arithmetic modules in your design. 
Having a good verification regression flow will save you countless hours when doing design modifications/improvements so don't cheap out on it and spend a reasonable amount of time thinking about your verification.

## Autograder Submission
Before being able to submit, first double check that you have been added to the `4804-ece` linux group by entering the following command on your terminal:
```bash
groups | grep "4804-ece"
```
If you see the group name `4804-ece` highlighted then you have been sucesfully added to the team and can proceed with the submission. However, if you got a blank output it means you haven't been added to the required group. Please inform your TA.

Update the requried autograder files:
### `include.json`
Open the `include.json` file and update the `student_info` section with the appropriate information. Next, update the `design_files` section to include all the necessary design files. The following example has a `gcd.sv` and `gcd_pkg.sv` verilog source files, therefore `include.json` would look like:
```json
{
    "student_info": {
        "name": "George Burdell",
        "GTID": "123456789",
        "email": "gburdell3@gatech.edu",
        "top_level_module": "gcd",
        "design_files": [
            "gcd_pkg.sv",     // additional pkg file
            "gcd.sv"          // gcd module is implemented here
        ],
        "testbench_files": [  // used to tell the autograder what files to ignore
            "tb_gcd.sv",
            "task.sv"
        ]
    }
}
```
**Warning**: Do not include any comments on `include.json`. The comments on the example above are for illustration purposes. Keep in mind that .json files are **data-only**, meaning that comments will be parsed as data!

### `submit.sh`
Open `submit.sh` and update your GT username. Next execute the script by entering the following lines on your terminal. Make sure your shell is set to `tcsh`:
```bash
submit.sh
```
This script will automatically copy your submission to the autograder and validate your submission.

### Invalid Submissions
In the case that you get an invalid submission message, double-check the following:
1. Make sure that your _pkg.sv files are listed before your gcd.sv file
2. Make sure that you updated both `include.json` and `submit.sh`
3. Double check that you have been added to the `4804-ece` linux group

If you encounter any further issues with the autograder, please let your TA know.

## Canvas Submission
Please submit one compressed <gt_id>_assignment_1.tar.gz to Canvas with all the files listed and structured as follows:

```bash
|
|-assignment_1-|
               |-src-|
               |     |-verilog---|
               |     |           |-gcd.sv
               |     |           |-tb_gcd.sv
               |     |           |-task.sv
               |     |           |-other_design_files
               |     |
               |     |-Makefiles-|
               |     |           |-Makefile_sim_presyn
               |
               |-sim-|
               |     |-behav-----|
               |                 |-other_tb_files
               |-scripts-
               |-include.json-
               |-submit.sh-
               |-readme.txt-
```
You can compress the entire assignment_1 directory with this command:

```bash
tar -czvf <gt_id>_assignment_1.tar.gz assignment_1
```
Please include only the files that are necessary such as design, tb, makefile and readme. Do not include any intermediate sim files or log files.