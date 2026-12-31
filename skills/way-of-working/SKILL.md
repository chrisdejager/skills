---
name: way-of-working
description: Combines the skills in this collection into one way of working — which skill applies when (software-factory for features, code-quality for every change, test-pyramid for test plans, ddd-architecture for structure, living-docs for docs, debuggability for setup and bugs, git-workflow for branches and pull requests, context-budget always). Use at the start of every session in a project whose AGENTS.md says it follows way-of-working, and whenever it is unclear which of these skills applies.
license: MIT
---

# Way of Working

A project opts in with one line in its `AGENTS.md` ("This project follows way-of-working"), and may name exceptions there. The project's `AGENTS.md` wins over this skill and over every skill below: it holds the stack, the commands and the project's own rules.

## Which skill when

| When | Skill |
|---|---|
| A new feature or project, or a change across several files | **software-factory**: the gates, then the slices |
| Planning what to test (the test plan at Gate 3) or deciding at which level a test belongs | **test-pyramid** |
| Every code change | **code-quality** |
| Designing or changing the structure: a context, aggregate, layer or screen; the architecture gate | **ddd-architecture** |
| Code changes that a doc describes; a lasting decision; setting up docs; a README or other user docs | **living-docs** |
| Setting up a project or service; investigating a bug or production problem | **debuggability** |
| Creating a branch; opening, stacking or merging a pull request | **git-workflow** |
| Always: running commands, reading files, handing work to subagents | **context-budget** |

## How they fit together

- software-factory decides **when** code is built, reviewed and proven; the other skills decide **how**. Its subagent roles follow `AGENTS.md`, and through it this skill and every skill above.
- code-quality's quality gates include the project's docs check (living-docs) and run on every slice.
- The tests code-quality asks for land at the level test-pyramid gives them.
- software-factory's stacked pull requests per slice follow git-workflow.
- A skill that does not fit the change at hand is skipped, not forced.

## Talking with the user

- **Plain words.** A term the user hasn't used and the glossary doesn't have gets a one-line meaning the first time. A translated term is checked: does it say the same in the user's language?
- **A choice comes with a visual where that helps**: a mockup, a diagram, an example with real data.
- **An option that breaks a project rule** comes with a code sketch and an honest size, everything it drags in included, before it is recommended. Why: "40 lines" that also needs a listener and a workaround is a different choice.

## Session title

Where the agent can rename its session, it does so when a big new step starts: a feature, the next step after a pull request merges, or the first task after the context was cleared. The title names that step ("<project>: <topic> – <next step>").

If one of these skills is not installed, read it at [github.com/chrisdejager/skills](https://github.com/chrisdejager/skills).
