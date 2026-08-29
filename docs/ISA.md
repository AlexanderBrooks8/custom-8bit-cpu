# Instruction Set Architecture

The processor uses fixed-width 16-bit instructions and a 4-bit opcode in bits `[15:12]`.

## Opcodes

| Opcode | Mnemonic | Class | Operation |
|---|---|---|---|
| `0000` | `ADD`  | Register | `Rd = Rs1 + Rs2` |
| `0001` | `SUB`  | Register | `Rd = Rs1 - Rs2` |
| `0010` | `AND`  | Register | `Rd = Rs1 & Rs2` |
| `0011` | `OR`   | Register | `Rd = Rs1 \| Rs2` |
| `0100` | `BEQ`  | Branch | Branch when the latched zero flag is `1` |
| `0101` | `BNE`  | Branch | Branch when the latched zero flag is `0` |
| `0110` | `B`    | Branch | Unconditional branch |
| `0111` | `HALT` | Control | Disable program-counter updates |
| `1000` | `ADDI` | Immediate | `Rd = Rs1 + imm` |
| `1001` | `SUBI` | Immediate | `Rd = Rs1 - imm` |
| `1010` | `ANDI` | Immediate | `Rd = Rs1 & imm` |
| `1011` | `ORI`  | Immediate | `Rd = Rs1 \| imm` |

Any unrecognized opcode decodes as `HALT` in the current RTL.

## Register-format instructions

```text
15          12 11       9 8        6 5        3 2        0
+-------------+-----------+----------+----------+----------+
|   opcode    |    Rd     |   Rs1    |   Rs2    | unused   |
+-------------+-----------+----------+----------+----------+
     4 bits       3 bits      3 bits     3 bits     3 bits
```

Used by `ADD`, `SUB`, `AND`, and `OR`.

## Immediate-format instructions

```text
15          12 11       9 8        6 5                     0
+-------------+-----------+----------+-----------------------+
|   opcode    |    Rd     |   Rs1    |         imm[5:0]      |
+-------------+-----------+----------+-----------------------+
     4 bits       3 bits      3 bits            6 bits
```

- `ADDI` and `SUBI` sign-extend the 6-bit immediate to the datapath width.
- `ANDI` and `ORI` zero-extend the 6-bit immediate.

## Branch-format instructions

```text
15          12 11                                           0
+-------------+----------------------------------------------+
|   opcode    |                branch offset                 |
+-------------+----------------------------------------------+
     4 bits                       12 bits
```

The decoder exposes a 12-bit branch field. With the default `MEM_WIDTH=7`, the top-level CPU uses the low 7 bits of that field as a signed PC-relative instruction offset, shifts it left by one byte-address bit, and computes:

```text
branch_target = PC + 2 + (signed_offset << 1)
```

Because instructions are 2 bytes wide, the normal sequential PC increment is also `+2`.

## Register file

The ISA addresses 8 registers using 3-bit register indices.

- `R0` is hardwired to zero and ignores writes.
- `R1` through `R7` are writable 8-bit registers.

## Zero flag semantics

The ALU produces a combinational zero flag. The top-level CPU latches that flag only when an ALU-result instruction writes a register. `BEQ` and `BNE` therefore branch based on the result of the most recent register-writing ALU operation.
