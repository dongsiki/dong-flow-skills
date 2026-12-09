---
name: dong-flow
description: Run Dong Flow (동플로우, upgraded pocock-flow) end to end — grill-me, to-spec (+ DESIGN.md for UI/design), to-tickets, hybrid serial/parallel implement, code-review (+ visual QA), and retro — moving directly to the next stage as soon as one finishes. Use when the user says "동플로우", "dong-flow", "pocock-flow", or wants plan-to-retro coding or design execution in one go.
---

# Dong Flow (동플로우)

Take one piece of work from idea to retrospective by running six stages in order. Finish a stage, state in one line what it produced, then start the next stage immediately. Pause only where a stage asks the user for a decision or hits an escalation cap.

## Loading a stage skill

Each stage skill sits in a sibling folder: `../<stage>/SKILL.md`.

- Invoke the skill by name when supported.
- If invocation is unavailable or refused (`disable-model-invocation`), read `../<stage>/SKILL.md` and follow it directly.
- Resolve nested "Call the Skill tool with X" instructions the same way.

## Stages

1. **grill-me**: interview the user until the plan has zero ambiguity. Use `grill-with-docs` instead when the repo has docs or a glossary worth checking.
2. **to-spec**: turn the agreed plan into a spec. When the work involves web/app UI or graphic/panel design, read [`DESIGN-TRACK.md`](DESIGN-TRACK.md) here and lock `DESIGN.md` + a representative visual prototype before Stage 3.
3. **to-tickets**: break the spec into tracer-bullet tickets with explicit `Blocked by` edges.
4. **implement**: record the start point (`git rev-parse HEAD`) before the first edit, then execute the ticket frontier in rounds using the **Serial vs Parallel 4-Gate Check** below (with `tdd` where agreed seams allow; skip per-ticket review because stage 5 covers it). Update each ticket's `Status` in the ledger at every state change (`ready-for-agent` → `in-progress` → `merged (<sha>)` / `blocked (<reason>)`).
5. **code-review**: review everything since the stage 4 start point against the stage 2 spec (Standards + Spec axes). When stage 4 changed web/UI or graphic design deliverables, add the independent **Visual QA** axis defined in [`DESIGN-TRACK.md`](DESIGN-TRACK.md).
6. **retro**: run a retrospective on this session.

## Stage 4: Serial vs Parallel 4-Gate Check

Before each frontier round, classify ready tickets (`Blocked by` all done) through four gates. Default to **serial** whenever any gate is uncertain.

1. **Frontier size & Git**: the folder is a Git repo and at least **2** ready tickets exist on the frontier.
2. **Foundation isolation**: none of the parallel candidates touch shared foundation files — package manifests/lockfiles, build/lint/TS config, DB schema/migrations, global state/router/app entrypoint, shared types, or design tokens/global CSS. Run foundation tickets **serially first** and commit them before parallel rounds.
3. **Disjoint write-scope**: declare each candidate ticket's expected file/directory `write-scope` before dispatch; only tickets with **zero overlap** enter the same parallel batch (park overlapping tickets for the next round).
4. **Worth parallelizing & resource isolation**: each ticket is non-trivial (more than a 1–2 minute trivial edit) and uses isolated runtime resources (no shared port, DB, or single logged-in browser tab).

- **If all 4 gates pass**: read [`PARALLEL-FACTORY.md`](PARALLEL-FACTORY.md) and run the round in parallel worktree factory mode (cap 2–4 workers, watchdog, sequential merge queue, cleanup).
- **Otherwise**: implement the next ready ticket serially on the current branch, run typecheck/tests, commit, and re-evaluate the next frontier.

## When no issue tracker is set up

Use local ledger files instead of stopping:

- Spec: `.scratch/<feature-slug>/spec.md`
- Tickets: `.scratch/<feature-slug>/issues/<NN>-<slug>.md` (one file per ticket, in dependency order)

If the folder is not a Git repo, execute stage 4 serially, record the list of modified files instead of a commit hash, and review those files in stage 5.

## Finishing

Verify every ticket is `merged` (or explicitly reported `blocked`), `git status` is clean, and no stray worktrees or test servers remain. After retro, report the spec path, ticket ledger summary (including serial/parallel rounds), review summary per axis (including Visual QA when run), and retro candidates.
