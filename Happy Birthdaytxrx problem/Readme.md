# Happy Birthday Design – Verilog Implementation

## 1. Problem statement

The objective is to design a small digital system containing a transmitter and a receiver.

The transmitter generates a sequence of 10-bit words using a 10-bit counter. It sends each word serially, one bit per clock, with the least significant bit (LSB) sent first.

The receiver observes the serial stream and searches continuously for a 9-bit birthday pattern. The pattern is made by joining:

- Month: 4 bits (valid values 1–12)
- Date: 5 bits (valid values 1–31)

For example, July 10 is:

```text
Month = 7  = 0111
Date  = 10 = 01010

Birthday pattern = 011101010
```

Every time the receiver finds the pattern, it increments a hit counter. Once every second, the current hit count is captured and presented on a five-digit seven-segment output.

This implementation follows the assignment's detailed transmitter requirement: a 10-bit counter from 0 to 1023. It does not use a random-number generator.

## 2. Files included

There are three Verilog source files:

| File | Module(s) | Purpose |
|---|---|---|
| `transmitter.v` | `serial_transmitter` | Generates 10-bit words and transmits them LSB first |
| `birthday_receiver.v` | `birthday_receiver` | Stores the latest nine received bits, detects the birthday, and counts hits |
| `happy_birthday_top.v` | `happy_birthday_top` | Connects transmitter and receiver and converts the count to seven-segment outputs |

All files use **Verilog-2001** syntax. They do not require SystemVerilog features.

## 3. Overall architecture

```text
                  10 kHz clock
                       |
                       v
             +-------------------+
             | 10-bit data       |
             | counter           |
             +-------------------+
                       |
                       v
             +-------------------+
             | Transmitter       |
             | shift register    |
             | LSB first         |
             +-------------------+
                       |
                 tx_serial
                       |
                       v
             +-------------------+
             | Receiver shift    |
             | register (9 bits) |
             +-------------------+
                       |
                       v
             +-------------------+
             | Birthday pattern  |
             | comparator        |
             +-------------------+
                       |
                       v
             +-------------------+
             | Hit counter       |
             | + 1-second timer  |
             +-------------------+
                       |
                       v
             +-------------------+
             | Decimal digit     |
             | extraction        |
             +-------------------+
                       |
                       v
             +-------------------+
             | Seven-segment     |
             | decoder           |
             +-------------------+
```

The transmitter and receiver are connected internally in the top-level module. The transmitter's serial output (`tx_serial`) is connected directly to the receiver's serial input.

## 4. How each module works

### A. `serial_transmitter` – transmitter.v

The transmitter contains four main registers:

- `data_counter[9:0]`: generates values from 0 to 1023.
- `shift_reg[9:0]`: holds the word currently being transmitted.
- `bit_count[3:0]`: tracks the bit position from 0 to 9.
- `busy`: indicates that a frame is being transmitted.

When `i_tx_ena_n` is LOW and the transmitter is idle, the current counter value is copied into the shift register. The serial output is connected to `shift_reg[0]`, so the LSB is sent first.

After each bit, the shift register shifts right. When bit 9 has been transmitted, `o_tx_done` pulses for one clock and the data counter increments. If transmission is still enabled, the next counter value is loaded immediately.

The transmitter uses a synchronous, active-high reset.

### B. `birthday_receiver` – birthday_receiver.v

The receiver has a 9-bit shift register called `rx_shift`. Every clock, the incoming serial bit is shifted into this register. It therefore keeps a sliding window of the latest nine received bits.

The birthday pattern is formed as:

```verilog
{MONTH, DATE}
```

Since the transmitter sends LSB first, the receiver compares against the reversed bit order of this pattern.

The comparison uses:

```verilog
{rx_shift[7:0], i_rx_serial}
```

This expression includes the bit arriving on the current clock. It avoids waiting an extra clock for the shift-register update.

When the nine-bit window matches the reversed birthday pattern, `hit_now` becomes HIGH. The hit counter increments by one at the clock edge.

The shift register is **not cleared after a match**. This is intentional: checking every new nine-bit window allows overlapping occurrences to be detected.

The receiver also contains a one-second timer. At a 10 kHz clock, 10,000 cycles equal one second. At the end of the interval, the hit count is copied to `o_display_count`, the hit counter is cleared for the next interval, and `o_hit_count_valid` pulses HIGH for one clock.

### C. `happy_birthday_top` – happy_birthday_top.v

The top-level module connects the transmitter and receiver. It also converts the captured binary hit count into decimal digits and then into seven-segment patterns.

For simplicity, decimal digits are extracted using division and modulo by constants:

```verilog
units     = count % 10;
tens      = (count / 10) % 10;
hundreds  = (count / 100) % 10;
thousands = (count / 1000) % 10;
ten_thousands = (count / 10000) % 10;
```

Each digit is passed to the `seven_segment` function.

This is a straightforward synthesizable description, although constant division/modulo can use more combinational resources than a dedicated BCD conversion circuit.

The segment output order is `abcdefg`, and the encodings are active-HIGH. A board with active-LOW segments will need inverted outputs.

## 5. Timing calculations

The assignment specifies a 10 kHz system clock.

```text
Clock frequency = 10,000 Hz
Clock period     = 1 / 10,000 = 100 microseconds
Bits per frame   = 10
Frame time       = 10 x 100 microseconds = 1 millisecond
Frame rate       = 1,000 frames/second
```

The transmitter counter has 1024 possible values:

```text
0 to 1023
```

At 1000 frames per second, a complete counter cycle takes:

```text
1024 / 1000 = 1.024 seconds
```

The display timer is separate from the transmitter counter. It counts 10,000 system-clock cycles to create a one-second update interval.

## 6. Top-level ports

| Port | Direction | Width | Description |
|---|---|---:|---|
| `i_clk` | Input | 1 | 10 kHz clock |
| `i_rst` | Input | 1 | Active-high synchronous reset |
| `i_tx_ena_n` | Input | 1 | Active-low transmitter enable |
| `o_hit_count` | Output | 35 | Five seven-segment digits, 7 bits each |
| `o_hit_count_valid` | Output | 1 | One-clock pulse when a new count is captured |

`o_hit_count[6:0]` represents the units digit, `[13:7]` the tens digit, `[20:14]` the hundreds digit, `[27:21]` the thousands digit, and `[34:28]` the ten-thousands digit.

The display output holds the most recently captured one-second count between updates.

## 7. Changing the birthday

The default example is July 10:

```verilog
parameter [3:0] MONTH = 4'd7;
parameter [4:0] DATE  = 5'd10;
```

Change the parameters when instantiating the top module.

For example, for December 24:

```verilog
happy_birthday_top #(
    .MONTH(4'd12),
    .DATE (5'd24)
) dut (
    // Connect the ports here
);
```

The month and date must be valid: month 1–12 and date 1–31.

## 8. Simulation and compilation

Add all three `.v` files to the same Vivado or ModelSim project.

Select `happy_birthday_top` as the top module.

For a basic simulation:

1. Generate a 10 kHz clock (100 microsecond period).
2. Assert `i_rst` HIGH for a few clock cycles.
3. Deassert reset.
4. Drive `i_tx_ena_n` LOW to enable transmission.
5. Observe `tx_serial`, `rx_shift`, `hit_now`, `o_hit_count`, `second_counter`, `o_display_count`, and `o_hit_count_valid`.

For easier debugging, first simulate the transmitter and receiver separately. A receiver-only testbench can drive the expected birthday serial bits directly. For July 10, the serial bit order is:

```text
Original pattern:  011101010
LSB-first stream:  010101110
```

The receiver should detect the pattern when the ninth bit has arrived.

## 9. Design assumptions and hardware notes

1. The top-level design internally connects the transmitter to the receiver. There is no external serial input port in this version.
2. The transmitter and receiver use the same clock, as specified in the assignment.
3. The receiver checks every nine-bit sliding window and does not reset its window at ten-bit frame boundaries.
4. The hit counter and captured display count are 14 bits wide.
5. The display uses five parallel, active-HIGH seven-segment digit patterns in `abcdefg` order.
6. Actual FPGA boards may use active-LOW segments and multiplexed digit enables. Those board-specific signals are not included because the assignment does not specify a particular display board.
7. The simple `/` and `%` decimal digit extraction is chosen for readability. Synthesis results should be checked if area or timing is important.

## 10. Summary

The transmitter generates a continuously changing sequence of 10-bit words and sends them LSB first. The receiver collects the serial bits in a nine-bit sliding register and compares every new window against the configured birthday pattern. Each match increments the hit counter. A separate timer captures the number of matches once per second, and the top-level module converts that value into five seven-segment digits.

The design is divided into three Verilog files so that the transmitter, receiver, and top-level/display logic are easy to understand, simulate, and maintain.

