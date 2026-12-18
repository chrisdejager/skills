![Skills](banner.jpeg)

# Skills

How I work with coding agents: my own list of skills, written, put together and refined over real projects. Each one is a folder with a `SKILL.md`, in the [Agent Skills](https://agentskills.io) format.

| Folder | For | Installed by `install.sh` |
|---|---|---|
| [`skills/`](skills/) | coding agents | yes |
| [`claude-app/`](claude-app/) | the Claude app (claude.ai) | no: upload by hand under *Settings → Capabilities → Skills* |

## The skills

- **[way-of-working](skills/way-of-working/SKILL.md)**: the skills below combined into one way of working: which one applies when. A project opts in with one line in its `AGENTS.md`.
- **[discovery](skills/discovery/SKILL.md)**: find out what to build before planning it: the problem, an appetite, a rough throwaway prototype in a timebox, optionally mockups shown to interested people with good questions, and a product brief harvested from it, split into phases that are planned one at a time.
- **[software-factory](skills/software-factory/SKILL.md)**: a 4-gate feature workflow (Product, Architecture, Program Design, Vertical Slices) with the user's approval at every gate, then the slices built in guided or autopilot mode by subagent roles ([`agents/`](skills/software-factory/agents/)).
- **[code-quality](skills/code-quality/SKILL.md)**: how code is written and verified on every change: test first, illegal states impossible, objective gates (static analysis, CRAP, mutation testing).
- **[test-pyramid](skills/test-pyramid/SKILL.md)**: which kinds of tests and how many: unit, sociable unit, integration, acceptance, end-to-end.
- **[ddd-architecture](skills/ddd-architecture/SKILL.md)**: how an application is structured with DDD, whatever the stack: contexts, layers, a framework-free domain, logic out of the UI, a glossary.
- **[living-docs](skills/living-docs/SKILL.md)**: docs that stay true to the code: which docs, diagrams as text in a tool chosen per project and checked by its parser, ADRs, updated in the same commit; a short README with the details in a reference.
- **[debuggability](skills/debuggability/SKILL.md)**: request ids, structured logs, a debugger without rebuild, production problems reproducible locally.
- **[git-workflow](skills/git-workflow/SKILL.md)**: one branch per pull request, how it is named, merge commits, stacked pull requests merged forward.
- **[context-budget](skills/context-budget/SKILL.md)**: keeping an agent's context small: only the output you need, targeted reads, fewer calls, fewer fresh agents.
- **[claude-cloud-docker](skills/claude-cloud-docker/SKILL.md)**: running a docker compose project in Claude Code cloud sessions.
- **[teach](claude-app/teach/SKILL.md)** (Claude app): learn a topic over many sessions, each course kept in one artifact.

Each skill stands on its own: none refers to another, names a stack or a command. Only way-of-working combines them. A project's `AGENTS.md` says it follows way-of-working (or names the skills it uses), and records its framework, tools and commands (such as the one that runs its quality gates). Apart from claude-cloud-docker, they name no runtime or model. The model and reasoning effort per subagent role are the user's choice; project specifics, such as whether CI runs the gates, go in the project's `AGENTS.md`.

## Using them

Don't install everything. Read a skill, take what makes sense for you, and make it your own: copy the folder into your agent's skills folder (`~/.agents/skills` for Codex and Gemini CLI, `~/.claude/skills` for Claude Code) or into a repo's `.agents/skills`, and change what doesn't fit. They are my way of working; yours will differ.

## How I keep them up to date

`install.sh` keeps a checkout of the `stable` branch in `~/.local/share/agent-skills` and links each skill into `~/.agents/skills`. Claude Code reads only its own folder, so if `~/.claude` exists it also links each skill into `~/.claude/skills` and each subagent role into `~/.claude/agents`. It never touches a real file or folder there, removes links whose skill is gone, and keeps the version it has when offline. It points at this repo; in a fork, change `repo` at the top.

**On my machine**, as a user-level hook in `~/.claude/settings.json`, so every session (worktrees too) starts on the latest release:

```json
{
  "hooks": {
    "SessionStart": [
      { "hooks": [ { "type": "command", "command": "bash ~/.local/share/agent-skills/install.sh" } ] }
    ]
  }
}
```

Run it once by hand first: `curl -fsSL https://raw.githubusercontent.com/chrisdejager/skills/stable/install.sh | bash`.

**In Claude Code cloud sessions**: the same `curl … | bash` line in the cloud environment's setup script (user-level settings and hooks don't reach the cloud). The setup script runs once and is then cached for up to about a week, so to start every session on the latest release, a project adds this to the SessionStart hooks in its `.claude/settings.json`; it does nothing where the skills aren't installed:

```json
{ "type": "command", "command": "f=~/.local/share/agent-skills/install.sh; [ -f \"$f\" ] && bash \"$f\"; exit 0", "timeout": 60 }
```

## Releasing

Work on `main`. When a change is ready for every project: `git push origin main:stable`. Sessions pick it up when they start; a running session never changes under its feet.

To use your working copy everywhere while you change skills: `install.sh --dev /path/to/skills` (remembered, so the session hook keeps it). Back to the release: `install.sh --release`.

## License

[MIT](LICENSE). Every `SKILL.md` says `license: MIT`, so the license travels with a skill you copy. When you copy a skill, keep its copyright notice: the [LICENSE](LICENSE) here, or the `LICENSE` in the skill's folder where it has one.

## Credits

- **code-quality** is adapted from [ub-mode](https://github.com/unclebob/ub-mode) by Robert C. Martin (MIT); its folder carries both copyright notices.
- **teach** is inspired by the `teach` skill in [mattpocock/skills](https://github.com/mattpocock/skills) by Matt Pocock; the text is my own.
- **software-factory** follows the gated workflow Dex Horthy describes; the text is my own.
- **discovery** uses the appetite from Ryan Singer's [Shape Up](https://basecamp.com/shapeup), the questions of Rob Fitzpatrick's *The Mom Test*, and the split of discovery and delivery from Marty Cagan and Jeff Patton's dual-track agile; the text is my own.
- **test-pyramid** uses the terms of Martin Fowler's [The Practical Test Pyramid](https://martinfowler.com/articles/practical-test-pyramid.html).
