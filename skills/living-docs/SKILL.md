---
name: living-docs
description: Documentation that stays true to the code — which docs a project keeps (architecture with diagrams as text, glossary, debugging, dependencies, ADRs, external resources), updated in the same commit as the code they describe, with every diagram checked by its tool's own parser; the diagram tool is asked at the start of a project. Also how user docs are written: a short README as the entrance, details in a reference, upgrade notes outside the README. Use when changing code that a doc describes, writing or reviewing architecture docs or diagrams, writing or restructuring a README or other user docs, adding upgrade notes, recording a lasting decision, or setting up a project's docs.
license: MIT
---

# Living Docs

Docs describe the system as it is now. A doc that describes old code is a bug.

## The docs

| File | Holds |
|---|---|
| `README.md` | The entrance: what it is and for whom, how it works in a few lines, requirements, a quickstart that works as written, everyday commands. Links to the details. |
| `docs/reference.md` | The details a user looks up: configuration, settings, options, edge cases. Split by topic when it grows. |
| `CHANGELOG.md`, `UPGRADE.md` | Only once others use the project: what changed per release, and the steps between major versions. |
| `docs/architecture.md` | The current architecture and program design: text plus diagrams (context map, components, main flows, data). |
| `docs/glossary.md` | The domain terms as used in code and conversation. |
| `docs/debugging.md` | How to find a request, attach the debugger and reproduce a problem locally. |
| `docs/dependencies.md` | How to update packages and run the dependency audit. |
| `docs/adr/NNNN-<slug>.md` | Decisions that outlive a feature: context, decision, consequences. Never rewrite an old ADR; supersede it with a new one. |
| `docs/external/` | What lives outside the repo: env var names, accounts, dashboards. Never secrets. |

A project adds what it needs (a visual design doc, a deploy doc) and lists all of them in `AGENTS.md`.

## Writing user docs

- **README first, details behind a link.** Order it by the reader's task: what it is, whether it fits, install, use, configure. Past about 150 lines, move details to `docs/`.
- **One place per fact.** Link instead of repeating; two copies drift apart.
- **One sentence per point.** No why in user docs: the rationale goes in `AGENTS.md` or an ADR.
- **Examples work as written.** Every command and snippet in the README runs as shown, with clear placeholders.
- **Temporary text has an end.** Migration and upgrade steps go in `UPGRADE.md` or the release notes, never in the README. Remove them when nobody needs them any more; git keeps them.

## Rules

- **A doc is a map, not a retelling.** It names the parts, what each is for and why, and how they connect. Behaviour is stated by the tests and the code; a doc doesn't repeat details they hold (timings, keys, ids, orders). Each fact lives in one place; other places link to it. Why: every retold detail is one more place that drifts.
- **The current state only.** A replaced decision leaves the doc; git keeps the old text. No strikethrough history. ADRs are the exception: they record decisions and are superseded, never edited.
- **Docs travel with the code.** A change updates the docs that describe it in the same commit. A unit is not done while a doc describes the old code.
- **Ask for the diagram tool at the start of a project**, and record the answer in `AGENTS.md`. Offer tools whose diagrams are text in the repo, so they are reviewed and changed with the code: Mermaid (renders on GitHub and GitLab without extra tooling; the usual default), PlantUML, D2 or Structurizr (C4 models). Don't reopen it later.
- **Diagrams in the chosen tool**, in architecture and program-design docs, updated in the same edit as the text around them. Text and diagram never disagree.
- **Every diagram parses**: a docs check runs the tool's own parser over every diagram in `docs/` and is one of the project's quality gates. It proves a diagram renders, not that it matches the code; that is the rule above.
- **One instruction file for agents**: `AGENTS.md`. No generated agent-instruction files from framework recipes or generators.
