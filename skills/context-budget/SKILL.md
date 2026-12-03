---
name: context-budget
description: Keeping an agent's context small, because every model call re-reads all of it — show only the command output you need, read files by section, batch calls, and start fewer fresh agents. Use in every working session, especially long ones, when running tests or builds, reading docs, or handing work to subagents.
license: MIT
---

# Context Budget

Every model call re-reads the whole context, and every new agent starts with a large fixed context (tool definitions, skill list) before it reads anything. Measured on real work, the number of calls drives the cost far more than the size of command output. So:

- **Command output: only what you need.** Tests and gates: the failures, warnings and the summary line with the counts (pipe through `tail`, or grep for `FAIL|Error|Warning|Tests:|score`). Now and then read the full summary, to check that the tests you meant to run did run (compare the counts with the previous run). A long error: save the full output to a file and read only the relevant part; never let a stack trace or a page of HTML flood the context.
- **Read targeted.** `grep -n` the headings or terms first, then read only those line ranges; never read a whole long doc. A brief for a subagent names the sections and files it needs.
- **Fewer calls.** Batch independent reads and commands in one call. Don't re-read a file you just wrote. While building, run the narrowest test (one file or filter); the full suite and gates once per step, not after every edit. Changing files with a script through the shell is fine when it saves calls.
- **Fewer fresh agents.** Give follow-up work (a next step, review fixes) to the agent that already has the context instead of starting a new one. A reviewer gets the diff and the named doc sections, not a whole folder.
