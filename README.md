# AXI4-Lite Protocol

Verilog implementations of AXI4-Lite masters that talk to an AXI BRAM slave (Xilinx AXI BRAM Controller + BRAM).

## Repository Structure

```
AXI4_Lite_protocol/
├── AXI_Lite_Master/
│   ├── m_axi_bram.v            # Testbench master: single write + read-back
│   ├── axi_bram_fsm.v          # FSM master: continuous read from BRAM
│   └── axi_bram_fsm_dadda.v    # FSM master: read -> multiply -> write back
├── Docs/
│   ├── Assignment-3.pdf        # Assignment problem statement
│   └── Assignment 3 Report.pdf # Report
└── README.md
```

## What Each File Does

### `m_axi_bram.v`: Testbench
Acts as an AXI-Lite master and drives `s_axi_bram_wrapper` (the BRAM slave).
1. Applies reset and generates a 100 MHz clock.
2. Writes `0xA5A5A5A5` to address `0x04` (write address, data and response channels).
3. Reads the same address back (read address and data channels).

### `axi_bram_fsm.v`: Read-only master
A 2-state FSM (`ADDR` -> `DATA`) that continuously reads a BRAM preloaded from a `.coe` file.
- Sends the read address, waits for `RVALID`, and outputs the word on `data_out`.
- Increments the address by 4 and repeats.

### `axi_bram_fsm_dadda.v`: Read, multiply and write master
A 6-state FSM (`RADDR` -> `RDATA` -> `WAIT` -> `WRITE` -> `WAIT2` -> `RESP`) that does a small hardware compute loop:
1. **Read** a 32-bit word from BRAM.
2. **Split** it into two 16-bit operands (`a = [15:0]`, `b = [31:16]`).
3. **Multiply** them using a 16x16 Dadda multiplier with a 32-bit Brent-Kung adder for the final stage.
4. **Write** the 32-bit product to a separate region of BRAM (starting at `0x80`).

The file also contains the supporting modules: `dadda_16`, `bk_adder_32`, `fa`, `ha`, `greybox`, `blackbox`.

## AXI4-Lite Channels Used

| Channel | Signals |
|---|---|
| Write Address | `awaddr`, `awvalid`, `awready` |
| Write Data | `wdata`, `wstrb`, `wvalid`, `wready` |
| Write Response | `bresp`, `bvalid`, `bready` |
| Read Address | `araddr`, `arvalid`, `arready` |
| Read Data | `rdata`, `rresp`, `rvalid`, `rready` |

Address width: 15 bits. Data width: 32 bits.

## Tools

Written for Xilinx Vivado (block design with the AXI BRAM Controller). The testbench can be simulated in Vivado Simulator or any Verilog simulator once the slave wrapper is available.
