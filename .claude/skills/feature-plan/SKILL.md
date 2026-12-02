---
name: feature-plan
description: Turn a weather_app spec in .claude/specs/ into a step-by-step implementation plan saved to .claude/plans/. Manual only, run as /feature-plan N.
argument-hint: "<phase number 1-9 | F1-F9> [--fresh]"
disable-model-invocation: true
model: opus
allowed-tools: Read, Glob, Grep, Write, Bash(ls *), Bash(mkdir *)
---

# /feature-plan: write the implementation plan

You are turning an approved spec into an ordered build plan (the *how*). You do not write code. The plan must be detailed enough that a different, faster model can follow it task by task without re-reading every doc.

Arguments: `$ARGUMENTS`

## 1. Find the spec

Resolve the target the same way `/feature-spec` does (bare `1`–`9` = build phase §15, `F1`–`F9` = feature §4) and find `.claude/specs/<slug>.md` (Glob `.claude/specs/<NN>-*.md` or `.claude/specs/F<N>-*.md`).

- No spec: stop and tell the user to run `/feature-spec <arg>` first.
- Spec has **[blocking]** open questions with no answer written under them: stop and list them.
- Plan already exists at `.claude/plans/<slug>.md` and `--fresh` was not passed: stop and say so.

## 2. Read

1. The spec, fully.
2. `CLAUDE.md`, plus the sections of `.claude/docs/project-overview.md`, `tech-stack.md` and `DESIGN.md` the spec cites.
3. The current code: Glob `lib/` and `test/`, and read every file the plan will change, so tasks say "edit X" vs "create X" correctly and reuse what exists.

## 3. Write the plan

Order: **domain → data → presentation**, tests in the same task as the code they cover (CLAUDE.md "How we work"). Each task is small enough for one focused change (roughly 1–5 files) and ends in a green state.

```markdown
# Plan <slug>: <title>

> Spec: .claude/specs/<slug>.md · Written: <YYYY-MM-DD> · Status: not started

## Summary
3–5 lines: approach, key risks, anything reused from earlier phases.

## File map
| Path | Create / Edit | Purpose |
|---|---|---|

## Packages and codegen
Packages needed (must be in tech-stack.md; if one isn't installed yet, the exact `flutter pub add` line). Codegen commands to run and when.

## Tasks

### T1. <imperative title>  · layer: domain
- **Files:** …
- **Do:** precise steps: class names, signatures, freezed unions, annotations, tokens, ARB keys.
- **Tests:** test file paths and the named cases (`'emits [loading, success] when …'`).
- **Covers:** US-1, AC-1.2 (from the spec)
- **Done when:** the command(s) that must pass, e.g. `flutter test test/features/weather/domain`.
- [ ] done

### T2. …

## Quality gates (final task)
The CLAUDE.md gate commands in CI order, coverage target, goldens to generate (`--update-goldens` only for new goldens), integration test if the spec asks.

## Spec coverage check
| Acceptance criterion | Task(s) |
|---|---|
Every criterion in the spec appears here. If one has no task, add a task.

## Notes for the coder
Gotchas, decisions D1–D7 that are easy to break here, things NOT to do in this phase.
```

## 4. Save and report

- `mkdir -p .claude/plans`, then write the file.
- Reply with: the path, task count, and any risks or assumptions. Nothing else.
