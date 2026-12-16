# 6. Abort a merge

You can throw away a merge you have not committed. `git merge --abort` returns the branch to the commit it was on when the merge started, and it clears the conflict markers.

Use it when you merged the wrong branch, the conflict is bigger than you want to finish right now, or you want a clean tree before trying again.

Abort does not delete the other branch. `feature/add-shift` stays where it is. Only the in-progress merge is cancelled.

## Commands

With a merge in progress (you can see `You have unmerged paths` in `git status`):

```bash
git merge --abort
git status
grep -n '<<<<<<' rtl/alu.v
```

If no merge is in progress:

```bash
git merge --abort
```

## Expected output

After a successful abort, `git status` is:

```text
On branch main
nothing to commit, working tree clean
```

`grep` finds no markers. `rtl/alu.v` is back to the version from the commit you were on. If you had already merged `feature/add-xor` before you started the shift merge, that XOR merge commit is still there. Abort undoes the shift merge only.

If you run abort with nothing to abort:

```text
fatal: There is no merge to abort (MERGE_HEAD missing).
```

That is Git telling you there is no merge in progress. It did not change any files.

If you edited files after the conflict appeared, abort can fail:

```text
error: Entry 'tb/alu_tb.v' not uptodate. Cannot merge.
fatal: Could not reset index file to revision 'HEAD'.
```

The usual cause is a testbench edit on top of the merge. When you truly want to discard the attempt, including those edits:

```bash
git reset --hard HEAD
```

That moves the branch back to the commit it is on and **deletes uncommitted work** in the worktree. Do not use it as the normal button. Use `git merge --abort` first. Use `git reset --hard HEAD` only when abort cannot reset the index and you have decided the uncommitted edits can go.

`git status` during a merge also tells you the abort command. You do not have to remember it from scratch.

## Try it

If lesson 5 left you mid-merge:

```bash
git status
git merge --abort
git status
grep -n '<<<<<<' rtl/alu.v tb/alu_tb.v
bash scripts/sim.sh
```

Status is clean, grep is silent, and the sim passes on whatever `main` contains now (the v0.1 ALU, plus XOR if that merge commit is still on `main`).

If you are not mid-merge, make a tiny conflict and abort it:

```bash
git switch main
git switch -c experiment/abort-demo
echo "side A" >> README.md
git add README.md
git commit -m "Append a line on the demo branch"
git switch main
echo "side B" >> README.md
git add README.md
git commit -m "Append a different line on main"
git merge experiment/abort-demo
git status
git merge --abort
git status
```

The second `git status` is clean. Your `main` commit (`side B`) is still there. The demo branch is still there. The merge did not land.

Do not push these practice commits.

## Common mistakes

- Using abort to undo a merge you already committed. Abort only works **before** the merge commit. A finished merge stays in history. Fixing it is a new commit. Rewriting a pushed merge is git-04, and it is not the tool for this exercise.
- Aborting, then thinking `feature/add-shift` was deleted. Check with `git branch -a`. The branch is still there, so you can merge it again.
- Running `git reset --hard` while you still wanted the resolution you had started typing. `--hard` throws that typing away.

## In a real company

Abort is how you back out when you merged the wrong release branch into your RTL branch, or when the conflict shows two people edited a generated file that should not have been committed. You abort, fetch, and try again from a clean tree. You do not leave the tree full of conflict markers and switch tasks. A dirty merge blocks `git switch` (`fatal: cannot switch branch while merging`), so the rest of your work waits until you abort or finish.

[Lesson 5](05-merge-conflicts.md) · [Lesson 7: Stash](07-stash.md)
