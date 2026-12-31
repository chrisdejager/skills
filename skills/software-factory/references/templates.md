# Templates

One template per file in `docs/plans/<feature>/`. Keep the headings, so every plan reads the same; leave a
section out only with a reason ("no UI", "none"). Sections marked *(if relevant)* are optional.

## `00-status.md` — read at every session start, so keep it short (≤ ~60 lines)

```markdown
# Status: <feature>

- Gate 1 — Product: pending | in progress | APPROVED <date>
- Gate 2 — Architecture: pending | in progress | APPROVED <date>
- Gate 3 — Program Design: pending | in progress | APPROVED <date>
- Gate 4 — Slice plan: pending | in progress | APPROVED <date>

Mode: guided | autopilot (<since when, scope, branch>)

## Resume here
<one or two lines: the next step, and anything to ask the user first; true once this branch merges, so no "on branch X" or "in review">

## Slices
Plan per slice in `04-slices.md`; the log per slice in `slices/`.

- [ ] 1. <name> — `slices/01-<name>.md`
- [ ] 2. <name>

## Assumptions and open questions
- <what, why, what it would cost to change> — or "None open."

## Notes for a fresh session
- <what was decided in chat that a new session must know: way of working, preferences, constraints>
```

## `slices/NN-<name>.md` — the log of one slice

```markdown
# Slice N — <name>

Log of the steps, decisions and proofs. The checklist lives in `../00-status.md`.

- [x] Na. <step> — done <date>: <what was built>. Decisions: <...>. Proven: <command and result, honesty check>.
- [ ] Nb. <step>

Decisions for slice N:
1. <decision> — <why; alternative rejected>
```

## `01-product.md` — Gate 1, no tech talk

```markdown
# Product: <feature>

## Problem
<the problem in the end user's words, not the developer's>

## Success metric
<one real number (conversion, time, taps, tickets, …) and how it is measured>

## Announcement — the blog post before the feature
<3–6 sentences announcing it to users. If you can't write this, you're building the wrong thing.>

## Scope
**In:** <…>
**Out (later):** <…>

## Use cases
- Now: <what the user wants to get done, one line each: "plan two sessions for one task">
- Likely later: <from the roadmap; not built now, but Gate 2 checks the domain against them>

## Behaviour rules *(if relevant)*
- <rules the user states in their own words: "a new item goes to the bottom">

## Screens
- `mockups/<screen>.html` — <what it shows> — or "no UI"
```

Banned here: databases, schemas, endpoints, architecture, file names — move them to Gate 2. Mockups are plain
HTML, one file per screen, no framework or build step, iterated until the user says "yes, that".

## `02-architecture.md` — Gate 2, after reading the existing code

```markdown
# Architecture: <feature>

## Domain — agreed with the user before the rest of this doc is written
<the concepts and their words (the glossary's), their rules and events; what is one thing and what are two; a diagram>
<the core types' public API: signatures only, no columns>
<per use case of Gate 1, now and later: how the domain expresses it, or that it can't>

## Fit
<which existing modules or services it touches, and how; a C4 context/container diagram>

## Domain map *(if the project uses DDD)*
<contexts: core / supporting / generic, which way the dependencies point; a context map>

## Endpoints
<verb + route + purpose, one line each — or "none">

## Data
<new or changed tables, with outlines of the queries that hit them; an ER diagram>

## Flow
<the end-to-end call order of the main path; a sequence diagram>

## Debugging & observability *(if relevant)*
<request ids, logs, how a production problem is reproduced locally>

## External
<third-party APIs, webhooks, env var NAMES (never values) — or "none">

## One-way doors
<choices that are expensive or impossible to undo later (data model, identities, data that cannot be fetched again,
external contracts): per choice the roadmap need it protects and the cheapest form chosen now — or "none">

## Decisions
1. <decision> — <why; alternative>
2. <rule that matches or filters> — <why; alternative>. **Still gets through:** <the wrong result it lets pass>
```

**The domain comes first.** Ask of every two concepts that overlap (two dates, two states, two kinds of length)
whether they are one, and of every concept whether a use case needs more than one of it. Show it to the user and get a
yes, then write the rest. Columns are only the mapping of these types, so storage never decides their shape. A
feature without new concepts or rules says so in one line.

**One owner per rule.** A result the client shows at once while the server stays the authority means the logic exists
twice, with tests on both sides. Ask the user, per case, whether that instant feedback is worth it. Without a yes, the
server decides and the client shows its answer.

A rule that decides whether two things are the same, belong together or count always names what it still lets through,
and the gate's summary asks whether that is acceptable. Example: "A search result is our track when the artist matches
and the length differs by at most 3 seconds. Still gets through: another track by the same artist that is as long.
Acceptable?" Read like that, the user asks for the title to match too, before anything is built.

## `03-program-design.md` — Gate 3, the step everyone skips

```markdown
# Program Design: <feature>

## Files
<every file created or changed, one line each on why it lives there; a component diagram>

## Types & signatures
<code blocks with types and signatures, NO bodies — readable in seconds: "right" or "wrong">

## Call stack
<per main flow, what calls what, top to bottom; sequence diagrams>

## Test plan
<per test file: the test names and what each asserts, before any of them exist>

## Least confident decisions
1. <the calls most worth challenging now, while changing them is free>
```

## `04-slices.md` — Gate 4

```markdown
# Slices: <feature>

Build order. Every slice ends in a working, testable state and a feedback moment.

### 1. <the thinnest real capability> (walking skeleton)
<what the user can do after it>
- Depends on: none

### 2. <real happy path>
<…>
- Depends on: 1

### 3. <one capability: a rule, an error case, an edge case, polish>
<…>
- Depends on: <2, or the slices whose code it changes>

### 4. <another capability>
<…>
- Depends on: 2 (independent of 3: can be built at the same time)
```

Never horizontal (all database, then all services, then all UI, nothing testable until the end).
