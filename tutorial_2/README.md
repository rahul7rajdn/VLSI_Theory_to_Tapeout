Tutorial 2: Digital Synthesis using Synopsys Design Compiler
============================================================

This tutorial covers basic synthesis, and post-synthesis simulation using the Standard Delay Format (SDF).
We will build upon our progress from tutorial_1 by first synthesizing our FSM.sv design. The synthesized design will be
simulated using the same regression framework we developed for Tutorial 1. Simulation will be performed on the structural 
Verilog netlist, both with and without its .sdf file. The latter will allow us to "simulate-with-gate-delays", and identify
setup and hold issues in our design. Note: we use designations "compiler" and "synthesis" tool interchangably in this tutorial.

# Objectives 
The objectives of this tutorial are as follows:
1. Develop a working understanding of how to transform synthesizeable Verilog into a synthesized gate netlist.
2. Understand the various technology inputs required to allow a synthesis tool to compile behavioural Verilog into a gate-netlist.
3. Understand how to *properly* constrain a design, being mindful of not only required cycle time and input and output delays, but also loading on output ports and drive strength on input ports.
4. Understand how to read a timing report for inputs to, outputs from, and signal paths within your design, and develop familiarity with area and power reports.
5. Examine an SDF file, and understand how to incorporate it into your post-syn simulation.
6. Understand the basics of simulation and debug of timing failures based on vcs messages and Verdi waveform examination.

# Procedure 

## Part 1: Housekeeping and orientation
1. Housekeeping 1/2. Please make the following edits in your .my-cshrc and .aliases.csh files. In .my-cshrc:
    
```bash
umask 022

if ( -e ~/.aliases.csh ) then
  source ~/.aliases.csh
endif
```

You don't actually need the umask setting right now - it's really for teamwork use. But there's no time like the present :). This is a good time to find out for yourself what umask does, and an important related command.
The second portion is meant to make sure that your aliases are sourced when you connect to the server; this is supposed to already exist in your .my-cshrc, but if it doesn't, make sure to add it.

```bash
chmod g+s <dirname>
```
2. Housekeeping 2/2. Add the following handy commands in your .aliases.csh file. Note: pick whatever alias suits you. These entries are just suggestions. 
```
alias dc_shell "dc_shell -topo -64bit"
alias dc_gui "dc_shell -topo -gui -64bit"
```

3. Let's examine the (now marginally more involved) standardized directory structure adopted to support synthesis and post-synthesis (post-syn) verification of the design. You'll notice a few more sub-directories than before in this repository. *Note:* all paths will be referenced relative to the root of this design directory.
```bash
|
|-scripts-
|
|-src-|
|     |-verilog
|     |-syn
|     |-Makefiles
|
|-sim-|
|     |-behav
|     |-syn
|
|-syn-
```

4. If you are required to use FreePDK45 rather than an industry PDK, perform the following steps:
    1. Clone the repository (_git clone https://github.gatech.edu/ECE-4804-F22/tutorial_2_)
    2. Enter the tutorial 2 directory (_cd tutorial\_2_)
    3. Check to see all existing branches- we need to switch to the FreePDK branch (_git branch -la_)
    4. At this time, you most likely have only cloned from the main branch, thus you will not see any branches other than main. Switch to the FreePDK branch now (_git switch tutorial2\_45nmpdk_). This command will automatically check to see if a branch exists in the remote repository of that name, and if so, clones it.
    5. Now if you check your existing branches, you should see tutorial2_45nmpdk. Check to see if the PDK exists (_ls_). If so, you are now on the correct branch.
   
## Part 2: Running (a mostly prepared) synthesis 

1. We will first synthesize our design using the Makefile to start off, just to provide us with the knowledge that our setup is working fine, and we can compile our synthesized Verilog into a gate netlist. Go to syn. and run
``` bash
[<username>@ece-linlab12 syn]$ make design
```
This command will trigger a number of unix commands (see your Makefile for details) with the last one calling DC to execute the script called _synthesis.tcl_
The tool will run for some time before completing the synthesis task. To exit from the compiler just type exit:
```bash
dc_shell-topo> exit
```
to return to your unix shell. In the current form of the script we have deliberately omitted the _exit_ statement from the script as part of this tutorial to allow you to try out commands in dc_shell or in the dc_gui interface.

2. At this time, your synthesis should have completed, albeit unsuccessfully. Notice that the synthesis run ended with a summary of errors, warnings and information items for you to take note of. You may need to scroll up your terminal to see the head of that table. In short, errors are always catastrophic (don't bother proceeding). Warnings are potentially fatal, and Information items are usually harmless but worth looking over. This summary was provided by the command _print_message_info_ at the end of your _synthesis.tcl_ script. You can view that command without opening an editor by simply doing
```bash
[<username>@ece-linlab12 syn]$ tail -15 synthesis.tcl
```
to see the last 15 lines of the _synthesis.tcl_ file.

3. Now that the compiler has done it's job we can start at the end. You'll notice two directories, _results_ and _reports_, along with a log file called _dc.log_

4. If your synthesis run had errors (and it likely will in the early stages of flow development), the _dc.log_ file is the one to look at to search for error, warning and information messages. These messages are found immediately after commands in your synthesis flow that caused them so you'll know where the problems occurred, but we're yet to look at these commands so this much awareness will suffice for now.
    - There are multiple errors inserted in the flow to trigger _Error_ in _dc.log_. Try to find the first one, fix it and return to Part2 step1. (Hint: configuration.tcl)

5. Visit the _reports_ directory. This directory contains a number of reports that were generated by the synthesis run (at the behest of the commands in the script). Perhaps the most important are the timing reports _timing.max.rpt_, _timing.max.fullpath.rpt_, _timing.min.rpt_, and _timing.min.fullpath.rpt_.
   - If you only fixed the error that was pointed out in the comments of configuration.tcl, these files should all say "Error: Current design is not defined. (UID-4)". This is due to some other errors that we have inserted into the flow. Try to find and fix these errors, then return to Part2 step1. (Hint: Check the design name in configuration.tcl. Is this correct? Does this fix the problem? We are reading in the design in read.tcl, does everything look right there?)
   - If you are unable to find the errors now, do not worry! Skip the remaining steps in this section, and jump to Part 3. As you find the errors while going line-by-line, come back to this section.

6. Assuming you have now successfully taken care of the major errors, the synthesis script should have finished running and reported 0 errors, and plenty of warnings and lints. Congratulations! However, just because the script runs correctly, doesnt mean that it is operating as intended. This is a great time to go back to the reports directory and check to see if things are as we expect.
   - Start by visiting the _timing.max.rpt_ and _timing.min.rpt_ files which are a *sorted* list of the most timing-challenged paths based on their timing slack starting with the ones closest to violation. In this example, you'll notice the slack in your _timing.min.rpt_ looks fine, but your _timing.max.rpt_ has a couple of paths with a negative slack. Oops! Does this mean we are violating setup or hold? Just because our script runs and doesn't throw an error, it doesn't mean that our design is functioning as expected. This is why it is important to look through the reports to verify that the design meets your specs.
   - The reason that we have this violation is because our timing configuration wasn't set up properly. In order to fix this, first navigate to _constraints.tcl_ and find our clock period. What is it? We could fix the problem by just lowering our frequency, but there may be another issue. Now navigate to _configuration.tcl_, and all the way at the bottom, find _set INPUT_DELAY_. Think about why the pre-set value for input delay could be causing issues, and then set it to something you find more reasonable (for example, something similar to our output delay).
   - WARNING: It is important to remember that your clock configuration exists for a reason. It is all too easy to just remove all constraints and then get excited that your design is "functioning" correctly, but doing so will just cause issues later down the line because it is not realistic to have no constraints. In this case, we were able to notice an error with the input delay being too high, but make sure that removing or relaxing these constraints is not the solution to timing issues; when you tape-out your silicon, the real constraints will leave you with a dead chip.
    
7. Rerun the synthesis script now. Check _timing.max.rpt_ and _timing.min.rpt_ and confirm that all of the paths meet timing. Then move over to the _timing.max.fullpath.rpt_ and _timing.min.fullpath.rpt_ files which are a **detailed** listing of the timing for each of those top paths. Notice that they come in different categories. Below are examples of the paths that you'll find in this report. Pay attention to the different _Path Group_ entries associated with each path.

<img src="img/timing_report_path_regin.png" width="600">
<img src="img/timing_report_path_regout.png" width="600">
<img src="img/timing_report_path_clk.png" width="600">

The _fullpath_ reports in this example fall into one of three _user-defined_ types, designating timing paths from design inputs to FFs (_REGIN_), FFs to design outputs (_REGOUT_), and finally paths that are FF-to-FF (_clk_). Notice also that unlike the sorted report list, the worst path is not first in the detailed _fullpath_ report. **You need to be careful about this!** *Take the time to read these entries* and interpret their meaning. The _clk_ groups will be most familiar to you since FF-to-FF paths have been covered in class. The _REGIN_ and _REGOUT_ may be a bit new since they involve assigning a time when inputs arrive (or outputs need to resolve) at the design relative to the clock edge. Even those input arrival and required output times are for you to constrain by the script as you will soon see. 

8. Visit the _results_ directory. 
    * It will contain a number of compiler-generated files including, most importantly for this tutorial _fsm.syn.v_, which is the **structural Verilog netlist** of your design, instantiating standard cells from the standard cell library provided to the synthesis tool. A quick inspection of the fsm.syn.v file will indicate use of cells like _DFCND1_ (**D**-type **F**F, with asynchronous **C**lear (with i**N**verted input) of **D**rive strength **1**. You can debug the rest :), or, DFF_X2 if you are in freepdk45.
    * This directory also contains the _fsm.sdf_ file, which contains per-instance delay values (the same INXD1 cell can have different delays depending on input slew and fanout). After the initial "INTERCONNECT" section which will be empty in a post-synthesis sdf file (why?), you'll get to a section that lists a delay path for each timing arc of a combinational logic gate which as been designated by it's instance name and its cell type. Cross reference any one of these cells with the corresponding entry in the _fsm.syn.v_ file. Notice that the delay numbers appear as 3-tuples, corresponding to _min_, _typ_, and _max_ conditions. The _typ_ and _max_ entries are the same for reasons that will become clear to you later.
    * The _fsm.ddc_ and the _fsm.sdc_ files are really not required at this time. You'll need those later for apr. The _fsm.ddc_ is a binary file. The _fsm.sdc_ file on the other hand, can be opened. Feel free to open it now but it'll connect with you more at the end of the tutorial.

9. Browse the _qor.rpt_, _power.rpt_, _power.hier.rpt_, _area.rpt_ files for familiarity. Look at the _check_design.rpt_ file to get a summary of Errors and Warnings resulting from this synthesis run.

**Commentary:** It may be helpful to some users to think of this entire process not one of running synthesis on their Verilog description but rather **setting up a synthesis flow**. In a real design, you'll likely run synthesis dozens of times even after your flow is set up because you'll likely make Verilog bug fixes and architectural optimizations.

## Part 3: Walking through synthesis step by step, line by line 

1. Now we're ready to begin the arduous walk-through the synthesis script, running commands one at a time. You may have already gone through some of the scripts to fix some errors, but there is a lot more to learn. We promise this exercise to be simultaneously painful but ultimately rewarding. I recommend running the gui version to start off: 
 
```bash
[<username>@ece-linlab12 syn]$ dc_gui
```
For a few simple reasons for now:
* You can enter the beginning of any of the synthesis commands and hit _Tab_ to get a list of options available for the command. 
* Errors and warnings are color-coded and hard to miss while you're working your way through the flow and can immediately catch if you did something wrong.
* Easy to scroll up and down the design

2. Work through each line of the _synthesis.tcl_ file, and then that of each file that it calls, reading through the comments to help you navigate the files. You will have to cut-paste commands, line by line of not only the commands in _synthesis.tcl_ but also the _.tcl_ files that it sources. **Pace yourself** - this line-by-line walkthrough is not something to be done in one seating, but rather in the course of a few days. 
3. At each stage, you want to make sure you understand that the command is doing at a minimum. Optionally explore the command by entering the command with "-help" as the only argument. For example running help on the (very rich) report_timing command gives you a whole host of options at your disposal. Don't worry, it is expected that you will look at the command reference to understand what each of these switches mean when you need them.

<img src="img/command_help.png" width="600">

Also consult the provided guides available on canvas (link [here](https://gatech.instructure.com/courses/408250/files/folder/References/Design%20Compiler)) on more details and explanations pertaining to these commands. 

4. If you were able to go through all those commands - congratulations! You've made it past one of the two most painful portions of this class. Look out for the other one in tutorial 3 :).


## Part 4: Simulating your design
This section of the tutorial examines how to verify a design that has already been synthesized. You want to make sure that the design is (1) functionally correct and (b) will meet timing, both in terms of performance (setup) and avoiding race conditions (hold). 

1. We first go to sim/behav and setup our behavioural simulation like we did for tutorial_1. Consider this a review of tutorial_1 for you.
2. Next go to **sim/syn** and run:
```bash
[<username>@ece-linlab12 syn]$ make link_src
```
This command will populate your simulation directory with the correct _.include_ file, testbench, structural Verilog netlist output generated by the synthesis tool along with its accompanying _.sdf_ file. Inspect the Makefile to understand how things are set up. The simulation framework is quite similar to what was done in tutorial_1p2. 

3. Run _make vcs_ without assigning TESTNAME in order to run the default test per the assignment in _tb\_fsm\_syn.sv_ to perform the simulation. Once the simulation concludes, view the resulting simulation waveforms on Verdi and compare them with their behavioural counterparts for correctness (or use $fmonitor or $fwrite to dump signal state that you can use for comparison).

3. Look at all the Verilog files that have been instantiated in the fsm_syn.include file. the inclusion of a Verilog file tcbn65gplus.v_ that is in the PDK library. Now that you have a structural gate netlist of your design, you need a Verilog description of the operation of every single standard cell in your design. That's what you're providing with this file. Go to the directory containing that Verilog file and you'll notice there are actually two Verilog files there. Do a side-by-side comparison of those **almost identical** files. What's different about them? You'll eventually need that other file, but in the next tutorial. 

4. Now go to the Makefile and change the SDF variable in the Makefile:
```bash
SDF=1
```
Now visit the tb_fsm_syn.sv file and search for the portion of the file that deals with the SDF compiler directive. Notice how setting SDF=1 invokes the 
_$sdf\_annotate_ that assigns an instance (not a cell - why?) to its appropriate _.sdf_ file. Now rerun the simulation (make vcs) and, if you are using the TSMC branch, you will see the errors listed in the instances of text in the terminal that reads something like:
```bash
"/tools/pdk/tsmc/musesemi/65MSRFGP/tcbn65gplus_200a/TSMCHOME/digital/Front_End/verilog/tcbn65gplus_200a/tcbn65gplus.v", 9193: Timing violation in tb_dut.fsm0.state_r_reg_1_
    $hold( posedge CP:68600, posedge CDN:68606, limit: 21 );
```
The _$hold_ or _$setup_ messages are telling you that you have a hold problem in your simulation. Not only that, in this case, it is telling me that the problem has to do with the relative arrival times of signals at the pins **CP** (clk) and **CDN** (reset) of an FF by the hierarchical name of tb_dut.fsm0.state_r_reg_1_. Further, it indicates the line in the standard cell library Verilog (tcbn65gplus.v) that failed the timing check at 686ns (68600 time units * 10ps per unit - see the command that you're using to invoke vcs in the Makefile). All that's left is to verify in Verdi that there is indeed such a violation. 

If you are in the FreePDK branch, you will likely not see these errors due to the differences in flip-flop timing. Proceed with the tutorial and repeat the *simulating your design* steps when you recieve TSMC access for a full understanding.

5. Now the search for the root cause of this failure begins. There are various strategies to do this, one of which I will discuss in class (involving looking at the "notifier" signal of the flip flop that toggles from 1'x to 1'b0 when there's a failure and then toggles state every time there is a timing failure. You can look at FF signal pins and use the "trace driver" function of Verdi to work back **if needed**. However, in this case, it's pretty clear what's going on. We know that the timing involves the reset pin as mentioned above. The _rst\_i_ and _go\_i_ signals - external signals provided to the design - are not showing up at the "right time". At least not at times that you constrained the design for (remember you set an input delay for your signals?). These signals are transitioning at a time that violates FF _hold_ constraints.
 
6. Go to the tasks.sv file and you'll notice that the _wait\_state\_reset_ function has commented lines that assign _rst\_i_ and _go\_i_ with an offset.

<img src="img/broken_input_signal_assignment.png" width="600">

Instead the lines immediately proceeding them perform these assignments without any delay. Uncomment the commented lines and comment out the non-delayed lines like so: 

<img src="img/delayed_input_signal_assignment.png" width="600">

7. Now rerun the simulation with SDF=1 and notice that you've addressed the underlying cause of the violations.
8. Now you're ready to view the signals again in Verdi and notice the following things:
    * The clock is distributed to all the FFs in this design without any buffering. This would be true for a million-flop design. Recall why.
    * Signals at FF outputs are delayed relative to the clock (clk-q delay), logic delay is reflected in the simulation.
9. The use of $fmonitor may not be as effective in a post-syn or a post-apr simulation because real delay modeling will give rise to glitching, causing $fmonitor to register a change in it's monitored variables and print a line in the file for every glitching signal. You need a way to sample signals of interest at the rising edge of clock, optionally predicated on any events. $fwrite is one way to do that. 
10. Create a framework that will effectively test this state machine in a manner that will work for both behavioural and post-synthesis netlists. Compare results to check for correctness. Note that the existing tasks in the _tasks.sv_ file are just simplified illustrations. You should change them to suit your needs. 

:tada: **Congratulations!! You survived tutorial 2!!!** :tada:

# Miscillaneous comments, tidbits and questions.
1. Please report any and all bugs (even the most trivial) to the TA. If you have thoughts on what would have been nice to include in this tutorial to help you be more productive, we're all ears - let us know. We'll include it in our upgrade list for next year. 
2. IC design tools distinguish from ports (which are the logical input/outputs of a design) from pins, which are "physical" entities. For instance, a physical design could have a single port with 2 pins. To make this slightly more confusing, tools like Synopsys DC which don't deal with actual layout pins distinguish between ports as input/output terminals of a top-level design while pins are the terminals of modules within it. 
3. Power = 1/2sCV^2f, where _s_ is the switching activity. How does your synthesis tool estimate power without knowing what s is *at each node in the design*?.
4. Go to the TSMC_PATH directory listed under configuration.tcl just to be aware of how your PDK is set up to support various synthesis and APR tools. I don't expect it will be clear what all these files do, but browsing the directory and cross-referencing with paths the configuration.tcl script refers to provides some initial orientation to how PDKs are typically set up.
5. One thing to look out for in **multi-line commands** is the issue with the "newline" symbol "\\". You **cannot** have a space after the "\\" or the tool will not interpret the subsequent lines as belonging to the command. If you're lucky, the truncated command makes no sense and throws an error. If you're unlucky, the command will run, but not with the options you intended and throw an error much later in the flow, leaving you scratching your head. This is a very annoying bug to avoid. Thankfully modern editors have a _tcl-mode_ which will highlight characters appropriately. Hopefully the color coding will assist in avoiding this issue.
