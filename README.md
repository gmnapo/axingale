
# AXIngale: Real-time Audio Effects Processor

*Team: [jonnysciar](https://github.com/jonnysciar), [gmnapo](https://github.com/gmnapo), [damianopasquini02](https://github.com/damianopasquini02), Rin* \
*2025–2026*

A real-time stereo audio effects processor targeted at the Digilent Basys-3 FPGA board (based on Xilinx's Artix-7), using the Digilent **Pmod I2S2** as a 24-bit / 44.1 kHz stereo audio source and sink, and the Digilent **Pmod JSTK2** as an interactive controller.

## Table of Contents

1. [Getting Started](#getting-started)
2. [System Architecture](#system-architecture)
3. [Module Reference](#module-reference)
   - [Audio Processor](#audio-processor)
   - [Interfaces](#top-level-infrastructure)
4. [Controls](#controls)
5. [Known Bugs](#known-bugs)

## Getting Started

### Prerequisites

- Vivado 2020.2
- A Basys-3 board
- Digilent Pmod JSTK2 and Pmod I2S2 connected to `JA` (top row) and `JB` ports respectively

### Steps

1. Clone the repository and open it.
2. Re-build the project:
   ```bash
   make          # create project, synthesise, implement, and generate the bitstream (default)
   
   # Other Makefile targets
   make project  # create and validate the Vivado project and block design only
   make clean    # remove all build artefacts
   ```
4. Connect the Basys-3 board to the PC via the USB cable, power it on and program the FPGA via:

   ```bash
   make program
   ```

   *(Alternatively, open Vivado HW Manager and program the FPGA manually with `<REPO_PATH>/build/prj.runs/impl_1/design_1_wrapper.bit`.)*

## System Architecture

![System Architecture](./docs/top.svg)

Incoming stereo audio from the I2S receiver streams directly through the **`audio_processor`** subsystem over AXI4-Stream (AXIS), applying real-time effects (reverb, moving-average low-pass filter, stereo channel mixing, balance, and volume) controlled by the 2-axis joystick and on-board switches. The processed stream is then broadcast back to the I2S transmitter and to an on-board 16-LED logarithmic VU-meter, while active channel-mixing modes are reflected on the joystick's RGB LED.

### Audio Processor

The `audio_processor` subsystem includes both the Pmod JSTK2 SPI control path and the five-stage 24-bit stereo DSP pipeline:

![Audio Processor](./docs/audio_processor.svg)

### Interfaces

All streaming modules communicate over standard AXI4-Stream (`TDATA`, `TVALID`, `TREADY`, `TLAST`, where `TLAST = 0` marks the left sample and `TLAST = 1` marks the right sample) at `200 MHz`.

## Controls

| Control | Source |
|---|---|
| Enable moving-average filter | `SW0` (`enable_filter`) |
| Enable reverb | `SW1` (`enable_reverb`) |
| `REVERB` gain (`alpha`) / `REVERB` delay | `JSTK X` / `JSTK Y` when `TRIG = 1` |
| `BALANCE` / `VOLUME` | `JSTK X` / `JSTK Y` when `TRIG = 0` |
| Cycle `OUTPUT SELECTOR` mode | Rising edge of `JSTK BTN` |

---

## Known Bugs

- Resetting the board during runtime causes the Pmod JSTK2 to become unresponsive.

## TO-DO

- Changing `delay`, `bram_controller`, `edge_detector_trigger` with unencrypted versions
- Adding cocotb testbenches

