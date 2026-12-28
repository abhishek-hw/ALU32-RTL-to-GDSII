# 32-Bit ALU Design and ASIC Implementation

## 1. Project Overview

This project focuses on the design and implementation of a **32-bit Arithmetic Logic Unit (ALU)** using Verilog HDL. The RTL design is synthesized using **Cadence Genus** and taken through a physical-design flow using **Cadence Innovus** with a **GPDK45** standard-cell technology setup.

An ALU is a combinational digital circuit that performs arithmetic, logical, comparison and shift operations on binary operands. It is a fundamental building block of processors and digital systems.

The objective of this project is to understand the complete digital implementation process, starting from RTL design and synthesis and progressing through floorplanning, I/O pin placement, power planning, placement, clock-tree synthesis, routing and physical verification.

> **Project status:** The repository documents the RTL, synthesis and physical-design flow. Only stages supported by the files, logs and reports included in the repository should be described as completed. Missing reports or sign-off evidence are not assumed.

## 2. Design Architecture

The design is organized into functional Verilog modules and integrated through the top-level module, `alu32`.

The RTL source files used in this project are:

| Module / File | Responsibility |
|---|---|
| `alu32.v` | Top-level ALU module; integrates the functional blocks |
| `add_sub32.v` | 32-bit arithmetic operations, including addition and subtraction |
| `logic32.v` | Bitwise logic operations |
| `comparator32.v` | Comparison operations |
| `shifter32.v` | Shift operations |

The exact operation encoding, input/output port names, signedness rules and flag behavior are defined by the RTL source code. Refer to the Verilog files for the authoritative interface and implementation details.

### Main design inputs and outputs

The ALU operates on 32-bit data operands. Its control input selects the required operation, and its result is provided through the top-level output interface.

For exact signal names and widths, see the module declaration in `alu32.v`.

## 3. Tools and Technology

| Component | Tool / Technology |
|---|---|
| RTL design | Verilog HDL |
| Logic synthesis | Cadence Genus 21.14 |
| Physical design | Cadence Innovus 21.15 |
| Standard-cell technology | GPDK45 |
| Timing constraints | Synopsys Design Constraints (SDC) |
| Physical-design inputs | Technology LEF, standard-cell LEF and MMMC setup |

The Cadence tools and GPDK45 technology files are expected to be available through an authorized local installation. Proprietary PDK files and licensed standard-cell libraries are not included in this repository.

## 4. Timing Constraints

The SDC configuration used for the design includes the following constraints:

```tcl
create_clock -name clk -period 10 [get_ports clk]

set_clock_uncertainty 0.10 [get_clocks clk]
set_clock_transition 0.10 [get_clocks clk]

set_input_delay 1.0 \
    -clock clk \
    [remove_from_collection [all_inputs] [get_ports clk]]

set_output_delay 1.0 -clock clk [all_outputs]

set_load 0.05 [all_outputs]
```

These constraints describe a 10 ns clock period, clock uncertainty and transition, input and output delays, and an output load. The units of time and load must be interpreted using the units configured in the timing library and design environment.

The SDC file should be treated as the source of truth if its contents differ from this summary.

## 5. RTL-to-Physical-Design Flow

The intended implementation flow is:

```text
Verilog RTL
    |
    v
Functional Simulation
    |
    v
Cadence Genus Synthesis
    |
    v
Synthesized Gate-Level Netlist
    |
    v
Cadence Innovus Initialization
    |
    v
Floorplanning
    |
    v
I/O Pin Placement
    |
    v
Power Planning
    |
    v
Standard-Cell Placement
    |
    v
Pre-CTS Optimization
    |
    v
Clock Tree Synthesis (CTS)
    |
    v
Post-CTS Optimization
    |
    v
Signal Routing
    |
    v
Post-Route Optimization
    |
    v
Timing and Physical Verification
    |
    v
GDSII Stream-Out
```

### 5.1 RTL Design and Functional Verification

The ALU is described in Verilog using separate modules for arithmetic, logic, comparison and shifting functions. The top-level module connects these blocks.

Functional simulation is used to check that the RTL produces the expected outputs for the applied input operands and operation-select signals. Testbench files and simulation evidence should be included where available.

### 5.2 Logic Synthesis — Cadence Genus

Cadence Genus is used to elaborate and synthesize the RTL into a standard-cell gate-level netlist.

The synthesis stage uses:
- Verilog RTL source files
- Timing constraints (`constraints.sdc`)
- The appropriate standard-cell timing library
- Synthesis configuration and Tcl scripts

The synthesized netlist is used as an input to the Innovus physical-design flow.

### 5.3 Physical Design — Cadence Innovus

Cadence Innovus is used to implement the synthesized netlist physically.

The Innovus Tcl flow is organized around these stages:

1. **Design initialization:** Load the synthesized netlist, technology LEF, standard-cell LEF and MMMC configuration.
2. **Design checks:** Check the initialized design and timing constraints.
3. **Floorplanning:** Define the core and floorplan geometry.
4. **I/O pin placement:** Place the top-level input and output pins around the floorplan boundary.
5. **Power planning:** Connect power and ground nets, create power rings and stripes, and perform special routing.
6. **Standard-cell placement:** Place the standard cells inside the core.
7. **Pre-CTS optimization:** Optimize the design before clock-tree synthesis.
8. **Clock-tree synthesis:** Build the clock distribution network.
9. **Post-CTS optimization:** Optimize the design after clock-tree synthesis.
10. **Signal routing:** Route the signal nets.
11. **Post-route optimization:** Optimize the routed design where required.
12. **Physical checks:** Run timing, design-rule and connectivity checks.
13. **Database and output export:** Save the implementation database and export supported output formats.

The exact completion status of each stage must be confirmed from the Innovus log, saved database and generated reports.

## 6. Results and Evidence

Use actual tool-generated reports to document implementation results. Useful metrics include:

- Synthesized standard-cell count
- Synthesis cell area
- Placed or final cell area
- Worst setup slack and worst hold slack
- Signal-metal area, if reported
- Estimated or calculated power, if available
- DRC and connectivity violation counts
- GDSII stream-out status

No numerical PPA or sign-off result should be claimed unless the corresponding report is available and its stage and units are identified.

Screenshots can be included to illustrate the Innovus layout, floorplan, placement or routing view. A layout screenshot alone does not prove that DRC, LVS or other sign-off checks passed.

## 7. Reproducing the Flow

To reproduce the implementation:

1. Install and configure the required Cadence tools and obtain authorized access to the GPDK45 technology files.
2. Check the RTL file names and top-level module name.
3. Update all machine-specific paths in the Genus and Innovus Tcl scripts.
4. Confirm the timing libraries, LEF files, MMMC setup, power/ground net names and routing-layer availability.
5. Run RTL simulation and inspect the results.
6. Run Genus synthesis and verify the generated netlist and reports.
7. Run Innovus using the synthesized netlist and the required physical-design inputs.
8. Inspect the logs and reports after each implementation stage.

The supplied scripts may require changes for a different Cadence installation or technology configuration. Do not assume that a script is portable without checking its paths and library setup.

## 8. Limitations and Notes

- Cadence tools and the GPDK45 library are external dependencies.
- Technology files, licensed libraries and foundry data are not redistributed with this project.
- Some physical-design reports or stage-by-stage screenshots may not be available.
- GDSII generation, DRC cleanliness, LVS cleanliness and tape-out readiness must not be claimed unless independently verified.
- Report values should always include their units and the implementation stage at which they were measured.

## 9. Conclusion

This project demonstrates the design of a modular 32-bit ALU in Verilog HDL and the use of an industry-style ASIC implementation flow with Cadence Genus and Cadence Innovus. It provides practical exposure to the transition from RTL to a standard-cell implementation and to important physical-design stages such as floorplanning, I/O placement, power planning, placement, CTS and routing.

The project can be extended by adding more comprehensive functional tests, collecting complete synthesis and physical-design reports, and validating the final layout with the appropriate physical-verification tools.
