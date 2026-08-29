# Architecture

The CPU is a compact single-cycle-style educational processor with an 8-bit datapath, 16-bit fixed-width instructions, byte-addressed instruction memory, and a custom 12-instruction ISA.

## Block diagram

```mermaid
flowchart LR
    PC[Program Counter] -->|byte address| IMEM[Instruction Memory\n128 bytes default]
    IMEM -->|16-bit instruction| DEC[Instruction Decoder]

    DEC -->|read/write addresses| RF[Register File\n8 x 8-bit\nR0 = 0]
    DEC -->|ALU operation| ALU[8-bit ALU\nADD / SUB / AND / OR]
    DEC -->|6-bit immediate| EXT[Immediate Extend]
    DEC -->|use_imm| MUX{Operand 2 Mux}

    RF -->|operand 1| ALU
    RF -->|operand 2| MUX
    EXT --> MUX
    MUX --> ALU

    ALU -->|writeback data| RF
    ALU -->|zero| Z[Latched Zero Flag]

    DEC -->|BEQ / BNE / B / HALT| CTRL[Branch / PC Control]
    Z --> CTRL
    PC -->|current address| CTRL
    DEC -->|branch offset| CTRL
    CTRL -->|next_pc / enable| PC
```

## Major modules

### `cpu_top.sv`
Integrates the datapath and control path. It connects the register file, decoder, ALU, instruction memory, and program counter; performs immediate extension; latches the zero flag; computes branch decisions and targets; and exposes each register as a simulation/debug output.

### `decoder.sv`
Decodes the 4-bit opcode and extracts register addresses, immediate values, and branch offsets. It produces the ALU operation and control signals for immediate selection, register writeback, branching, and halt.

### `register_file.sv`
Implements eight parameterized-width registers with two asynchronous read ports and one synchronous write port. Register `R0` behaves as a zero register: reads return zero and writes are suppressed.

### `alu.sv`
Implements addition, subtraction, bitwise AND, and bitwise OR. A reduction operation generates `zero_flag` whenever the ALU result is all zeros.

### `instruction_memory.sv`
Implements byte-addressed instruction storage initialized with `$readmemb("program.mem", memory)`. With the default 7-bit address, memory contains 128 byte slots, or up to 64 full 16-bit instructions. Two adjacent bytes are concatenated to produce each instruction.

### `pc.sv`
Implements the program-counter register. Reset initializes the PC to zero; when enabled, the next PC is captured on the rising clock edge. `HALT` disables PC updates.

## Control flow

The normal next address is:

```text
PC + 2
```

For a taken branch, the current implementation computes:

```text
PC + 2 + (signed_offset << 1)
```

The branch conditions are:

```text
B   -> always taken
BEQ -> taken when latched zero flag = 1
BNE -> taken when latched zero flag = 0
```

The zero flag is updated after register-writing ALU instructions, allowing a pattern such as `SUBI` followed by `BNE` to form a loop.

## Current scope

This implementation intentionally focuses on core processor datapath/control concepts. It does not currently include data memory, load/store instructions, pipelining, caches, interrupts, or peripherals.
