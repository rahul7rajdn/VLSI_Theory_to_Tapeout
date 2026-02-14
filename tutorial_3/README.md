Tutorial 3: Auto-Place and Routing the Synthesized Netlist
============================================================

This tutorial covers basic Auto-Place and Route (APR), and post-synthesis simulation using the Standard Delay Format (SDF).
We will build upon our progress from Tutorial 2 by first running APR on our fsm.syn.v netlist - the result of synthesis. The APRd design will be simulated using the same regression framework we developed for Tutorial 1. Simulation will be performed on the structural Verilog netlist, using the .sdf file produced by APR. Like in synthesis, the latter will allow us to "simulate-with-gate-delays", but this time with clock and ideal_network delays (and their associated mismatches) included because these networks will actually get built during APR.

# Pre-requisities   
1. A **solid** command over [Tutorial 1](https://github.gatech.edu/ECE-4804-F22/tutorial_1) and [Tutorial 2](https://github.gatech.edu/ECE-4804-F22/tutorial_2). 
2. Downloaded, ready to read copies of the icc_user guide and the icc_command_reference found [here](https://gatech.instructure.com/courses/408250/files/folder/References/ICC). **Please do not distribute these copies**
3. A good understanding of timing, max-paths, min-paths, and the role of clock skew.
4. Having gone through the lecture that provided an overview of the APR process for a module.

# Objectives 
The objectives of this tutorial are as follows:
1. Develop a working understanding of how to transform synthesized Verilog into an APR Verilog netlist which will differ from the synthesized netlist in the following ways:
- Buffers/Inverters added to build the clock tree distribution
- Buffers/Inverters to make buffer trees on ideal_networks
- Hold-fix delay cells added to satisfy hold-time constraints
- Resized gates to make timing now that wiring and placement information is more concrete
2. Understand the various technology inputs required to allow an APR tool to APR the synthesized netlist.
3. Understand the key steps of the APR flow, what they do and why they occur in the sequence that they do.
4. Understand how to read a post-APR timing report, which is marginally more involved than the post-synthesis report.
5. Understand the basics of simulation and debug of timing failures based on vcs messages and DVE waveform examination.

# Procedure 

## Part 1: Housekeeping and orientation
1. Housekeeping: Please make the following edits in your .aliases.csh files:
```
alias icc2 'icc2_shell'
alias icc2_gui 'icc2_shell -gui'
```
2. Let's examine the standardized directory structure adopted in this class - see the link [here](img/tree.md). You'll now notice "apr" show up both at the top level as well as under src. There are a **_lot_** more .tcl files but hang in there. Some files do not need to be read, while the rest are simpler to go through than those in Tutorial 2. *Note:* all paths will be referenced relative to the root of this design directory. 

3. If you are required to use FreePDK45 rather than an industry PDK, perform the following steps:
   1. Clone the repository (git clone https://github.gatech.edu/ECE-4804-F22/tutorial_3)
   2. Enter the tutorial 2 directory (cd tutorial_3)
   3. Check to see all existing branches- we need to switch to the FreePDK branch (git branch -la)
   4. At this time, you most likely have only cloned from the main branch, thus you will not see any branches other than main. Switch to the FreePDK branch now (git checkout freepdk45). This command will automatically check to see   if a branch exists in the remote repository of that name, and if so, clones it.
   5. Now if you check your existing branches, you should see freepdk45. Check to see if the PDK exists (ls). If so, you are now on the correct branch.

## Part 2: Running (mostly-prepared) APR flow 

2.1. Like in Tutorial 2, we will begin at the end. We will attemp to run the design using the Makefile. However, you will quickly notice that this will fail. Just like in the previous tutorial we have intentionally inserted errors in the flow on some of the major scripts. Try reading through the error messages to figure out what is wrong. Most errors have comments pointing out that something could be possible wrong. Now let's try to run the design, first, APR requires synthesis files as pre-requisite files. Go to _syn_ and run 
``` bash
[<username>@ece-linlab12 syn]$ make design
```
After the synthesis is completed, view the reports in _syn/reports_ and check that synthesis has generated the required files _syn/results/fsm.syn.v_ and _syn/results/fsm.sdc_. Then, go to _apr_ and run
``` bash
[<username>@ece-linlab12 apr]$ make design
```
This command will trigger a number of unix commands (see your Makefile for details) with the last one calling icc to execute the script called _apr.tcl_
The tool will run for some time before **unsuccesfully** completing the APR task. To exit from the compiler just type exit:
```bash   
icc2_shell> exit    
```
Parse through the error messages and fix the corresponding issues in the flow. Repeat `make design` on the APR directory until it completes succesfully.

**Hint**: Make sure to check the following files: 01_read_design.tcl, and user_config.tcl.

Note: In the current form of the script we have deliberately omitted the _exit_ statement from the script as part of this tutorial to allow you to try out commands in icc2_shell.

2.2. At this time, your APR run should have completed successfully. Notice that the APR run ended with a summary of errors, warnings and information items for you to take note of. You may need to scroll up your terminal to see the head of that table. In short, errors are always catastrophic (don't bother proceeding any further till fixed). Warnings are potentially (and often eventually) fatal, and Information items are usually harmless but worth looking over. This summary was provided by the command _print_message_info_ at the end of your _apr.tcl_ script.

2.3. Now that the APR run has completed, we can examine the results to understand what we're trying to get to. You'll notice two directories, _results_ and _reports_, along with a log file called _icc2.log_. You will also notice another directory called _ndm_, and within that directory, you will see a directory called _fsm_. That directory contains designs that you have saved off (yes, you can actually save your design at any point -- like, say, after placement -- something that I'm sure you missed while running synthesis :) ). The designs are stored in a proprietary  _ndm_ format (the same format that the library is in) and so you'll see _ndm_ being referred to every so often. You can load the designs in this directory after starting up _icc2\_gui_. We'll get to this later...

2.4. If your APR run had errors (and it likely will in the early stages of flow development), the _icc2.log_ file is the one to look at to search for error, warning and information messages. These messages are found immediately after commands in your APR flow that caused them so you'll know where the problems occurred, but we're yet to look at these commands so this much awareness will suffice for now.

2.5. Visit the _reports_ directory. It will contain a number of APR-generated files including, most of which should be familiar to you by now. In addition to the reports that you are familiar with from Tutorial 2, you'll find reports for the clock_tree, utilization, design and legality. Have a look at them.

2.6. Next, visit the _results_ directory contains timing, power, area information while the results will contain two important files:
+ _fsm.apr.v_: Open the file and notice that .VDD and .VSS pins are now part of each gate instantiation. Our synthesis flow can afford the luxury of assuming a default VDD. However, APR represents a physical design and therefore **must** have ports for power (VDD) and ground (VSS). These ports names are assigned by default.
+ _fsm.def_ : Open this **D**esign **E**xchange **F**ormat (DEF) file. This file contains the _placement_ information (location, orientation, polygon outline) of every single cell, macro, wire, via antenna - basically every actual physical entity in your design that is needed to build up your entire design. Indeed, that's exactly the plan. The integrator will import your DEF file and use (1) the stdcell (and if your design had memory, which it does not) and memory libraries as reference libraries which it combines with (2) the technology file that contains information about wires, metal layers, and via types. Both these reference materials can be used to precisely construct your design. 

Together, _fsm.apr.v_ and _fsm.def_ uniquely define the design: the _fsm.apr.v_ will describe the logical connectivity and the _fsm.def_ will describe physical connectivity.

**Commentary:** Like in synthesis, think of the process of making necessary adjustments to your APR files as a way to **set up your APR flow**. In a real design, you'll likely run APR several of times even after your flow is set up because you'll likely make Verilog bug fixes and architectural optimizations, or change settings in synthesis.

## Part 3: Walking through APR step by step, line by line 

Now, just like Tutorial 2, we go through the APR flow step by step. The main file to navigate through is your __apr.tcl__ file. This file, much like __synthesis.tcl__ in Tutorial 2, is your main _.tcl_ file which sources all the other scripts. Those scripts in turn call other files, but with the exception of ***pin_placement.txt***, we are not going to go any deeper into the weeds. You're welcome to on your own, but we have the opinion that doing so is not a productive use of your time.

```bash
icc2_gui
```
We will now work through each major section of the APR flow, which is organized into cluster of commands in the _apr.tcl_ file. We will cut and paste the appropriate chunk of code from your favourite text editor into the console window of the icc tool. Look out for any error messages that may come up. We will do this process in the following stages.

3.1. Mid-level overview where you will use the interactive window to cut-paste commands to run each significant phase of the APR flow. Have a look at the result of each stage on the design once the gui design window pops up.
+ Initialization: reading in the design configuration, physical_variables, the synthesis netlist, and the constraints.
+ Floorplanning: specifying the physical design area in which your cells/rings will be placed and placing pins where they need to go.
+ Power Planning: Implementing power rings and meshes for your design.
+ Placement: Placing standard cells and macros (Macros are not used for your design in this class) .
+ Clock Network design: Implementing the clock tree for the design.
+ Routing: Performing hold-fixing, cell resizing and routing your design.
+ Chip finishing: Running final LVS/DRC, adding metal fill as needed.
+ Data generation. Producing FRAM views, generating _.apr.v_ files. **Don't exit the design yet!!**. 

As you walk through each section, you'll notice that the script saves the design (_save\_design_) before each major step above. You can now load the design at each checkpoint by going to _File->Open Block_ and selecting your design. You may get an empty list of options but remember- your design is stored in _ndm/fsm_ so you'll have to open the browser, select the folder _ndm/fsm_ and then you will see the saved designs under the "Block name" category of the menu. Select _fsm_ (the final output of the _apr.tcl_ script).
You should see the following finished design:

<p align="center">
<img src="img/fsm_finished.png" width="800">
</p>
 
 3.2. Figure out how to view and navigate your design. With the final design still open and viewable in the gui like so:
- Let's first practice panning and zooming. Use the View->Zoom menu to figure out shortcuts for moving around your design. Examine the use of of the left mouse button to select and the middle button to zoom into sections using either the push-button-and-drag or the scroll mechanisms (keyboard keys + and - will do that for your too). Hit _f_ to get to full view.
- Hit F8 and see what happens. Hit it again to restore.
- Hit F7 to see what happens. Hit it again to restore.
- On the right of the design window, you'll see a menu of different object types. You'll notice that the _Objects_ tab is selected by default. Clock on the _"Layers"_ tab instead to see something like this:

<p align="center">    
<img src="img/layers_selection.png" width="800">
</p>

- Rows denote layers, columns denote "type" of shape in that layer (wire, pin, track...). Play with selecting layers on and off and you'll soon realize you have to keep clicking "Apply" at the top left of that mini-window to apply your changes. Of course, this is annoying to continously, so click on the gear (settings) to it's right and click on _"Auto apply"_. Then try selecting and unselecting objects again.
- Now go back and forth to clock on different object types and layers to get an appreciation of how your design is made up of various components (stdcell row sites, power trunks, pins, wiring tracks, wiring metals and so on). 
- We're also leaving it to you to figure out how to use the ruler tool (Hint: Look for a ruler icon on the toolbar on the top). Please...use the Ctrl+U keyboard shortcut for rulers. 

3.3. Now that you know your way around viewing the design, measure the power ring and the power mesh: their widths, spacings relative to each other and to the core-area (the inner "box") as well as the die area (the "outer box"). The measured geometries of many key quantities can be found to have been configured in the _user_config.tcl_ file (Floorplan + routing layers section). Those geometries are useful. It's worth knowing what those variable settings are since you'll be using them to control your design.
 
3.4. Scan through the rest of _user_config.tcl_, _tech_node_config.tcl_, and _read_lib.tcl_ files. They contain a lot of the information that you're used to seeing in the synthesis script. As with previous tutorial, look out for comments we have left for you in all of the _.tcl_ files.

3.5 Next, step into _01\_read\_design.tcl_. This is where we read our synthesis verilog netlist and create scenarios- this is crucial to prepare our design for APR. We need to tell the tool the constraints of our library, and all of the situations we need to plan for. Read the comments in this section very carefully.

3.6. (SKIP FOR NOW) Next run floorplanning step-by-step. The file contains commentary that will help you understand this step. You'll need to prepare a pin_placement.txt file for the flow to be able to produce pin locations that _ICC2_ will understand. The _.txt_ file is much easier to write compared to the .tcl file (especially later on when you have to put down buses - yes the script will accept bus bit ranges like _my\_signal<8:5>_ and place each pin at a desired offset relative to the previous one). Open the pin_placement.txt file - here you have 2 options:
+ The torture route : You know from _02\_floorplan.tcl_ that a gen_pin_placement.py file converts .txt files into the .tcl file that is fed to _ICC2_ to place pins at the target locations. You can read the python code to figure out what this script does, what the variables mean, and how to use this script.
+ The "short-cut" route: Look at the _.txt_ file and correlate pin locations that you see to decipher what the python code is doing to produce the tcl statements. Just pay attention to the syntax constrains like the need for commas to separate signals, layers and their offsets. Pragmatically, you'll need to just change the number next to, and within each of the _#N_, _#E_, _#W_, _#S_ sections. The file is quite intuitive - pins that you want in a certain edge of the core got under the appropriate section. 

We recommend the "short-cut" approach. The point is to get to a quick way to configure your pin locations. Given time, students could come up with a more concrete, organized and even functionally richer way to convert pin placement intent into a _.tcl_ format, but we have bigger fish to fry... 

3.7. Once pin placement has been run, you can now run floorplanning one of two ways (try both). The text in the file explains the relevance of both approaches. Play with them, change numbers around and see what happens, this is the time to break your designs at little to no cost :)

3.8. Browse the _04\_place\_opt.tcl_, _05\_clock\_opt.tcl_, _06\_route.tcl_, _07\_chip\_finish.tcl_, _08\_report.tcl_, _09\_output.tcl_ files to understand their intent.

If you were able to go through all those commands - congratulations! You've made it past the second of the two most painful portions of this class!!


## Part 4: Simulating the design
This section of the tutorial examines how to verify a design that has already been APR'ed. You want to make sure that the design is (1) functionally correct and (2) will meet timing, both in terms of performance (setup) and avoiding race conditions (hold). 

4.1. We first go to sim/behav and setup our behavioral simulation like we did for tutorial_2.
4.2. Next go to **sim/apr** and run:
```bash
make link_src
```
If you are using the TSMC version of the tutorial use the following make target instead:
```bash
make link_files
```
This command will populate your simulation directory with the correct _.include_ file, testbench, structural Verilog netlist output generated by the APR tool along with its accompanying _.sdf_ file. Inspect the Makefile to understand how things are set up. This time, if you look at the _.include_ file, you'll notice that the tcbn65 standard cell Verilog model has a _pwr_ suffix. APR netlist files instantiate standard cells that have _.VDD_ and _.VSS_ pin assignments so to simulate without erroring out, you need to use the stdcell Verilog library that also defines these ports for each cell.

4.3. You should be familiar enough with the flow to just run simulation with SDF=1 directly. Set the simulation to run with SDF, and then run _make vcs_ without assigning TESTNAME in order to run the default test per the assignment in _tb\_fsm\_sapr.sv_ to perform the simulation. Once the simulation concludes, view the resulting simulation waveforms on DVE and compare them with their behavioural counterparts for correctness (or use $fmonitor or $fwrite to dump signal state that you can use for comparison).

4.4. Now you're ready to view the signals again in Verdi and notice the following things:
+ The clock is distributed to all the FFs in this design this time with a clock distribution network! 
+ You will have a buffer tree built for rst_i because of the commands in the _06\_route.tcl_ file

:tada: **Congratulations!! You survived tutorial 3!!!** :tada:

# Miscellaneous comments, tidbits and questions.
1. Please report any and all bugs (even the most trivial) to the TA. The best way to do this is to use the **Issues** button listed along the top of this repository page. File a "grievance", or a suggestion for improvement of the document (e.g. "It would have really helped me if you had ...."). If you have thoughts on what would have been nice to include in this tutorial to help you be more productive, we're all ears - let us know. We'll include it in our upgrade list for next year. 

2. APR is a different beast than synthesis. There's a lot more going on, but finding and debugging errors tends to be a bit easier. Runtimes can be very large so be very vigilant about Errors and Warnings, especially between the start of _Flooplaning_ and the end of _Generate_ stages.

3. One thing to note: There **will** be times where you will be convinced that the design has to be LVS clean, after all, the tool constructed the physical design based on a netlist you gave it. Appreciate 2 things: (1) If there is an LVS error being reported, there's **almost definitely** going to be an LVS error on Calibre, the sign-off tool (I actually know of only one case where ICC2 says LVS is not clean and Calibre finds it to be so). More importantly, LVS errors can and must be fixed in ICC2. (2) The tool has caused LVS errors because you did not configure it properly. You've either not strapped power somewhere, or you've created shorts or opens due to routing congestion (those are the two most popular causes - missing power/ground connections and broken routes).

4. If you have routing congestion that causes the router to fail, there's several things you can do (congestion driven placement, global routing etc.). For this class, just increase your area budget after consulting with your TA and move on.

6. This tutorial is the tip of a very large iceberg. You can find more tips and tricks in the icc2_user_guide or the icc2_command_reference manual.
