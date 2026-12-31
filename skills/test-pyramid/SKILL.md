---
name: test-pyramid
description: Which kinds of tests a project has and how many of each — many unit tests, sociable unit tests where it matters, fewer integration tests against real infrastructure, a few acceptance scenarios, the fewest end-to-end flows — plus testing UI code, fakes for outside services and test isolation. Use when planning what to test (a test plan, a new feature or project) or deciding at which level a test belongs.
license: MIT
---

# Test Pyramid

From many and fast to few and slow:

- **Unit tests, the most**: one unit on its own, no I/O. Enforce it: run this suite with the database out of reach, so a test that needs one fails there.
- **Sociable unit tests, where it matters**: a group of units working together (a use case with its domain objects), still in memory, with fakes only at the edge.
- **Integration tests, fewer**: real infrastructure (the database with fixtures, HTTP through the real application), for what only shows up there: mapping, queries, wiring, serialization.
- **Acceptance scenarios, few**: only what a non-technical person should read and confirm, in the language of the spec. They are defined by who reads them, not by a level: run them at the lowest level that proves the behaviour.
- **End-to-end flows, the fewest**, once there is a UI: through the real UI, a handful of critical paths.

Across the levels:

- **Each rule is tested once, at the layer it lives in.** Component tests cover the wiring, not the domain's rules again; the client doesn't re-test the server's rules; a layer doesn't re-guard or re-test what the layer above it never offers. Why: one rule tested in every layer multiplies the tests, and each copy has to change with it.
- **UI code**: unit tests for plain logic and state; component tests through the DOM for what the user does, with the real state and a fake backend.
- **Tests never call outside services.** They use fakes behind the same interfaces, so the suite runs offline.
- **Isolation**: the simplest reset that works (e.g. truncate the tables between tests), until the suite gets slow.

Terms after Martin Fowler's [The Practical Test Pyramid](https://martinfowler.com/articles/practical-test-pyramid.html).
