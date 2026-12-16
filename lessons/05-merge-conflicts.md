# 5. Merge conflicts

A 3-way merge stops when both branches edited the same lines since their common ancestor. Git does not guess which RTL you wanted. It leaves **conflict markers** in the file and waits.

This repository has a real case ready. Both practice branches started from tag `v0.1`, and both rewrote the same lines of `rtl/alu.v`:

| Branch | What it does to opcode `3'b100` |
| --- | --- |
| `feature/add-xor` | XOR. `result = a ^ b`, carry 0. Tests use opcode `100`. |
| `feature/add-shift` | Logical shift left. Shift right is opcode `3'b101`. Tests use `100` and `101`. |

Merge XOR into `main` first. That 3-way merge is clean: `main` has not edited those lines since `v0.1`. Then merge the shift branch. Git stops inside `rtl/alu.v`.

The testbench does **not** conflict. Each branch filled a different slot (`<xor-tests>` and `<shift-tests>`). Git combines those slots. A testbench with no markers can still be wrong. You will see that when you simulate.

## Commands

Stay on `main`. Merge XOR first so the conflict matches this lesson. The other order also conflicts, and the two sides inside the markers are swapped.

```bash
git switch feature/add-xor
git switch feature/add-shift
git switch main
git merge --no-edit feature/add-xor
bash scripts/sim.sh
git merge feature/add-shift
```

The two `git switch` lines create local branches from `origin/...` if you do not already have them (lesson 2 may have done this). `git merge feature/add-xor` needs that local name. Merging `origin/feature/add-shift` instead still conflicts, and the marker then reads `>>>>>>> origin/feature/add-shift`, which will not match the listing below.

The XOR merge should print `ALL TESTS PASSED` (the new vectors are the XOR ones). The shift merge then stops.

Look at the file:

```bash
git status
git diff
```

Search for markers:

```bash
grep -n '<<<<<<' rtl/alu.v tb/alu_tb.v
git diff --check
```

## Expected output

The XOR merge:

```text
Auto-merging rtl/alu.v
Auto-merging tb/alu_tb.v
Merge made by the 'ort' strategy.
```

The shift merge:

```text
Auto-merging rtl/alu.v
CONFLICT (content): Merge conflict in rtl/alu.v
Auto-merging tb/alu_tb.v
Automatic merge failed; fix conflicts and then commit the result.
```

`git status`:

```text
On branch main
You have unmerged paths.
  (fix conflicts and run "git commit")
  (use "git merge --abort" to abort the merge)

Changes to be committed:
	modified:   tb/alu_tb.v

Unmerged paths:
  (use "git add <file>..." to mark resolution)
	both modified:   rtl/alu.v
```

`tb/alu_tb.v` is already staged. `rtl/alu.v` is not. You are in the middle of a merge until you commit or abort. `git switch` will refuse to change branches.

`rtl/alu.v` contains two conflicts. `<<<<<<< HEAD` is **your current branch** (`main`, which already has XOR). `>>>>>>> feature/add-shift` is **the branch you merged in**. `=======` splits them.

During a merge, "ours" means the branch you are on, and "theirs" means the branch you named in `git merge`. If you had checked out `feature/add-shift` and merged `main`, those labels would point the other way.

First conflict, the header comment:

```verilog
//   3'b011 OR     result = a | b, carry = 0
<<<<<<< HEAD
//   3'b100 XOR    result = a ^ b, carry = 0
//   any other     result = 0,     carry = 0
//
// zero is 1 when result is 0.
// Opcodes 3'b101, 3'b110, and 3'b111 are reserved.
=======
//   3'b100 SHL    result = a shifted left 1,  carry = bit shifted out
//   3'b101 SHR    result = a shifted right 1, carry = bit shifted out
//   any other     result = 0,                 carry = 0
//
// zero is 1 when result is 0.
// Opcodes 3'b110 and 3'b111 are reserved.
>>>>>>> feature/add-shift
```

Second conflict, the `case` statement. The `default` arm below the markers is outside the conflict. Leave it in place.

```verilog
<<<<<<< HEAD
            3'b100: begin // XOR
                result = a ^ b;
                carry = 1'b0;
            end
            // reserved: 3'b101, 3'b110, 3'b111
=======
            3'b100: begin // SHL, logical shift left by 1. b is ignored.
                result = {a[6:0], 1'b0};
                carry = a[7];
            end
            3'b101: begin // SHR, logical shift right by 1. b is ignored.
                result = {1'b0, a[7:1]};
                carry = a[0];
            end
            // reserved: 3'b110, 3'b111
>>>>>>> feature/add-shift
            default: begin
                result = 8'h00;
                carry = 1'b0;
            end
```

`git diff --check` reports each marker:

```text
rtl/alu.v:11: leftover conflict marker
rtl/alu.v:17: leftover conflict marker
rtl/alu.v:24: leftover conflict marker
rtl/alu.v:57: leftover conflict marker
rtl/alu.v:63: leftover conflict marker
rtl/alu.v:73: leftover conflict marker
```

Line numbers can shift a little if your `main` already has other edits. Six hits, all in `rtl/alu.v`, means you are looking at the right conflict. `tb/alu_tb.v` should not appear.

## How to resolve it

Both authors took opcode `3'b100`. Keeping only one side drops an operation, and the other side's tests fail. The map that keeps every operation, and keeps the existing opcode `111` test (reserved, result 0), is:

| Opcode | Operation |
| --- | --- |
| `3'b000` | ADD |
| `3'b001` | SUB |
| `3'b010` | AND |
| `3'b011` | OR |
| `3'b100` | XOR (unchanged from `feature/add-xor`) |
| `3'b101` | SHL (this was `3'b100` on the shift branch) |
| `3'b110` | SHR (this was `3'b101` on the shift branch) |
| `3'b111` | reserved, result 0 |

The ADD, SUB, AND, and OR comment lines sit **above** the first `<<<<<<<`. Leave them. Delete from `<<<<<<< HEAD` through `>>>>>>> feature/add-shift` in the header and put this in that spot:

```verilog
//   3'b100 XOR    result = a ^ b, carry = 0
//   3'b101 SHL    result = a shifted left 1,  carry = bit shifted out
//   3'b110 SHR    result = a shifted right 1, carry = bit shifted out
//   any other     result = 0,                 carry = 0
//
// zero is 1 when result is 0.
// Opcode 3'b111 is reserved.
```

The header then reads:

```verilog
// Opcode map (v0.1):
//   3'b000 ADD    result = a + b, carry = carry out
//   3'b001 SUB    result = a - b, carry = borrow
//   3'b010 AND    result = a & b, carry = 0
//   3'b011 OR     result = a | b, carry = 0
//   3'b100 XOR    result = a ^ b, carry = 0
//   3'b101 SHL    result = a shifted left 1,  carry = bit shifted out
//   3'b110 SHR    result = a shifted right 1, carry = bit shifted out
//   any other     result = 0,                 carry = 0
//
// zero is 1 when result is 0.
// Opcode 3'b111 is reserved.
```

Replace the second conflict, markers included, with both operations. Do not leave `<<<<<<<`, `=======`, or `>>>>>>>` in the file. Keep the `default` arm.

```verilog
            3'b100: begin // XOR
                result = a ^ b;
                carry = 1'b0;
            end
            3'b101: begin // SHL, logical shift left by 1. b is ignored.
                result = {a[6:0], 1'b0};
                carry = a[7];
            end
            3'b110: begin // SHR, logical shift right by 1. b is ignored.
                result = {1'b0, a[7:1]};
                carry = a[0];
            end
```

The merged testbench still asks for SHL on opcode `100` and SHR on opcode `101`. Those vectors fail until you renumber them. Change this block in `tb/alu_tb.v`:

```verilog
        // SHL (opcode 3'b100) and SHR (opcode 3'b101), added on feature/add-shift.
        // b is ignored. carry is the bit that shifts out.
        op = 3'b100; a = 8'h01; b = 8'h00; check(8'h02, 1'b0);
        op = 3'b100; a = 8'h80; b = 8'h00; check(8'h00, 1'b1);
        op = 3'b101; a = 8'h02; b = 8'h00; check(8'h01, 1'b0);
        op = 3'b101; a = 8'h01; b = 8'h00; check(8'h00, 1'b1);
```

to:

```verilog
        // SHL (opcode 3'b101) and SHR (opcode 3'b110).
        // Moved off 3'b100 so XOR can keep that opcode.
        // b is ignored. carry is the bit that shifts out.
        op = 3'b101; a = 8'h01; b = 8'h00; check(8'h02, 1'b0);
        op = 3'b101; a = 8'h80; b = 8'h00; check(8'h00, 1'b1);
        op = 3'b110; a = 8'h02; b = 8'h00; check(8'h01, 1'b0);
        op = 3'b110; a = 8'h01; b = 8'h00; check(8'h00, 1'b1);
```

Leave the XOR vectors on opcode `100`. Leave the opcode `111` vector, which still expects zero.

Then check, simulate, and finish the merge:

```bash
grep -n '<<<<<<' rtl/alu.v tb/alu_tb.v
git diff --check
bash scripts/sim.sh
git add rtl/alu.v tb/alu_tb.v
git commit --no-edit
bash scripts/sim.sh
echo $?
```

`grep` prints nothing. `git diff --check` prints nothing. The sim prints `ALL TESTS PASSED`. `echo $?` prints `0`.

If you simulate **before** editing the testbench, you get four `FAIL` lines for the old shift opcodes and a non-zero exit. That is the point of the testbench: the text merge of `tb/alu_tb.v` was clean, and the design is still wrong.

`git commit --no-edit` finishes the merge with the message `Merge branch 'feature/add-shift'`. `git merge --continue` also finishes it, and it may open an editor. Use `--no-edit` here.

If you already committed and only then notice a failing sim, fix the testbench and make a new commit. Leave the merge commit in the history.

## Try it

Run the two merges so you can see the markers:

```bash
git switch feature/add-xor
git switch feature/add-shift
git switch main
git merge --no-edit feature/add-xor
git merge feature/add-shift
grep -n '<<<<<<' rtl/alu.v
```

Confirm the two hunks match this lesson. **Stop there.** Lesson 6 aborts this merge so you can feel the way back. The full resolve-and-simulate path is exercise 6 in [EXERCISES.md](../EXERCISES.md), in a fresh clone if this one is already mid-merge.

## Common mistakes

- Deleting the markers and saving one side only. XOR-only fails the shift tests. Shift-only fails the XOR tests. Keeping both on opcode `100` fails both.
- Putting SHR on opcode `111`. The original testbench expects `111` to return zero.
- Committing while `<<<<<<<` is still in the file. `git diff --check` is there to catch that. Icarus will also reject the file as bad Verilog.
- Assuming a staged testbench is correct because it was not listed as unmerged. Run `bash scripts/sim.sh` before `git commit`.
- Editing `main` and the feature branch "to the same thing" by hand on each branch, instead of resolving the merge that is in progress. Resolve this merge, then commit.

## In a real company

A conflict in an opcode map, a register address, or a shared `defines` file is a design conflict. The text is how Git shows it. The fix is an agreement: which opcode, which address, which bit. Then the testbench is updated to that agreement and simulated before the merge commit. Taking "ours" because you are in a hurry drops someone else's ECO. In a team you would resolve this on a feature branch and open a pull request (git-03), and you would ask the block owner if the opcode map is not yours to assign. The markers you see in Git Bash are the same markers GitHub shows when a pull request cannot merge cleanly.

[Lesson 4](04-no-ff-merges.md) · [Lesson 6: Abort a merge](06-abort-a-merge.md)
