# Building the slices with subagents

How the orchestrator, the `slice-builder` and the `reviewer` build the slices, in both modes.

## Roles

- **The orchestrator** (the main agent) only orchestrates: read `00-status.md`, hand the next open slice (or, in guided mode, its next step) to a `slice-builder` with a brief that names the plan-doc sections and files it needs, check the result from the report and the diff (the slice's tests honest, existing tests extended before new ones added, `docs/architecture.md` matches the code), commit, check it off. It never builds a slice and doesn't rerun the tests or gates itself: the slice-builder's one full run is the proof. `00-status.md`, `slices/` and git history are the only memory between slices. Why: the orchestrator's context then grows only by briefs and reports.
- **The roles** are defined once, for any agent runtime, in [../agents/](../agents/): a name, a description and the instructions, nothing runtime-specific. Install them where the runtime looks for subagents.
- **Models per role** are the user's preference, not the project's. If the user's own instructions don't say, ask once and suggest they add it there (e.g. *Agent roles: all <model>, effort high*). The orchestrator passes it on every time it starts a subagent.

## Working with the slice-builder

- **One slice-builder per slice.** The next step, a re-steer and the review fixes for that slice go to the same agent, which keeps its context; the next slice gets a new one. In guided mode it builds only the step its brief names, reports, and waits.
- **Run it in the background**, so the user can keep talking to the orchestrator: about the plan, the diff so far, or anything else. A re-steer, or a question about why the slice-builder chose something, goes as a message to the running slice-builder.
- **Its own words reach the user unchanged.** When it reports a choice or a question, or answers "why?", pass its answer on verbatim (quoted), not as a summary: the orchestrator did not make the choice.
- **One orchestrator session per slice, too.** At every slice boundary (committed, reviewed, fixed) bring *Resume here* in `00-status.md` up to date and tell the user the session can be cleared; the next session starts from the status. Why: every turn re-reads the whole context, even a short "waiting".

## Branches and pull requests (autopilot)

- **One branch and pull request per slice.** A slice that depends on another is **stacked**: its branch starts from that slice's branch and its pull request targets it, so every pull request shows one slice. Independent slices each start from the same base (the latest `main`, or the last merged slice) and target it. A fix on slice N is a new commit on its branch, merged forward into the branches stacked on it. Gates that work on changed code (such as mutation testing) take the slice's base branch, which the brief names. Each parallel slice has its own slice-builder and its own review; when one lands, the orchestrator merges it into the others that are still open and resolves conflicts in shared docs there. Why: one pull request at the end of a run is too big to review; stacked ones keep a chain of dependent slices reviewable one at a time.
- **Pushing.** Push the slice's branch after its commit and open its pull request as a draft without asking; the user reviews when it suits them. Never merge, never push another branch, never delete anything outside the change.
- **Independent review per pull request**, before the next slice starts (except a small, obvious change, which the orchestrator reads itself: see the skill): a fresh `reviewer` that wrote none of the code reads the slice's diff against its base branch, Gates 1–3 and `AGENTS.md`. Clearly right fixes go to the slice's own slice-builder, land on its branch and are merged forward; the rest goes in the pull request body. Then the one full run on the final commit, and mark the pull request ready.
- **The pull request body** is the slice's report: the log, the assumptions made, deviations from Gate 3, the full run (green, on which commit), anything the gates report without failing (such as surviving mutants in screen components, one short line per file), review findings, the reviewer's cost lines, and a reading order for the diff (domain → application → UI → tests). At the end of the run, list the pull requests in merge order in chat, with the production and test lines per slice and the two or three costliest rules of the run, each with its cheaper alternative. A full size analysis of the code only on request.
