#!/bin/bash
# Define a string variable with a value

test="
toggle_go_i 
toggle_wb_i        
all_transition_wait
all_transition_wb  
reset_state_reset_go
read_state_reset   
wait_state_reset   
wait_state_late_reset
all_transition     
all_state_reset  
all_test"           

if [ -f "./run_log/*.log" ]; then
    rm ./run_log/*.log
fi

make clean
for val in $test; do
    make vcs TESTNAME=$val
    make clean
done

for val in $test; do
    python3.8 verify_result.py -t $val
done

HEADER='\033[95m'
OKBLUE='\033[94m'
OKCYAN='\033[96m'
OKGREEN='\033[92m'
WARNING='\033[93m'
FAIL='\033[91m'
ENDC='\033[0m'
BOLD='\033[1m'
UNDERLINE='\033[4m'

FILE=./run_log/error.log
if [ -f "$FILE" ]; then
    echo -e "${FAIL}****************************************************************************************************${ENDC}\e"
    echo -e "${FAIL}****** summary: FAIL *******************************************************************************${ENDC}\e"
    echo -e "${FAIL}****************************************************************************************************${ENDC}\e"
else 
    echo -e "${OKGREEN}****************************************************************************************************${ENDC}\e"
    echo -e "${OKGREEN}****** summary: PASS *******************************************************************************${ENDC}\e"
    echo -e "${OKGREEN}****************************************************************************************************${ENDC}\e"
fi
echo -e "\n"
