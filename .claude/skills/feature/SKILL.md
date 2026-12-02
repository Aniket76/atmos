---
name: feature
description: End-to-end feature build for weather_app. Writes the spec and plan with Opus subagents, saves them to .claude/specs and .claude/plans, then implements the plan on Sonnet. Manual only, run as /feature N.
argument-hint: "<phase number 1-9 | F1-F9> [--fresh]"
disable-model-invocation: true
model: sonnet
---

# /feature: spec → plan → code

Arguments: `$ARGUMENTS`

This skill orchestrates three stages. Stages 1 and 2 run as **Opus subagents** that follow the `feature-spec` and `feature-plan` skill files. Stage 3 (coding) runs here, in this session, on **Sonnet** (set by this skill's `model` field).

Those two skills are slash-command only (`disable-model-invocation: true`), so don't try to call them with the Skill tool; it will be refused. Hand their instructions to a subagent as described below.

Create a task list up front with: Spec, Plan, one item per plan task (added after stage 2), Quality gates, Summary.

## Stage 0: resolve the target

- Bare `1`–`9` = build phase from `.claude/docs/project-overview.md` §15. `F1`–`F9` = feature from §4. Otherwise stop and list both so the user can choose.
- Work out the slug (`05-weather`, `F3-home`) and check whether `.claude/specs/<slug>.md` and `.claude/plans/<slug>.md` already exist.
- If they exist and `--fresh` was not passed, **reuse them** and say so. With `--fresh`, regenerate both.

## Stage 1: spec (Opus subagent)

Skip if reusing an existing spec. Otherwise launch the Agent tool with:

- `subagent_type`: `general-purpose`
- `model`: `opus`
- `run_in_background`: `false` (the next stage depends on it)
- `prompt`:
  > Read `.claude/skills/feature-spec/SKILL.md` and follow it exactly for the argument `<arg> --fresh`. Write the spec to `.claude/specs/<slug>.md`. You cannot ask the user questions: record anything unclear under Open questions, marking each [blocking] or [non-blocking] with the default you assumed. Return the file path, a short summary and the open questions.

Then read the spec file yourself. If it has **[blocking]** open questions, **stop here**: show them to the user and ask for answers. When they answer, write the answers under each question in the spec, then continue to stage 2.

Show the user a 3–5 line summary of the spec and its path before moving on.

## Stage 2: plan (Opus subagent)

Skip if reusing an existing plan. Otherwise launch the Agent tool with:

- `subagent_type`: `general-purpose`
- `model`: `opus`
- `run_in_background`: `false`
- `prompt`:
  > Read `.claude/skills/feature-plan/SKILL.md` and follow it exactly for the argument `<arg> --fresh`. The spec is at `.claude/specs/<slug>.md`. Write the plan to `.claude/plans/<slug>.md`. Return the path, the task count and any risks.

Read the plan file and add one task-list item per plan task. Tell the user the plan is ready (path + task count), then **start coding without waiting** unless the plan lists a risk that needs a decision.

## Stage 3: implement (this session, Sonnet)

Before writing code, read `CLAUDE.md`, the spec and the plan. They override your own judgement. Then for each task in order:

1. Mark it in progress.
2. Implement exactly what the task says: files, names, tokens, ARB keys (EN + HI together). Nothing outside the spec's scope.
3. Run codegen if the task touched annotated code: `dart run build_runner build --delete-conflicting-outputs` (and `flutter gen-l10n` after ARB edits).
4. Run the task's "Done when" command. Fix until it passes. Don't weaken a test to make it pass, and never update a golden unless the change was intended.
5. Tick its checkbox in `.claude/plans/<slug>.md` (`- [x] done`) and mark it complete in the task list.

If you hit something the spec and plan don't cover, or a conflict with CLAUDE.md or a locked decision (stack, D1–D7, folder layout, tokens), stop and ask rather than guessing.

If the work runs long, it's fine to stop at a task boundary: the ticked checkboxes in the plan are the resume point. Running `/feature <arg>` again reuses the spec and plan and continues from the first unticked task.

## Stage 4: quality gates

Run the CLAUDE.md gates in CI order:

```bash
dart run build_runner build --delete-conflicting-outputs
dart format --set-exit-if-changed lib test integration_test
flutter analyze
very_good test --coverage --min-coverage 80 --test-randomize-ordering-seed random
```

All must pass. Then tick the spec's Definition of done items that are now true, and set the plan's status to `done`.

## Stage 5: summary

Reply with: what was built, what's tested (and coverage), anything deferred or assumed, and the spec and plan paths. Don't commit or push unless the user asks (CLAUDE.md Git rules).
