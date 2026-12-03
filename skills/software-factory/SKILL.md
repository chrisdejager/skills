---
name: software-factory
description: A 4-gate feature workflow (after Dex Horthy) — Product, Architecture, Program Design, Vertical Slices — with the user's explicit approval at every gate before implementation code exists, then the slices built in guided or autopilot mode. Use when starting a new feature, a new project, or any change across several files. Not for trivial tweaks like renames, copy changes or one-line config edits.
---

# Software Factory

Make the important decisions before code exists, where changing them costs a sentence. Four gates, in order; each needs explicit approval ("approve", "yes", "continue" — anything else means revise and ask again). No implementation code before the slice plan is approved.

Run them for a real feature: several files, a new endpoint, table or screen, or a diff of roughly 100+ lines. Skip them for trivial tweaks, throwaway code, or when the user says so. If in doubt, ask once.

This workflow says when code is built, reviewed and proven, not how: the project's rules for code, tests and quality gates, and the commands that run them, come from the project (usually its `AGENTS.md`).

## Files

`docs/plans/<feature>/`: `00-status.md` (gate approvals, mode, slice checklist, assumptions and open questions, notes for a fresh session), `01-product.md` + `mockups/`, `02-architecture.md`, `03-program-design.md`, `04-slices.md`, `slices/NN-<name>.md`. Templates for each: [references/templates.md](references/templates.md) — read it before writing a gate doc or a new status file.

- `00-status.md` stays short (≤ ~60 lines) with one "Resume here" line. The log per slice (steps, decisions, how it was proven) goes in `slices/NN-<name>.md`, linked from the checklist. Why: the status is read at every session start; logs only when needed.

- At session start, if `00-status.md` exists: read the folder and continue from the first open gate or slice.
- Nothing decided may live only in chat. At every gate and slice boundary the docs are complete enough for a fresh session.
- **Plan files freeze on approval.** Once a gate is approved its doc is the record of what was decided and is not edited to match the code. Per slice only two docs change: `docs/architecture.md` (text and diagrams, for every file, type, signature, endpoint or flow the slice changes) and the slice log, which notes any deviation from Gate 3. A changed *decision* still reopens its gate. Why: "as built" notes in the gate docs cost every slice an edit and make the plans hard to read; after slice 1 the code and `docs/architecture.md` are the truth.
- **The current state of the system lives in `docs/architecture.md`**: the architecture and program-design diagrams, brought over from Gates 2 and 3 when the first slice changes that part of the code, and kept up to date by every slice from then on. The next phase's Gate 2 starts from it and from the code, not from an old plan.

## Gates

At each gate: write the doc, summarize the decisions in at most ~10 bullets with the path (don't paste the whole doc into chat), and ask **"Approve Gate N, or what should change?"**. On approval, mark it `APPROVED <date>` in `00-status.md`. If a later gate shows that an approved decision is wrong: stop, fix that doc, reopen that gate.

1. **Product** — the problem in the end user's words, a success metric (one real number and how it is measured), the announcement post, one plain-HTML mockup per screen, iterated until the user says "yes, that". If the project has a visual design doc (`docs/design.md`), the mockups follow it. A UI element it doesn't cover yet is designed with rendered options the user picks from, and added to that doc in the same gate. No tech talk: databases, schemas, endpoints, architecture and file names move to Gate 2.
2. **Architecture** — read the existing code first; never design against an imagined codebase. Fit, endpoints, data (with outlines of the queries), main flow, external dependencies (env var names only). **Design for the current phase, except one-way doors.** What this phase builds gets designed; later roadmap items get no design, abstraction or extension point of their own. A choice that is expensive or impossible to undo later — the data model and identities, data that cannot be fetched again, external contracts — is decided now against the roadmap, in its cheapest form that keeps the road open, and listed under *One-way doors*; everything else is a two-way door and stays light. Why: ideas change once things get concrete, and agents tend to build the whole end goal they read in a spec (YAGNI, last responsible moment); but a wrong data model or data never stored can't be refactored away. This only holds while change stays cheap: the project's tests and quality gates run from slice 1.
3. **Program design** — files, types and signatures without bodies (readable in seconds: "right" or "wrong"), main flows, test plan, and the least confident decisions, numbered.
4. **Slices** — one line per slice. Slice 1 is a tracer bullet end to end, slice 2 the real happy path, then one capability per slice. Never horizontal.

## Branches

One branch per pull request, named after the plan folder and what it builds: `<plan>/<NN>-<slice-name>` for a slice (`phase-1-tree/07-subitems`), `<plan>/<NN>-<MM>` for small slices that belong in one pull request, `<plan>` for a plan without slices (`dev-image-ci`), `harness/<topic>` for work on the way of working itself: skills, `AGENTS.md`, agent hooks (`harness/token-budget`). `deps/<topic>` for a package update outside a plan, such as a security fix (`deps/twig-3.31`). Start it from the latest `main`; after its PR is merged, the next piece of work gets a new branch. Pull requests are merged with a **merge commit**, not squashed. Why: the branch name lands in the merge message and the small step commits stay in `main`, so `git log --first-parent main` reads as one line per slice while `blame` and `bisect` still reach the step that changed a line. This naming also applies when the agent runtime proposes a branch name of its own.

**Slices stack.** Each slice's branch starts from the previous slice's branch (the first one from the gates branch, or from `main` once the gates are merged), and its pull request targets that branch, so every pull request shows one slice. A fix on slice N is a new commit on its branch, merged forward (`git merge`, never a rebase) into N+1 and the branches after it. The user merges bottom-up with a merge commit and deletes the merged branch in GitHub, which retargets the next pull request to `main`. Gates that work on changed code (such as mutation testing) take the slice's base branch, which the brief names, so a slice does not mutate the slices below it again. Why: one pull request at the end of an autopilot run is too big to review; stacked pull requests keep the run going while each review stays one slice; and mutation testing of earlier slices again can take most of a slice's time.

## Building the slices: two modes

The mode is recorded in `00-status.md` (`Mode: guided` or `Mode: autopilot`). The user picks it at Gate 4 and may switch at any slice boundary.

**Models per role.** Which model and reasoning effort each role uses (orchestrator, `slice-builder`, `reviewer`) is the user's preference, not the project's. If the user's own instructions don't say, ask once and suggest they add it there (e.g. *Agent roles: all <model>, effort high*). The orchestrator passes it on every time it starts a subagent. Why: the role files stay the same for every runtime and every model; the choice belongs to the user and changes over time.

**In both modes: one slice, one fresh context.** The main agent only orchestrates: read `00-status.md`, hand the next open slice (or, in guided mode, its next step) to a new `slice-builder` subagent with a brief that names the plan-doc sections it needs (see *Token budget*), check its result from the report and the diff (the slice's tests honest, existing tests extended before new ones added, `docs/architecture.md` matches the code), commit, check it off. The orchestrator does not run the tests or quality gates itself: the slice-builder runs the one full run after the review fixes, and that run is the proof. Why: a re-run costs many minutes and proves nothing new. The main agent never builds a slice itself, so its own context stays small. `00-status.md`, `slices/` and git history are the only memory between slices. Why: across several slices the main context grows only by the briefs and reports, not by every file read and test run.
- **Run the slice-builder in the background**, so the user can keep talking to the orchestrator while it works: ask about the plan, the diff so far or anything else, and re-steer. The orchestrator answers what it can from the plan docs and the diff; a re-steer, or a question about why the slice-builder chose something, goes as a message to the running slice-builder, not to a new one.
- **The slice-builder's own words reach the user unchanged.** When the user asks why something was done, or the slice-builder reports a choice or a question, pass its answer on verbatim (quoted), not as a summary: the orchestrator did not make the choice.
- **One slice-builder per slice.** The next step, a re-steer and the review fixes for that slice go to the same agent, which keeps its context; the next slice gets a new one.
- **One orchestrator session per slice, too.** At every slice boundary (committed, reviewed, fixed) the orchestrator brings *Resume here* in `00-status.md` up to date and tells the user the session can be cleared; the next session starts from the status. Why: the orchestrator's own context grows with reviews, merges and side questions, and every turn re-reads it, even a short "waiting".

**Guided** (default) — one slice, or a step of it, at a time, small enough to review. After each: prove it works with the fast checks, check that `docs/architecture.md` still matches the code, check it off, ask "continue or re-steer?". The slice-builder builds only the step its brief names and then reports; it waits for the next step or the re-steer. Commit when the user asks.

**Autopilot** — only when Gates 1–3 are approved and Gate 3 has a test plan.
- One branch per slice, stacked as in *Branches* above. Build all slices without waiting for the user, except where *Stop and ask* says so.
- **Check the tools before you start.** Every tool the planned proofs need must work now (a browser tool: make one test call; the stack: start it). If one is missing, ask while the user is still there — not at the end.
- **One slice, one fresh context**, as above; the slice-builder builds the whole slice before it reports.
- Per slice: test first → pass → refactor with the fast checks, commit (why / what / how proven), the independent review below, its fixes, then **one** full run of the tests and quality gates on the final commit; then check it off in `00-status.md` and write the log in `slices/NN-<name>.md`.
- **Pushing.** Push the slice's branch after its commit and open its pull request as a draft without asking, then the independent review below; the user reviews the pull requests when it suits them. Never merge, never push another branch, never delete anything outside the change.
- **Stop and ask** — blocking, work halts: a quality gate stays red after three honest attempts (attack the premise first), an approved decision turns out wrong, a new dependency is needed, or a slice grows far beyond its plan.
- **Assume and continue** — reversible, work goes on: when the spec is ambiguous on a detail, choose the industry standard, write it under *Assumptions* in `00-status.md` (what, why, what it would cost to change), and continue — first with slices that don't depend on it. Collect these; ask them as one numbered message only when no unblocked slice is left, or at the end.
- **Slices are built one after another, never in parallel**: the next slice starts only when the previous slice's review fixes are in. Why: a slice built on code with open findings builds on its bugs, and its fixes then have to be merged into work in progress.
- **Independent review per pull request**, before the next slice starts: a fresh `reviewer` subagent that wrote none of the code reads that slice's diff (against its base branch) against Gates 1–3 and `AGENTS.md`, and lists findings — including every place where the code and `docs/architecture.md` or its diagrams no longer agree, and deviations from Gate 3 the slice log doesn't note. Fixes that are clearly right go to that slice's own slice-builder, land on its branch and are merged forward; the rest goes in the pull request body. Then the one full run on the final commit, and mark the pull request ready.
- **Each pull request body** is that slice's report: the log, the assumptions made, deviations from Gate 3, the full run (green, on which commit), anything the quality gates report without failing (such as surviving mutants in screen components, one short line per file), review findings, and a reading order for the diff (domain → application → UI → tests). At the end of the run, list the pull requests in merge order in chat.

## Token budget

Every model call re-reads the whole context, and every new agent starts with a large fixed context (tool definitions, skill list) before it reads anything. Measured on real slices, the number of calls drove the cost far more than the size of command output. So:

- **Command output: only what you need.** Tests and gates: the failures, warnings and the summary line with the counts (pipe through `tail`, or grep for `FAIL|Error|Warning|Tests:|score`). Once per slice, read the full summary to check that the tests you meant to run did run (compare the counts with the previous run). A long error: save the full output to a file and read only the relevant part; never let a stack trace or a page of HTML flood the context.
- **Read targeted.** `grep -n` the headings or terms first, then read only those line ranges; never `cat` a whole plan doc. A brief for a subagent names the sections and files it needs.
- **Fewer calls.** Batch independent reads and commands in one call. Don't re-read a file you just wrote. In the red-green loop run the narrowest test (one file or filter); run the full suite and gates once per step, not after every edit. Changing files with a script through the shell is fine when it saves calls.
- **Roles, not models.** This skill names agent roles (`slice-builder`, `reviewer`). Each role is defined once, for any agent runtime, in this skill's [agents/](agents/) folder: a name, a description and the instructions, nothing runtime-specific. Install them where the runtime looks for subagents; the model per role is the user's choice (see *Models per role*). So the workflow does not change when the model or the runtime does.
- **Fewer fresh agents.** One subagent per slice; send review fixes back to that same agent instead of starting a new one. The independent reviewer gets the diff and the named doc sections, not the whole plan folder.

## Durable context

Offer an ADR for a decision that outlives the feature, and record what lives outside the repo (env var names, accounts, dashboards), where the project keeps its docs.
