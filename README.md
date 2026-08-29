# Custom 8-Bit CPU Architecture

A custom 8-bit processor designed in SystemVerilog with a 16-bit fixed-width instruction format, eight-register file, four-operation ALU, PC-relative branching, and a custom 12-instruction ISA. The same major processor blocks were also reproduced as a functional Minecraft redstone computer.

The RTL was verified using Siemens Questa and synthesized with Precision Synthesis through EDA Playground, targeting the Xilinx Artix-7 device used by the Digilent Basys 3 platform.

## Highlights

- 8-bit datapath and 16-bit instructions
- 8 architectural registers with `R0` hardwired to zero
- Custom 12-instruction ISA
- Register and immediate arithmetic / bitwise operations
- Conditional (`BEQ`, `BNE`) and unconditional (`B`) PC-relative branches
- Latched ALU zero flag for branch decisions
- Byte-addressed instruction memory with 2-byte instruction fetch
- Modular SystemVerilog RTL using `logic`, `always_comb`, and `always_ff`
- Fibonacci demonstration program and register-level simulation waveform
- Separate Minecraft redstone implementations of the ALU, decoder, register file, program counter, and program memory

## Architecture

```mermaid
flowchart LR
    PC[Program Counter] --> IMEM[Instruction Memory]
    IMEM -->|16-bit instruction| DEC[Decoder]
    DEC --> RF[Register File\n8 x 8-bit]
    DEC --> EXT[Immediate Extend]
    RF -->|operand 1| ALU[8-bit ALU]
    RF -->|operand 2| MUX{Operand 2}
    EXT --> MUX
    MUX --> ALU
    ALU -->|writeback| RF
    ALU --> Z[Latched Zero Flag]
    DEC --> CTRL[Branch / PC Control]
    Z --> CTRL
    CTRL --> PC
```

See [`docs/ARCHITECTURE.md`](docs/ARCHITECTURE.md) for the full datapath/control description.

## Instruction set

| Mnemonic | Opcode | Description |
|---|---|---|
| `ADD`  | `0000` | Register addition |
| `SUB`  | `0001` | Register subtraction |
| `AND`  | `0010` | Register bitwise AND |
| `OR`   | `0011` | Register bitwise OR |
| `BEQ`  | `0100` | Branch if latched zero flag is set |
| `BNE`  | `0101` | Branch if latched zero flag is clear |
| `B`    | `0110` | Unconditional branch |
| `HALT` | `0111` | Stop PC updates |
| `ADDI` | `1000` | Add signed 6-bit immediate |
| `SUBI` | `1001` | Subtract signed 6-bit immediate |
| `ANDI` | `1010` | AND with zero-extended 6-bit immediate |
| `ORI`  | `1011` | OR with zero-extended 6-bit immediate |

The complete instruction encodings and branch behavior are documented in [`docs/ISA.md`](docs/ISA.md).

## RTL modules

```text
rtl/
├── alu.sv
├── cpu_top.sv
├── decoder.sv
├── instruction_memory.sv
├── pc.sv
└── register_file.sv
```

`cpu_top.sv` integrates the datapath and control path. The implementation is parameterized around an 8-bit datapath (`DATA_WIDTH=8`) and a 7-bit instruction-memory address (`MEM_WIDTH=7`) by default.

## Verification: Fibonacci program

`program.mem` contains a compact Fibonacci loop that exercises register/immediate arithmetic, data movement through `ADD` with `R0`, zero-flag updates, `BNE`, and `HALT`.

```text
ADDI R1, R0, 0
ADDI R2, R0, 1
ADDI R3, R0, 8

loop:
ADD  R4, R1, R2
ADD  R1, R2, R0
ADD  R2, R4, R0
SUBI R3, R3, 1
BNE  loop
HALT
```

The full machine-code mapping is in [`docs/FIBONACCI.md`](docs/FIBONACCI.md).

![Fibonacci waveform](docs/images/FibonacciWaveform.png)

## Minecraft redstone implementation

A separate Minecraft build reproduces the major CPU blocks using redstone logic. The color-coded construction makes individual datapath/control structures visually distinct.

### ALU

![Minecraft ALU](docs/images/ALUMinecraft.png)

### Instruction decoder

![Minecraft decoder](docs/images/DecoderMinecraft.png)

### Register file

![Minecraft register file](docs/images/RegisterMinecraft.png)

### Program counter

![Minecraft program counter](docs/images/ProgramCounterMinecraft.png)

### Program memory

![Minecraft program memory](docs/images/ProgramMemoryMinecraft.png)

## Tools

- SystemVerilog
- Siemens Questa
- Precision Synthesis
- EDA Playground
- Digilent Basys 3 / Xilinx Artix-7 target
- Minecraft redstone for the physical logic implementation

## Repository structure

```text
custom-8bit-cpu/
├── README.md
├── program.mem
├── rtl/
│   ├── alu.sv
│   ├── cpu_top.sv
│   ├── decoder.sv
│   ├── instruction_memory.sv
│   ├── pc.sv
│   └── register_file.sv
└── docs/
    ├── ARCHITECTURE.md
    ├── ISA.md
    ├── FIBONACCI.md
    └── images/
        ├── ALUMinecraft.png
        ├── DecoderMinecraft.png
        ├── FibonacciWaveform.png
        ├── ProgramCounterMinecraft.png
        ├── ProgramMemoryMinecraft.png
        └── RegisterMinecraft.png
```

## Notes

The generated vendor synthesis netlist is intentionally not included in this public repository. The source RTL and verification artifacts are provided instead.
