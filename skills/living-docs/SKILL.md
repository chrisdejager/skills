---
name: living-docs
description: Documentation that stays true to the code — which docs a project keeps (architecture with Mermaid diagrams, glossary, debugging, dependencies, ADRs, external resources), updated in the same commit as the code they describe, with every diagram checked by Mermaid's own parser. Use when changing code that a doc describes, writing or reviewing architecture docs or diagrams, recording a lasting decision, or setting up a project's docs.
---

# Living Docs

Docs describe the system as it is now. A doc that describes old code is a bug.

## The docs

| File | Holds |
|---|---|
| `docs/architecture.md` | The current architecture and program design: text plus Mermaid diagrams (context map, components, main flows, data). |
| `docs/glossary.md` | The domain terms as used in code and conversation. |
| `docs/debugging.md` | How to find a request, attach the debugger and reproduce a problem locally. |
| `docs/dependencies.md` | How to update packages and run the dependency audit. |
| `docs/adr/NNNN-<slug>.md` | Decisions that outlive a feature: context, decision, consequences. Never rewrite an old ADR; supersede it with a new one. |
| `docs/external/` | What lives outside the repo: env var names, accounts, dashboards. Never secrets. |

A project adds what it needs (a visual design doc, a deploy doc) and lists all of them in `AGENTS.md`.

## Rules

- **Docs travel with the code.** A change updates the docs that describe it in the same commit. A unit is not done while a doc describes the old code.
- **Diagrams in Mermaid**, in architecture and program-design docs, updated in the same edit as the text around them. Text and diagram never disagree.
- **Every diagram parses**: a `make docs-check` target runs Mermaid's own parser over every diagram in `docs/` and is part of `make quality`. It proves a diagram renders, not that it matches the code; that is the rule above.
- **One instruction file for agents**: `AGENTS.md`. No generated agent-instruction files from framework recipes or generators.
