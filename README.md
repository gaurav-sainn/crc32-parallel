# CRC-32 Parallel (8-bit Input)

## Overview
This Verilog project implements a clocked CRC-32 update engine. It accepts one 8-bit input byte when `data_valid` is asserted and performs the eight bit-steps combinationally, updating a 32-bit CRC register on one rising clock edge.

## RTL architecture
- `crc32_parallel.v` — parameterized CRC update logic and output flags.
- `tb_crc32_parallel.v` — testbench for reset and one input-byte example.

### Interface
| Signal | Direction | Width | Description |
|---|---|---:|---|
| `clk` | Input | 1 | Rising-edge clock |
| `rst_n` | Input | 1 | Asynchronous active-low reset |
| `init` | Input | 1 | Synchronous reload of the initial CRC value |
| `data_valid` | Input | 1 | Enables processing of `data_in` |
| `data_in` | Input | 8 | Input byte, processed MSB first |
| `crc_out` | Output | 32 | Inverted CRC register (`crc_reg XOR FFFFFFFF`) |
| `crc_reg` | Output | 32 | Raw internal CRC state |
| `crc_valid` | Output | 1 | High when raw state equals `MAGIC_RESIDUAL` |

## CRC update behavior
The RTL defaults are:
- `POLYNOMIAL = 32'h04C11DB7`
- `INIT_VALUE = 32'hFFFFFFFF`
- `MAGIC_RESIDUAL = 32'hC704DD7B`

The `next_crc32` function iterates over input bits 7 down to 0. For each bit it XORs the current top CRC bit with the input bit, shifts the register left, and conditionally XORs the polynomial. The updated state is captured only when `data_valid` is high. `init` reloads the initial value and has priority over `data_valid`.

## Testbench
The supplied testbench uses a 10 ns clock period (100 MHz), applies active-low reset, then processes byte `8'hC2`. It prints the raw and inverted CRC values and compares them with the testbench's expected values:
- Raw state: `32'h1A001443`
- Inverted output: `32'hE5FFEBBC`

The testbench reports PASS/FAIL for this single data-byte check. It does not provide a multi-byte packet test or an independent software reference model.

## Run the simulation
Compile `crc32_parallel.v` and `tb_crc32_parallel.v` in a Verilog simulator such as Questa/ModelSim, set `tb_crc32_parallel` as the simulation top, and run to completion.

## Scope and limitations
This is an MSB-first, non-reflected update implementation as written in the RTL. CRC conventions also depend on reflection, initialization, final XOR, byte order, and residue definition; verify those settings against the protocol before integrating it. `crc_valid` is a direct equality check against the configurable magic residual; the supplied testbench does not exercise receiver packet validation.

## Future improvements
- Add multi-byte vectors and packet-level loopback tests.
- Add an independent reference model and parameter-specific expected vectors.
- Verify `crc_valid` with both valid and corrupted frames.
