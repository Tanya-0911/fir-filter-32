# Advanced UART IP Core with AXI4-Lite Interface

An RTL-based UART IP Core implemented in Verilog, featuring an AXI4-Lite slave interface, configurable baud rate, independent transmitter and receiver modules, programmable control registers, and interrupt generation.

The project focuses on modular RTL design, synchronous digital systems, bus protocol integration, and functional verification using simulation.

## Project Overview

This project implements a UART peripheral that allows a processor or external bus master to configure and communicate with a UART device through an AXI4-Lite interface.

The design supports:
- 8-bit UART serial transmission and reception.
- Configurable baud-rate divisor.
- Independent UART transmitter and receiver.
- AXI4-Lite read and write transactions.
- Memory-mapped control and status registers.
- Interrupt generation for UART events.
- FIFO implementation for independent buffering experiments.

## Architecture

The design consists of the following modules:

| Module | Description |
|---|---|
| `axi_lite_slave.v` | Handles AXI4-Lite read and write transactions. |
| `uart_registers.v` | Implements memory-mapped UART control and status registers. |
| `baud_generator.v` | Generates baud-rate timing pulses for transmission. |
| `uart_tx.v` | Serializes 8-bit parallel data into UART frames. |
| `uart_rx.v` | Receives UART frames and reconstructs parallel data. |
| `fifo.v` | Implements a parameterized FIFO buffer. |
| `interrupt_controller.v` | Generates interrupts for UART events. |
| `uart_top.v` | Integrates the complete UART peripheral. |

### Block Diagram

```text
                 AXI4-Lite Interface
                         |
                         v
                  AXI4-Lite Slave
                         |
                         v
                   UART Registers
                         |
             +-----------+-----------+
             |                       |
             v                       v
       Baud Generator            UART RX
             |                       |
             v                       |
          UART TX                    |
             |                       |
             +----------+------------+
                        |
                 Interrupt Controller
                        |
                       IRQ
```

The UART transmitter and receiver connect to external serial TX and RX pins. The FIFO is implemented and independently verified but is not yet integrated into the top-level datapath.

## AXI4-Lite Register Map

The UART peripheral uses a memory-mapped register interface.

| Address | Register | Access | Description |
|---|---|---|---|
| `0x00` | CTRL | Read/Write | UART, TX and RX enable controls |
| `0x04` | STATUS | Read Only | UART transmission and reception status |
| `0x08` | BAUD_DIV | Read/Write | Configurable baud divisor |
| `0x0C` | TX_DATA | Write | Data to be transmitted |
| `0x10` | RX_DATA | Read | Most recently received byte |

### CTRL Register — 0x00

| Bit | Description |
|---|---|
| 0 | UART Enable |
| 1 | TX Enable |
| 2 | RX Enable |

### STATUS Register — 0x04

| Bit | Description |
|---|---|
| 0 | TX Busy |
| 1 | RX Busy |
| 2 | TX Done |
| 3 | RX Valid |
| 4 | Framing Error |

### BAUD_DIV Register — 0x08

Stores the configurable baud divisor.

The default reset value is `13`.

### TX_DATA Register — 0x0C

Writing an 8-bit value to this register initiates UART transmission when UART and TX are enabled and the transmitter is idle.

### RX_DATA Register — 0x10

Stores the most recently received 8-bit UART data value.

## UART Communication

The transmitter implements a standard 8N1 UART frame:

- 1 start bit
- 8 data bits
- No parity bit
- 1 stop bit

Data is transmitted least-significant bit first.

The receiver incorporates:
- Two-stage input synchronization.
- Start-bit validation.
- Mid-bit start sampling.
- Eight-bit serial data reception.
- Stop-bit validation.
- Framing-error detection.

## Interrupt Generation

The interrupt controller generates an interrupt when any of the following events occurs:

- Transmission completes (`tx_done`).
- A new byte is received (`rx_valid`).
- A framing error occurs (`framing_error`).

The current implementation uses event-based interrupt generation without programmable interrupt masks or sticky interrupt-status registers.

## Verification and Simulation

The project is simulated using Icarus Verilog.

### Tools Used

| Tool | Purpose |
|---|---|
| Verilog HDL | RTL implementation |
| Icarus Verilog | RTL compilation and simulation |
| GTKWave | Waveform analysis |
| Yosys | Future synthesis and hardware analysis |
| Ubuntu / WSL | Development environment |

### Verified Modules

The following functional tests have been completed:

| Module | Verification |
|---|---|
| UART TX | 8N1 transmission test |
| UART RX | Serial reception test |
| Baud Generator | Baud tick generation |
| FIFO | Reset, full, empty and simultaneous read/write |
| UART Registers | Control, status, baud and data registers |
| AXI4-Lite Slave | 9 test cases passed |
| Interrupt Controller | Compilation and top-level integration |
| UART Top | 6 top-level tests passed |

### Top-Level Loopback Verification

A complete UART loopback test was performed.

The test connects the transmitter output (`uart_txd`) directly to the receiver input (`uart_rxd`).

Test sequence:

1. Reset the UART peripheral.
2. Configure the baud divisor to 13.
3. Enable UART, TX and RX through AXI4-Lite.
4. Write `0xA5` to the TX_DATA register.
5. Transmit the byte through the UART TX interface.
6. Receive the transmitted byte through UART RX.
7. Read RX_DATA through AXI4-Lite.
8. Verify the received data and interrupt generation.

**Verified result:**

```text
----------------------------------
 UART TOP-LEVEL LOOPBACK TEST
----------------------------------
PASS: Reset test
PASS: Baud divisor configuration
PASS: UART TX/RX enable
INFO: Transmitting 0xA5
PASS: UART loopback reception
PASS: AXI RX_DATA verification
PASS: Interrupt generation
----------------------------------
 ALL UART TOP-LEVEL TESTS PASSED
----------------------------------
```

The integrated design successfully transmitted and received `0xA5` and verified the received value through the AXI4-Lite interface.

Note: Additional multi-pattern and consecutive-byte verification is planned.

## Repository Structure

```text
advanced-uart-ip/
│
├── rtl/
│   ├── axi_lite_slave.v
│   ├── uart_registers.v
│   ├── baud_generator.v
│   ├── uart_tx.v
│   ├── uart_rx.v
│   ├── fifo.v
│   ├── interrupt_controller.v
│   └── uart_top.v
│
├── tb/
│   ├── tb_baud_generator.sv
│   ├── tb_uart_tx.sv
│   ├── tb_uart_rx.sv
│   ├── tb_fifo.sv
│   ├── tb_uart_registers.sv
│   ├── tb_axi_lite_slave.sv
│   └── tb_uart_top.sv
│
├── sim/
│   └── Simulation executables
│
├── docs/
│   └── Design documentation and diagrams
│
└── README.md
```

## Running the Simulation

Clone the repository:

```bash
git clone https://github.com/YOUR_USERNAME/advanced-uart-ip-axi4-lite.git

cd advanced-uart-ip-axi4-lite
```

Compile the integrated UART design:

```bash
iverilog -g2012 -Wall -s uart_top -o sim/uart_top_compile \
rtl/baud_generator.v \
rtl/uart_tx.v \
rtl/uart_rx.v \
rtl/uart_registers.v \
rtl/axi_lite_slave.v \
rtl/interrupt_controller.v \
rtl/uart_top.v
```

Compile the top-level testbench:

```bash
iverilog -g2012 -Wall -s tb_uart_top -o sim/uart_top_test \
rtl/baud_generator.v \
rtl/uart_tx.v \
rtl/uart_rx.v \
rtl/uart_registers.v \
rtl/axi_lite_slave.v \
rtl/interrupt_controller.v \
rtl/uart_top.v \
tb/tb_uart_top.sv
```

Run simulation:

```bash
vvp sim/uart_top_test
```

## Future Improvements

The following improvements are planned:

- [ ] Test multiple UART data patterns (`0x00`, `0xFF`, `0x55`, `0xAA`, `0xA5`).
- [ ] Verify consecutive-byte transmission.
- [ ] Integrate FIFO buffering into the UART datapath.
- [ ] Implement programmable interrupt enable and status registers.
- [ ] Improve AXI4-Lite protocol verification and corner-case coverage.
- [ ] Add more comprehensive framing-error and reset tests.
- [ ] Perform Yosys synthesis and inspect hardware resource utilization.
- [ ] Perform timing analysis.
- [ ] Explore FPGA implementation.

## Learning Outcomes

This project provides practical experience in:

- RTL design using Verilog.
- Finite State Machine implementation.
- UART serial communication protocols.
- AXI4-Lite bus interface design.
- Memory-mapped peripheral architecture.
- FIFO design and verification.
- Digital timing and baud-rate generation.
- Functional verification using SystemVerilog testbenches.
- Modular hardware integration and debugging.

## Project Status

**Current status: Functional RTL integration and initial top-level verification completed.**

The UART IP Core has passed individual module tests and an end-to-end AXI-to-UART loopback test. Further verification, synthesis, and FPGA implementation remain planned.

---

**Author:** Tanya  
**Project:** Advanced UART IP Core with AXI4-Lite Interface  
**Domain:** Digital Design | RTL Design | Design Verification | VLSI  
**Languages:** Verilog, SystemVerilog  
**Tools:** Icarus Verilog, GTKWave, Yosys, Ubuntu/WSL
