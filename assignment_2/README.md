Assignment 2
============
In this assignment, you will synthesize your GCD(Great Common Division) module you designed in [assignment_1](https://github.gatech.edu/ECE-4804-F22/assignment_1.git). You will leverage the learning from [tutoral_2](https://github.gatech.edu/ECE-4804-F22/tutorial_2.git), setup the synthesis flow for your own GCD design, view the outputs and reports (power, performance and area) of your synthesized design, and perform post-syn simulation.

## Objectives
1. Understand the DC compiler synthesis flow.
2. Understand the tcl (pronounced "tickle") files involved and their purpose.
3. Understand how the important commands and varialbes affect the synthesis.
4. Be familiar with tcl scripting.
5. Understand what input data is needed to set up synthesis, know how to constrain your design in Design Compiler (DC), run synthesis results, and finally observed and interpret synthesis output results.
6. Perform post synthesis simulation to verify the design behavior using back-annotated SDF information.

## Commands and Variables
In [tutoral_2](https://github.gatech.edu/ECE-4804-F22/tutorial_2.git), you have finished a complete synthesis flow. There are multiple design compiler commands that set the constraints we want the design to meet. Please show the dc_shell commands that sets these requirements(hint: check .tcl files):
<!---Nealson, not sure what these are. Have we told them what the frequency, input delays, output delays, setup and hold uncertainties are for this design for them to configure the design?--->

1. Set the clock
``` 
Deliverable 1.1 (1 point)
```
2. Set the hold skew
``` 
Deliverable 1.2 (1 point)
```
3. Set the setup skew
``` 
Deliverable 1.3 (1 point)
```
4. Set the input delay
``` 
Deliverable 1.4 (1 point)
```
5. Set the output delay
``` 
Deliverable 1.5 (1 point)
```
6. Set tool to prioritize hold violation issues at all cost
``` 
Deliverable 1.6 (1 point)
```

## Synthesize your GCD and run simulation.
Now, it's time to symthesize your GCD designed in [assignment_1](https://github.gatech.edu/ECE-4804-F22/assignment_1.git).
Please refer to the steps and files in [tutoral_2](https://github.gatech.edu/ECE-4804-F22/tutorial_2.git). Accordingly, prepare a synthesis environment for your GCD design files. Update the related synthesis setting files(tcl files, makefiles, tb_gcd_syn...). Run the synthesis and post-synthesis simulation.

**Please make sure you update the constraints to set input and output delays relative to the correct timing edge as shown in the figure below. Additionally, we assume that there is a 10% setup uncertainty, and we also need to budget for another 5% to handle hold uncertainty.**

<p align="center">
<img src="./imgs/clk_io.png" alt="" width="600"/>
</p>

Now, you will run multiple rounds of synthesis with different timing targets and create plots and tables of _area vs cycle time_ and _power vs cycle time_. Start by setting the clock period to **5ns** and synthesize your design. Try to update the clock period until your timing fails, and you have to provide the best clock frequency your design can function at. Make sure that while you are trying different cycle times, the clock uncertainties are fixed at the values you calculated at cycle time=5ns. (Hint: Try a fairly small cycle time to get a negative slack, estimate the best cycle time from the negative slack, and then update the cycle time and rerun.)

Minor hold time violations are allowed. Think about why this is ok to do in synthesis.

1. Area vs Cycle Time table (5 Data Points Minimum)
``` 
Deliverable 2.1 (2 point)
```
2. Area vs Cycle Time plot (5 Data Points Minimum)
``` 
Deliverable 2.2 (2 point)
```
3. Power vs Cycle Time table (5 Data Points Minimum)
``` 
Deliverable 2.3 (2 point)
```
4. Power vs Cycle Time plot (5 Data Points Minimum)
``` 
Deliverable 2.4 (2 point)
```
5. Share the observations you have on the tables and plots. 
``` 
Deliverable 2.5 (2 point)
```

## Check reports & results
Next, examine the reports and results of your design with the best clock frequency.

1. Given the timing constraints, what was the best clock period and clock frequency your design was able to function at?
``` 
Deliverable 3.1 (1 point)
```
2. What are the time, resistance, capacitance, volatage, current units set to? (result/(module_name).sdc)
``` 
Deliverable 3.2 (1 point)
```
3. How many cells does your design have? (Hint: result/(module_name).syn.v, report/area.rpt)
``` 
Deliverable 3.3 (1 point)
```
4. What is the total cell area, combinational cell area and noncombinational cell area? (Hint: report/area.rpt)
``` 
Deliverable 3.4 (1 point)
```
5. What is the path group, startpoint, endpont, and slack of the most timing-challenged max path in your design? If multiple paths are equal, only include provide information for one. (Hint: report/timing.max.rpt, report/timing.max.fullpath.rpt)
``` 
Deliverable 3.5 (1 point)
```
6. What is the total power consumption of your module? Which power group is consuming the most power?(report/power.rpt)
``` 
Deliverable 3.6 (1 point)
```
7. How long does it take to compile? Report the overall compilation time. (report/qor.rpt)
``` 
Deliverable 3.7 (1 point)
```
8. Show the screenshot of your design block-level schematic, which can be viewed with Verdi (see tutorial 1).
``` 
Deliverable 3.8 (1 point)
```

9. What is the clock-to-Q delay you see in the post-synthesis simulation waveform?
``` 
Deliverable 3.9 (1 point)
```

## Submission
Please answer all the questions listed above, clearly mark the question numbers and submit one PDF file to Canvas.
