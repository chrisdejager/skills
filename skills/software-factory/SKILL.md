---
name: software-factory
description: A 4-gate feature workflow (after Dex Horthy) — Product, Architecture, Program Design, Vertical Slices — with the user's explicit approval at every gate before implementation code exists, then the slices built in guided or autopilot mode. Use when starting a new feature, a new project, or any change across several files. Not for trivial tweaks like renames, copy changes or one-line config edits.
license: MIT
---

# Software Factory

Make the important decisions before code exists, where changing them costs a sentence. Four gates, in order; each needs explicit approval ("approve", "yes", "continue" — anything else means revise and ask again). No implementation code before the slice plan is approved.

Run them for a real feature: several files, a new endpoint, table or screen, or a diff of roughly 100+ lines. Skip them for trivial tweaks, throwaway code, or when the user says so. If in doubt, ask once.

This workflow says when code is built, reviewed and proven, not how: the project's rules for code, tests and quality gates, and the commands that run them, come from the project (usually its `AGENTS.md`).

## Files

`docs/plans/<feature>/`: `00-status.md` (gate approvals, mode, slice checklist, assumptions and open questions, a *Resume here* line), `01-product.md` + `mockups/`, `02-architecture.md`, `03-program-design.md`, `04-slices.md`, `slices/NN-<name>.md` (the log per slice: steps, decisions, how it was proven). Templates: [references/templates.md](references/templates.md) — read it before writing a gate doc or a new status file.

- At session start, if `00-status.md` exists: read it and continue from the first open gate or slice. Keep it short (≤ ~60 lines); logs live in `slices/`.
- **`00-status.md` in a pull request describes the state after it merges**: "slice 11 done; next: …", never its review state ("on branch X", "in review"); the open pull request shows that. Why: otherwise the status is wrong the moment it merges and needs a commit straight after.
- Nothing decided may live only in chat. At every gate and slice boundary the docs are complete enough for a fresh session.
- **Plan files freeze on approval.** An approved gate doc is the record of what was decided, not edited to match the code; a changed *decision* reopens its gate. Per slice only `docs/architecture.md` and the slice log change; the log notes any deviation from Gate 3.
- **`docs/architecture.md` holds the current state of the system**: the diagrams from Gates 2 and 3, brought over when the first slice changes that part of the code and kept up to date by every slice. The next phase's Gate 2 starts from it and from the code, not from an old plan.

## Gates

At each gate: write the doc, summarize the decisions in at most ~10 bullets with the path (don't paste the whole doc into chat), and ask **"Approve Gate N, or what should change?"**. On approval, mark it `APPROVED <date>` in `00-status.md`. If a later gate shows that an approved decision is wrong: stop, fix that doc, reopen that gate.

**Before Gate 1: is the idea ready?** If the user names a product brief (usually `docs/briefs/<name>/brief.md`), the plan covers one of its phases, usually the next: Gate 1 starts from that phase and checks it against Gate 1 instead of redoing the work, and `00-status.md` and `01-product.md` name their source at the top (`Source: <path>, phase N`), so every later session finds it. If the user names none, look in `docs/briefs/` for one that fits and ask whether that is the one meant. Without a brief, state the problem, for whom, and what is out, in a few sentences. If that doesn't come out clear, say so and offer to explore first: a rough throwaway prototype or mockups in a timebox agreed with the user (an afternoon, say), a log of what was decided and why, then Gate 1 from that log. The prototype's code is thrown away: Gate 1 keeps its behaviour, not its implementation. Why: ideas get clear by making them concrete, and finding out in production code what you really wanted costs whole slices.

1. **Product** — the problem in the end user's words, a success metric (one real number and how it is measured), the announcement post, an appetite if the user names one (how much time this is worth), one plain-HTML mockup per screen, iterated until the user says "yes, that". Mockups settle what is on a screen and what it does, not its polish. If the project has a visual design doc (`docs/design.md`), the mockups follow it; a UI element it doesn't cover yet is designed with rendered options the user picks from, and added to that doc in the same gate. No tech talk: databases, schemas, endpoints, architecture and file names move to Gate 2.
2. **Architecture** — read the existing code first; never design against an imagined codebase. Fit, endpoints, data (with outlines of the queries), main flow, external dependencies (env var names only). **Design for the current phase, except one-way doors.** Later roadmap items get no design, abstraction or extension point of their own. A choice that is expensive or impossible to undo later — the data model and identities, data that cannot be fetched again, external contracts — is decided now against the roadmap (the brief's later phases, if there is a brief), in its cheapest form that keeps the road open, and listed under *One-way doors*. Why: ideas change once things get concrete, and agents tend to build the whole end goal they read in a spec; but a wrong data model or data never stored can't be refactored away. This only holds while change stays cheap: the project's tests and quality gates run from slice 1.
3. **Program design** — files, types and signatures without bodies (readable in seconds: "right" or "wrong"), main flows, test plan, and the least confident decisions, numbered.
4. **Slices** — per slice a heading, one line on what the user can do after it, and what it depends on (`depends on: 2`, or `none`):
   - slice 1: a walking skeleton — the real architecture, end to end, with as little behaviour as possible; fakes only where the tests keep using them;
   - slice 2: the real happy path;
   - then one capability per slice.

   Never horizontal. Two slices are independent when neither depends on the other and they change no code in common (shared docs such as `docs/architecture.md` don't count).

## Building the slices

The user picks the mode at Gate 4 and may switch at any slice boundary; it is recorded in `00-status.md`.

- **Guided** (default): one slice, or a step of it, at a time, small enough to review. After each: prove it works, check that `docs/architecture.md` still matches the code, check it off, ask "continue or re-steer?". Commit when the user asks.
- **Autopilot**: only when Gates 1–3 are approved and Gate 3 has a test plan. All slices are built without waiting for the user, except where *Stop and ask* says so. First check that every tool the planned proofs need works, while the user is still there.

Per slice, in this order: build it test first with fast checks → commit → independent review → fix what is clearly right → **one** full run of the tests and quality gates on the final commit, which is the proof → check it off in `00-status.md` and write the slice log.

**A small, obvious change needs no reviewer agent**: a few files, one behaviour, no new design choice (a copy or style tweak, a fix with its test, a review fix). The orchestrator reads its diff itself and says so in the pull request body. A fresh reviewer costs a whole agent run; it pays off where someone could have chosen differently, not where the diff explains itself.

**Order.** A slice starts only when the slices it depends on are done, fixes included: a slice built on code with open findings builds on its bugs. Independent slices may be built at the same time, after slices 1 and 2 have set the structure, and at most three at once: more means a longer queue for review and more merge conflicts.

- **Stop and ask** — work halts: a quality gate stays red after three honest attempts, an approved decision turns out wrong, a new dependency is needed, a slice grows far beyond its plan, or a slice the approved plan doesn't have turns out to be needed.
- **Assume and continue** — reversible, work goes on: when the spec is ambiguous on a detail, choose the industry standard, write it under *Assumptions* in `00-status.md` (what, why, what it would cost to change), and continue with slices that don't depend on it first. Ask the collected assumptions as one numbered message when nothing unblocked is left, or at the end.

How the slices are built by subagents, with stacked branches and a pull request per slice: [references/building.md](references/building.md) — read it before building the first slice.
