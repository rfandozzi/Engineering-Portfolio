# Fast React: FPGA-Based Two-Player Reaction Game

## Project Overview

Designed and implemented a two-player reaction-time game in SystemVerilog using an UPduino FPGA and a TM1638 LED and button interface. The game challenges players to react to moving LED patterns, with the first player to win five rounds declared the winner.

## Design Methodology

1. **Finite-State Machine (FSM):** Implemented game states to control round announcements, countdowns, moving LED sequences, scoring, and game completion.
2. **Timing and control:** Used the FPGA's 6 MHz clock and counters to control LED movement, countdown timing, and increasing difficulty between rounds.
3. **Player input and scoring:** Implemented button-press detection, reaction timing, score tracking, and simultaneous-input handling.
4. **Hardware integration:** Connected the game logic to the TM1638 display and button driver through a top-level SystemVerilog module.
5. **Verification:** Developed a SystemVerilog testbench to simulate game behavior and tested the design on the physical FPGA.

## Project Files

1. **fastReact.sv:** Main FSM implementing game logic, timing, player inputs, and scoring.
2. **top.sv:** Top-level module integrating the game logic with the TM1638 hardware interface.
3. **ledandkey.sv:** Driver for communicating with the TM1638 LED and button board.
4. **fastReact_tb.sv:** SystemVerilog testbench for verifying game behavior.
5. **fastReact_tb_in.txt:** Supporting testbench input file.
6. **pins.pcf:** FPGA pin assignments for hardware connections.
7. **dependencies.mk:** Build dependencies for the FPGA project.

## Results and Interpretation

Successfully implemented the reaction game on the UPduino FPGA, integrating sequential logic, input handling, and real-time LED control.

Testing revealed challenges with simultaneous button presses and scoring behavior, motivating additional tie-handling logic in the FSM.

The project demonstrates the implementation and verification of a digital system, from behavioral SystemVerilog design to physical FPGA operation.
