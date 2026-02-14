#!/usr/bin/env python3
import time
import sys
from signal import pause
import gpiozero as gpio

sys.path.append("./scan_drivers_python") # Adds higher directory to python modules path.

from drivers.ti_device import Device
from drivers.ti_device_ports import *
from drivers.ti_scancontroller import ScanController

def run_lfsr_and_sa_test():
    # Needs to be changed...
    # lfsr_ok = (scan.outScanDict["some_lfsr_out"]["value"] == expected_lfsr_result)
    # sa_ok   = (scan.outScanDict["some_sa_out"]["value"]   == expected_sa_result)
    # return lfsr_ok, sa_ok

    # This is a placeholder
    return True, True

def main():
    device = RASPBERRY

    scan = ScanController(device,'../test_code/c0_vdd_vs_freq/c0_vdd_vs_freq_seq.txt','../test_code/c0_vdd_vs_freq/c0_vdd_vs_freq_config.txt')
    print("Reset False ...")
    scan.reset(True)
    scan.reset(False)
    scan.reset(True)

    scan.updateScanVector() 
    scan.scan_in()
    scan.scan_out()

    print(scan.outScanDict["scan_cordic_out_x"]["value"])
    print(scan.outScanDict["scan_cordic_out_y"]["value"])
    print(scan.outScanDict["scan_cordic_out_z"]["value"]) 

    output_path = "../result/fpga/c0_vdd_vs_freq/c0_vdd_vs_freq.txt"
    with open(output_path, "w") as f:
        f.write("VDD_tile | scan_ro0_s | scan_ro0_fine | Measured_Freq | LFSR_Pass | SA_Pass\n")
        f.write("--------------------------------------------------------------------------\n")

        # Sweep from 0.6V to 12.V with a step of 0.1V for VDD_tile
        vdd_values = [0.6, 0.7, 0.8, 0.9, 1.0, 1.1, 1.2]

        for vdd in vdd_values:
            # Waits for the user to set a proper voltage level:
            input(f"Set power supply to {vdd:.1f} V and press Enter once stable...")

            # Sweep ring oscillator coarse/fine:
            for s_val in range(16):      # 0x0..0xF
                for fine_val in range(4):  # 0x0..0x3

                    # Update scan dictionary:
                    # Format them as 4'hX and 2'hX to match your config definitions:
                    scan.scanDict["scan_ro0_s"]["value"] = f"4'h{s_val:X}"
                    scan.scanDict["scan_ro0_fine"]["value"] = f"2'h{fine_val:X}"

                    # Ensure clock out is disabled so we can measure the RO on the scope:
                    scan.scanDict["scan_clk_out_en"]["value"] = "1'b0"

                    # Write new settings:
                    scan.updateScanVector()
                    scan.scan_in()
                    scan.scan_out()

                    # Prompt user to measure the frequency:
                    measured_freq = input(
                        f"Measure RO frequency at s=0x{s_val:X}, fine=0x{fine_val:X}, "
                        "then enter freq (MHz) here (or leave blank): "
                    )

                    measured_freq = measured_freq.strip() or "NA"

                    # Run the LFSR/SA test at this frequency:
                    lfsr_ok, sa_ok = run_lfsr_and_sa_test()

                    # Log the result line:
                    log_line = (
                        f"{vdd:.1f}      | {s_val:#04x}       | {fine_val:#04x}         | "
                        f"{measured_freq}         | {lfsr_ok}       | {sa_ok}\n"
                    )
                    f.write(log_line)
                    f.flush()

                    print(f"Logged: {log_line.strip()}")

    print(f"Detailed results written to: {output_path}")

    pause()


if __name__ == "__main__":
    main()