Programmable Pulse Generator Using Verilog HDL

1. Problem Statement

Design a parameterized Pulse Generator that produces a periodic digital output with configurable HIGH and LOW durations.

The design uses two parameters:

- "PULSE_DURATION": Number of clock cycles for which the output remains HIGH.
- "PULSE_PERIOD": Total number of clock cycles in one complete pulse (HIGH + LOW).

The output must repeat after every "PULSE_PERIOD" clock cycles. The first pulse must start synchronously on the first rising clock edge after reset is deasserted.

2. Design Approach

The pulse generator is implemented using a simple counter-based approach. No finite state machine (FSM) is required.

The design consists of:

- A clock input.
- An active-low synchronous reset ("rst_n").
- A counter to track the current clock cycle within a period.
- A registered output signal ("pulse").

Working Principle

1. When reset is active, the counter is initialized to zero and the output is set LOW.
2. After reset is deasserted, the counter starts incrementing on every rising edge of the clock.
3. The output is HIGH whenever the counter value is less than "PULSE_DURATION".
4. Once the counter reaches "PULSE_DURATION", the output becomes LOW.
5. When the counter reaches "PULSE_PERIOD - 1", it wraps around to zero.
6. The same sequence repeats continuously.

The LOW duration is calculated as:

"LOW_DURATION = PULSE_PERIOD - PULSE_DURATION"

3. Example

Consider the following configuration:

- "PULSE_DURATION = 3"
- "PULSE_PERIOD = 8"

Therefore:

- HIGH duration = 3 clock cycles.
- LOW duration = 5 clock cycles.
- Total period = 8 clock cycles.

Expected output sequence:

Clock Cycle| Counter Value| Pulse Output
1| 0| HIGH
2| 1| HIGH
3| 2| HIGH
4| 3| LOW
5| 4| LOW
6| 5| LOW
7| 6| LOW
8| 7| LOW
9| 0| HIGH

The sequence repeats every eight clock cycles.

4. Files Included

"pulse_generator.v"

Contains the synthesizable Verilog RTL implementation.

The module is parameterized, allowing the HIGH duration and total pulse period to be configured during elaboration.

"tb_pulse_generator.v"

Contains the Verilog testbench used to verify the design.

The testbench generates a clock, applies reset, instantiates three pulse generators with different parameter combinations, and monitors their outputs.

It also generates a VCD waveform file for simulation analysis.

5. Verification

The design is verified using three different parameter combinations.

Test Case| PULSE_DURATION| PULSE_PERIOD| HIGH Cycles| LOW Cycles
1| 3| 8| 3| 5
2| 2| 5| 2| 3
3| 5| 7| 5| 2

All three instances share the same clock and reset signals but operate independently using their own counters.

Verification Objectives

- Verify the exact HIGH duration for each configuration.
- Verify the exact LOW duration for each configuration.
- Verify that the output repeats after the configured period.
- Verify synchronous initialization and the first pulse after reset deassertion.

6. Simulation Instructions

The design can be simulated using Icarus Verilog and GTKWave.

Compile the RTL and testbench:

iverilog -o pulse_sim pulse_generator.v tb_pulse_generator.v

Run the simulation:

vvp pulse_sim

Open the generated waveform:

gtkwave pulse_generator.vcd

Observe the following signals in GTKWave:

- "clk"
- "rst_n"
- "pulse1"
- "pulse2"
- "pulse3"

The waveforms should demonstrate the expected HIGH and LOW durations for all three configurations.

7. Design Assumptions

- The reset is active-low and synchronous.
- "PULSE_DURATION" must be greater than or equal to 1.
- "PULSE_PERIOD" must be greater than or equal to "PULSE_DURATION".
- Both parameters are compile-time parameters.
- The clock period determines the real-time duration of the generated pulse.

8. Conclusion

A simple counter-based programmable pulse generator was designed using Verilog HDL.

The implementation supports configurable HIGH and LOW durations through parameters and generates a continuously repeating pulse waveform.

The design was verified using three different parameter configurations to check the correctness of the output timing and periodic operation.
