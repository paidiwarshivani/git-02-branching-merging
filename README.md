# Branching and merging

Previously, in [git-01-basics](https://github.com/paidiwarshivani/git-01-basics), you cloned a repository and used the everyday local loop: `status`, `add`, `commit`, `log`, and `diff`, plus `.gitignore`, undoing mistakes, and the basics of `push`, `pull`, and `fetch`. The design in that repo is an 8-bit counter (`rtl/counter.v` and its testbench).

This repository is the next step. You will use branches the way a chip-design team does when two people change the same RTL, then merge that work back together. The design is a small 8-bit ALU (`rtl/alu.v` and `tb/alu_tb.v`).

You are in the middle of a five-repository series:

1. [git-01-basics](https://github.com/paidiwarshivani/git-01-basics) (public) — clone, commit, diff, ignore, undo, push/pull/fetch
2. **git-02-branching-merging** (public) — this repo
3. [git-03-pull-request](https://github.com/paidiwarshivani/git-03-pull-request) (public) — pull requests and review
4. [git-04-team-collab](https://github.com/paidiwarshivani/git-04-team-collab) (private) — SSH, rebase, forks, force-with-lease
5. [git-05-org-workflow](https://github.com/paidiwarshivani/git-05-org-workflow) (public) — orgs, CI, releases, recovery

## Goals

By the end you can:

- Create a branch with `git switch -c` and with `git checkout -b`, and move between branches
- List local branches and remote-tracking branches
- Tell a fast-forward merge from a 3-way merge, and force a merge commit with `--no-ff`
- Read conflict markers, resolve them, and finish the merge
- Abort a merge that you do not want to finish
- Stash uncommitted work (`push`, `list`, `pop`) so you can switch branches
- Tell a lightweight tag from an annotated tag, and know how tags are pushed
- Delete a branch locally and on a remote you own
- Read `git log --graph`
- Use the branch names this course uses, which match a common team pattern

## Prerequisites

- [git-01-basics](https://github.com/paidiwarshivani/git-01-basics) finished, or the same comfort with commit, status, and diff
- [Git for Windows](https://git-scm.com/download/win) and **Git Bash**. Type the commands in Git Bash. The prompt looks like `user@PC MINGW64 ~/git-02-branching-merging (main)`.
- Icarus Verilog, so you can run the ALU testbench. In Git Bash, `iverilog -V` and `vvp` should be found. A commonly used Windows build is at [bleyer.org/icarus](https://bleyer.org/icarus/). The project itself is [steveicarus/iverilog](https://github.com/steveicarus/iverilog).
- `make` is optional. If `make` is not found, use `bash scripts/sim.sh`.

You can do every Git exercise with no simulator. Come back and run the testbench before you call a merge finished. In a team, a merge that does not simulate is not done.

Vivado works too. Add `rtl/alu.v` as a design source and `tb/alu_tb.v` as a simulation-only source, run behavioral simulation, and read the Tcl console. You are looking for the line `ALL TESTS PASSED`. You do not need a waveform for these exercises. The Git commands are the same.

## The design

`rtl/alu.v` is a combinational 8-bit ALU. On `main`, at the annotated tag `v0.1`, the opcodes are:

| Opcode | Operation | `result` | `carry` |
| --- | --- | --- | --- |
| `3'b000` | ADD | `a + b` | carry out |
| `3'b001` | SUB | `a - b` | borrow |
| `3'b010` | AND | `a & b` | 0 |
| `3'b011` | OR | `a \| b` | 0 |
| anything else | reserved | 0 | 0 |

`zero` is 1 when `result` is `8'h00`.

The commit history on `main` builds that ALU in small steps, then adds these lessons. `v0.1` points at the commit that finishes the testbench, **before** the lessons. Checking out the tag shows the RTL drop without this write-up. That is what a tag is for: a name that stays on a drop while `main` moves on.

## Run the testbench

From the repository root, in Git Bash:

```bash
bash scripts/sim.sh
```

If you have `make`:

```bash
make sim
```

A good run prints one `PASS` line per vector and then:

```text
ALL TESTS PASSED
```

`vvp` also prints `$finish called`. That only means the simulation ended. The line that matters is `ALL TESTS PASSED`.

A bad run prints `FAIL` lines, then `N TEST(S) FAILED`, and the script exits non-zero. Check with:

```bash
echo $?
```

`0` means the script succeeded.

Generated files go in `build/` and are listed in `.gitignore`. Do not commit them.

## How to work through it

1. Clone the repository (commands are in lesson 1 and in [EXERCISES.md](EXERCISES.md)).
2. Read the lessons in order. Do each **Try it** in Git Bash.
3. Do [EXERCISES.md](EXERCISES.md) in a **second clone** when you want a clean pass whose output matches the write-up. The Try it steps already merge branches in your first clone.
4. Keep [CHEATSHEET.md](CHEATSHEET.md) open as the short reminder.

Lines in command blocks are what you type. Example output is indented as text. Your commit hashes will differ. The words `Fast-forward`, `CONFLICT`, and `ALL TESTS PASSED` are the part to recognize.

Do the fast-forward of `docs/opcode-map` **before** you merge `feature/add-xor` or `feature/add-shift`. After those feature merges, `docs/opcode-map` is no longer a fast-forward.

Practise locally. Do **not** push your practice merges, tags, or deleted-branch experiments to this shared repository. The practice branches have to stay as they are so the next person can do the same exercises. Pushing is shown in the lessons for the day you have a repository you own. Forks and permissions are covered in git-04.

## Lesson index

| Lesson | What you learn |
| --- | --- |
| [1. Branches and switch](lessons/01-branches-and-switch.md) | `git branch`, `git switch`, `git switch -c`, `git checkout -b` |
| [2. Listing branches](lessons/02-listing-branches.md) | Local branches, remote-tracking branches, `git branch -a` and `-vv` |
| [3. Fast-forward and 3-way merge](lessons/03-fast-forward-and-three-way.md) | What each merge does, and `--ff-only` |
| [4. `--no-ff`](lessons/04-no-ff-merges.md) | A merge commit even when Git could fast-forward |
| [5. Merge conflicts](lessons/05-merge-conflicts.md) | Conflict markers in `rtl/alu.v` and how to resolve them |
| [6. Abort a merge](lessons/06-abort-a-merge.md) | `git merge --abort` |
| [7. Stash](lessons/07-stash.md) | `git stash push`, `list`, and `pop` |
| [8. Tags](lessons/08-tags.md) | Lightweight vs annotated, `v0.1`, pushing tags |
| [9. Deleting branches](lessons/09-deleting-branches.md) | `git branch -d` / `-D`, delete on the remote, prune |
| [10. Graph and naming](lessons/10-history-graph-and-naming.md) | `git log --graph`, team branch names |

## Practice branches already on this remote

These were pushed on purpose. You merge them locally. You do not have to create the conflict yourself.

| Name | What it is |
| --- | --- |
| `docs/opcode-map` | One commit ahead of `main`. Adds `docs/opcode-map.md` only. Merges with a **fast-forward** if you merge it first. |
| `feature/add-xor` | Branched from `v0.1`. Adds XOR as opcode `3'b100` and XOR tests. |
| `feature/add-shift` | Branched from `v0.1`. Adds logical shift left as `3'b100` and shift right as `3'b101`. |
| `v0.1` | **Annotated tag** on the ALU drop (ADD, SUB, AND, OR). |

`feature/add-xor` and `feature/add-shift` both edit the same lines of `rtl/alu.v`. Merge XOR into `main` first (that merge is clean). Then merge the shift branch: Git stops with a real conflict. [EXERCISES.md](EXERCISES.md) has the exact markers, the opcode map to aim for, and the testbench check.

The history below `v0.1` is also a lesson: small commits, one change each. Run `git log --oneline --graph --decorate --all` and read lesson 10 beside it.

Some commits in this repository have a `Co-authored-by` trailer. That line records a second person on the commit. It does not change how branch, merge, stash, or tag commands work.

## Next

Next is [git-03-pull-request](https://github.com/paidiwarshivani/git-03-pull-request). A team usually does not merge straight into the shared `main` from a laptop. You push the feature branch and open a pull request so someone can review the same merge you practiced here, including the same conflict markers when the branch is out of date.
