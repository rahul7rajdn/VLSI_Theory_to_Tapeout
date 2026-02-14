# Introduction to Post-Silicon Testing (Validation and Characterization)

**Instructor: Visvesh Sathe**

**Teaching Assistant: Kelvin Hau**

**Term: Spring 2026**

## Introduction

**Welcome to ECE4834/8834 - VLSI-II: Validation and Characterization!**

Following the design, simulation, and tape-out of your Matrix Multiplication module last semester, you will now transition to post-silicon validation and characterization.

While we await the return of this year’s fabrication, you will begin by familiarizing yourself with the testing infrastructure through emulation and last year's silicon. The semester's testing efforts are divided into three phases:

1. **FPGA Emulation:** You will start by emulating a version of the Hive SoC containing your module. This phase focuses on mastering the scan chain software package and executing functional tests.

2. **Validation & Characterization:** You will perform testing on the Fall '24 CORDIC chip. Treating the CORDIC as a "black box," you will use provided functional tests to focus on characterizing the Ring Oscillator and performing power measurements.

3. **Silicon Bring-up:** Once this year’s chips arrive, you will apply these same methodologies to validate your own hardware.

---

## Testing Principles and Best Practices

To ensure successful validation, adhere to the following principles throughout the semester:

1. **Simulation-First Validation:** Never attempt a test on physical hardware that has not first been fully verified in simulation. Debugging on-chip is significantly more difficult than in a simulated environment; use the simulator to establish your "golden" baseline.

2. **Rigorous Documentation:** Maintain a detailed Test Notebook. Document every test procedure, measurement, and unusual observation immediately. Anomalies that seem minor during testing often become critical bottlenecks later. Getting to the root cause of "weird" behavior is essential for credible characterization.

3. **Data Management and Traceability:** Hardware testing generates vast amounts of data that can quickly become unmanageable. Establish a strict directory structure and use automated scripts to store configuration files and results. This minimizes human error and ensures that every data point can be traced back to its specific test conditions.

4. **Integrated Regression Testing:** Adapt your verification regression flow to include post-silicon results. Your regression suite should be able to parse results from independent chip runs, providing a high-level view of functional coverage and stability across different test cycles.

5. **Hardware Asset Tracking:** Maintain a shared "Chip Tracker" (using a physical marker and a digital spreadsheet). Clearly label each individual chip and log its specific performance characteristics or known hardware defects. Never rely on memory to distinguish between multiple DUTs (Devices Under Test).

---

## Assignments

All of the assignemtns will be divided intro three major categories: **Emulation**, **Chip-I (last year's chip)**, and **Chip-II (your chip)**. In addition, there will be a final presentation on the last week of class (check Canvas for due dates).

---

### Emulation: Setup

#### MCU: Raspberry Pi

The first step is to set up the microcontroller and create a testing directory to keep all of your tests organized (follow the template). Complete all of the steps listed under the following repositories:

1. [Raspberry Pi Setup](https://github.gatech.edu/ECE-4804-F22/mcu_setup)
2. [Test Directory Setup](https://github.gatech.edu/ECE-4804-F22/test_plan_and_directory)

Note: You will be using the same Raspberry Pi (setup) for all of your future testing efforts as well as emulation.

#### FPGA: Altera DE-10

Next, follow the steps under the following repository to complete the FPGA setup.

1. [FPGA Setup](https://github.gatech.edu/ECE-4804-F22/fpga_setup)

---

### Emulation: Testing

Emulation typically serves as a pre-silicon validation step to test software before a chip is fabricated. In this course, we utilize emulation to provide early exposure to the post-silicon testing environment.

Your goal is to run functional tests on the emulated Hive SoC to gain proficiency with the scan chain interface and the overall test directory structure. Using the test plan provided in the repository below, you are expected to create comprehensive test cases that validate every specified scenario.

1. [FPGA Testing](https://github.gatech.edu/ECE-4804-F22/fpga_testing)

---

### Emulation: Demo (In Progress)

Check Canvas for details

---

### Chip-I: Setup

We are now ready to begin physical hardware testing with silicon. To bridge the gap while this semester’s chips are being fabricated, we will utilize the Fall 2024 – Spring 2025 CORDIC chip for our initial characterization.

Before proceeding, ensure your test environment is correctly configured. Success in post-silicon validation depends heavily on precise equipment setup. Please follow the instructions in the setup repository carefully:

1. [Chip-I Setup](https://github.gatech.edu/ECE-4804-F22/chip_setup)

---

### Chip-I: Testing

Now that you have familiarized yourself with functional testing through emulation testing, the next phase involves parametric characterization and power measurements.

While we provide the functional "black box" tests for the CORDIC chip, you must perform additional measurements to characterize its performance. Use the test plan in the repository below to guide your efforts. Your task is to develop the test scripts and collect data for every scenario listed. The provided functional tests include brief documentation to help you initialize the hardware before beginning your measurements.

1. [Chip-I Testing](https://github.gatech.edu/ECE-4804-F22/chip_testing_and_characterization)

---

### Chip-I: In-Person Assessment (In Progress)

Idea: during weeks 9 and 10, each student will be individually asked to exceute a set of tests. Makes sure that every student fully understands the testing procedure.

---

### Chip-II: Setup

With your fabricated chips now in hand, we must repeat the setup process once more. Remember that success in post-silicon validation depends heavily on precise equipment setup. Please follow the instructions in the setup repository carefully:

1. [Chip-II Setup](https://github.gatech.edu/ECE-4804-F22/chip_setup)

---

### Chip-II: Testing

You should be able to combine the previous emulation and chip-I testing efforts and collect all of the necessary data and measurements for your chip. Once again, the test plan can be found in the following repository:

TODO: create new test plan repo

1. [Chip-II Testing](https://github.gatech.edu/ECE-4804-F22/chip_testing_and_characterization)

---

### Final Submission and Presentation (Group)

After finishing testing and characterization of your chips, it is time to present on your findings. Download the [example presentation](https://github.gatech.edu/ECE-4804-F22/intro_to_testing/tree/main/example_presentations/ECE4804_Spring2024_Final_Presentation.pptx) to read the exact requirements. Feel free to view the example presentations under _/example_presentation/past_presentations/_ for inspiration for your own presentation.

