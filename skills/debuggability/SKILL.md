---
name: debuggability
description: Debuggability as a design requirement for any application — a request id through responses, errors and every log line, structured logs, a log line per use case, a step debugger without a rebuild, production problems reproducible locally, and a `docs/debugging.md`. Use when setting up a project or a new service, designing its architecture, or investigating a bug, error or production problem.
---

# Debuggability

Set up early, in the first slice: adding it later means touching everything.

- **A request id per request**, taken from the incoming header or generated, returned in the response headers and error bodies, and on every log line. One id finds everything a request did.
- **Structured logs** (one JSON object per line) to stderr; the runtime collects them. No log files inside the container.
- **A log line per use case**: its name, its input and how long it took, written by one explicit middleware or decorator, not by every handler.
- **A step debugger without a rebuild**: installed in the dev image, started on demand (a trigger), on by default in dev.
- **Production problems reproducible locally**: the same images and config as production, and a way to load production-like data.
- **`docs/debugging.md`**: how to find a request by its id, attach the debugger, and reproduce a production problem locally.

When a bug is found: reproduce it in a test first, then fix the cause (code-quality, *Root causes*).
