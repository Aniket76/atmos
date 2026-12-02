---
name: feature-spec
description: Write the spec sheet for one feature or build phase of weather_app and save it to .claude/specs/. Manual only, run as /feature-spec N.
argument-hint: "<phase number 1-9 | F1-F9> [--fresh]"
disable-model-invocation: true
model: opus
allowed-tools: Read, Glob, Grep, Write, Bash(ls *), Bash(mkdir *)
---

# /feature-spec: write a feature spec sheet

You are writing the **spec** (the *what* and *why*) for one unit of work in `weather_app`. You do not write code and you do not write the implementation plan; `/feature-plan` does that from your spec.

Arguments: `$ARGUMENTS`

## 1. Resolve the target

- A bare number `1`–`9` = **build phase** from `.claude/docs/project-overview.md` §15 (e.g. `5` = Weather: Home, City weather, Day detail).
- `F1`–`F9` = **feature** from §4 (e.g. `F3` = Home).
- Anything else, or no argument: stop and list the phases and features so the user can pick.

Build a slug from the title: `05-weather`, `F3-home`. Output path: `.claude/specs/<slug>.md`.

If that file already exists and `--fresh` was not passed, stop and say so (when run by `/feature`, the orchestrator decides whether to reuse it). Never silently overwrite a spec.

## 2. Read the sources (all of them, every time)

1. `CLAUDE.md` (repo root) for rules and precedence.
2. `.claude/docs/project-overview.md`: the target's section, plus every section it touches (screens §5, flows §6, decisions D1–D7 §7, entities §8, use cases §9, Bloc map §10, data layer §11, folder structure §13, quality §14).
3. `.claude/docs/tech-stack.md`: allowed packages and the "not using" list.
4. `.claude/docs/DESIGN.md`: components §5, screens §6, a11y §7, copy and ARB keys §8, goldens §9 for everything this target renders.
5. `.claude/docs/design/screens/*.png`: open the artboards named for this target in DESIGN.md §6.11 and look at them.
6. Existing specs in `.claude/specs/` and plans in `.claude/plans/` for earlier phases, so you know what already exists and don't re-spec it.
7. The current code under `lib/` and `test/` (Glob/Grep) to confirm what is actually built. Trust the code over an old spec if they differ, and note the difference.

If two sources disagree, do not pick one. Record it under Open questions.

## 3. Write the spec

Use exactly this structure. Be specific: real class names, file paths, ARB keys, token names, failure types. Pull from the docs; don't invent behaviour they don't describe.

```markdown
# Spec <slug>: <title>

> Source: project-overview.md §… · DESIGN.md §… · Status: draft · Written: <YYYY-MM-DD>

## 1. Goal
One paragraph: what the user gets and which template pattern this demonstrates (§1 table).

## 2. Scope
**In:** bullet list.
**Out (deferred to phase N):** bullet list, so the coder doesn't drift.

## 3. Dependencies
Phases/features that must already exist, and what this one assumes from them (contracts, widgets, DI, routes). Flag anything missing in the codebase.

## 4. User stories and acceptance criteria
Numbered stories (US-1…). Each has Given/When/Then criteria that a test can check.

## 5. Screens and states
Per screen: route, layout per breakpoint (compact/medium/expanded), components used (DESIGN.md names), and every state: loading, content, stale, offline, empty, error. Reference the artboard PNG names.

## 6. Domain
Entities, value objects, failures and use cases touched (new vs existing), with signatures. Pure logic (aggregators, calculators, mappers) called out with the cases it must handle.

## 7. Data
Endpoints, DTOs, mappers, data sources, repository contract, Drift tables/migrations, SharedPreferences keys, cache rules (D1, D7).

## 8. State management
Each Bloc/Cubit from §10: events, states (freezed unions), transformers, and the emission sequence for each flow.

## 9. Navigation
Routes, guards, typed arguments, entry and exit points.

## 10. Copy and localization
Table of every ARB key used: key, EN, HI (mark "needs native review" when unsure). New keys flagged as new.

## 11. Accessibility
Semantics labels, merged labels, tap targets, text-scale behaviour (1.3 / 1.6 / 2.0), reduce-motion.

## 12. Decisions that apply
Which of D1–D7 and which CLAUDE.md rules constrain this work, one line each on how.

## 13. Edge cases and errors
Failure → UI mapping (DESIGN.md §8.3) for this target, plus odd inputs (partial days, GPS jitter, 10-favourite cap, empty API fields…).

## 14. Testing requirements
Unit, bloc, widget, golden (exact list from DESIGN.md §9 that applies), integration. Coverage targets from §14.

## 15. Definition of done
Checkbox list: every acceptance criterion, plus the CLAUDE.md quality gates (codegen clean, analyze 0, format, tests, coverage).

## 16. Open questions
Numbered. Mark each **[blocking]** (can't build correctly without an answer) or **[non-blocking]** (state the default you assumed). Write "None" if there are none.
```

## 4. Save and report

- `mkdir -p .claude/specs`, then write the file.
- Reply with: the path, a 3–5 line summary, and the open questions (blocking ones first). Nothing else.
