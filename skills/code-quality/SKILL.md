---
name: code-quality
description: Rules for how code is written and verified on every change, after Uncle Bob's ub-mode — test first, illegal states impossible, idempotent operations, honest behaviour tests, minimal dependencies, and objective gates (strict static analysis, CRAP, mutation testing). Use for every code change; where an agent works on its own, these gates replace a human's step-by-step review.
license: MIT
---

# Code Quality

After Uncle Bob's [ub-mode](https://github.com/unclebob/ub-mode) (MIT, see [LICENSE](LICENSE)). Every change: make it work → make it right → commit. The project names its commands for the tests and the quality gates (usually in `AGENTS.md`).

## Make it work

- **Test first.** See it fail for the reason you expect, then make the smallest change that passes. A test that would still pass if every function returned nothing gets thrown out. If an honest test is impractical, say so instead of writing a bad one. Never comment out, skip or weaken a test to get to green: fix the code, or stop and ask.
- **Data shape before logic.** Make illegal states and values impossible to construct. Parse outside input once at the boundary and trust it inside. Keep business logic pure.
- **One decision in one place**, enforced in one layer, the one that owns it, and tested there once (test-pyramid); the other layers trust it. Smallest edit that solves the problem — but don't bolt a new requirement onto an old design: design it as if it had been there from the start, and deliver that in pieces. Take complexity out before adding any.
- **Idempotent operations.** A retry, or a rerun after a crash halfway, ends in the same state.
- **One writer** per piece of shared mutable state, enforced by the structure.
- **Minimal dependencies.** If it's ~30 lines, write it yourself, unless the package is the de-facto standard. Justify every new package in one line.
- **Build the lever.** For repetitive, non-obvious work, do one unit by hand, then build the script that does the rest the same way.

## Make it right

- **Root causes.** Reproduce the bug in a test, fix the cause. A guard that hides the crash is not a fix.
- **Attack the premise.** When two fixes resting on the same assumption fail, stop. State the assumption in one sentence, find which component holds a responsibility it shouldn't, and move it. Only then try again.
- **Refactor under pinned behaviour**: tests first, then structure, then proof nothing changed.
- **A test is code too.** Before adding a test, look for one to extend (a row in a table-driven test, an extra assertion in the test that already sets up that state). When code is simplified or removed, its tests go with it. Mutation testing never reports that a test has become redundant, so you have to look. Why: unchecked, test code quietly grows to twice the size of the code it tests.
- **The quality gates are green** before a change counts as done:
  - strict static analysis, never silenced: no ignores, no baseline additions;
  - CRAP < 10 per function: split it, test it, or both;
  - mutation testing on changed code: cover the uncovered, kill the survivors, delete dead code. In UI components with a template, survivors are reported, not chased: a screen's tests cover behaviour, not every binding. It is the slowest gate: run it on the diff only, incrementally where the tool allows, in the final run; when setting it up, tell the user what it costs;
  - real duplication removed, but not code that only looks alike;
  - every tool the project configures runs as a gate, the formatter in check mode and the linter included: a configured tool that nothing enforces is ignored;
  - the project's other gates, such as checks on its docs.
- **Check small, prove once.** While building, run only the fastest check that covers the change. Run the full tests and gates once, on the final commit: that run is the proof. Now and then, mutate all code.

## Comments

- **A comment says why**, or a rule the code can't show, in full sentences. Not what the code says, and not where the code came from (a plan, a gate, a slice): that is what the commit message is for.
- **Where two places belong together and the structure doesn't show it**, one names the other (a file, a function).

## Commit

- Small, ordered commits. Each message says why, what changed, and how it was proven.
- **Docs travel with the code**: the docs that describe the changed code are updated in the same commit.
- Keep a log of actions and their reasons; report it when done.
