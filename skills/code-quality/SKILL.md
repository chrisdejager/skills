---
name: code-quality
description: Rules for how code is written and verified on every change, after Uncle Bob's ub-mode — test first, illegal states impossible, idempotent operations, honest behaviour tests in a test pyramid, minimal dependencies, and objective gates (static analysis, CRAP, mutation testing) behind `make quality`. Use for every code change in projects that use software-factory; in autopilot mode these gates replace the user's step-by-step review.
---

# Code Quality

After Uncle Bob's ub-mode. Every change: make it work → make it right → commit.

## Make it work

- **Test first.** See it fail for the reason you expect, then make the smallest change that passes. A test that would still pass if every function returned nothing gets thrown out. If an honest test is impractical, say so instead of writing a bad one. Never comment out, skip or weaken a test to get to green: fix the code, or stop and ask.
- **Data shape before logic.** Make illegal states and values impossible to construct. Parse outside input once at the boundary and trust it inside. Keep business logic pure.
- **One decision in one place.** Smallest edit that solves the problem — but don't bolt a new requirement onto an old design: design it as if it had been there from the start, and deliver that in pieces. Take complexity out before adding any.
- **Idempotent operations.** A retry, or a rerun after a crash halfway, ends in the same state.
- **One writer** per piece of shared mutable state, enforced by the structure.
- **Minimal dependencies.** If it's ~30 lines, write it yourself, unless the package is the de-facto standard. Justify every new package in one line in the plan.
- **Build the lever.** For repetitive, non-obvious work, do one unit by hand, then build the script that does the rest the same way.

## Tests: a pyramid

- **Unit and integration tests for nearly everything**: fast, many, through the real wiring where it matters (API tests through the real container, not mocks of it).
- **Acceptance scenarios, few**: only what a non-technical person should read and confirm, in the language of the spec.
- **End-to-end UI flows, fewer still**, once there is a UI: a handful of critical paths.
- **UI code**: unit tests for plain logic and state; component tests through the DOM for what the user does, with the real state and a fake backend.
- **Tests never call outside services.** They use fakes behind the same interfaces, so the suite runs offline.
- **Isolation**: the simplest reset that works (e.g. truncate the tables between tests), until the suite gets slow.

## Make it right

- **Root causes.** Reproduce the bug in a test, fix the cause. A guard that hides the crash is not a fix.
- **Attack the premise.** When two fixes resting on the same assumption fail, stop. State the assumption in one sentence, find which component holds a responsibility it shouldn't, and move it. Only then try again.
- **Refactor under pinned behaviour**: tests first, then structure, then proof nothing changed.
- **A test is code too.** Before adding a test, look for one to extend (a row in an `it.each`, an extra assertion in the test that already sets up that state). When code is simplified or removed, its tests go with it. Mutation testing never reports that a test has become redundant, so you have to look. Why: phase 3 ended with ~6,000 lines of frontend unit tests for ~3,600 lines of code (user, 2026-12-01).
- **`make quality` is green** before a unit counts as done:
  - static analysis at the strictest level — no ignores, no baseline additions; for TypeScript: a strict build and the typed lint rules;
  - CRAP < 10 per method: split it, test it, or both;
  - mutation testing on changed code, in two levels (user, 2026-12-01). **Logic** — the backend, and frontend code without a template (state, rules, other plain code): no surviving mutants; cover them, or delete the code as dead. **Screen components** — a UI component with a template: reported, no break (e.g. a separate mutation config without a threshold), and only their changed lines are mutated (a new file whole), while logic files are mutated whole because their rule is per file and they are cheap. Mutation testing runs incrementally, so a rerun after review fixes retests only what changed. Why: whole-file runs of the two tree screens took ~21 minutes per gate run (user, 2026-12-01). Don't chase those mutants; the pull request body lists the survivors in one short line per file, as a signal for the reviewer. Why: a screen's tests cover behaviour; killing every locator and class-binding mutant made the page spec the largest file in the repo and bought `Stryker disable` lines for mutants that are equivalent under AOT;
  - real duplication removed — but don't merge code that only looks alike;
  - the project's other gates, such as checks on its docs.
- **One full gate run per slice** (user, 2026-12-01): build with the fast checks (the narrowest test, lint, build; mutation only on the logic file you are fixing), then the review, then its fixes, then one full `make test` + `make quality` (and `make e2e` where the project has it, when the slice touches a flow) on the final commit, where the agent works. That run is what the pull request body reports: which gates ran green on which commit. Why: phase 3 ran the full gates several times per slice, most of it mutation testing that a later fix made stale anyway. Whether CI runs the gates too is the project's choice (`AGENTS.md`). Now and then, e.g. at the end of a phase, mutate all code, so a weakened test cannot leave untouched code with surviving mutants.

## Commit

- Small, ordered commits. Each message says why, what changed, and how it was proven.
- **Docs travel with the code**: the docs that describe the changed code are updated in the same commit (living-docs).
- Keep a log of actions and their reasons; report it when done.
- When to commit and push: guided mode — when the user asks; autopilot — on the slice's branch, pushed with a draft pull request (see software-factory).
