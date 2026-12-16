# Exercises

Do these on your own Windows PC, in **Git Bash**, in a new clone. The lessons already merge some of these branches in your first clone. A second folder keeps every result easy to check.

Tick the boxes in a notebook. Leave this file unmodified so later checkouts stay clean.

Do not push to `https://github.com/paidiwarshivani/git-02-branching-merging.git`. Your merges, tags, and deleted-branch experiments stay local. The practice branches have to remain as published so the exercises keep working.

If you get stuck, `git merge --abort` (lesson 6). If the clone is a tangle, delete the folder and clone again. Nothing you do locally changes the GitHub repository unless you push.

## Practice branches and the tag

| Name | What it does | Command when you are ready | What to expect |
| --- | --- | --- | --- |
| `docs/opcode-map` | One commit ahead of `main`. Adds `docs/opcode-map.md` only. Does not edit the ALU. | `git merge docs/opcode-map` | **Fast-forward**, if this is the first merge you do. |
| `feature/add-xor` | From `v0.1`. XOR on opcode `3'b100`, plus three XOR tests. | `git merge --no-edit feature/add-xor` | **3-way merge, clean.** Sim still passes. |
| `feature/add-shift` | From `v0.1`. SHL on `3'b100`, SHR on `3'b101`, plus four shift tests. Edits the **same lines** of `rtl/alu.v` as the XOR branch. | `git merge feature/add-shift` after XOR is merged | **Conflict** in `rtl/alu.v`. Testbench text merges cleanly and is still wrong until you renumber shift opcodes. |
| `v0.1` | Annotated tag on the ADD/SUB/AND/OR drop, behind the tip of `main`. | `git show v0.1` | Tag object with a message. `git cat-file -t v0.1` prints `tag`. |

Merge `docs/opcode-map` first. Merge `feature/add-xor` second. Merge `feature/add-shift` third. That order makes the conflict match the markers below (`HEAD` is XOR, the incoming side is the shifter).

## 0. Clone

```bash
cd ~
git clone https://github.com/paidiwarshivani/git-02-branching-merging.git git-02-practice
cd git-02-practice
```

- [ ] `git status` says `On branch main` and the worktree is clean
- [ ] `git branch -a` lists `main`, `origin/main`, `origin/docs/opcode-map`, `origin/feature/add-xor`, and `origin/feature/add-shift`
- [ ] `git tag -n9` shows `v0.1` and the message `v0.1: 8-bit ALU with ADD, SUB, AND, and OR`

`git merge` needs a local branch. A fresh clone only has `origin/...` bookmarks until you switch once. Do that now, then return to `main`:

```bash
git switch docs/opcode-map
git switch feature/add-xor
git switch feature/add-shift
git switch main
```

- [ ] Each first switch prints `Switched to a new branch` and `set up to track 'origin/...'`
- [ ] You end on `main`
- [ ] `git branch` lists all four local names

If a later `git merge` says `not something we can merge`, you skipped this step. Switch to that branch, switch back to `main`, and merge the local name. Merging `origin/feature/add-shift` also conflicts, but the marker will say `>>>>>>> origin/feature/add-shift` instead of `>>>>>>> feature/add-shift`.

## 1. Simulate before you merge

```bash
bash scripts/sim.sh
echo $?
```

- [ ] You see `ALL TESTS PASSED`
- [ ] `echo $?` prints `0`
- [ ] There is no `PASS` line for opcode `100`. Those vectors live on the feature branches.

`make sim` is the same run if you have `make`. In Vivado, a behavioral sim of `tb/alu_tb.v` should print the same `ALL TESTS PASSED` line in the Tcl console.

## 2. Fast-forward `docs/opcode-map`

What this branch does: documents the v0.1 opcodes in a new file.

```bash
git switch main
git merge docs/opcode-map
git log --oneline --graph --decorate -3
```

- [ ] The merge output contains the word `Fast-forward`
- [ ] It lists `docs/opcode-map.md` as a new file
- [ ] It does **not** say `Merge made by the 'ort' strategy`
- [ ] `docs/opcode-map.md` exists and mentions that both feature branches claim opcode `3'b100`
- [ ] `git log --graph` is still a straight line at the top. `main` and `docs/opcode-map` point at the same commit

Run it again:

```bash
git merge docs/opcode-map
```

- [ ] You see `Already up to date.`

If you already merged a feature branch in this clone before this step, you will not get a fast-forward. Clone a new folder and do this exercise first.

## 3. `--no-ff` on a branch you create

`docs/opcode-map` already fast-forwarded, so this is a new branch of your own.

```bash
git switch main
git switch -c feature/try-no-ff
mkdir -p notes
echo "practice merge commit" > notes/no-ff-practice.txt
git add notes/no-ff-practice.txt
git commit -m "Add a note to practice --no-ff"
git switch main
git merge --no-ff --no-edit feature/try-no-ff
git log --oneline --graph --decorate -6
```

- [ ] The merge output says `Merge made by the 'ort' strategy.` (Git before 2.34 says `recursive`)
- [ ] The top commit's subject is `Merge branch 'feature/try-no-ff'`
- [ ] The graph shows two parents on that commit
- [ ] `notes/no-ff-practice.txt` is on `main`

## 4. Stash

```bash
git switch main
echo "// stash practice" >> rtl/alu.v
git stash push -m "wip: margin note on the ALU"
git status
git stash list
git switch feature/add-xor
git switch main
git stash pop
git restore rtl/alu.v
git status
```

- [ ] `git stash push` prints `Saved working directory and index state On main: wip: margin note on the ALU`
- [ ] `git stash list` shows `stash@{0}: On main: wip: margin note on the ALU`
- [ ] After the push, `git status` is clean and you can switch branches
- [ ] `git stash pop` brings the comment back and prints `Dropped refs/stash@{0}`
- [ ] After `git restore rtl/alu.v`, `git status` is clean again

On a clean tree, `git stash push` prints `No local changes to save`. During a conflicted merge it refuses (`needs merge`). You are not in a merge here.

## 5. Merge `feature/add-xor` (clean 3-way)

What this branch does: adds XOR as opcode `3'b100`.

`main` now contains the lesson commits and your `--no-ff` merge, which `feature/add-xor` does not have. The feature branch contains the XOR commit, which `main` does not have. Git does a 3-way merge. The two sides touch different lines of `rtl/alu.v`, so there is no conflict.

`main` is not a straight ancestor of `feature/add-xor`, so a fast-forward-only merge must refuse:

```bash
git merge --ff-only feature/add-xor
```

- [ ] You see `fatal: Not possible to fast-forward, aborting.`
- [ ] `git status` is still clean. `--ff-only` did not start a merge.

Then merge for real:

```bash
git merge --no-edit feature/add-xor
bash scripts/sim.sh
```

- [ ] The output says `Merge made by the 'ort' strategy.`
- [ ] It does **not** say `Fast-forward`
- [ ] `bash scripts/sim.sh` prints `ALL TESTS PASSED`, including opcode `100` with `a=f0` `b=0f` `result=ff`

## 6. Conflict: merge `feature/add-shift`

What this branch does: adds SHL as opcode `3'b100` and SHR as opcode `3'b101`. Those are the same header lines and the same `case` lines the XOR branch edited.

### 6a. Watch the conflict, then abort

```bash
git merge feature/add-shift
git status
grep -n '<<<<<<' rtl/alu.v tb/alu_tb.v
git merge --abort
git status
bash scripts/sim.sh
```

- [ ] Git prints `CONFLICT (content): Merge conflict in rtl/alu.v`
- [ ] `git status` says `You have unmerged paths`, lists `tb/alu_tb.v` under changes to be committed, and lists `rtl/alu.v` as `both modified`
- [ ] `grep` finds markers only in `rtl/alu.v`
- [ ] After abort, status is clean, grep finds nothing, and the sim passes (XOR is still merged; the shift merge is not)

If abort says `There is no merge to abort`, you are not mid-merge. Run `git merge feature/add-shift` again.

### 6b. Merge again and resolve

```bash
git merge feature/add-shift
```

The conflict to expect, first hunk (header):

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

Second hunk (`case`). Keep the `default` arm that sits **below** `>>>>>>> feature/add-shift`.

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
```

`HEAD` is `main` after the XOR merge. The other side is `feature/add-shift`.

**Resolution.** Both branches used opcode `100`. Keep every operation, and keep opcode `111` as the reserved zero the original test still checks:

| Opcode | Operation |
| --- | --- |
| `3'b100` | XOR |
| `3'b101` | SHL (moved off `100`) |
| `3'b110` | SHR (moved off `101`) |
| `3'b111` | reserved, result 0 |

The ADD through OR comment lines are above the first marker. Leave them. Delete from `<<<<<<< HEAD` through `>>>>>>> feature/add-shift` and put the XOR, SHL, and SHR lines in that spot. The finished header is:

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

`case` arms to aim for, in place of the second conflict (markers gone):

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

The testbench merged with no markers, and its shift vectors still use opcodes `100` and `101`. Update `tb/alu_tb.v`:

```verilog
        // SHL (opcode 3'b101) and SHR (opcode 3'b110).
        // Moved off 3'b100 so XOR can keep that opcode.
        // b is ignored. carry is the bit that shifts out.
        op = 3'b101; a = 8'h01; b = 8'h00; check(8'h02, 1'b0);
        op = 3'b101; a = 8'h80; b = 8'h00; check(8'h00, 1'b1);
        op = 3'b110; a = 8'h02; b = 8'h00; check(8'h01, 1'b0);
        op = 3'b110; a = 8'h01; b = 8'h00; check(8'h00, 1'b1);
```

### 6c. Verify, then commit the merge

```bash
grep -n '<<<<<<' rtl/alu.v tb/alu_tb.v
git diff --check
bash scripts/sim.sh
echo $?
git add rtl/alu.v tb/alu_tb.v
git commit --no-edit
bash scripts/sim.sh
echo $?
```

- [ ] `grep` prints nothing
- [ ] `git diff --check` prints nothing (no leftover conflict markers)
- [ ] The sim prints `ALL TESTS PASSED` **before** you commit
- [ ] You see XOR passes on opcode `100` (`a=f0 b=0f result=ff`)
- [ ] You see SHL passes on opcode `101` (`a=01 result=02`, and `a=80 result=00 carry=1`)
- [ ] You see SHR passes on opcode `110` (`a=02 result=01`, and `a=01 result=00 carry=1`)
- [ ] Opcode `111` still passes with `result=00`
- [ ] `echo $?` prints `0`
- [ ] The merge commit exists. `git log -1 --oneline` shows `Merge branch 'feature/add-shift'`
- [ ] A second sim after the commit still prints `ALL TESTS PASSED`

If you simulate before fixing the testbench opcodes, four shift vectors `FAIL` and the script exits non-zero. Fix the opcodes and run it again. Do not commit a red testbench.

If you commit too early and the sim fails afterwards, edit the testbench, simulate, and make a new commit. Leave the merge commit in place.

## 7. Tags

```bash
git cat-file -t v0.1
git show v0.1
git describe
git switch --detach v0.1
git status
bash scripts/sim.sh
git switch main
git tag v0.1-local
git cat-file -t v0.1-local
git tag -d v0.1-local
```

- [ ] `git cat-file -t v0.1` prints `tag` (annotated)
- [ ] `git show v0.1` includes the message `v0.1: 8-bit ALU with ADD, SUB, AND, and OR`
- [ ] `git describe` on `main` prints `v0.1-` plus a count and a short hash, because `main` has moved past the tag
- [ ] Detached, `git status` says `HEAD detached at v0.1`
- [ ] The sim at the tag passes and does **not** include XOR or shift vectors (those commits are not in `v0.1`)
- [ ] `git switch main` puts you back on the branch
- [ ] `git cat-file -t v0.1-local` prints `commit` (lightweight), and `git tag -d` removes only that local tag

`git push` does not push tags. Pushing one tag you own is `git push origin <name>`. `git push origin --tags` pushes every local tag. Do not push either of those to this shared repository, and do not move `v0.1`.

## 8. Delete the local branches you created

```bash
git switch main
git branch -d feature/try-no-ff
git branch
```

- [ ] `feature/try-no-ff` deletes with `-d` because you merged it
- [ ] `git branch -d feature/add-shift` **fails** if you have not merged it, with `not fully merged` and a hint to use `-D`
- [ ] You do **not** `-D` `feature/add-xor`, `feature/add-shift`, or `docs/opcode-map`. After a successful exercise 6 they are merged, so `-d` would succeed locally. Leaving the local names in place is fine. Do not `git push origin --delete` any of them.

`git push origin --delete <branch>` removes a branch on a remote you are allowed to change. `git fetch --prune` then drops the stale `origin/<branch>` bookmark from your clone. That pair is for a repository you own. It is not for this one.

## 9. Read the graph

```bash
git log --oneline --graph --decorate --all
```

- [ ] You can see `tag: v0.1` on `Test AND, OR, and a reserved opcode`, not on the newest commit
- [ ] You can see `feature/add-xor` and `feature/add-shift` coming off that tag
- [ ] The top of `main` shows your shift merge commit, with two parents
- [ ] Running the same command without `--all` hides commits that are not ancestors of `HEAD`

## Done when

- [ ] `bash scripts/sim.sh` prints `ALL TESTS PASSED` and `echo $?` is `0`
- [ ] `git diff --check` prints nothing
- [ ] `grep -n '<<<<<<' rtl/alu.v tb/alu_tb.v` prints nothing
- [ ] `git status` is clean
- [ ] You did not push

The worked resolution and the marker text are also in [lesson 5](lessons/05-merge-conflicts.md). Command reminders are in [CHEATSHEET.md](CHEATSHEET.md).

## Next

[git-03-pull-request](https://github.com/paidiwarshivani/git-03-pull-request) takes this same feature-branch merge and puts a review in front of it.
