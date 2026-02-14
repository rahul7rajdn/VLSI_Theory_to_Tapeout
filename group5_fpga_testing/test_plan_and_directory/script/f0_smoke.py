#!/usr/bin/env python3
import time
import sys
from signal import pause
import gpiozero as gpio

sys.path.append("..") # Adds higher directory to python modules path.

from drivers.ti_device import Device
from drivers.ti_device_ports import *
from drivers.ti_scancontroller import ScanController

device = RASPBERRY

scan = ScanController(device,'../test_code/f0_smoke/f0_smoke_config.txt','../test_code/f0_smoke/f0_smoke_seq.txt')
print("Reset False ...")
scan.reset(True)
scan.reset(False)
scan.reset(True)

scan.scan_in()
scan.updateScanVector() 
scan.scan_out()

print(scan.outScanDict["scan_cordic_out_x"]["value"])
print(scan.outScanDict["scan_cordic_out_y"]["value"])
print(scan.outScanDict["scan_cordic_out_z"]["value"]) 

output_path = "../result/fpga/f0_smoke/f0_smoke.txt"
with open(output_path, "w") as f:
    f.write("Inputs:\n")
    f.write("x: {}\n".format(scan.scanDict["scan_cordic_init_x"]["value"]))
    f.write("y: {}\n".format(scan.scanDict["scan_cordic_init_y"]["value"]))
    f.write("z: {}\n".format(scan.scanDict["scan_cordic_init_z"]["value"]))

    f.write("\nOutputs:\n")
    f.write("x: {}\n".format(scan.outScanDict["scan_cordic_out_x"]["value"]))
    f.write("y: {}\n".format(scan.outScanDict["scan_cordic_out_y"]["value"]))
    f.write("z: {}\n".format(scan.outScanDict["scan_cordic_out_z"]["value"]))

print(f"Results written to {output_path}")

# Keep script alive if needed, else remove 'pause()'.
pause()


