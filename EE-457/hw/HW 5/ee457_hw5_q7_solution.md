# EE 457 HW 5 - Question 7

Given row a:

| Block | Delay |
| --- | ---: |
| I-Mem | 400 ps |
| ADD | 100 ps |
| Each mux | 30 ps |
| ALU | 120 ps |
| Regs read | 200 ps |
| D-Mem | 350 ps |
| Sign extend | 20 ps |
| Shift-left-2 | 0 ps |
| ALU control | 50 ps |

## 7.1 Control Unit can start generating MemWrite

The control unit needs the opcode field from the instruction. The instruction is only
available after instruction memory finishes:

```text
PC -> I-Mem = 400 ps
```

So the control unit can start generating `MemWrite` at:

```text
7.1 = 400 ps
```

## 7.2 Clock cycle time

The clock cycle must be long enough for the slowest instruction.

The longest instruction is `lw`. The important detail is that the `ALUSrc` mux is
not on the controlling operand path for `lw`.

For `lw`, the ALU needs:

```text
Base register operand:
PC -> I-Mem -> register file read
= 400 + 200
= 600 ps

Immediate operand:
PC -> I-Mem -> sign extend -> ALUSrc mux
= 400 + 20 + 30
= 450 ps
```

The ALU must wait for both operands, so it starts when the slower base register
operand arrives at 600 ps. The selected immediate path through the `ALUSrc` mux
is ready earlier and does not add 30 ps after the register-file read.

So the `lw` path is:

```text
PC -> I-Mem/register read -> ALU -> D-Mem -> MemtoReg mux

= 400 + 200 + 120 + 350 + 30
= 1100 ps
```

For comparison, `sw` does not need the final `MemtoReg` mux:

```text
PC -> I-Mem/register read -> ALU -> D-Mem write

= 400 + 200 + 120 + 350
= 1070 ps
```

Thus the longest path is still `lw`, and the clock cycle time is:

```text
7.2 = 1100 ps
```

## 7.3 Time available to generate MemWrite

`MemWrite` is a write enable, so it only needs to be valid by the end of the clock
cycle. Since the control unit can start after `I-Mem`, the available time is:

```text
Clock cycle time - I-Mem delay
= 1100 - 400
= 700 ps
```

Therefore:

```text
7.3 = 700 ps
```

## Final Answers

| Part | Answer |
| --- | ---: |
| 7.1 | 400 ps |
| 7.2 | 1100 ps |
| 7.3 | 700 ps |
