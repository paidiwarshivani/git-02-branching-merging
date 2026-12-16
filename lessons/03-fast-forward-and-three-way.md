# 3. Fast-forward and 3-way merge

`git merge <branch>` joins `<branch>` into the branch you have checked out. Two different things can happen. The message Git prints tells you which one you got.

## Fast-forward

A fast-forward is possible when your current branch is a direct ancestor of the other branch. The other branch is simply "ahead". Git moves your branch pointer forward to that commit. It does not create a new commit.

```text
before                         after git merge docs/opcode-map

main                           main, docs/opcode-map
 |                              |
 A                              A
                                 \
                                  B     <- the docs commit
```

`main` and `docs/opcode-map` point at the same commit afterwards. The history is still a straight line.

`docs/opcode-map` was created from the tip of `main` and adds one file, `docs/opcode-map.md`. It does not change `rtl/alu.v`. Merging it into `main`, before any other merge, is a fast-forward.

## 3-way merge

A 3-way merge happens when each branch has commits the other does not have. Git compares three commits: the tip of the branch you are on, the tip of the branch you named, and their best common ancestor (the commit where they diverged). That is the "three".

If the two sides changed different lines, Git combines them and creates a **merge commit**. A merge commit has two parents.

```text
before                              after git merge feature/add-xor

main                                main
 |                                   |
 M     both sides have unique        C     merge commit, parents M and X
 |     commits since A              / \
 A                                 M   X
  \                                     |
   X    feature/add-xor                 A
```

`feature/add-xor` was branched from the tag `v0.1`. `main` has the lesson commits after that tag, so `main` is not a direct ancestor of the feature branch. Merging XOR into `main` is a 3-way merge. The feature branch edits `rtl/alu.v`, and those lesson commits do not, so Git can combine them with no conflict.

## Commands

Do this while you are on `main`, and do it **before** you merge `feature/add-xor` or `feature/add-shift`.

```bash
git switch docs/opcode-map
git switch main
git status
git merge docs/opcode-map
```

`git merge` uses a **local** branch. After a clone, `docs/opcode-map` exists as `origin/docs/opcode-map` until you switch to it once. That first switch creates the local branch. If you skip it, Git says `merge: docs/opcode-map - not something we can merge`. Switching back to `main` before the merge is required: you merge into the branch you have checked out.

`git status` should be clean (`nothing to commit, working tree clean`). If you have uncommitted edits, Git may refuse to start the merge. Stash or commit them first (lesson 7).

To require a fast-forward and refuse anything else:

```bash
git merge --ff-only docs/opcode-map
```

## Expected output

A fast-forward looks like this. The hashes and the line count will differ. The word `Fast-forward` and the new file name are the signal.

```text
Updating <old>..<new>
Fast-forward
 docs/opcode-map.md | 22 ++++++++++++++++++++++
 1 file changed, 22 insertions(+)
 create mode 100644 docs/opcode-map.md
```

There is no line that says `Merge made by the 'ort' strategy.` That line belongs to a merge commit, not to a fast-forward.

Open `docs/opcode-map.md`. It is the v0.1 opcode table.

If you run the merge a second time:

```text
Already up to date.
```

If `main` has moved (you already merged a feature branch, or you committed on `main`) and you ask for `--ff-only`:

```text
fatal: Not possible to fast-forward, aborting.
```

Git also prints a hint about `--no-ff` and `rebase`. Rebase is taught in git-04. For this course, if you still want the opcode-map file, `git merge docs/opcode-map` without `--ff-only` does a 3-way merge and adds the file. To see an actual fast-forward, clone the repository again into a new folder and merge `docs/opcode-map` first.

## Try it

```bash
git switch docs/opcode-map
git switch main
git merge docs/opcode-map
git log --oneline --graph --decorate -5
ls docs/opcode-map.md
```

The top of the graph is a straight line. `main` and `docs/opcode-map` point at the same commit. There is no extra merge bubble.

Leave this merge in your lesson clone. The exercises use a fresh clone so you can watch the fast-forward again from the start.

## Common mistakes

- Merging the feature branches first, then expecting `docs/opcode-map` to fast-forward. A fast-forward needs `main` to be an ancestor of that branch. A merge commit on `main` breaks that.
- Reading "Already up to date" as a failure. It means `main` already contains every commit from that branch.
- Starting a merge with a dirty worktree. Finish, stash, or discard the edits, then merge.

## In a real company

A fast-forward is what you get when your branch was cut from the latest `main` and nobody else has merged in the meantime. The history stays straight. A 3-way merge is what you get when `main` moved while you were writing RTL: someone else landed a commit, and Git has to combine their snapshot with yours. Both are normal. The testbench decides whether the combination is actually correct. A clean merge only means the text combined. It does not mean the opcode map is the one the spec asked for.

[Lesson 2](02-listing-branches.md) · [Lesson 4: Merge with --no-ff](04-no-ff-merges.md)
