# 7. Stash

`git stash` stores uncommitted edits and puts the worktree back to a clean `HEAD`, so you can switch branches. The stash is a stack on **your machine**. It is not a commit on a branch, and `git push` does not send it.

Use it when the ALU edit is half done, the sim is red, and you need to hop to `main` or to a colleague's branch. Commit instead when the change is something you want to keep as history.

A stash entry saves tracked edits, staged and unstaged. A new file you have never `git add`ed is **untracked**. A plain stash leaves untracked files where they are. `git stash push -u` includes them.

## Commands

```bash
git status
git stash push -m "wip: trying a new opcode"
git stash list
git status
git stash pop
```

`git stash` with no extra arguments is the same as `git stash push` with a default message. The `-m` form is the one to use, because `git stash list` then tells you what the entry was.

Other forms you will see:

```bash
git stash apply
git stash drop
git stash push -u -m "wip: new test file"
git stash push -m "wip: alu comment only" -- rtl/alu.v
```

- `apply` restores the newest stash and **keeps** it in the list.
- `pop` restores it and **drops** it when the restore is clean.
- `drop` deletes a stash entry without restoring it.
- `-u` includes untracked files.
- The `-- rtl/alu.v` form stashes only that path.

## Expected output

On a clean tree:

```text
No local changes to save
```

After a real stash:

```text
Saved working directory and index state On main: wip: trying a new opcode
```

`git stash list`:

```text
stash@{0}: On main: wip: trying a new opcode
```

The `{0}` entry is the newest. The next stash is `{1}`.

`git stash pop` prints a normal status (your edit is back, unstaged) and then:

```text
Dropped refs/stash@{0} (<hash>)
```

If the pop itself conflicts, Git keeps the stash entry. The markers look like a merge conflict. Fix the file, `git add` it, and drop the stash yourself with `git stash drop` once you are sure the edit is restored. Do not drop it before you have the edit back.

Stash refuses to run in the middle of a merge:

```text
rtl/alu.v: needs merge
```

Abort or finish the merge first (lesson 6).

## Try it

Start on `main`, with a clean `git status` and no merge in progress.

```bash
git switch main
echo "// stash practice" >> rtl/alu.v
git stash push -m "wip: margin note on the ALU"
git status
git stash list
git switch feature/add-xor
git switch main
git stash pop
```

The comment is back in `rtl/alu.v`. Throw it away so later merges stay clean:

```bash
git restore rtl/alu.v
git status
```

`git checkout -- rtl/alu.v` is the older spelling of that restore. `git status` should be clean.

The stash is local. There is nothing to push.

## Common mistakes

- Stashing and forgetting to pop. The edit is not gone. `git stash list` still shows it. `git stash pop` brings it back onto the branch you are on now, which might be the wrong branch. Pop on the branch where the edit belongs.
- Expecting a brand-new untracked file to disappear. Add `-u`, or `git add` the file before stashing.
- Stashing instead of committing a finished, simulated change. A stash is not backed up on GitHub. A commit on a branch is.
- Popping in the middle of a conflicted merge. You will get a second set of markers.

## In a real company

You are halfway through a shifter edit, it does not compile, and someone asks you to look at their branch or to reproduce a bug on `main`. You stash, switch, look, switch back, and pop. You do not commit "WIP broken ALU" onto `main` to make the switch possible. You also do not leave the only copy of a Friday's work in the stash over the weekend if you can put it on a private branch as a real commit. A branch can be pushed. A stash cannot.

[Lesson 6](06-abort-a-merge.md) · [Lesson 8: Tags](08-tags.md)
