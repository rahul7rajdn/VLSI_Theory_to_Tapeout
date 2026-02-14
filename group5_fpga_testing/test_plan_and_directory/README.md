Test Plan and Directory Setup
================================
Before you start to test, it is important to have a test plan and a corresponding method to organize the tests and document the results. This repository provides an example directory structure as a starting point for you to develop a test plan.

## Directory Structure
The overall directory structure is shown below. The prefix _f0_ stands for _**functional test 0**_ and _c0_ stands for _**characteristic test 0**_. Functional tests focus on verifying the "correctness" of the setup and chip. This includes the MCU functionality, PCB components, ring oscillators, scan operations, etc. After checking that the setup is working as expected, the performance of your design can be measured with characteristic tests such as a VDD sweep and a clock frequency sweep. The files in this directory are all placeholders with the exception of the _/script/scan_drivers_python/_ directory, which contains the files necessary to communicate the with the FPGA and Chip using scan.

```cmd
.
├── doc
│   ├── c0_ro0_transfer_curve.md
│   ├── f0_smoke.md
│   └── f1_ro0.md
├── README.md
├── result
│   ├── chip
│   │   ├── chip_0
│   │   │   ├── c0_ro0_transfer_curve
│   │   │   │   └── readme.md
│   │   │   ├── f0_smoke
│   │   │   │   └── readme.md
│   │   │   ├── f1_ro0
│   │   │   │   ├── f1_ro0.png
│   │   │   │   └── readme.md
│   │   │   └── makefile
│   │   └── chip_1
│   │       ├── c0_ro0_transfer_curve
│   │       │   └── readme.md
│   │       ├── f0_smoke
│   │       │   └── readme.md
│   │       ├── f1_ro0
│   │       │   └── readme.md
│   │       └── makefile
│   └── fpga
│       ├── c0_ro0_transfer_curve
│       │   └── readme.md
│       ├── f0_smoke
│       │   └── readme.md
│       ├── f1_ro0
│       │   └── readme.md
│       └── makefile
├── script
│   ├── makefile
│   └── scan_drivers_python
│       ├── drivers
│       │   ├── scanModule.py
│       │   ├── testScanModule.py
│       │   ├── ti_abstract_port.py
│       │   ├── ti_device_ports.py
│       │   ├── ti_device.py
│       │   ├── ti_hw_raspberry_gpio.py
│       │   ├── ti_hw_scancontroller.py
│       │   └── ti_scancontroller.py
│       ├── examples
│       │   └── scan_transactions.py
│       └── scan_files
│           ├── scanSequence.txt
│           └── scanSettings.txt
└── test_code
    ├── c0_ro0_transfer_curve
    │   ├── c0_ro0_transfer_curve_config.txt
    │   └── c0_ro0_transfer_curve_seq.txt
    ├── f0_smoke
    │   ├── f0_smoke_config.txt
    │   └── f0_smoke_seq.txt
    └── f1_ro0
        ├── f1_ro0_config.txt
        └── f1_ro0_seq.txt

```

## Installing the Directory Setup

1. From the MCU terminal, install the following commands.

```
sudo date -s '9 Jul 2019 22:44' ## make sure you use the current time
sudo apt update

## Install Git
sudo apt install git

## Install Tree
sudo apt install tree

## Install Vim (You can also use VSC to connect to the MCU over SSH)
sudo apt install vim
```

2. Clone the repository using the following command:

```
git clone https://github.gatech.edu/ECE-4804-F22/test_plan_and_directory.git
```

## Directory Explanation

The purpose of each sub-directory is explained below.

### _/doc_ 
This directory contains the descriptions of tests as either a _.md_ or _.txt_. Each test should have a corresponding file. Please check out [f1_ro0.md](/doc/f1_ro0.md) as an example.

### _/result_
This directory serves the same purpose as the _/sim_ directory while you were verifing the CORDIC module. There will be a link to a makefile in each of the chip directories and the fpga directory. The makefile should also link the test descriptions in _/doc_, the test sequences in _/test_code_, and required scripts in _/scripts_ to the current directory. The results of each test for fpga/chips are dumped in the corresponding directory.

### _/script_
All the control, pre-processing, and post-processing scripts as well as common packages are stored in this directory and linked by the makefile in _/result_ and _/test_code_. How to use the scan drivers to communicate with the FPGA and Chip will be covered in the [FPGA Setup repository](https://github.gatech.edu/ECE-4804-F22/fpga_setup/tree/main). 

*NOTE*: The python script that reads scanSettings.txt is CASE SENSITIVE for hexadecimal, and requires letters to be LOWERCASE. Thus, make sure to format accordingly (eg. 33ff, not 33FF)

### _/test_code_
The test configurations and sequences for each test are located in this directory. The common scripts should parse these test sequences and generate test signals for the chip or fpga.
