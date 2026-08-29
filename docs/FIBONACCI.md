# Fibonacci Verification Program

The included `program.mem` image exercises immediate operations, register-register arithmetic, zero-flag behavior, conditional branching, and halt by iteratively generating Fibonacci values.

## Program

| Byte address | Machine word | Assembly | Purpose |
|---:|---:|---|---|
| `0x00` | `0x8200` | `ADDI R1, R0, 0` | Initialize first Fibonacci value |
| `0x02` | `0x8401` | `ADDI R2, R0, 1` | Initialize second Fibonacci value |
| `0x04` | `0x8608` | `ADDI R3, R0, 8` | Initialize loop counter |
| `0x06` | `0x0850` | `ADD R4, R1, R2` | Compute next value |
| `0x08` | `0x0280` | `ADD R1, R2, R0` | Copy old `R2` into `R1` |
| `0x0A` | `0x0500` | `ADD R2, R4, R0` | Copy new value into `R2` |
| `0x0C` | `0x96C1` | `SUBI R3, R3, 1` | Decrement loop counter and update zero flag |
| `0x0E` | `0x5FFB` | `BNE -5` | Loop back to byte address `0x06` while counter != 0 |
| `0x10` | `0x7000` | `HALT` | Stop execution |

After eight loop iterations, the expected key register values are:

```text
R1 = 21
R2 = 34
R3 = 0
R4 = 34
```

## Simulation waveform

The supplied simulation capture exposes the register-file debug outputs and shows the Fibonacci progression over time.

![Fibonacci register waveform](images/FibonacciWaveform.png)
