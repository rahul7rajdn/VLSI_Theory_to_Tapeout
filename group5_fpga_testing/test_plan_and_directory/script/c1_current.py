#!/usr/bin/env python3
import time
import sys
from signal import pause
import gpiozero as gpio

sys.path.append("./scan_drivers_python") # Adds higher directory to python modules path.

from drivers.ti_device import Device
from drivers.ti_device_ports import *
from drivers.ti_scancontroller import ScanController


def enable_leakage_mode(scan):
    """
    Configure the tile for leakage measurement:
      - Turn off ring oscillators, tile clock gating, etc.
      - Possibly disable LFSR and SA.
    """
    scan.scanDict["scan_ro0_en"]["value"] = "1'b0"
    scan.scanDict["scan_ro1_en"]["value"] = "1'b0"

    # Optionally disable clock to CORDIC, SA, etc.
    scan.scanDict["scan_tiles_cordic_clk_en"]["value"] = "1'b0"
    scan.scanDict["scan_tiles_cordic_en"]["value"] = "1'b0"

    # If you're measuring pure tile leakage, also set:
    scan.scanDict["scan_sa_start_multiplication"]["value"] = "1'b0"
    scan.scanDict["scan_sa_clk_enb"]["value"] = "1'b0"

    # Write the new settings
    scan.updateScanVector()
    scan.scan_in()
    scan.scan_out()

def enable_dynamic_mode(scan):
    """
    Configure the tile for dynamic measurement:
      - Enable ring oscillator, LFSR, SA, etc. so the tile is actively switching.
    """
    scan.scanDict["scan_ro0_en"]["value"] = "1'b1"
    scan.scanDict["scan_ro1_en"]["value"] = "1'b1"

    scan.scanDict["scan_tiles_cordic_clk_en"]["value"] = "1'b1"
    scan.scanDict["scan_tiles_cordic_en"]["value"] = "1'b1"

    # Enable SA (LFSR/SA logic) if you'd like to measure their contribution.
    scan.scanDict["scan_sa_start_multiplication"]["value"] = "1'b1"
    scan.scanDict["scan_sa_clk_enb"]["value"] = "1'b1"
    # Possibly set bypass signals to 0 if you want real data flow... maybe?
    # scan.scanDict["scan_sa_data_in_bypass"]["value"] = "1'b0"
    # scan.scanDict["scan_sa_core_bypass"]["value"] = "1'b0"

    # Write the new settings
    scan.updateScanVector()
    scan.scan_in()
    scan.scan_out()

def main():
    device = RASPBERRY
    scan = ScanController(
        device,
        '../test_code/c1_current/c1_current_seq.txt',
        '../test_code/c1_current/c1_current_config.txt'
    )

    # Reset sequence
    print("Performing reset sequence...")
    scan.reset(True)
    scan.reset(False)
    scan.reset(True)
    print("Reset complete.")

    # Initial scan to set up baseline from config
    scan.scan_in()
    scan.updateScanVector()
    scan.scan_out()

    # Show some outputs (CORDIC as example)
    print("Initial Cordic outputs:")
    print("X:", scan.outScanDict["scan_cordic_out_x"]["value"])
    print("Y:", scan.outScanDict["scan_cordic_out_y"]["value"])
    print("Z:", scan.outScanDict["scan_cordic_out_z"]["value"])

    # Prepare output file
    output_path = "../result/fpga/c1_current/c1_current_measurements.txt"
    with open(output_path, "w") as f:
        header = (
            "VDD_TILE  | Leakage_Current(mA) | Active_Current(mA) | Dynamic_Current(mA)\n"
            "--------------------------------------------------------------------------\n"
        )
        f.write(header)

        # Measuring from 0.6 to 1.2 in 0.1 V steps:
        vdd_values = [0.6, 0.7, 0.8, 0.9, 1.0, 1.1, 1.2]

        for vdd in vdd_values:
            # Prompt user to set supply
            input(f"Set VDD_TILE to {vdd:.1f} V. Press Enter once stable.")
            
            # 1) Measure Leakage
            print("Configuring tile for leakage measurement...")
            enable_leakage_mode(scan)
            measured_leakage = input(
                f"Measure leakage current at {vdd:.1f} V (in mA). Enter value: "
            )
            try:
                leakage_current = float(measured_leakage.strip())
            except ValueError:
                leakage_current = 0.0

            # 2) Measure Active (Dynamic)
            print("Configuring tile for dynamic measurement...")
            enable_dynamic_mode(scan)
            measured_active = input(
                f"Measure active current at {vdd:.1f} V (in mA). Enter value: "
            )
            try:
                active_current = float(measured_active.strip())
            except ValueError:
                active_current = 0.0

            dynamic_current = active_current - leakage_current

            # Log results
            log_line = (
                f"{vdd:.1f}       | {leakage_current:17.4f} | "
                f"{active_current:16.4f} | {dynamic_current:16.4f}\n"
            )
            f.write(log_line)
            f.flush()

            print(f"Logged: {log_line.strip()}")

    print(f"Measurements saved to {output_path}.")

    # Optionally keep script alive (remove if unnecessary)
    pause()


if __name__ == "__main__":
    main()