---
name: health-review
description: A periodic review of a codebase's health as a whole, not of one diff — structure, duplication, drift between code, comments and docs, the framework's and the styling's current practice, gates that are configured but not enforced, readability for people and agents. Only when the user asks for it (/health-review [scope]), for example at the end of a phase; never on its own.
disable-model-invocation: true
license: MIT
---

# Health review

A look at the whole, not at a diff: what a series of good pull requests can still leave behind. Run it when the user
asks, for example at the end of a phase. Scope: the argument (a part of the codebase, the docs, a path); without one,
ask.

## How

1. Read the project's agent instructions (`AGENTS.md`), its architecture doc and the current plan's status. Measure
   before reading: file and folder sizes, the longest lines, the formatter's and linter's verdicts, the dependency
   audit. Numbers make findings checkable.
2. Read the code in scope by section, and check:
   - **Structure**: what belongs together is visibly together. First the context, then its layers, and features only
     inside the UI layer; the folders match the boxes of the architecture diagram. Dependencies point inwards;
     decisions live in plain code, not in UI components; a component doesn't reach into another one's markup.
   - **Duplication**: the same decision, value, timing or style in two places. Not code that only looks alike.
   - **Drift**: each fact lives in one place. A doc or comment that retells what the code or a test states is a
     finding, also while it is still true. Comments say why, in full sentences; where two places belong together and
     the structure doesn't show it, one names the other.
   - **Practice**: the framework's current idioms for the version installed (check the version, not memory); styling
     only through the design tokens; names that say what a thing is.
   - **Gates**: every tool that is configured is also enforced.
3. Leave out what the gates already catch and what is a matter of taste. Check every finding against the code before
   reporting it: a finding is a fact with a place, not an impression.

## Report

At most ~10 findings, most important first: each with its evidence (`file:line`, a number), the principle it breaks
and the smallest fix. Then what is good and should stay, and what was considered and left alone, with why. Change no
code during the review. Ask whether to turn the findings into a plan: one spec with the findings and slices of one
pull request each.
