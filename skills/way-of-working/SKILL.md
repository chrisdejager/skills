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

## One session, many tasks

- A session goes on from task to task. Between tasks, clear the context and resume from what the repo holds (with software-factory: `00-status.md`); in the middle of a task, compact it instead. Why: a clean context is cheaper and keeps the agent on the task (context-budget), and the machine, its running services and the branch stay as they are.
- Before clearing, what lives only in the chat goes into a file or a commit, and the work is pushed.
- Where the agent can rename its session or conversation, its title names the next step ("<project>: <topic> – <next step>"), and changes when that step does: a slice done, a pull request opened or merged, a phase started. Why: the list of sessions then shows where each one stands.

If one of these skills is not installed, read it at [github.com/chrisdejager/skills](https://github.com/chrisdejager/skills).
