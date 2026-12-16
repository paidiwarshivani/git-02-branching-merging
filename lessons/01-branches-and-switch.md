# 1. Branches and switch

A branch is a movable name for a commit. `main` is a branch. It points at the latest commit on the line you cloned. When you commit, the branch you are on moves forward to the new commit. The older commits stay where they are.

`HEAD` means "the commit I have checked out". When you are on a branch, `HEAD` points at that branch, and the branch points at a commit. `git status` starts with the branch name. Look at it before you commit. Committing on the wrong branch is the most common branch mistake.

Chip teams use a branch per change: one branch for XOR, another for the shifter, `main` left in a state that still simulates.

## Create a branch and switch to it

You are in the repository root in Git Bash.

Create a branch and stay where you are (this does not switch):

```bash
git branch experiment/hello
```

Switch to it:

```bash
git switch experiment/hello
```

Create and switch in one step. This is the form to prefer:

```bash
git switch -c experiment/hello
```

The older spelling does the same thing. You will see it in older notes and in a lot of team wikis:

```bash
git checkout -b experiment/hello
```

Switch back:

```bash
git switch main
```

`git checkout main` still switches branches. `git checkout` also restores files, which is why Git added `git switch` for branches and `git restore` for files. Both switch commands work. This course uses `git switch` for moving between branches.

If the branch already exists, drop the `-c` / `-b`:

```bash
git switch experiment/hello
```

## Expected output

Creating and switching:

```text
Switched to a new branch 'experiment/hello'
```

`git checkout -b` prints the same line.

Switching back to a branch that tracks `origin/main`, before you have any local commits of your own:

```text
Switched to branch 'main'
Your branch is up to date with 'origin/main'.
```

After you have local commits, Git adds a line that you are ahead of `origin/main`. Leave those commits local. Do not push them to this shared repository.

If you try to create a branch that is already there:

```text
fatal: a branch named 'experiment/hello' already exists
```

Switch to it instead of creating it again.

## Try it

From `main`:

```bash
git switch -c experiment/hello
echo "branch practice" > scratch-note.txt
git add scratch-note.txt
git commit -m "Add a scratch note on a new branch"
git switch main
ls scratch-note.txt
```

`ls` should say the file is not there. The commit is on `experiment/hello`. `main` did not move.

```bash
git switch experiment/hello
ls scratch-note.txt
git switch main
```

The file is back on that branch. Leave `experiment/hello` in place. Lesson 9 deletes it. Stay on `main` when you finish.

## Common mistakes

- Committing on `main` when you meant to be on the feature branch. Read the first line of `git status`, or the branch name in the Git Bash prompt, before `git commit`.
- Using `git branch experiment/hello` and then editing files without switching. `git branch` only creates the name. Until you `git switch`, your edits are still on the old branch.
- Creating `experiment/hello` twice. The second `git switch -c` fails because the name exists.
- Putting a space in a branch name. Use a hyphen: `experiment/hello`, not `experiment/hello world`.

## In a real company

An RTL change gets its own branch, named after the change (`feature/add-xor`), not after the person (`alex` or `wip`). `main` stays simulatable. You commit the ALU work on the feature branch, run the testbench there, and only then merge. Reviewers look at that branch. Pull requests, which are how a team reviews the branch before it joins `main`, are the next repository in this series.

[Lesson 2: Listing branches](02-listing-branches.md)
