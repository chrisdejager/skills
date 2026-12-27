# Skills: agent instructions

This repo is public, and its skills are copied one folder at a time. So each skill has to make sense on its own.

- **One topic per skill.** A skill says what to do and why; the stack, commands and tools go in a project's `AGENTS.md`.
- **Skills never name each other.** Say "the project's quality gates" instead; only `way-of-working` combines the skills.
- **Check the source.** Before you adapt, summarise or credit a source, open it and compare; don't describe it from memory.
- **Keep skills short.** When `SKILL.md` gets too long, move detail to `references/`; don't raise the limit in `check.sh`.
- **Run `./check.sh` before every commit.** It checks what a script can check of these rules.
- **Work on a `harness/<topic>` branch with a pull request**, merged with a merge commit.
- **Release only when the user asks**, with `./release.sh`: every project uses the new version from its next session on.
