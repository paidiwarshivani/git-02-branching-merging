# Cheatsheet — branching and merging

Repository root, Git Bash. Do not push practice merges to the shared course repo.

## Branches

```bash
git branch                         # local branches
git branch -v                      # local, with last commit
git branch -r                      # remote-tracking (origin/...)
git branch -a                      # both
git branch -vv                     # local plus upstream

git switch <branch>                # check out a branch
git switch -c <branch>             # create and switch
git checkout -b <branch>           # same create-and-switch, older spelling
git switch -c <branch> --track origin/<branch>
```

Names used here: `feature/<change>`, `fix/<change>`, `docs/<change>`. Lowercase, hyphens, one purpose.

## Merge

```bash
git switch <branch>                # once, so the local name exists
git switch main
git merge <branch>                 # fast-forward if possible, else 3-way
git merge --ff-only <branch>       # fast-forward or stop
git merge --no-ff --no-edit <branch>
```

`merge: <branch> - not something we can merge` means you only have `origin/<branch>`. Switch to it once, switch back to `main`, and merge the local name.

| Output | What happened |
| --- | --- |
| `Fast-forward` | Branch pointer moved. No merge commit. |
| `Merge made by the 'ort' strategy.` | Merge commit (3-way, or `--no-ff`). Older Git says `recursive`. |
| `Already up to date.` | Nothing to merge. |
| `CONFLICT (content): Merge conflict in rtl/alu.v` | Same lines changed on both sides. |
| `fatal: Not possible to fast-forward, aborting.` | `--ff-only` refused a diverged branch. |

This repo, in order: `docs/opcode-map` (fast-forward), `feature/add-xor` (clean 3-way), `feature/add-shift` (conflict in `rtl/alu.v`).

## Conflicts

Markers: `<<<<<<< HEAD` (branch you are on), `=======`, `>>>>>>> <incoming>`.

```bash
git status                         # unmerged paths
grep -n '<<<<<<' rtl/alu.v tb/alu_tb.v
git diff --check                   # leftover conflict markers
bash scripts/sim.sh                # run this before you commit
git add rtl/alu.v tb/alu_tb.v
git commit --no-edit               # finish the merge
# or: git merge --continue         # may open an editor
```

Agreed opcodes after both feature branches: `100` XOR, `101` SHL, `110` SHR, `111` still reserved. Renumber the shift vectors in `tb/alu_tb.v` or the sim fails even though that file had no markers.

## Abort

```bash
git merge --abort                  # back to the pre-merge commit
git reset --hard HEAD              # only if abort cannot reset, discards uncommitted edits
```

`fatal: There is no merge to abort (MERGE_HEAD missing).` means no merge is in progress.

## Stash (local only, not pushed)

```bash
git stash push -m "wip: message"
git stash push -u -m "wip: include untracked"
git stash list
git stash pop                      # apply and drop if clean
git stash apply                    # apply and keep the entry
git stash drop
```

`No local changes to save` — clean tree. `needs merge` — finish or abort the merge first.

## Tags

```bash
git tag                            # list
git tag -n9                        # list with annotation
git tag <name>                     # lightweight
git tag -a <name> -m "message"     # annotated
git show v0.1
git cat-file -t v0.1               # tag = annotated, commit = lightweight
git describe                       # nearest annotated tag
git switch --detach v0.1           # look, do not commit
git switch main
git tag -d <local-name>            # local delete only

git push origin <tag>              # one tag; plain git push does not send tags
git push origin --tags             # every local tag
```

`v0.1` is the annotated ALU drop. Do not move it.

## Delete branches

```bash
git branch -d <branch>             # local, only if merged
git branch -D <branch>             # local, even if not merged
git push origin --delete <branch>  # remote you own — not this course repo
git fetch --prune                  # drop stale origin/<branch> bookmarks
```

`-d` on an unmerged branch:

```text
error: the branch '<name>' is not fully merged.
If you are sure you want to delete it, run 'git branch -D <name>'.
```

## Graph

```bash
git log --oneline --graph --decorate --all
```

`*` commit (top is newer), `|` parent link, `/` and `\` join or split. `--all` shows branches that are not ancestors of `HEAD`. `(tag: v0.1)` stays on the old commit when `main` moves.

## Simulate

```bash
bash scripts/sim.sh
echo $?                            # 0 is pass
make sim                           # if make is installed
```

Pass line: `ALL TESTS PASSED`. `$finish called` only means the sim ended.

## Lesson index

1. [Branches and switch](lessons/01-branches-and-switch.md)
2. [Listing branches](lessons/02-listing-branches.md)
3. [Fast-forward and 3-way](lessons/03-fast-forward-and-three-way.md)
4. [`--no-ff`](lessons/04-no-ff-merges.md)
5. [Conflicts](lessons/05-merge-conflicts.md)
6. [Abort](lessons/06-abort-a-merge.md)
7. [Stash](lessons/07-stash.md)
8. [Tags](lessons/08-tags.md)
9. [Deleting branches](lessons/09-deleting-branches.md)
10. [Graph and naming](lessons/10-history-graph-and-naming.md)

Guided lab: [EXERCISES.md](EXERCISES.md).
