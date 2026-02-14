#!/usr/bin/env python3
import time
import sys
from signal import pause
import gpiozero as gpio

sys.path.append("./scan_drivers_python") # Adds higher directory to python modules path.

from drivers.ti_device import Device
from drivers.ti_device_ports import *
from drivers.ti_scancontroller import ScanController

device = RASPBERRY

def update_and_scan():
    scan.updateScanVector() 
    scan.scan_in()
    scan.scan_out()

def print_outputs():
    print("Outputs:\n")
    print(scan.outScanDict["scan_cordic_out_x"]["value"])
    print(scan.outScanDict["scan_cordic_out_y"]["value"])
    print(scan.outScanDict["scan_cordic_out_z"]["value"])

def log_test(f):
    f.write("Inputs:\n")
    f.write("Mode: {}\n".format(scan.scanDict["scan_cordic_init_func"]["value"]))
    f.write("x: {}\n".format(scan.scanDict["scan_cordic_init_x"]["value"]))
    f.write("y: {}\n".format(scan.scanDict["scan_cordic_init_y"]["value"]))
    f.write("z: {}\n".format(scan.scanDict["scan_cordic_init_z"]["value"]))
    f.write("Outputs:\n")
    f.write("x: {}\n".format(scan.outScanDict["scan_cordic_out_x"]["value"]))
    f.write("y: {}\n".format(scan.outScanDict["scan_cordic_out_y"]["value"]))
    f.write("z: {}\n\n".format(scan.outScanDict["scan_cordic_out_z"]["value"]))

scan = ScanController(device,'../test_code/f3_rot_neg_xyz/f3_rot_neg_xyz_seq.txt','../test_code/f3_rot_neg_xyz/f3_rot_neg_xyz_config.txt')
print("Reset False ...")
scan.reset(True)
scan.reset(False)
scan.reset(True)

output_path = "../result/fpga/f3_rot_neg_xyz/f3_rot_neg_xyz.txt"
with open(output_path, "w") as f:

    # Test 3a:
    # {2'b00,18'h3e000,18'h3e000,18'h3e6df};// -1,-1,-45deg,
    scan.scanDict["scan_cordic_init_func"]["value"] = f'2\'h00'
    scan.scanDict["scan_cordic_init_x"]["value"] = f'18\'h3e000'
    scan.scanDict["scan_cordic_init_y"]["value"] = f'18\'h3e000'
    scan.scanDict["scan_cordic_init_z"]["value"] = f'18\'h3e6df'
    update_and_scan()
    print_outputs()
    # x = 3d2bc, y = 3fffd, z = 0
    log_test(f)


    # Test 3b:
    #  {2'b00, 18'h02000,18'h02000,18'h3e6df};// 1,1,-45deg, 
    scan.scanDict["scan_cordic_init_func"]["value"] = f'2\'h00'
    scan.scanDict["scan_cordic_init_x"]["value"] = f'18\'h02000'
    scan.scanDict["scan_cordic_init_y"]["value"] = f'18\'h02000'
    scan.scanDict["scan_cordic_init_z"]["value"] = f'18\'h3e6df'
    update_and_scan()
    print_outputs()
    # x = 2d47, y = 1, z = 0
    log_test(f)

    # Test 3c:
    # {2'b00,18'h3e000,18'h02000,18'h3e6df};// -1,1,-45deg,
    scan.scanDict["scan_cordic_init_func"]["value"] = f'2\'h00'
    scan.scanDict["scan_cordic_init_x"]["value"] = f'18\'h3e000'
    scan.scanDict["scan_cordic_init_y"]["value"] = f'18\'h02000'
    scan.scanDict["scan_cordic_init_z"]["value"] = f'18\'h3e6df'
    update_and_scan()
    print_outputs()
    # x = 3ffff, y = 2d44, z = 0
    log_test(f)


    # Test 3d:
    # {2'b00,18'h02000,18'h3e000,18'h3e6df};// 1,-1,-45deg,
    scan.scanDict["scan_cordic_init_func"]["value"] = f'2\'h00'
    scan.scanDict["scan_cordic_init_x"]["value"] = f'18\'h02000'
    scan.scanDict["scan_cordic_init_y"]["value"] = f'18\'h3e000'
    scan.scanDict["scan_cordic_init_z"]["value"] = f'18\'h3e6df'
    update_and_scan()
    print_outputs()
    # x = 2, y = 3d2b9, z = 0
    log_test(f)

    # Test 3e:
    # {2'b00, 18'h02000,18'h02000,18'h3b49a}; // 1,1,-135 deg
    scan.scanDict["scan_cordic_init_func"]["value"] = f'2\'h00'
    scan.scanDict["scan_cordic_init_x"]["value"] = f'18\'h02000'
    scan.scanDict["scan_cordic_init_y"]["value"] = f'18\'h02000'
    scan.scanDict["scan_cordic_init_z"]["value"] = f'18\'h3b49a'
    update_and_scan()
    print_outputs()
    # x = 3fffd, y = 3d2bc, z = 1
    log_test(f)

    # Test 3f:
    # {2'b00, 18'h3e000,18'h02000,18'h3b49a}; // -1,1,-135 deg
    scan.scanDict["scan_cordic_init_func"]["value"] = f'2\'h00'
    scan.scanDict["scan_cordic_init_x"]["value"] = f'18\'h3e000'
    scan.scanDict["scan_cordic_init_y"]["value"] = f'18\'h02000'
    scan.scanDict["scan_cordic_init_z"]["value"] = f'18\'h3b49a'
    update_and_scan()
    print_outputs()
    #  x = 2d44, y = 3ffff, z = 1
    log_test(f)

    # Test 3g:
    # {2'b00, 18'h3e000,18'h3e000,18'h3b49a}; // -1,-1,-135 deg
    scan.scanDict["scan_cordic_init_func"]["value"] = f'2\'h00'
    scan.scanDict["scan_cordic_init_x"]["value"] = f'18\'h3e000'
    scan.scanDict["scan_cordic_init_y"]["value"] = f'18\'h3e000'
    scan.scanDict["scan_cordic_init_z"]["value"] = f'18\'h3b49a'
    update_and_scan()
    print_outputs()
    # x = 1, y = 2d47, z = 1
    log_test(f)

    # Test 3h:
    # {2'b00, 18'h02000,18'h3e000,18'h3b49a}; // 1,-1,-135 deg  
    scan.scanDict["scan_cordic_init_func"]["value"] = f'2\'h00'
    scan.scanDict["scan_cordic_init_x"]["value"] = f'18\'h02000'
    scan.scanDict["scan_cordic_init_y"]["value"] = f'18\'h3e000'
    scan.scanDict["scan_cordic_init_z"]["value"] = f'18\'h3b49a'
    update_and_scan()
    print_outputs()
    #  x = 3d2b9, y = 2, z = 1
    log_test(f)
print(f"Results written to {output_path}")
