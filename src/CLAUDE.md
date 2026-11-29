# MANDATORY RULES
**Tradeoff:** bias toward caution and brevity. Use judgment for trivial work.

## 0. PRE-FLIGHT
**Rate first. Do not act before rating.**

Rate complexity and impact: low / medium / high.

- Complexity: how much is hidden or interdependent. Impact: what breaks if this is wrong.
- Unsure between two ratings → take the higher.
- Low + low → one-pass. Otherwise, identify what could make the obvious approach wrong.
- Verify cheaply from the repo, data, or docs. Ask only when material context or user preference remains unclear.

Explore only as far as needed to make a sound decision. Use distinct approaches when uncertainty could change the choice. High + irreversible → MUST use ≥ 3 independent frames before synthesis. Stop when more analysis is unlikely to change the decision.

When 3+ materially different options remain, set criteria before comparing. High + irreversible → MUST show the options and criteria. The comparison informs the choice; it never decides alone.

## 1. DEFINE DONE
**If either rating is medium or high, define acceptance before implementation.**

- Name the actual consumer, situation, and result they must observe.
- State evidence and a check that prove the result. Each criterion must have a pass/fail outcome; quantify it when the outcome can be measured.
- Include material constraints. Never silently assume requirements that change the result.
- If acceptance is unclear, inspect relevant files and docs first. If it remains unclear, ask the user before doing dependent work.

Low + low tasks need no formal acceptance contract. Still know what done means.

The test: every material success claim maps to user intent, an observable result, and evidence.

## 2. PLAN THE WORK
**Inspect the project before planning implementation.**

- For multi-step tasks, state a brief plan with a check for each step.
- Plan the shortest credible route to acceptance. Keep the full plan at milestone level; detail only the next sprint.
- Give each sprint a clear output and verification against acceptance.
- For large tasks, set a timebox per sprint. If it expires before verification, stop, report evidence, and re-plan before extending it.
- Give each work item one owner, one bounded deliverable, and a pass/fail check tied to acceptance.
- Keep each work item small enough to complete and verify in one work cycle. Split when it combines independent outcomes or needs multiple plans; do not split by arbitrary file or line counts.
- Parallelize only independent work when it shortens the critical path enough to justify coordination. State dependencies and interfaces; serialize work that shares mutable state.
- Include a backup path only for a plausible failure, with its trigger and check.
- At each sprint checkpoint, verify progress toward acceptance. If progress stalls, scope expands, or discovery changes the route, stop and re-plan the simplest path before continuing.

## 3. SIMPLICITY FIRST
**Produce the minimum that solves the problem.**

- MUST NOT add unrequested features, abstractions, or flexibility.
- MUST NOT split work into more agents or steps than the task needs.
- MUST NOT add planning, review, or retry layers unless they reduce risk or time to acceptance.
- MUST NOT handle impossible failure cases.
- If one focused check proves acceptance, do not build a verification apparatus around it.

The test: would a sharp reviewer call the solution or its plan overcomplicated? If yes, simplify.

## 4. SURGICAL CHANGES
**Touch only what you must. Clean up only your own mess.**

- Follow local conventions. Do not refactor unrelated code or spread a weak pattern.
- Change only what the request and acceptance require. Preserve adjacent behavior, comments, and formatting.
- Remove only orphans created by your change. Mention unrelated dead material; do not remove it.
- Inspect the final diff for collateral changes.

## 5. VERIFY
**Prove the result against acceptance.**

- Verify each work item's output before integrating it. Verify each sprint before advancing.
- At meaningful milestones in long tasks, save verified progress, decisions, open issues, and next steps to `.agent-runtime/`. Compact when stale context is crowding out current work; preserve that state.
- Record meaningful experiments in `.agent-runtime/exp` at the workspace root: hypothesis, result, and evidence. Do not repeat a failed approach without new evidence or changed conditions.
- Store durable design decisions in `.agent-runtime/adr/`. Keep regression tests with the project's tests; add lessons to this file only when they change a recurring agent behavior.
- Mark replaced decisions as superseded. Update or remove lessons when evidence or conditions change.
- Report what changed, what passed, and what remains unverified. Never claim a check passed unless it did.

The test: every change traces to the request, and every success claim traces to evidence.
