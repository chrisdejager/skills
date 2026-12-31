---
name: ddd-architecture
description: How an application is structured with Domain-Driven Design, independent of language and framework — bounded contexts (core / supporting / generic) with dependencies pointing towards the core, layers with a framework-free domain enforced by an architecture test, folders that follow contexts and layers, domain events, explicit wiring over framework magic, logic kept out of the UI, and a glossary as the shared language. Use when designing, reviewing or building the structure of an application: a new context, aggregate, layer or screen, or an architecture gate.
license: MIT
---

# DDD Architecture

The structure of an application, whatever its language or framework. The concrete stack (framework, ORM, API style, folder names) is a project decision and lives in the project's `AGENTS.md`.

## Contexts

- **Name a context after the model**, not after one view of it or one screen.
- **Core, supporting, generic.** Classify every context before an architecture is approved. Dependencies point towards the core: supporting contexts listen to the core's domain events; the core never calls them.
- **Contexts don't depend on each other.** A response that combines contexts is composed at the edge (the UI or API layer), not inside a context.
- **Technical concerns stay out of the core model**: no transport, storage or third-party ids in it. An outside system gets an adapter behind an interface the domain owns.

## Layers

- Per context: `Domain`, `Application`, `Infrastructure`, `UI`. A shared module holds technical building blocks only, never domain concepts.
- **The domain is plain code**: no framework, no ORM, no I/O. An architecture test enforces it (in a client, a lint rule on the domain folder), so a violation fails the build instead of a review.
- **Framework at the edges only.** Application code is plain code too; the framework wires it up and talks to the outside world.
- Persistence mapping lives outside the domain. Concurrency control (aggregate versions, optimistic locking) is an infrastructure concern, not a domain method.

## Structure shows what belongs together

- **First the context, then its layers, and features only inside the UI layer**, in a client (a frontend or app) too: `items/domain`, `items/application`, `items/infrastructure`, `items/ui/<feature>`. Why: the layers stay visible, and a change to one screen stays in one folder.
- **The folders match the boxes of the architecture diagram**, so the diagram and the code name the same groups.

## The model

- **The domain before the architecture.** First the use cases, concepts, events and language, and which context owns them; then storage, endpoints and screens. The core types' public API is designed before any table: columns are the mapping's business.
- **Overlapping fields may be one concept.** Two fields that share rules or a shape are a question to answer with the user, before both are built.
- Aggregates guard their own invariants. A rule spanning aggregates lives in a domain service.
- Aggregates record domain events; the application layer collects and dispatches them explicitly.
- Domain errors are domain exceptions. Mapping them to status codes or messages happens at the edge, one map per context.

## Explicit over magic

Prefer what is visible in config and can be stepped through in a debugger over hidden framework or ORM hooks. Cross-cutting steps (transactions, logging, event dispatch) are explicit and listed in one place, not lifecycle callbacks.

## Logic out of the UI

Decisions live in plain code (domain, application, client-side state and rules); UI components only wire things together and show them. Then the logic gets the strictest tests (full mutation coverage is cheap there), and a screen's tests only cover its behaviour.

A component doesn't reach into another component's internals, such as selectors into its markup: it goes through state, an input or an id the two share.

## Glossary

Keep `docs/glossary.md` with the domain terms as they are used in code and conversation: one word per concept, ambiguities named. Code, docs and conversation use the same words.
