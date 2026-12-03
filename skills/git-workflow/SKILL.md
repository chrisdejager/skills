---
name: git-workflow
description: How branches and pull requests are named, started and merged — one branch per pull request named after the plan or topic, started from the latest main, merged with a merge commit (never squashed), stacked pull requests merged forward and never rebased. Use when creating a branch, opening, stacking or merging a pull request, or fixing an earlier branch in a stack.
license: MIT
---

# Git Workflow

- **One branch per pull request**, started from the latest `main`. After its pull request is merged, the next piece of work gets a new branch.
- **Named after what it builds**: `<plan>/<NN>-<slice-name>` for a slice of a plan (`phase-1-tree/07-subitems`), `<plan>/<NN>-<MM>` for small slices that belong in one pull request, `<plan>` for a plan without slices, `harness/<topic>` for work on the way of working itself (agent instructions, skills, hooks), `deps/<topic>` for a package update outside a plan (`deps/twig-3.31`). This naming also applies when a tool proposes a branch name of its own.
- **Merged with a merge commit**, not squashed. Why: the branch name lands in the merge message and the small step commits stay, so `git log --first-parent main` reads as one line per pull request while `blame` and `bisect` still reach the step that changed a line.
- **Small, ordered commits.** Each message says why, what changed, and how it was proven.

## Stacked pull requests

When work comes in parts that each need their own review:

- Each branch starts from the previous one, and its pull request targets that branch, so every pull request shows one part.
- A fix on an earlier part is a new commit on its branch, merged forward (`git merge`, never a rebase) into the branches after it. Why: a rebase rewrites commits that later branches and reviews already point to.
- Merge bottom-up with a merge commit and delete the merged branch, so the next pull request retargets to `main`.
