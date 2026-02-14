#!/usr/bin/env python

from drivers.ti_hw_raspberry_gpio import RaspberryPi
from drivers.ti_device import Device
''' List of supported hardware platforms
    RST, PHI, PHI_BAR, UPDATE, CAPTURE, SACN_IN, SCAN_OUT'''

RASPBERRY = Device(RaspberryPi, 26, 6, 5, 27, 22, 25, 18)


