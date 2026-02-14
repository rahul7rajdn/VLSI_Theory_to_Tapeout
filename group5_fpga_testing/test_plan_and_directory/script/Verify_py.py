import math
import re
from collections import deque
import argparse
from itertools import tee
import numpy as np

# Constants for CORDIC
uRotations = range(12)  # Number of CORDIC Rotations
k = 0.607352            # Scaling factor
test= 0
test_out= 0
fails = 0
av_e= 0

# Conversion function from hex to fixed-point with 13 fractional bits
# Conversion function from hex to fixed-point with fractional bits
def hex_to_fixed(hex_str, fraction_bits=13, bit_size=16):
    # Convert hex to integer
    value = int(hex_str, 16)
    
    # Adjust for two's complement if the value is negative
    if value & (1 << (bit_size - 1)):  # Check the sign bit for given bit_size
        value -= 1 << bit_size
    
    return value / (2 ** fraction_bits)

# Function to parse each line of the log file
def parse_line(line):
    line = re.sub('xxxxx', '0', line)
    line = re.sub('xxx', '0', line)
    line = re.sub('X', '0', line)
    match = re.search(
        r"time=\s*(\d+),\s*rst_i=(\d),\s*valid_i=(\d),\s*i_data=([\da-fA-F]+),\s*i_func=(\d),"
        r"\s*i_data\.x=([\da-fA-F]+),\s*i_data\.y=([\da-fA-F]+),\s*i_data\.z=([\da-fA-F]+),"
        r"\s*o_vld=(\d),\s*o_data\.x=([\da-fA-F]+),\s*o_data\.y=([\da-fA-F]+),\s*o_data\.z=([\da-fA-F]+)",
        line
    )
    if match:
        return {
            'time': int(match.group(1)),
            'rst_i': int(match.group(2)),
            'valid_i': int(match.group(3)),
            'i_data': match.group(4),
            'i_func': int(match.group(5)),
            'i_data_x': hex_to_fixed(match.group(6), fraction_bits=13, bit_size=16),
            'i_data_y': hex_to_fixed(match.group(7), fraction_bits=13, bit_size=16),
            'i_data_z': hex_to_fixed(match.group(8), fraction_bits=13, bit_size=16),
            'o_vld': int(match.group(9)),
            'o_data_x': hex_to_fixed(match.group(10), fraction_bits=13, bit_size=18),
            'o_data_y': hex_to_fixed(match.group(11), fraction_bits=13, bit_size=18),
            'o_data_z': hex_to_fixed(match.group(12), fraction_bits=13, bit_size=18),
        }
    else:
        return None

def compare_values(expected, actual, tolerance=0.09):
    error = abs((expected - actual) / expected) if expected != 0 else abs(actual)
    error2 = abs(abs(expected) - abs(actual))
    if (error <= tolerance or error2 < .0008):
        result = "PASS" 
    else :
        fails =1
        result = "FAIL"
    return result, error

# CORDIC calculation function
def cordic_algorithm(x_r, y_r, z_r, mode):
    if not mode:
        if z_r > 1.74533:
          x_r = -x_r
          y_r = -y_r
          z_r -= math.pi
        elif z_r < -1.74533:
          x_r = -x_r
          y_r = -y_r
          z_r += math.pi
    if  mode:
        if x_r < 0:
            x_r = -x_r
            y_r = -y_r
            z_r += math.pi

        elif y_r < 0:
            x_temp = x_r
            x_r = -y_r
            y_r = x_temp
            z_r += math.pi * 1.5

    if not mode:  # Mode == Rotation
        for rot in uRotations:
      
            # Set Sigma
            if z_r == 0:
                sigma = 1
            else:
                sigma = (z_r / abs(z_r))
    
            # Cordic Math
            y_r2 = y_r
            
            z_r = z_r - sigma * float("%.4f" % math.atan(2**(-rot)))
            y_r = y_r + sigma * (2**-rot) * x_r
            x_r = x_r - sigma * (2**-rot) * y_r2
      

    else:   # Mode == Vectoring
        for rot in uRotations:

            # Set Sigma
            if y_r == 0 and x_r == 0:
                sigma = -1
            elif y_r == 0:
                sigma = -(x_r / abs(x_r))
            elif x_r == 0:
                sigma = -(y_r / abs(y_r))
            else:
                sigma = -(y_r / abs(y_r) * x_r / abs(x_r))

      
            # Cordic Math
            y_r2 = y_r
            z_r = z_r - sigma * float("%.4f" % math.atan(2**(-rot)))
            y_r = y_r + sigma * (2**-rot) * x_r
            x_r = x_r - sigma * (2**-rot) * y_r2
    return x_r * k, y_r * k, z_r

# CORDIC calculation function mathmatical
def cordic_algorithm_g(x_r, y_r, z_r, mode):
    if not mode:
        if z_r > 1.74533:
          x_r = -x_r
          y_r = -y_r
          z_r -= math.pi
        elif z_r < -1.74533:
          x_r = -x_r
          y_r = -y_r
          z_r += math.pi
    if  mode:
        if x_r < 0:
            x_r = -x_r
            y_r = -y_r
            z_r += math.pi

        elif y_r < 0:
            x_temp = x_r
            x_r = -y_r
            y_r = x_temp
            z_r += math.pi * 1.5
    
    if  mode:
        x_rr = np.sign(x_r) * math.sqrt(x_r*x_r+y_r*y_r)
        y_rr =0
        if x_r != 0:
            z_rr = z_r + math.atan(y_r/x_r)
        
    if  not mode:
        x_rr = (x_r*math.cos(z_r)-y_r*math.sin(z_r))
        y_rr =  (y_r*math.cos(z_r)+x_r*math.sin(z_r))
        z_rr = 0
    


    return x_rr, y_rr, z_rr

# Queue to store inputs waiting for output validation
input_queue = deque()
parser = argparse.ArgumentParser()
parser.add_argument('-t','--test', help='Enter testname such as "all_test"', default='default', required=True)
parser.add_argument('-d', '--detail', type=int, help='Do you want detailed output', default=0)  # New parameter
args = vars(parser.parse_args())
testname =  args['test']
details =   args['detail']

# Read and process the log file
with open('cordic_results.txt', 'a') as results_file:
    with open(f"./dut_log/{testname}.log", 'r') as f: 
        # Create two iterators to look at current and next lines
        lines1, lines2 = tee(f)
        next(lines2, None)  # Advance the second iterator by one for peeking

        for line, next_line in zip(lines1, lines2):
            data = parse_line(line)
            next_data = parse_line(next_line) if next_line else None
            #print(data)
            if data and next_data:
                # When valid_i is high, store the input in the queue
                if 3 < (int(next_data['time']) - int(data['time'])) and data['time'] != next_data['time'] and data['valid_i'] == 1:
                    input_queue.append({
                        'time': data['time'],
                        'x': data['i_data_x'],
                        'y': data['i_data_y'],
                        'z': data['i_data_z'],
                        'mode': data['i_func']
                    })
                    function = "vec" if data['i_func'] == 1 else "rot" 
                    #print(f"Test {test} input at time {data['time']}: func={function} x={data['i_data_x']}, y={data['i_data_y']}, z={data['i_data_z']}\n")
                    test += 1

                # When output valid goes high, retrieve the first input from the queue for comparison
                if 3 < (int(next_data['time']) - int(data['time'])) and data['time'] != next_data['time'] and data['o_vld'] == 1 and input_queue:
                    # Dequeue the first input that was waiting for an output
                    input_values = input_queue.popleft()
                    x_r, y_r, z_r = cordic_algorithm(
                        input_values['x'],
                        input_values['y'],
                        input_values['z'],
                        input_values['mode']
                    )

                    x_rr, y_rr, z_rr = cordic_algorithm_g(
                        input_values['x'],
                        input_values['y'],
                        input_values['z'],
                        input_values['mode']
                    )
                
                    # Calculate and display comparison results
                    x_result, x_e = compare_values(x_r, data['o_data_x'])
                    y_result, y_e = compare_values(y_r, data['o_data_y'])
                    z_result, z_e = compare_values(z_r, data['o_data_z'])

                    xx_result, xx_e = compare_values(x_rr, data['o_data_x'])
                    yy_result, yy_e = compare_values(y_rr, data['o_data_y'])
                    zz_result, zz_e = compare_values(z_rr, data['o_data_z'])

                    # Display comparison
                    #function = input_values['mode'] 
                    function = "vec" if input_values['mode'] == 1 else "rot" 
                    print(f"========================================================")
                    print(f"Test {test} input at time {input_values['time']}: func={function} x={input_values['x']}, y={input_values['y']}, z={input_values['z']}")
                    print(f"========================================================\n")
                    print(f"Output at time {data['time']} with:")
                    print(f"Expected Output: x={x_r:.4f}, y={y_r:.4f}, z={z_r:.4f}")
                    print(f"Logged Output:   x={data['o_data_x']:.4f}, y={data['o_data_y']:.4f}, z={data['o_data_z']:.4f}")
                    print(f"Test {test_out} Results: x={x_result}, y={y_result}, z={z_result}\n")
                    print(f"Test {test_out} Error: x={100*x_e %}, y={100*y_e %}, z={100*z_e %}\n")
                    av_e += x_e
                    if fails ==1 or details ==1:
                        results_file.write(f"Test {test_out} of {testname}\n")
                        results_file.write(f"Test {test} input at time {data['time']}: x={data['i_data_x']}, y={data['i_data_y']}, z={data['i_data_z']}\n")
                        results_file.write(f"Test {test_out} Comparison at time {data['time']} with input at time {input_values['time']}:\n")
                        results_file.write(f"Expected Output: x={x_r:.4f}, y={y_r:.4f}, z={z_r:.4f}\n")
                        results_file.write(f"Golden Output: x={x_rr:.4f}, y={y_rr:.4f}, z={z_rr:.4f}\n")
                        results_file.write(f"Logged Output:   x={data['o_data_x']:.4f}, y={data['o_data_y']:.4f}, z={data['o_data_z']:.4f}\n")
                        results_file.write(f"Test Golden {test_out} Results: x={xx_result}, y={yy_result}, z={zz_result}\n\n")
                        results_file.write(f"Test Golden {test_out} Error: x={100*xx_e %}, y={100*yy_e %}, z={100*zz_e %}\n\n")
                        results_file.write(f"Test Expected {test_out} Results: x={x_result}, y={y_result}, z={z_result}\n\n")
                        results_file.write(f"Test Expected {test_out} Error: x={100*x_e} %, y={100*y_e} %, z={100*z_e} %\n\n")
                    test_out += 1
    if test != test_out or fails ==1:
        results_file.write(f"Test {testname} FAIL\n")
    else: 
        results_file.write(f"Test {testname} PASS\n")
    results_file.write(f"Test {testname} Error: x={100*av_e/(test_out+1)} %\n")    
exit
