# 4. Merge with --no-ff

A fast-forward does not create a commit, so the graph does not show where a feature started and ended. Many teams want that boundary visible. `git merge --no-ff <branch>` creates a merge commit even when Git could have fast-forwarded.

```text
after git merge --no-ff feature/try-no-ff

main
 |
 C     "Merge branch 'feature/try-no-ff'"
 |\
 A B
 |/
 ...
```

`C` has two parents: the old tip of `main`, and the tip of the feature branch. `git log --graph` draws that as a bubble. The feature commits stay grouped under the bubble.

`--no-ff` does not change how conflicts work. It only changes the "we could have fast-forwarded" case. If the histories have already diverged, a normal `git merge` creates a merge commit too. You do not need `--no-ff` for that.

## Commands

Make a tiny local branch, one commit ahead of `main`, then merge it both ways in your head: a plain merge would fast-forward, `--no-ff` will not.

```bash
git switch main
git switch -c feature/try-no-ff
echo "practice merge commit" > notes/no-ff-practice.txt
git add notes/no-ff-practice.txt
git commit -m "Add a note to practice --no-ff"
git switch main
git merge --no-ff --no-edit feature/try-no-ff
git log --oneline --graph --decorate -6
```

`--no-edit` keeps Git's default merge message and does not open an editor.

`--no-ff` and `--ff-only` are opposites. `--ff-only` refuses to merge unless a fast-forward is possible. `--no-ff` refuses to fast-forward, and makes a merge commit instead.

## Expected output

```text
Merge made by the 'ort' strategy.
 notes/no-ff-practice.txt | 1 +
 1 file changed, 1 insertion(+)
 create mode 100644 notes/no-ff-practice.txt
```

Git older than 2.34 prints `recursive` instead of `ort`. The merge is the same.

The graph shows a merge commit whose subject is:

```text
Merge branch 'feature/try-no-ff'
```

and, next to it, your note commit on the side.

If vim opens, Git is asking you to confirm the message. Type `:wq` and press Enter to save and quit, or quit with `:q!` and re-run the merge with `--no-edit`. You can point Git at Notepad on your machine with `git config --global core.editor notepad`. That setting is yours. It is not stored in this repository.

## Try it

Run the commands above. Then:

```bash
git log --oneline --graph --decorate -6
```

You should see two parents on the newest commit. `notes/no-ff-practice.txt` is now on `main`.

This branch is local practice. Do not push it.

## Common mistakes

- Using `--no-ff` and expecting no merge commit. The flag's job is to create that commit.
- Using `--no-ff` to resolve a conflict. It does not. Conflicts are lesson 5.
- Forgetting `--no-edit` and getting stuck in vim. `:wq` saves the default message. The message Git prepared is fine for this exercise.

## In a real company

Some teams merge feature branches with `--no-ff` (or with a "merge commit" button on a pull request) so `git log --graph` shows "this bubble was the shifter change". Other teams keep a straight line and only fast-forward. Both are real. This course uses merge commits so you can see the join. git-03 is where a pull request performs this merge after review. git-04 is where you will compare rebase with merge. For RTL, the rule that matters either way: do not land the branch while `bash scripts/sim.sh` is failing.

[Lesson 3](03-fast-forward-and-three-way.md) · [Lesson 5: Merge conflicts](05-merge-conflicts.md)
