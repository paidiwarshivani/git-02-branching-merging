# Opcode map for the v0.1 ALU

This file is the fast-forward practice branch `docs/opcode-map`.
Merging it into `main` only moves `main` forward and adds this file.
It does not change `rtl/alu.v`.

| Opcode | Name | result | carry |
| --- | --- | --- | --- |
| `3'b000` | ADD | `a + b` | carry out of bit 7 |
| `3'b001` | SUB | `a - b` | borrow (1 when a is smaller than b) |
| `3'b010` | AND | `a & b` | 0 |
| `3'b011` | OR | `a \| b` | 0 |
| `3'b100` | reserved | 0 | 0 |
| `3'b101` | reserved | 0 | 0 |
| `3'b110` | reserved | 0 | 0 |
| `3'b111` | reserved | 0 | 0 |

`zero` is 1 when `result` is `8'h00`.

`feature/add-xor` and `feature/add-shift` both claim opcode `3'b100`.
Merging both into `main` conflicts in `rtl/alu.v`. Do that after this
fast-forward. The steps are in `EXERCISES.md`.
