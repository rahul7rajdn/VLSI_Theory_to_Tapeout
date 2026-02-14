## Generated SDC file "hive_soc.out.sdc"

## Copyright (C) 2019  Intel Corporation. All rights reserved.
## Your use of Intel Corporation's design tools, logic functions 
## and other software and tools, and any partner logic 
## functions, and any output files from any of the foregoing 
## (including device programming or simulation files), and any 
## associated documentation or information are expressly subject 
## to the terms and conditions of the Intel Program License 
## Subscription Agreement, the Intel Quartus Prime License Agreement,
## the Intel FPGA IP License Agreement, or other applicable license
## agreement, including, without limitation, that your use is for
## the sole purpose of programming logic devices manufactured by
## Intel and sold by Intel or its authorized distributors.  Please
## refer to the applicable agreement for further details, at
## https://fpgasoftware.intel.com/eula.


## VENDOR  "Altera"
## PROGRAM "Quartus Prime"
## VERSION "Version 19.1.0 Build 670 09/22/2019 SJ Lite Edition"

## DATE    "Fri Mar 24 15:44:21 2023"

##
## DEVICE  "5CSXFC6D6F31C6"
##


#**************************************************************
# Time Information
#**************************************************************

set_time_format -unit ns -decimal_places 3



#**************************************************************
# Create Clock
#**************************************************************

create_clock -name {phi} -period 20.000 -waveform { 0.000 10.000 } [get_ports {phi}]
create_clock -name {phi_bar} -period 20.000 -waveform { 0.000 10.000 } [get_ports {phi_bar}]
create_clock -name {update} -period 20.000 -waveform { 0.000 10.000 } [get_ports {update}]

create_clock -name {pad0_clk_i} -period 20.000 -waveform { 0.000 10.000 } [get_ports {pad0_clk_i}]
create_clock -name {pad1_clk_i} -period 20.000 -waveform { 0.000 10.000 } [get_ports {pad1_clk_i}]

#**************************************************************
# Create Generated Clock
#**************************************************************



#**************************************************************
# Set Clock Latency
#**************************************************************



#**************************************************************
# Set Clock Uncertainty
#**************************************************************

set_clock_uncertainty -rise_from [get_clocks {update}] -rise_to [get_clocks {phi_bar}]  0.160  
set_clock_uncertainty -rise_from [get_clocks {update}] -fall_to [get_clocks {phi_bar}]  0.160  
set_clock_uncertainty -fall_from [get_clocks {update}] -rise_to [get_clocks {phi_bar}]  0.160  
set_clock_uncertainty -fall_from [get_clocks {update}] -fall_to [get_clocks {phi_bar}]  0.160  
set_clock_uncertainty -rise_from [get_clocks {phi_bar}] -rise_to [get_clocks {phi}]  0.160  
set_clock_uncertainty -rise_from [get_clocks {phi_bar}] -fall_to [get_clocks {phi}]  0.160  
set_clock_uncertainty -fall_from [get_clocks {phi_bar}] -rise_to [get_clocks {phi}]  0.160  
set_clock_uncertainty -fall_from [get_clocks {phi_bar}] -fall_to [get_clocks {phi}]  0.160  
set_clock_uncertainty -rise_from [get_clocks {phi}] -rise_to [get_clocks {update}]  0.160  
set_clock_uncertainty -rise_from [get_clocks {phi}] -fall_to [get_clocks {update}]  0.160  
set_clock_uncertainty -rise_from [get_clocks {phi}] -rise_to [get_clocks {phi_bar}]  0.160  
set_clock_uncertainty -rise_from [get_clocks {phi}] -fall_to [get_clocks {phi_bar}]  0.160  
set_clock_uncertainty -fall_from [get_clocks {phi}] -rise_to [get_clocks {update}]  0.160  
set_clock_uncertainty -fall_from [get_clocks {phi}] -fall_to [get_clocks {update}]  0.160  
set_clock_uncertainty -fall_from [get_clocks {phi}] -rise_to [get_clocks {phi_bar}]  0.160  
set_clock_uncertainty -fall_from [get_clocks {phi}] -fall_to [get_clocks {phi_bar}]  0.160  


#**************************************************************
# Set Input Delay
#**************************************************************



#**************************************************************
# Set Output Delay
#**************************************************************



#**************************************************************
# Set Clock Groups
#**************************************************************



#**************************************************************
# Set False Path
#**************************************************************



#**************************************************************
# Set Multicycle Path
#**************************************************************



#**************************************************************
# Set Maximum Delay
#**************************************************************



#**************************************************************
# Set Minimum Delay
#**************************************************************



#**************************************************************
# Set Input Transition
#**************************************************************

