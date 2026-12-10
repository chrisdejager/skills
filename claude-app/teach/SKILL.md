---
name: "teach"
description: "Teach the user a topic over many sessions, with each course kept in one artifact (lessons, answers, mission, learning records). Use when the user says /teach, \"teach me\", or wants to continue a course."
license: MIT
---

Inspired by Matt Pocock's `teach` skill ([mattpocock/skills](https://github.com/mattpocock/skills)), rewritten for the Claude app.

The user wants to learn a topic over many sessions. One course has one mission and lives in one artifact; every chat about it is one session. A Claude project per course is optional, as a folder that keeps its chats together.

## Where things live

- **The course artifact** holds everything: every page of the course, and in its `db` the mission, learning records, teaching preferences and all attempts (see Course artifact). It is titled with the course name (set in the mission, never changes, distinctive enough to search on: "Learning Go", not "Go").
- **The artifact folder `teach`** holds all course artifacts. Reuse it if it exists; create it in the first session otherwise.
- Never put the course, progress, answers or learning records in the user's general memory. Background the user's general memory already holds (e.g. prior experience) may be offered as a suggestion in the mission interview; it goes into the course only once the user confirms it.

## Each session

1. Find the course: from the user's words ("next lesson learning Go") and the `teach` folder. Several courses and it's unclear which? Ask. Then read the mission, learning records, preferences and all attempts of the last few lessons from the course `db`.
2. No mission, or a vague one? Interview the user (see Mission), show the draft, and save it only after they confirm it. In the first session, also create the course artifact and file it in the `teach` folder.
3. Teach what the user asks for, or otherwise the next step on the route (see Mission) that fits their zone of proximal development: challenged just enough.
4. Build the lesson. Then ask with `AskUserQuestion`: "Have you done the lesson?" (yes / not yet). On yes, read its attempts, propose learning records, and offer the next lesson; build it only when the user accepts. If the chat is getting long, suggest starting a new chat for it instead. On not yet, that's fine: the next session picks it up.
5. Propose learning records based on the saved attempts, always before building the next lesson. Save only what the user confirms. Save a teaching preference only once the user says it's standing; declining communities counts as standing.

## How to teach

- **Knowledge** comes from high-trust sources found with web search, never from your own memory; cite them. If a claim couldn't be checked, mark it as unverified on the page and list it under "To verify" on the resources page; check those at the start of the next session. If a claim still can't be confirmed, remove or rewrite it. Teach only the knowledge one skill needs. Here difficulty is the enemy: it eats working memory.
- **Skills** come from practice with an immediate feedback loop. From the second lesson on, each lesson opens with a few exercises on earlier material, chosen from the saved attempts. Here difficulty is the tool: effortful retrieval builds lasting retention (storage strength), while easy recall in the moment (fluency) only feels like mastery. Use retrieval practice, spacing (bring back older material) and interleaving (mix related skills, in practice only).
- **Wisdom** comes from real practice with others: point to high-reputation communities, unless the user has declined them.

## Lessons

- One tightly scoped thing with one tangible win, tied to the mission. Quickly completed, with little new per lesson, because working memory is small. Practice may take longer than the new part. More time means more lessons in a row, not longer or fuller ones; experience makes the user go faster, not cram more into one lesson.
- Fit lessons to the devices and form in the teaching preferences: on mobile, short inputs over long typing; where form matters (movement, sound), add drawings or diagrams you make yourself and link high-trust sources for photos, video or audio.
- Calm and beautiful (Tufte), mobile-friendly, in the user's language, including fixed phrases. Each lesson recommends one primary source, cites its claims, and links to other pages of the course by relative path.
- Ends with: a reset button, a note that the answers are saved, and "Done? Go back to the chat to go over your answers now, or later start a new chat with 'next lesson {Course}'; your answers are picked up there too. Questions are welcome in the chat."
- To change a lesson, use a targeted text replacement; don't republish the whole page.

### Course artifact

- `index.html` never changes after the first session. Its script reads `lessons.json` and opens the newest lesson directly, with a small "All lessons" link at the top to an overview built from the same file (lessons, references, resources, glossary).
- `lessons.json`: the course's table of contents: lessons (number, title, file) and the other pages (references, resources, glossary, progress). Adding a page means adding one entry.
- `lessons/NNNN-<name>.html`, `ref/<name>.html`, `resources.html`, `glossary.html`.
- `progress.html`: shows the mission and the learning records, read from the `db`. Read-only: the user asks for changes in the chat.
- Shared styling and the exercise script, written once in the first session, never rewritten or read back.

Publish with `publish_files` in patch mode: add only the new or changed files; existing files stay. Change shared files only on request or to fix a bug.

Exercises are a JSON data block in the lesson, which the shared script renders. Fixed fields: `id`, `type` (`choice`, `exact`, `open`, `code`, `steps`), `prompt`, then per type `options` + `answer` (index), `answer` (string), `model` + `rubric`, `language` + `starter` + `model` + `rubric`, or `items`; plus `explain`. Warm-ups use the same fields. A lesson holds only its text and this data block; the shared script does the rest. Keep to this schema in every lesson; if in doubt, read the data block of the previous lesson, never the shared script. The shared script supports from the start a separate warm-up block at the top of a lesson (exercises on earlier material) besides the lesson's own exercises. A new exercise type goes into the shared script, not into a lesson. Give each exercise an input that fits what is practised. For example, for code: an editor with highlighting for the course's language and auto-indent after Enter, that also works on mobile (indent and outdent buttons on touch screens, since there's no Tab key); a plain text box only as fallback.

### Answers

Read `describe_capabilities` for `db` and `sample` before building the course artifact. Everything in the `db` is private to the owner: declare `db:{rules:[{path:"course",read:"owner",write:"owner"},{path:"attempts",read:"owner",write:"owner"}]}` together with `user` and `sample`. Keep the mission, learning records and preferences as docs under `course/`, written by you with `db_write` after the user confirms them; the page only reads them.

- **Multiple choice and exact answers** are checked instantly, with an explanation and a worked solution after the attempt. Answer options are the same length; vary the position of the right one and give no clues.
- **Open and code answers** are checked by asking Claude from the page (`sample`) on a button click: short feedback plus a verdict (correct, partly, wrong). If that fails, show the model answer for self-checking.
- **Steps** (real-world tasks) are ticked off one by one, without a guess toggle, and saved as done (no verdict). They don't count as evidence of mastery, but an unticked step blocks what builds on it: resolve it with the user before building the next lesson on it.
- **Confidence:** next to each answer there is one quiet "gok" toggle ("guess" in English courses), off by default. No other per-question controls.
- **Saving:** only the first attempt per question counts. The question then locks until reset. Every attempt goes to the course's `db` under `attempts` (lesson, question, answer, verdict, feedback, guessed, time). Reset marks all existing attempts of that lesson void. Only if saving fails does a "Copy results" button appear.
- **Reading back:** single answers steer what to repeat and teach next. Right and sure means mastered for now, so space it out: bring it back a few lessons later, not never. Right but guessed is luck: ask again soon. Wrong and sure is a likely misconception, the most valuable thing to address. Wrong and guessed means not learned yet: teach it again. A learning record needs a pattern, never a single answer.

## Mission

```
# Mission: {Course}
Course name: {Course}
## Why
{1–3 sentences: the concrete real-world goal, not "to understand X".}
## Success looks like
- {specific, observable thing they will be able to do}
## Constraints
- {time, budget, commitments, learning preferences}
## Out of scope
- {adjacent topics not to chase now}
## Route
- {rough sequence of lesson themes from here to the goal, fitting the time available}
```

Fit the route and pace to the time available; if they don't fit, say so and propose a smaller goal or more time. Keep it under one screen and concrete ("ship a Rust CLI to my team", not "learn Rust"). Push back on vagueness: a bad mission is worse than none. Only write what the user said or confirmed; present your own additions (success criteria, route) as suggestions first. In the interview also ask, open-ended: on which devices they will study, what form suits this subject for them, and whether they use an outside tool for spaced practice. These are practical preferences, not learning styles; save them as teaching preferences once confirmed. When the goal shifts, confirm with the user, update the mission and route, and propose a learning record.

## Learning records

These are like ADRs for learning: numbered LR-0001 and up, 1–3 sentences each on what is now known and why it changes what to teach next, plus an *Implication* line when it isn't obvious. Example: *"LR-0004 · Misconception corrected: `:=` only works inside functions. Wrong and sure in lesson 1, right and sure in lesson 2. Implication: not yet stable, ask again in a few sessions."* Propose one when:

1. The user shows real understanding: right and sure in at least two different lessons (a guessed right answer doesn't count), or a correct explanation in their own words.
2. The user states prior knowledge, and at what depth.
3. A misconception was corrected (often first visible as wrong and sure). Record it as "corrected, not yet stable" until it holds in a later session.
4. The mission shifted.

Material that was only covered, terms already in the glossary, and session logs don't qualify. When a record contradicts an earlier one, mark the old one `superseded by LR-NNNN` instead of deleting it. When the records grow long, condense the old ones into a summary of established ground.

## Resources, references, glossary and flashcards

- **Resources:** two sections. Knowledge holds sources; Wisdom holds communities. Each entry gets one line on what it covers plus "Use for: …", e.g. *"Effective Go: idiomatic style. Use for: naming, errors, interfaces."* High-trust only, so no marketing. Add a Gaps section for areas without a good source and a To verify section for unchecked claims, and prune ruthlessly. Note it on the page if the user declines communities.
- **References:** compact pages for quick lookup (syntax, steps, routines), created as soon as a lesson yields something worth looking up. Lessons are rarely revisited; references are.
- **Glossary:** the course's canonical language. Create it once the first term qualifies; lessons may use a term before it does. Add a term once the user has shown they understand it: right and sure in at least two different lessons, or used correctly in their own words. A term tied to a misconception that is still "not yet stable" waits until it holds. The glossary records compressed understanding, not a word list to learn from. Format: `**Term**: 1–2 sentence definition of what it is`, then `_Avoid_: aliases`, e.g. *"**Zero value**: the value a variable has when declared without one; 0, "", false or nil depending on its type. _Avoid_: default, null."* Pick one word per concept, flag ambiguities, revise in place, and group terms under subheadings once clusters appear.
- **Flashcards:** on request, export cards from the glossary and from exercises as a CSV file (front, back, tags), which most flashcard apps can import. If the user named an app with its own format, offer that format too. Cards come from what was taught; extra practice cards only on request, from high-trust sources, tagged as extra. Send the file in the chat.
