Tutorial 1
============
This tutorial covers a sequence of successively more effective techniques for design entry and simulation with System Verilog.
You will find your tutorial organized in three separate directories as follows:


```bash
|
|-tutorial_1p0-|
|              |-src-|
|              |     |-verilog
|              |     |-Makefiles
|              |
|              |-sim-|
|                    |-behav
|                    
|-tutorial_1p1-|
|              |-src-|
|              |     |-verilog
|              |     |-Makefiles
|              |
|              |-sim-|
|                    |-behav
|
|-tutorial_1p2-|
|              |-src-|
|              |     |-verilog
|              |     |-Makefiles
|              |
|              |-sim-|
|                    |-behav
|
|-tutorial_1p3-|
               |-src-|
```

The tutorials are intended for you to go through **sequentially**, starting with tutorial_1p0 (These may be verbally referred to as tutorial one-point-zero in class), and making your way up to tutorial_1p3. The first three tutorial directories contain System Verilog descriptions of the same Finite State Machine (FSM). Each successive version employs more features and practices that appear a little cumbersome at first, but avoid wasted time and effort in later stages of design, especially when building larger systems.

## Tutorial Objectives
We recommend the following actions as you go through the tutorial
1. Browse through the directory structure that's been built for this tutorial. Over time, more sub-directories will show up.
2. Observe the use of soft links that allow you "local" access to your verilog files in the _sim/behav_ directory.
3. Do a **careful** reading of the files in this tutorial. The Makefile is a good place to start since it will directly (and indirectly) reference all the relevant files for this effort. Understand not only what each line does but why it is done this way, and not another. 
4. Read and think about the comments that have been written in the verilog files. They include questions that we expect you to know/find the answer to as you work through the tutorial
5. Be comfortable with setting up an *organized* directory for design entry and verification. For this, there's no substitute to "just do it". We strongly encourage you to actually create a separate "sandbox" peer-directory to the provided tutorial_1p* directories and set up an FSM simulation on your own. Feel free to either make your own FSM, or use what's available and just edit change the tasks and testbench. 



# Tutorial_1p0 - System Verilog Starter
This directory contains the bare basic setup that contains an FSM description in System Verilog, testbenches and a Makefile that will allow you to run simulations in an error free manner. The focus of this tutorial is:
1. Getting acquainted with the Makefile framework for running simulations (and later, synthesis, and finally APR). 
2. A line-by-line reading of the Makefile, fsm.sv and tb_fsm.sv files. (Remember, you'll need solid command over this content to build your own designs later)
3. The ability to run your debug environment (Synopsys Verdi) 

## Procedure

0. We begin by stepping into tutorial_1p0
1. Let's start at the end - go to the _sim/behav_ subdirectory of **tutorial_1p0**. Then type  ```make link_src``` and ```make vcs``` at the command prompt.
2. This will automatically and successfully run your Verilog simulation, using files that have been included in _fsm.include_. That's never enough. Just because your simulation does not error out, does not mean that you're good to go. Look in fsm.log (a file selected to serve as the simulation output log). You want to watch out for three kinds of messages: _Error_, _Warning_ and _Lint_. If you have Errors, your simulation won't complete. Warnings and Lint messages are important because they will catch a number of typos and bugs that will break your design, but continue to simulate, costing a lot of wasted time and effort. Always take the time to look at the log.
3. The simulation setup in tutorial_1p0 currently includes only the design file (_fsm.sv_) and the testbench file (_tb_fsm.sv_) which instantiates fsm.v and excites it's inputs with changes in it's input signals. We want to familiarize ourselves with this framework for simulation.
4. Start by looking in the _sim/behav_ directory and notice how the files are all symbolic links. **All** your source data should be kept under a suitable sub-directory of _src_ (which you will be able to put in a repository someday). Generated files, like the ones from SAPR, and simulation are kept in other locations.
5. Next, read through the _Makefile_ to see how dependencies were defined, how the simulator was called
6. Follow the trail through a **detailed** reading of the Verilog files in this simulation. Seek answers to the questions that were asked in that tutorial.

7. Now that you know how it was all done, time to look at some waveforms. Enter ```verdi``` at the prompt. We highly recommend you launch Verdi from the _sim/behav_ subdirectory location, as each verdi run will create logs and directories that can clutter your files unless cleaned up. 
8. Verdi is a very powerful, industry standard design debug tool. In this tutorial, we'll only look at some of the more basic aspects of this utility, such as waveform viewing, tracking your logic signals, and basic state machine tools.
9. We start with loading the simulation database, which is the output file from your simulation. You can do this two ways.
    * Enter ```verdi -dbdir <output directory> &```. In this case ```<output directory>``` is ```./simv.daidir/```. What's the "&" for? 
    * Just enter ```verdi &``` with no arguments. Then, once the window opens, go to "File->Import Design", and from the popup menu, select "From Dadir". From there, select the simv.daidir folder and select "open". Notice the "_Shift+L_" hotkey: what do you think that's for? (Hint: You'll end up making changes to your testbench/design, rerunning verdi and want to watch the new resulting changes in your simulation). 
<!-- <img src="img/1p0/dve_load_vpd.png" width="600"> -->

You will find the need to redirect simulation output to another file, but more on that later. 

10. Either way, you'll end up opening the simulation database. You should now see a listing of your design and testbench files:
   <img src="img/1p0/verdi_p10.png" width="600">


11. To highlight the debugging capabilities of Verdi, select the ```rst_i``` signal in the opened ```tb_dut.TESTPATTERN```. It should highlight the signal red. Select the "Driver" icon (Blue/white arrow with the letter D) from the top bar. Notice the "_Alt+Shift+D_" hotkey. Then select the "Load" icon, to the right of the driver. This will open the "OneTrace" tab on the bottom half of the Verdi window, showing the drivers and load of the ```rst_i``` signal. Why do you think this is useful? Note that you can also find the driver of a signal by double-clicking on the signal. 
   <img src="img/1p0/verdi_p11.png" width="600">


12. Next, making sure that you have "tb_dut" selected on the hierarchy, from the top bar select the 3rd icon: "New Schematic". This is a shortcut for the "Tools->New Schematic from Source->New Schematic" path. This will open a window showing a block-level diagram of your design. Notice the "fsm" block, the two "INIT" blocks and the signals that each of them contain. Pop this window out by selecting the "Undock" icon on the top right of the window.
   <img src="img/1p0/verdi_p12.png" width="600">


13. Select the "fsm" block and select the "push view in" key from the top bar (green down arrow). Notice the shortcut "_P_". This brings us down to the "fsm" in the hierarchy. Note that you can also enter the "fsm" block by double clicking on it. Notice the two blocks; the register and the combinational logic block.
   <img src="img/1p0/verdi_p13.png" width="600">


14. The symbol with three circles connected in a triangle represents the state machine block. Double click on that block. A new tab should appear in the main Verdi window that shows you the state-transition table for this state machine. Select "View->Transition Condition" from the top of this window. What does this show? Now also select "View->State Action." While this is a very simple state machine, consider the situations in which the state diagram may be useful.
   <img src="img/1p0/verdi_p14.png" width="600">


15. Close the state-transition table window and navigate back to the block-level diagram. Select the "clk_i" signal from the block-level diagram, and notice how it highlights each block that uses that signal. 

16. Select the "pop up view" key from the top bar, the green up-arrow next to "push view in". Notice the shortcut "_Shift-P_". This brings us back to the top level of the hierarchy. Notice that the "clk_i" signal we selected earlier is also highlighted in the upper level of the hierarchy. While a signal is relatively trivial to track for a simple design, how may this be helpful for larger blocks?

17. Time to look at some waveforms. Close the block level diagram and navigate back to the main Verdi window. To do this, go to "File->Open Waveform File" and select "novas.fsdb". Then, select the "New Waveform" icon (square wave, second icon from the left) from the top bar. It should open a window that looks like this:
   <img src="img/1p0/verdi_p17.png" width="600">


18. From the waveform window, select the "Get Signals" icon (top of the window second icon from the left). Notice the "_G_" hotkey. It should open the following window:
   <img src="img/1p0/verdi_p18.png" width="600">


19. From this window, select fsm0. This tutorial has a trivial number of signals. However, it is **very** time-consuming and cumbersome to have to look for specific signals in a design with over 10K signals. The search and wildcard function of Verdi is very handy here. Not only can you search for the design you want under "_Scope:_", you can also do for the signal you want under "_Signal:_".
   <img src="img/1p0/verdi_p19.png" width="600">


20. Select all of the signals by holding shift and clicking on the first and last ones. Then select "apply" and "ok". This should have now plotted all of your signals, like so:
   <img src="img/1p0/verdi_p20.png" width="600">


21. Next you need to be able to view the region of the waveform window you care about. First hit "_f_" for full view of the simulation. Then drag your mouse to select the x-range of interest **over** the signal area of the waveform and you'll see a light-blue highlighted area that indicates the new time-range of the window display.
   <img src="img/1p0/verdi_p21.png" width="600">


22. Verdi offers plenty of options. One of the most important is setting the timescale. Try navigating around different secitons of the waveform to get comfortable with these options.
   <img src="img/1p0/verdi_p22.png" width="600">


23. You can set the radix of the signal you want to look at. From the top, select "Waveform->Set Radix", and pick your radix. You can also cycle through edges to view signal values taken up by your variables of interest at every transition of some selected signal (Notice how I can select rising edge and follow the clock to better see how my data transitions)
   <img src="img/1p0/verdi_p23.png" width="600">

  
24. Another handy feature of the waveform viewer is the ability to create markers to measure delay between two events. Here's one way to do it.
    * click on "Waveform->Marker->Create Marker". We picked some clock edge. Then place the marker where you want it. Now go to "Waveform->Marker->Marker". Notice the shortcut "Shift+M". The popup window will show the details of the marker in relation to the reference, which is the cursor.
   <img src="img/1p0/verdi_p24.png" width="600">

 
25. Done! You now should have a working command of how files are going to be organized for this tutorial. Set up your own simulation flow, simulate your Verilog code with VCS and view results using Verdi. It would be a very good idea to take the "_fsm.v_" file and reconstruct this entire framework, even building your own test-bench file, to solidify your command over this material **before** moving on to the tutorial_1p1 section.

# Tutorial_1p1 - Using parameters, typedef, tasks, passing parameters to your testbench, and some Makefile tricks.
This directory targets the next level of proficiency within this tutorial.
Now that you have some level of understanding of the basic components that make up the design description and the simulation framework, we will proceed to look at some incremental additions to the design entry and simulation framework.

The objectives of this tutorial are:
1. Getting acquainted with a slightly more upgraded Makefile (setting variables within if-else clauses).
2. Parameter passing to vcs features to allow vcs to execute based on compiler directives provided to it, or based on parameter values.
3. Introducing tasks as a better way to "write functions" that help with readability, and reusability for verification.

## Procedure
0. We begin by stepping into the _tutorial_1p1_ directory.
1. Let's once again start at the end - go to the _sim/behav_ subdirectory of **tutorial_1p1**. Then type ```make link_src``` and ```make vcs``` at the command prompt.
2. Look at the name of the .fsdb file that was created - it's different from the one in tutorial_1p0. You are welcome to exercise your Verdi skills by opening up this .fsdb at this time.
3. Now look at the _vcs_ target in Makefile (We call _vcs_, _clean_, _wipe_ targets within the Makefile). Notice changes in the target relative to tutorial_1p0. Looking at differences in files is an all too common activity in VLSI/IC design. The unix command _diff_ is handy, but it's still cumbersome to parse through. We recommend using other utilities such as _tkdiff_ which will provide a graphical "difference of file" capability. To do this:
    * Make sure you are in the _tutorial_1p1/sim/behav_ directory
    * Then type :  ```../../../scripts/tkdiff-5-5-1/tkdiff  Makefile  ../../../tutorial_1p0/sim/behav/Makefile```
    * A window will pop up, highlighting differences, omissions, and additions of one file relative to another. 
    * This window will provide you with better contrast on differences between files. 

4. Next, go to the design file (_fsm.sv_) and do a **detailed** reading of the file. Feel free to use _tkdiff_ to help accelerate your reading if you prefer.
5. Next, repeat the detailed reading process for the testbench file (_tb_fsm.sv_). 
    * Notice that the testbench makes an "_`include_" call to a file called "_tasks.sv_". Explore that file.
    *  Notice that the tasks.sv file was not included in the .include file like other _.sv_ files but rather included within the testbench module. This is what allows the task to reference variables that belong to the testbench without having to declare ports for the task, much like you would have to do for a module.
    * Next, see how tasks defined in that file are used by the _tb_fsm.v_ file.
    * Also notice use of a _case_ statement that is looking for a parameter called _TESTNAME_ which you pass to vcs as part of your Makefile.
    * This framework allows you to specify a particular test for a design, control the name (and location) of the vpd file that is created, and have the testbench run the task corresponding to the test that you want to run.

# Tutorial_1p2 - Enhancing the Testbench & Verification Concepts
With the understanding of the best practices to design FSM with Verilog and tasks, we will move on to introduce the verification framework. This directory targets the basic setup of verification environment. There are two different testbenches provided in this section which we will refer to as traditional and extended.

## tb_fsm_traditional.sv
Uses the same structure as the testbench defined in part 1. Test patterns are generated manually (a.k.a. directed tests) and are grouped under Tasks under tasks.sv. The name "traditional" is just to represent an older style of verification, which can still be very effective.

To ensure the design is working properly, we need to verify the design with test cases. The same test pattern is input to the design under test(DUT) and a golden reference, which is usually written at a more abstract level (in this case golden_logs are already provided and are based on a fully verified version of the design). The operation of DUT is compared against the golden reference. 

As the design becomes more complex, the test cases increases, and a framework improves the verification efficiency. This testbench introduces a simple framework:
```
   Generate Input Stimuli -> Drive DUT -> Get Golden Reference -> Compare DUT & Golden
```

The objectives of the traditional testbench tutorial are:
1. Learn about the typical components in a verification framework.
2. Think of more test cases and scale the test plan with task within task.
3. Learn about the $monitor system task to observe signals of interest
4. Understand how DUT is verified by comparing the DUT's output and goldenlog file.
5. Use a shell script to automate the verification flow.

### Procedure
0. We begin by stepping into the _tutorial_1p2_ directory.
1. Let's once again start at the end - go to the _sim/behav_ subdirectory of **tutorial_1p2**. Then type ```make link_src```, then ```make vcs TESTNAME=toggle_go_i``` at the command prompt. This way, we are able to override the default TESTNAME variable in the makefile and use a different testcase, without having to edit and save.
2. Look at the log file that was created in ./dut_log/ - we have added a monitor in tb_fsm.sv to log events when there are changes in the signals of interest in design.
3. Now, we compare the dut log file with the golden log file to verify the behavior of the design is correct. Type ```python3.8 verify_result.py -t toggle_go_i```
4. We can see that the test passed since two logs in dut_log and golden_log are identical.
5. With the verification flow for one test pattern setup, we can focus on developing more test cases. View the additional tests added to task.sv.
6. As test cases increase, it is time comsuming to repeat the procedure of "make" and "verify result" every time we want to run a test. Additionally, when there is slight modification in design, we have to rerun all the tests again. We can write a shell script _run.sh_ to do this for use, and simply do ```./run.sh``` to run all the tests and check the results.
7. The results printed in the terminal are save in ./run_log/run.log, and if there is any error message, another file ./run_log/error.log will be generated to save the errors.

## tb_fsm_extended.sv
Next, the extended testbench introduces a more comprehensize and modern setup by leveraging Assertions, Coverage, Classes, and Randomization. It might be extremely helpful to look at the following resources before proceeding:
1. [Introduction to Verification](https://www.chipverify.com/tutorials/verification)
2. [System Verilog Classes](https://www.chipverify.com/systemverilog/systemverilog-class)
3. [System Verilog Assertions](https://www.chipverify.com/systemverilog/systemverilog-assertions)
4. [Functional Coverage in SV](https://www.chipverify.com/systemverilog/systemverilog-functional-coverage)

The objectives of the extended testbench tutorial are:
1. Understand class-based verification structures (Driver & Monitor)
2. Analyze an example of Assertion Based Verification and Randomized Verification
3. Generating random inputs and driving them to the DUT using an Interface
4. Learn about functional coverage in System Verilog

### Procedure
0. We begin by stepping into the _tutorial_1p2_ directory.
1. Let's once again start at the end - go to the _sim/behav_ subdirectory of **tutorial_1p2** and open the fsm.include file. Comment out (using #) tb_fsm_traditional.sv and uncomment tb_fsm_extended.sv. Then type ```make vcs``` (no need to link_src as it was already done for the previous simulation).
2. Look at the log file that was created in ./dut_log/ - you might have already noticed the difference with the previous log file. As opposed to using a \$monitor task, we created our own monitor class under fsm_monitor.sv whose purpose is to capture the signals of interest and write them to the log file. Sounds very similar to $monitor so why even have a monitor class? For this example, there's no practical reason. However, take this as a chance to ponder on the applications of a monitor class. 
3. Let's open fsm_driver.sv. You might have noticed that the tasks under "Directed Tasks" are virtually the same as the ones defined on tasks.sv. Take your time to read through the comments. You might have noticed that there's an additional task named random_test. Think about what it is doing.
4. For this testbench, we will not rely the golden logs to verify the design. Instead, take a look at fsm.sv, in particular, under the Assertion Based Verification comment block. Take some time to read through it and use the resources above to try to understand what each property is doing. Change some of the properties to make them intentionally wrong and see what happens when you run vcs. Can you think of more properties to verify the design?
5. Now, let's look at the next comment block: "Functional Coverage". Coverage deserves a whole tutorial for itself, however, we will attempt to simplify as much as possible. It's easiest to explain under the context of random inputs. So, assuming your test consists of random inputs, how do you guarantee that your entire design was exercised/covered by your test? You look at the Coverage! If your design was 100% covered, then you can rest assured that you tested every possible corner. However, this is only true if you targetted every possible corner when writing your coverage. The validity of the coverage results heavily depend on the quality of how they were written.
6. Let's visualize Coverage. Open verdi by following the same steps as Part 0. Once in the verdi window select Tools -> Coverage
   <img src="img/1p2/verdi_coverage.png" width=500>
7. Load the coverage database File -> Open/Add Database and select ```simv.vdb```.
8. Explore the Coverage window that has been opened. Take a look at fsm coverage, are there states not covered? If so, why?
9. Run the random test case multiple times and see if you get different coverage values.
10. Further explore by running other directed test cases and comparing the coverage values. Do they match the test cases?

# Tutorial_1p3 - Built-In Self-Test (BiST) Wrapper
This directory introduces and describes the purpose of a BiST Wrapper using a CORDIC wrapper file. Do not be concerned if you are not familiar with CORDIC, you do not need to know how it works to understand the purpose of BiST. BiST Wrapper files are commonly used to self-test the functionality of designs. 

The objective of this tutorial are:
1. Introduce BiST wrapper files.
2. Walk through the CORDIC wrapper file.
3. Understand the various components inside of the CORDIC wrapper file used to self-test the CORDIC.

## Procedure

0. We begin by stepping in the _tutorial_1p3_ directory.
1. Open up _cordic_wrapper.sv_ and read through the file.
2. For the CORDIC module to test itself without outside input, it must be capable on creating its own inputs and checking its own outputs. 
3. Psuedo-random input generation is done through the use of a linear feedback shift register (LFSR) contained within the driver module. The driver has two modes that enable either the passing of clocked inputs or LFSR outputs to the CORDIC modules. Notice that the driver is also capable of being bypassed in the event that it fails.
4. Output monitoring is done through the monitor, which uses a signature analyzer (SA) to monitor the CORDIC modules outputs. The SA compresses multiple outputs and checks the correctness of the last output after the LFSR reaches the set stopcode.
5. While testing, the LFSR and SA will be looking for a stop code, which is set based on the input seed to the LFSR. Once this stop code is detected, the LFSR and SA will stop.
6. Feel free to explore the Pseudo-Random Number Generator, LFSR, and SA files to get a closer look of their RTL implementation.
  
# Parting Thoughts
This tutorial will hopefully get you up, running and productive to be able to describe and simulate digital designs of significant complexity. However, this is only the beginning. The worst thing you can do is stick to the narrow constructs of this tutorial for the rest of the project. We strongly encourage you to master the framework presented in the tutorial so that you are confidently able to adapt it to your needs, make upgrades, and share them with the rest of the class.

# Miscellaneous comments, tidbits and questions.
Please report any and all bugs (even the most trivial) to the TA. The best way to do this is to use the **Issues** button listed along the top of this repository page. File a "grievance", or a suggestion for improvement of the document (e.g. "It would have really helped me if you had ...."). If you have thoughts on what would have been nice to include in this tutorial to help you be more productive, we're all ears - let us know. We'll include it in our upgrade list for next year.
