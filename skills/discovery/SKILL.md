---
name: discovery
description: Find out what to build before planning it — the problem and for whom, what it must bring them (design rules), an appetite (how much time it is worth), a rough throwaway prototype in a timebox, optionally mockups shown online to interested people with good questions, and a product brief harvested from what was learned, split into phases that can each be planned on their own. Use when an idea for a new application or feature is not clear yet, or when the user wants to explore or test an idea before it is planned. Not for small changes whose purpose is clear.
license: MIT
---

# Discovery

Find out what to build while changing your mind costs an afternoon, not a rebuilt feature. Ideas get clear by making them concrete, and building is now so cheap that it is tempting to find out what you want in production code: polish and optimisation then go into things that are thrown out later. Discovery makes the idea concrete in throwaway form and ends in a **product brief**: the problem, what is in and out, how it behaves, and the phases it is built in. The code made on the way is not kept.

Size it to the idea: a new application gets every step, a feature only what is unclear about it (often a rough prototype and the brief), a small change with a clear purpose none.

## Files

`docs/briefs/<name>/`: `brief.md` (the result), `log.md` (what was tried and decided, and why, written as it happens, under a heading per date), `mockups/`, `answers/` (only when people were asked or remarked something). A throwaway prototype lives in `docs/briefs/<name>/prototype/`, never in the product's code, and is deleted once the brief is approved. Nothing decided lives only in chat.

**Mockups and clickable prototypes:** plain HTML, no framework or build step. One file per screen, so a screen can be read, diffed and reused on its own, plus shared `mockups.css` and `mockups.js` for what the screens have in common, and an `index.html` that links the screens (and holds shared state, such as example data, when the screens must click through). The same folder can be published as one site for people to open. Mark on every screen whether it is built, in phase 1 or later, and keep prototype notes out of the screen itself (a side panel, or an ⓘ next to the title), so testers see a clean app.

## Steps

1. **Problem** — a few sentences in the end user's words: who has it, what it costs them now, what they do about it today. If this doesn't come out clear, work on that first, not on a screen.
   Then ask **what it must bring them**: a handful of values in their words (for example: overview, trust, calm, no administration, focus). They become design rules in the brief, and every screen is checked against them. Ask early: they change screens.
2. **Appetite** — how much time the idea is worth, not an estimate of what it takes: an afternoon, a few days, a week or two. The appetite shapes the solution: the few-days version of an idea is a different design from the two-weeks version, so pick the version that fits instead of stretching the time. Agree a timebox for discovery itself too (usually an afternoon for a feature, a few days for an application).
3. **Look at what exists** *(optional)* — existing methods, products and competitors that solve the problem: what they do, what they leave out, where yours differs. Check every source with a search, or mark it "from memory"; a sure-sounding citation gets acted on. Write what you found and its sources in `log.md`.
4. **Make it concrete, roughly** — the cheapest thing that answers the open question: mockups for what is on a screen, a clickable throwaway prototype when the interaction itself is the question. Rough on purpose: no edge cases, no performance, no real storage unless that is the question. Visual iteration is fine when the user wants it, since how calm or busy a screen feels can be the question too; polish beyond that waits for the real build. Iterate with the user, and write every decision and every rejected alternative in `log.md` as it happens, with why. Keep an eye on the timebox: at each new date heading in `log.md`, say how much of it is used. When it runs out, stop and ask: harvest what is there, cut, or consciously add time (and log why).
5. **Ask people** *(optional)* — put the mockups online where interested people can open them, with a short list of questions and a way to answer; where and how is the project's choice. Ask about their life before your idea (after Rob Fitzpatrick's *The Mom Test*): what they do now, the last time the problem came up, what it cost them, what they tried. Then the mockups: what they expect a screen to do, where they get stuck, what they miss. Never "would you use this?": polite yeses are not evidence. Five to seven questions at most. Keep the answers in `answers/<name>.md`, informal remarks too (with a date: "where is the task I just chose for this week?" counts), and write in `log.md` what changed your mind.
6. **Harvest** — write `brief.md` from the log, the mockups and the answers. Carry over behaviour, not implementation: interactions worth keeping become rules in the user's words, or scenarios ("given … when … then"). The prototype's code is not reused as product code; the mockups stay as the reference for the screens, and their parts (one file per screen, shared CSS) can be reused in later discovery.
7. **Split into phases** — each phase is a part that can be planned and built on its own and is worth having by itself: what is in it, its appetite, what it delivers. Phase 1 is the smallest part that is already worth having. A small feature is one phase. Later phases stay rough: they are the roadmap, not a plan.
8. **Decide** — the user approves the brief, or decides not to build it; then the brief says so and why, which is worth keeping too. On approval, say where the brief is and that planning can start from its first phase.

## `brief.md`

```markdown
# Brief: <name>

## Decision
Approved <date> | Not built, because <…> | Open

## Problem
<in the end user's words: who, what it costs them now, what they do today>

## Design rules
| What it brings | What that means for a screen |
|---|---|
| <a value in the user's words> | <how a screen is checked against it> |

## Concepts
- **<term>** — <what it means, in the user's words: the shared language of the brief>

## Appetite
<how much time the whole is worth, and what that rules out>

## Success metric
<one real number and how it is measured>

## Announcement
<3–6 sentences announcing it to users. If you can't write this, it isn't clear yet.>

## Scope
**In:** <…>
**Out (later):** <…>
**No-gos:** <what we decided not to do, and why>

## Behaviour rules
- <rules in the user's own words: "a new item goes to the bottom">

## Screens
- `mockups/<screen>.html` — <what it shows> — or "no UI"

## Scenarios *(if relevant)*
- Given <…> when <…> then <…>

## Phases
1. **<name>** — <what is in it; what it delivers>. Appetite: <…>
2. **<name>** — <…, rough>. Appetite: <…>

## Evidence
<what people said that shaped this, with a pointer into `answers/` — or "none: own judgement">

## Open questions and risks
- <…> — or "None open."
```

No tech talk in the brief: databases, endpoints, architecture and file names are decided after it, against the real code.
