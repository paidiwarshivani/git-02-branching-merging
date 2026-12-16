# 8. Tags

A tag is a name for one commit. A branch moves when you commit. A tag stays. This repository has an annotated tag, `v0.1`, on the commit that finished the ADD/SUB/AND/OR testbench. The lessons were committed after that, so `v0.1` is behind the tip of `main`.

There are two kinds of tag.

| | Lightweight | Annotated |
| --- | --- | --- |
| Create | `git tag <name>` | `git tag -a <name> -m "..."` |
| What it is | A name that points straight at a commit | Its own object: tagger, date, message, and the commit it points at |
| `git cat-file -t <name>` | `commit` | `tag` |
| What teams use for a release | Rarely | Yes |

`v0.1` is annotated. Its message is `v0.1: 8-bit ALU with ADD, SUB, AND, and OR`.

## Commands

```bash
git tag
git tag -n9
git show v0.1
git cat-file -t v0.1
git describe
git switch --detach v0.1
git switch main
```

`git tag -n9` prints up to nine lines of the annotation under each tag.

`git describe` prints the nearest annotated tag. On the `v0.1` commit it prints `v0.1`. On later commits it prints `v0.1-<count>-g<hash>`: how many commits you are past the tag, and a short hash of `HEAD`. `git describe` ignores lightweight tags unless you pass `--tags`.

Create a local lightweight tag and compare. This does not move `v0.1`.

```bash
git tag v0.1-local
git cat-file -t v0.1
git cat-file -t v0.1-local
git tag -d v0.1-local
```

`git tag -d` deletes a tag **in your clone only**.

## Looking at a tag checks out a detached HEAD

A tag is not a branch. `git switch v0.1` refuses:

```text
fatal: a branch is expected, got tag 'v0.1'
hint: If you want to detach HEAD at the commit, try again with the --detach option.
```

`git switch --detach v0.1` and `git checkout v0.1` both put you in detached HEAD. `git status` then starts with:

```text
HEAD detached at v0.1
```

`git checkout v0.1` also prints a note that you are in 'detached HEAD' state, and shows `git switch -c <new-branch-name>` as the way to keep any commit you make there.

You can look at the RTL drop. Do not commit while detached. A commit made there is on no branch, and it is easy to lose. Come back with:

```bash
git switch main
```

If you did mean to keep a commit, the hint in the checkout note is the way: `git switch -c <new-name>` before you leave.

The files at `v0.1` are the ALU, the testbench, the Makefile, and `.gitignore`. The lessons are not in that commit. `EXERCISES.md` will be missing until you switch back to `main`. That surprises people the first time. It is the tag doing its job.

## Pushing tags

`git push` does **not** push tags.

Push one tag:

```bash
git push origin v0.1
```

Push every tag in your clone:

```bash
git push origin --tags
```

Prefer the single-tag form. `--tags` publishes every local tag, including ones you created as experiments.

`v0.1` is already on this remote. A normal clone downloads it, because it points at a commit on `main`. Do not try to move `v0.1` onto a newer commit, and do not push tags to this shared repository. Moving a tag other people have fetched is a real mess: their clone keeps the old commit under the same name until they force an update. Release tags stay put. A new drop gets a new name (`v0.2`), which you will see again with semantic versions in git-05.

## Try it

```bash
git tag -n9
git show v0.1
git cat-file -t v0.1
git describe
git switch --detach v0.1
git status
ls lessons
git switch main
git tag v0.1-local
git cat-file -t v0.1-local
git tag -d v0.1-local
```

`ls lessons` while detached fails or shows nothing, because that directory was added after the tag. After `git switch main`, `ls lessons` works again. `git cat-file -t v0.1` prints `tag`. `git cat-file -t v0.1-local` prints `commit` before you delete it.

## Common mistakes

- Treating `v0.1` like a branch and committing on it. You were detached. The commit is not on `main`.
- Expecting `git push` to publish a tag. It does not. Push the tag by name.
- Reusing a release tag name for a different commit. Make a new tag.
- Deleting `v0.1` locally with `git tag -d v0.1` and thinking you deleted it on GitHub. `-d` is local. The remote tag stays. (Do not delete `v0.1` even locally. You want it for `git describe` and for this lesson.)

## In a real company

An annotated tag is the drop name you hand to the next group: FPGA build, physical design, or a silicon bring-up. The message says what the drop contains. Lightweight tags are personal bookmarks (`before-the-meeting`) and usually stay on your machine. The release tag is annotated, it is pushed on purpose (`git push origin v1.2.0`), and nobody moves it. If the drop is bad, you tag `v1.2.1`. You do not slide `v1.2.0` to a different commit after other people have built from it.

[Lesson 7](07-stash.md) · [Lesson 9: Deleting branches](09-deleting-branches.md)
