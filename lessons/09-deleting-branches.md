# 9. Deleting branches

Deleting a branch deletes the **name**. The commits stay as long as some other name can still reach them: another branch, a tag, or the branch you merged into. After a merge to `main`, deleting the feature branch is normal cleanup. The merge commit still has those commits as a parent, so they remain in `git log`.

There are three different deletes:

| You want to delete | Command |
| --- | --- |
| A local branch whose commits are already on the branch you have checked out | `git branch -d <name>` |
| A local branch even if it is not merged | `git branch -D <name>` |
| A branch on a remote you are allowed to update | `git push origin --delete <name>` |

`-D` is a capital D. It does not ask a second time.

After a remote delete, your clone can still show `origin/<name>` until you prune:

```bash
git fetch --prune
```

That updates remote-tracking bookmarks and removes ones the server no longer has. It does not delete your local branches.

## Commands

Safe local delete, after a merge, while you are on `main`:

```bash
git branch -d feature/try-no-ff
```

If the branch is not merged, `-d` stops. This is the message from Git 2.43, and current Git for Windows prints the same:

```text
error: the branch 'experiment/throwaway' is not fully merged.
If you are sure you want to delete it, run 'git branch -D experiment/throwaway'.
```

Only then, if you mean to throw those commits away:

```bash
git branch -D experiment/throwaway
```

Expected when it works:

```text
Deleted branch experiment/throwaway (was <hash>).
```

Remote delete, **on a repository you own**, not on this one:

```bash
git push origin --delete experiment/throwaway
git fetch --prune
```

Do not run that against `paidiwarshivani/git-02-branching-merging`. Do not delete `main`, `feature/add-xor`, `feature/add-shift`, or `docs/opcode-map` on this remote. Those are the exercise. If you do not have permission, GitHub rejects the push. That rejection is what you want here.

You cannot delete the branch you are currently on. Switch to `main` first.

## Try it

Delete the scratch branch from lesson 1 if it is still around. It was never merged, so `-d` refuses and `-D` removes it:

```bash
git switch main
git branch -d experiment/hello
git branch -D experiment/hello
```

If Git says the branch was not found, you already deleted it or never created it. Make a fresh one so you can see both answers:

```bash
git switch -c experiment/throwaway
echo "throwaway" > throwaway.txt
git add throwaway.txt
git commit -m "Throwaway commit"
git switch main
git branch -d experiment/throwaway
git branch -D experiment/throwaway
git branch
```

`-d` prints the "not fully merged" error. `-D` prints `Deleted branch experiment/throwaway`. `git branch` no longer lists it.

If lesson 4's `feature/try-no-ff` is already merged into your local `main`:

```bash
git branch -d feature/try-no-ff
```

That one should succeed without `-D`, because the commits are on `main`.

Leave the three practice branches in place.

## Common mistakes

- Using `-D` because `-d` complained, without reading the complaint. The complaint means those commits are not on your current branch. If the branch was the only copy of a week's RTL, `-D` drops the name that made it easy to find.
- Deleting the local branch and assuming the remote one is gone. `git branch -d` is local. The remote branch remains until `git push origin --delete`.
- Deleting the remote branch and still seeing `origin/feature/old` in `git branch -r`. Run `git fetch --prune`.
- Deleting `main`. Don't. Switch to another branch first, and even then, don't delete `main` on a shared repo.

## In a real company

After a feature is merged, the author deletes the remote feature branch. GitHub can do that with a button on the merged pull request ("Delete branch"). The local cleanup is `git branch -d` and `git fetch --prune`. The commits are still on `main`, so CI history and `git blame` still see them. Deleting an **unmerged** remote branch is how work disappears for the rest of the team. Do that only when the branch was a mistaken push and you have agreed the commits should go. Force-pushing the branch away is a different, riskier operation. It is covered in git-04 as `--force-with-lease`, and it is not this lesson.

[Lesson 8](08-tags.md) · [Lesson 10: Graph and naming](10-history-graph-and-naming.md)
