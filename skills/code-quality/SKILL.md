---
name: code-quality
description: Rules for how code is written and verified on every change, after Uncle Bob's ub-mode — test first, illegal states impossible, idempotent operations, honest behaviour tests in a test pyramid, minimal dependencies, and objective gates (strict static analysis, CRAP, mutation testing). Use for every code change; where an agent works on its own, these gates replace a human's step-by-step review.
---

# Code Quality

After Uncle Bob's ub-mode. Every change: make it work → make it right → commit. The project names its commands for the tests and the quality gates (usually in `AGENTS.md`).

## Make it work

- **Test first.** See it fail for the reason you expect, then make the smallest change that passes. A test that would still pass if every function returned nothing gets thrown out. If an honest test is impractical, say so instead of writing a bad one. Never comment out, skip or weaken a test to get to green: fix the code, or stop and ask.
- **Data shape before logic.** Make illegal states and values impossible to construct. Parse outside input once at the boundary and trust it inside. Keep business logic pure.
- **One decision in one place.** Smallest edit that solves the problem — but don't bolt a new requirement onto an old design: design it as if it had been there from the start, and deliver that in pieces. Take complexity out before adding any.
- **Idempotent operations.** A retry, or a rerun after a crash halfway, ends in the same state.
- **One writer** per piece of shared mutable state, enforced by the structure.
- **Minimal dependencies.** If it's ~30 lines, write it yourself, unless the package is the de-facto standard. Justify every new package in one line.
- **Build the lever.** For repetitive, non-obvious work, do one unit by hand, then build the script that does the rest the same way.

## Tests: a pyramid

From many and fast to few and slow:

- **Unit tests, the most**: one unit on its own, no I/O.
- **Sociable unit tests, where it matters**: a group of units working together (a use case with its domain objects), still in memory, with fakes only at the edge.
- **Integration tests, fewer**: real infrastructure (the database with fixtures, HTTP through the real application), for what only shows up there: mapping, queries, wiring, serialization.
- **Acceptance scenarios, few**: only what a non-technical person should read and confirm, in the language of the spec. They are defined by who reads them, not by a level: run them at the lowest level that proves the behaviour.
- **End-to-end flows, the fewest**, once there is a UI: through the real UI, a handful of critical paths.
- **UI code**: unit tests for plain logic and state; component tests through the DOM for what the user does, with the real state and a fake backend.
- **Tests never call outside services.** They use fakes behind the same interfaces, so the suite runs offline.
- **Isolation**: the simplest reset that works (e.g. truncate the tables between tests), until the suite gets slow.

## Make it right

- **Root causes.** Reproduce the bug in a test, fix the cause. A guard that hides the crash is not a fix.
- **Attack the premise.** When two fixes resting on the same assumption fail, stop. State the assumption in one sentence, find which component holds a responsibility it shouldn't, and move it. Only then try again.
- **Refactor under pinned behaviour**: tests first, then structure, then proof nothing changed.
- **A test is code too.** Before adding a test, look for one to extend (a row in a table-driven test, an extra assertion in the test that already sets up that state). When code is simplified or removed, its tests go with it. Mutation testing never reports that a test has become redundant, so you have to look. Why: unchecked, test code quietly grows to twice the size of the code it tests.
- **The quality gates are green** before a change counts as done:
  - static analysis at the strictest level — no ignores, no baseline additions; for typed languages, a strict build and the type-aware lint rules;
  - CRAP < 10 per method: split it, test it, or both;
  - mutation testing on changed code, in two levels. **Logic** — backend code, and UI code without a template (state, rules, other plain code): no surviving mutants; cover them, or delete the code as dead. Logic files are mutated whole: the rule is per file and they are cheap. **Screen components** — UI components with a template: only their changed lines are mutated (a new file whole), and survivors are reported, not a gate (e.g. a separate mutation config without a threshold). Don't chase them; list them in one short line per file for the reviewer. Why: a screen's tests cover behaviour; killing every locator and class-binding mutant makes the screen's test the largest file in the repo and buys suppression comments for equivalent mutants, while whole-file runs on screens take many minutes per run;
  - real duplication removed — but don't merge code that only looks alike;
  - the project's other gates, such as checks on its docs.
- **Fast checks while building, the full gates once.** While building: the narrowest test, lint, build, and mutation only on the logic file you are fixing. The full test suite and all quality gates run once, on the final commit of a change (after its review fixes), and that run is the proof the change reports: which gates ran green on which commit. Mutation testing runs incrementally, so a rerun retests only what changed. Why: full gates are slow, mostly mutation testing, and a later fix makes an earlier full run stale anyway. Now and then mutate all code, so a weakened test cannot leave untouched code with surviving mutants.

## Commit

- Small, ordered commits. Each message says why, what changed, and how it was proven.
- **Docs travel with the code**: the docs that describe the changed code are updated in the same commit.
- Keep a log of actions and their reasons; report it when done.
