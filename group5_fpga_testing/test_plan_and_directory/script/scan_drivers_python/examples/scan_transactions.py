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

scan = ScanController(device,'../scan_files/scanSequence.txt','../scan_files/scanSettings.txt')
print("Reset False ...")
scan.reset(True)
scan.reset(False)
scan.reset(True)

for i in range(16):
    print(i)
    scan.scanDict["scan_clk_sel"]["value"] = f'4\'d{i}'
    scan.scanDict["scan_clk_out_sel"]["value"] = f'4\'d{i}' # f'4\'h{i}' 
    scan.updateScanVector() 
    scan.scan_in()
    scan.scan_out()
    #print(scan.scanDict["scan_clk_out_sel"]["value"])
    #print(scan.outScanDict["scan_clk_out_sel"]["value"])
    time.sleep(1)
pause() 
