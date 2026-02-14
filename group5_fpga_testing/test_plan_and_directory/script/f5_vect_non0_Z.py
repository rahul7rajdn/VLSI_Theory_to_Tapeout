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
    print("\nOutputs:")
    print(scan.outScanDict["scan_cordic_out_x"]["value"])
    print(scan.outScanDict["scan_cordic_out_y"]["value"])
    print(scan.outScanDict["scan_cordic_out_z"]["value"])
    print()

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


scan = ScanController(device,'../test_code/f5_vect_non0_Z/f5_vect_non0_Z_seq.txt','../test_code/f5_vect_non0_Z/f5_vect_non0_Z_config.txt')
print("Reset False ...")
scan.reset(True)
scan.reset(False)
scan.reset(True)

output_path = "../result/fpga/f5_vect_non0_Z/f5_vect_non0_Z.txt"
with open(output_path, "w") as f:

    # Test 1: Quadrant 1 vector at 45 degrees
    scan.scanDict["scan_cordic_init_func"]["value"] = f'2\'h01'
    scan.scanDict["scan_cordic_init_x"]["value"] = f'18\'h02000'
    scan.scanDict["scan_cordic_init_y"]["value"] = f'18\'h02000'
    scan.scanDict["scan_cordic_init_z"]["value"] = f'18\'h1922'
    update_and_scan()
    print_outputs()
    log_test(f)

    # Test 2: Quadrant 2 vector at 135 degrees
    scan.scanDict["scan_cordic_init_func"]["value"] = f'2\'h01'
    scan.scanDict["scan_cordic_init_x"]["value"] = f'18\'h3e000'
    scan.scanDict["scan_cordic_init_y"]["value"] = f'18\'h02000'
    scan.scanDict["scan_cordic_init_z"]["value"] = f'18\'h1922'
    update_and_scan()
    print_outputs()
    log_test(f)

    # Test 3: Quadrant 3 vector at 225 degrees
    scan.scanDict["scan_cordic_init_func"]["value"] = f'2\'h01'
    scan.scanDict["scan_cordic_init_x"]["value"] = f'18\'h3e000'
    scan.scanDict["scan_cordic_init_y"]["value"] = f'18\'h3e000'
    scan.scanDict["scan_cordic_init_z"]["value"] = f'18\'h1922'
    update_and_scan()
    print_outputs()
    log_test(f)

    # Test 4: Quadrant 4 vector at 315 degrees
    scan.scanDict["scan_cordic_init_func"]["value"] = f'2\'h01'
    scan.scanDict["scan_cordic_init_x"]["value"] = f'18\'h02000'
    scan.scanDict["scan_cordic_init_y"]["value"] = f'18\'h3e000'
    scan.scanDict["scan_cordic_init_z"]["value"] = f'18\'h1922'
    update_and_scan()
    print_outputs()
    log_test(f)

print(f"Results written to {output_path}")

