# 10. History graph and branch names

`git log` walks parent commits. `--graph` draws that walk. `--oneline` is one line per commit. `--decorate` prints the branch and tag names on the commit they point at. `--all` includes branches you are not standing on.

Without `--all`, a feature branch that is not yet merged is invisible, because those commits are not ancestors of `HEAD`.

## Commands

```bash
git log --oneline --graph --decorate --all
```

A shorter page:

```bash
git log --oneline --graph --decorate --all -20
```

Recent Git also prints decoration when the output goes to a terminal. Keep `--decorate` in the command so a redirect or an older setting still shows the names.

## How to read it

Before you merge anything, the shape of **this** repository is:

```text
* <hash> (docs/opcode-map) Document the v0.1 opcode map
* <hash> (HEAD -> main, origin/main) <newest lesson commit>
* <hash> <earlier lesson commits>
| * <hash> (feature/add-shift) Add logical shift left and right
|/
| * <hash> (feature/add-xor) Add XOR as opcode 3'b100
|/
* <hash> (tag: v0.1) Test AND, OR, and a reserved opcode
* <hash> Add AND and OR to the ALU
* ...
* <hash> Initial commit
```

The two feature lines can swap places. The subjects will not.

- `*` is a commit. Newer commits are at the top.
- `|` continues a parent link downward.
- `/` and `\` are where history splits or joins.
- `HEAD -> main` is the branch you have checked out.
- `(tag: v0.1)` sits on the testbench commit, not on `HEAD`. The tag did not move when the lessons were added.
- `docs/opcode-map` is one commit above `main` until you fast-forward. After that fast-forward, `main` and `docs/opcode-map` share the top commit and the graph is a straight line again at the top.
- `feature/add-xor` and `feature/add-shift` both grow out of the `v0.1` commit. They do not contain the lesson commits. That is why merging either one into `main` is a 3-way merge, not a fast-forward.

After you merge XOR and then the shift branch, a new merge commit sits at the top with two parents. One parent is the previous `main`. The other is `feature/add-shift`. Below that is the earlier merge of `feature/add-xor`.

A `Co-authored-by` line in `git show` is a trailer on the commit message. It names a second person. It is not a branch and not a second parent. Second parents are what `--graph` draws.

## Branch names in a team

This repository uses a pattern you will see on a lot of engineering teams:

| Prefix | Use | Example in this repo |
| --- | --- | --- |
| `feature/` | A new behavior | `feature/add-xor`, `feature/add-shift` |
| `fix/` | A defect | `fix/borrow-flag` (you might create this yourself; it is not preloaded) |
| `docs/` | Documentation only, no RTL | `docs/opcode-map` |

Rules that keep the list readable:

- Lowercase, hyphens, no spaces: `feature/add-xor`.
- One branch, one purpose. The XOR branch does not also sneak in the shifter.
- The name says what the change is. `feature/add-xor` does. `shivani`, `test`, `wip`, and `final-final` do not.
- Many teams put a ticket id in the name: `feature/CHIP-142-add-xor`. Use the id your tracker actually has. Do not invent one.
- Some teams also use `release/` and `hotfix/`. You will compare that git-flow naming with trunk-based development in [git-05-org-workflow](https://github.com/paidiwarshivani/git-05-org-workflow). You do not need those prefixes to finish this repo.

`experiment/` in the lessons is a local scratch prefix for this course. It is not a team prefix to push.

## Try it

```bash
git log --oneline --graph --decorate --all
```

Find these four names: `main`, `v0.1`, `feature/add-xor`, `feature/add-shift`. If you have not merged `docs/opcode-map` yet, find that fifth name one commit above `main`.

Then run the same command without `--all` and notice which of those names disappear.

## Common mistakes

- Reading the graph from the bottom as "newer". The top is newer.
- Forgetting `--all` and concluding the feature branches were lost. They are still there. `git branch -a` lists them.
- Naming a long-lived branch after yourself and parking every ECO on it. The merge gets harder every week, and nobody else can tell what the branch is for.

## In a real company

The graph is how you answer "did the shifter land before or after the XOR change, and was it a merge commit?" during a debug. Branch names are how CI, reviewers, and the person on call find the right line. A team writes the pattern down (often in the repository README or the contributing guide) and sticks to it. The next repository adds pull-request templates and commit conventions on top of these names. The names you practiced here are the ones those reviews will show in the branch dropdown.

[Lesson 9](09-deleting-branches.md) · [Exercises](../EXERCISES.md)
