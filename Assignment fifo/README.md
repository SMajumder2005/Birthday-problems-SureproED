# Asynchronous FIFO with FSM-Based Read/Write Controllers

A 64 x 8-bit asynchronous FIFO (Gray-code pointers, two-flop synchronizers) driven by two independent FSM controllers, one per clock domain. The design is verified in three clock-ratio scenarios.

## Specification

| Item | Value |
|---|---|
| FIFO depth | 64 |
| Data width | 8 bits |
| Write clock | `clkA` |
| Read clock | `clkB` |
| Reset | Active-high, asynchronous assert, synchronous release (per domain) |
| Data pattern | `0x00 -> 0x01 -> 0x02 -> 0x03 -> 0x00 -> ...` |

## Repository layout

```
rtl/
  reset_sync.v          2-flop reset synchronizer (one per clock domain)
  write_controller.v    Write FSM (clkA)
  read_controller.v     Read FSM + checker (clkB)
  async_fifo.v          Dual-clock FIFO core
  fifo_system.v         Top level
tb/
  tb_async_fifo.v       Self-checking testbench, all 3 clock cases
scripts/
  plot_waves.py         Plots waveforms from the VCD (needs matplotlib)
docs/
  case1_waveform.png  case2_waveform.png  case3_waveform.png
  occupancy_overview.png
```

## Architecture

```
          clkA domain                                   clkB domain
   +------------------+      +------------------------------+      +------------------+
   | write_controller |      |          async_fifo          |      | read_controller  |
   |  FSM + counter   |wr_en |  memory[64]                  |rd_en |  FSM + checker   |
   |                  |----->|  wr_ptr (bin/gray) --sync--> |<-----|                  |
   |                  |wr_dat|  <--sync-- rd_ptr (bin/gray) |rd_dat|                  |
   |                  |<-----|  full                  empty |----->|                  |
   +------------------+ full +------------------------------+ empty+------------------+
```

* Pointers are 7 bits: 6 address bits plus 1 wrap bit.
* Only Gray-coded pointers cross clock domains, each through a 2-flop synchronizer.
* `full` is generated in the write domain: the next write Gray pointer equals the synchronized read Gray pointer with its top two bits inverted.
* `empty` is generated in the read domain: the next read Gray pointer equals the synchronized write Gray pointer.
* Both flags are registered, so each controller sees a glitch-free signal.
* `rd_data` is first-word-fall-through: it always shows the oldest word, and `rd_en` pops it.

## FSM state diagrams

### Write controller (`clkA`)

```mermaid
stateDiagram-v2
    [*] --> IDLE : reset
    IDLE --> WRITE : always
    WRITE --> WRITE : full = 0 / wr_en = 1, count = count + 1
    WRITE --> HOLD  : full = 1 / wr_en = 0
    HOLD  --> HOLD  : full = 1
    HOLD  --> WRITE : full = 0
```

* `wr_en = (state == WRITE) && !full`
* `wr_data = {6'b0, count}`; `count` is 2 bits wide, so it wraps 0,1,2,3,0,... automatically and only increments on an accepted write.

### Read controller (`clkB`)

```mermaid
stateDiagram-v2
    [*] --> IDLE : reset
    IDLE --> READ : always
    READ --> READ : empty = 0 / rd_en = 1, capture, compare, expected++
    READ --> WAIT : empty = 1 / rd_en = 0
    WAIT --> WAIT : empty = 1
    WAIT --> READ : empty = 0
```

* `rd_en = (state == READ) && !empty`
* On each accepted read: `received_data <= rd_data`, compare with `expected_data`, bump `error_count` on mismatch, `read_count++`, and `expected_data` wraps 0,1,2,3,0,...

## Clock-domain-crossing notes

* `clkA` and `clkB` are treated as fully asynchronous. No logic assumes any phase or ratio relationship.
* The external `reset` is asynchronous to both clocks, so it is passed through one `reset_sync` per domain. It asserts immediately and releases synchronously on each clock.
* The two controllers share only `full`, `empty`, and the FIFO data path. They never see each other's state.

## Running the simulation

Icarus Verilog:

```
mkdir -p sim && cd sim
iverilog -g2005 -Wall -o fifo_sim ../rtl/*.v ../tb/tb_async_fifo.v
vvp fifo_sim
cd ..
python3 scripts/plot_waves.py sim/fifo_waveform.vcd docs
```

The VCD (`fifo_waveform.vcd`) can also be opened in GTKWave. Each case lives under `tb_async_fifo.case1`, `case2`, `case3`.

## Verification

Each case runs for 20 us after reset release. The testbench checks:

1. Write sequence on the FIFO input is `0,1,2,3,0,...`.
2. Read sequence at the output matches the expected pattern (`error_count == 0`).
3. No accepted write while `full` is high.
4. No accepted read while `empty` is high.
5. Occupancy never leaves 0..64.
6. No loss or duplication: `writes accepted == reads completed + words left in FIFO`.
7. `full` and `empty` activity is recorded for each clock ratio.

### Results

| | Case 1 (100 / 100 MHz) | Case 2 (100 / 75 MHz) | Case 3 (75 / 100 MHz) |
|---|---|---|---|
| Writes accepted | 1997 | 1555 | 1497 |
| Reads completed | 1992 | 1494 | 1493 |
| Words left in FIFO | 5 | 61 | 4 |
| Max occupancy | 5 / 64 | 61 / 64 | 3 / 64 |
| FULL observed | No | Yes (221 of 2000 clkA cycles) | No |
| EMPTY observed | Yes (7 of 2000 clkB cycles, start-up only) | Yes (5 of 1500 clkB cycles, start-up only) | Yes (257 of 2000 clkB cycles) |
| Write while FULL | 0 | 0 | 0 |
| Read while EMPTY | 0 | 0 | 0 |
| Sequence errors | 0 | 0 | 0 |
| Result | PASS | PASS | PASS |

### Waveforms

Each figure shows `clkA`, `clkB`, `wr_en`, `wr_data`, `full`, `rd_en`, `rd_data`, `empty` and the FIFO occupancy, at start-up and in steady state.

![Case 1](docs/case1_waveform.png)
![Case 2](docs/case2_waveform.png)
![Case 3](docs/case3_waveform.png)
![Occupancy](docs/occupancy_overview.png)

## Observations

**Case 1, equal clocks.** Writer and reader move one word per cycle, so the FIFO stays almost empty. Occupancy hovers at a few words, set by the pointer-synchronizer latency. `empty` is high only for the first few cycles after reset, and `full` never occurs.

**Case 2, fast writer, slow reader.** The writer produces 100 M words/s while the reader consumes 75 M words/s, so the FIFO fills at about 25 M words/s and reaches the full region after roughly 2.5 us. From then on `full` pulses repeatedly and the write controller drops into `HOLD`. This throttles the writer to the reader's average rate (`wr_en` shows periodic gaps). `empty` is seen only at start-up.

**Case 3, slow writer, fast reader.** The reader is faster than the writer can supply, so the FIFO drains constantly. The reader spends most of its time in `WAIT`, and `empty` is high in about 13% of read cycles. `full` never occurs and occupancy stays at a few words.

**Conservative flags.** Each flag is computed from a pointer that has passed through two synchronizer flops, so it lags reality. `full` can assert slightly before the FIFO is physically full (Case 2 peaks at 61 of 64 measured at the write edge) and `empty` can stay asserted slightly after data is available. This costs a little throughput but never causes overflow, underflow, or data corruption.

In all three cases the data order, the 4-value repeating pattern, and data integrity are preserved.
