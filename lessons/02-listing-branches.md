# 2. Listing branches

Your clone holds two kinds of branch names.

- **Local branches** are yours to commit on: `main`, and any branch you create or check out.
- **Remote-tracking branches** are bookmarks of what you last fetched from the server. They are named `origin/...`. They live in your clone. `git fetch` moves them. Committing does not move them.

`origin` is the default name of the remote you cloned from. This remote is `https://github.com/paidiwarshivani/git-02-branching-merging.git`.

A fresh clone checks out only `main`. The practice branches are already downloaded as remote-tracking names. You do not have local copies of them until you switch to them.

## Commands

```bash
git branch
git branch -v
git branch -r
git branch -a
git branch -vv
```

| Command | What it lists |
| --- | --- |
| `git branch` | Local branches. The current one has a `*`. |
| `git branch -v` | Local branches, with the short hash and the commit subject |
| `git branch -r` | Remote-tracking branches (`origin/...`) |
| `git branch -a` | Local and remote-tracking |
| `git branch -vv` | Local branches, plus the upstream they track, such as `[origin/main]` |

Check out a practice branch. Git creates the local branch from the remote-tracking one and sets the upstream:

```bash
git fetch origin
git switch feature/add-xor
```

`git fetch` is the command from git-01 that updates remote-tracking branches. Right after a clone, you already have them. Fetch again later if someone else may have pushed.

If `git switch feature/add-xor` cannot find the branch (some older Git builds do not guess the remote name):

```bash
git switch -c feature/add-xor --track origin/feature/add-xor
```

Go back:

```bash
git switch main
```

You can also look at the same names on the website. On the repository code page, the button labelled `main` opens the branch list. The full branch list is [github.com/paidiwarshivani/git-02-branching-merging/branches](https://github.com/paidiwarshivani/git-02-branching-merging/branches). Tags are listed at [github.com/paidiwarshivani/git-02-branching-merging/tags](https://github.com/paidiwarshivani/git-02-branching-merging/tags).

## Expected output

`git branch` on a fresh clone:

```text
* main
```

`git branch -a` includes the practice branches. The order can vary.

```text
* main
  remotes/origin/HEAD -> origin/main
  remotes/origin/docs/opcode-map
  remotes/origin/feature/add-shift
  remotes/origin/feature/add-xor
  remotes/origin/main
```

`git branch -vv` shows the tracking link:

```text
* main  <hash> [origin/main] <subject of the latest commit>
```

The first time you switch to a practice branch:

```text
Switched to a new branch 'feature/add-xor'
branch 'feature/add-xor' set up to track 'origin/feature/add-xor'.
```

After that, `git branch -vv` shows `[origin/feature/add-xor]` on that line. You now have a local branch and a remote-tracking branch with the same short name.

## Try it

```bash
git branch -a
git switch feature/add-xor
bash scripts/sim.sh
git switch main
bash scripts/sim.sh
```

On `feature/add-xor` the testbench prints three extra `PASS` lines for opcode `100` (XOR). On `main` those lines are absent, and opcode `111` still returns zero. Both runs end with `ALL TESTS PASSED`.

Switch back to `main` before lesson 3. Do not merge yet. Do not commit on `feature/add-xor`.

```bash
git switch feature/add-shift
bash scripts/sim.sh
git switch main
```

On the shift branch, opcode `100` is a shift left, not XOR. Each branch is internally consistent. They disagree with each other, which is why merging both into `main` conflicts. That happens in lesson 5.

## Common mistakes

- Thinking `origin/feature/add-xor` is a branch you can commit on. It is a remote-tracking bookmark. Commit on the local branch `feature/add-xor` after you have switched to it.
- Expecting `git branch` to show `feature/add-shift` before you have ever switched to it. It shows up under `git branch -r` first.
- Editing files on `feature/add-xor` and then wondering why `main` does not have those edits. Switch back, and the worktree matches `main`.

## In a real company

Before you start a change, you look at `git branch -a` (or the branch list on GitHub) so you do not redo a branch someone else already pushed. `git branch -vv` tells you whether your local `main` is tied to `origin/main`, or whether you are sitting on a local branch that has never been pushed. A branch with no `[origin/...]` in that column exists only on your machine until you push it.

[Lesson 1](01-branches-and-switch.md) · [Lesson 3: Fast-forward and 3-way merge](03-fast-forward-and-three-way.md)
