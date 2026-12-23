---
name: handover
description: >-
  Writes a fresh, short HANDOVER.md (goal, state, running jobs, next steps, open questions) so the next
  session continues without re-proposing settled ideas or drifting from the project's conventions, and
  routes lasting knowledge (rejected ideas, user corrections, conventions) to memory or CLAUDE.md instead.
  Run before /clear or /compact, or for a 引き継ぎ / handover note.
argument-hint: "[output path]"
disable-model-invocation: true
allowed-tools: Bash("${CLAUDE_SKILL_DIR}/scripts/check_paths.sh" *)
---

# Handover

The reader is the next session, which knows nothing of this one.

1. **HANDOVER.md holds only short-lived state.** Every lasting fact has one home (table below);
   HANDOVER.md links to it and never copies it, because two copies drift apart.
2. **Everything you name must exist now.** Check each path, function, flag, task id and claim against the
   repo before writing it; when the repo disagrees with what you believed, the repo wins and you say so.
   Say something ran only if you can point to its output (path, task id, commit).
3. **Write it fresh every time.** Do not restore or merge an old HANDOVER.md, and do not narrate history.

## Failure modes this prevents

- **Re-proposing settled ideas**: a rejection lived only in the conversation, so the next session suggests it again (step 2).
- **Drifting from conventions**: new code, outputs or logs land in other places or another style than the existing work (step 3).
- **Misreporting what ran**: a planned or half-finished run is reported as done (rule 2, State section).

## Where each kind of information lives

| Kind | Home |
|---|---|
| Rejected, disproved or superseded ideas | The project's ledger if it has one (e.g. `docs/experiments/labbook.yaml`, `docs/papers/ledger.md`); else auto memory |
| User corrections about how to work (style, reporting, layout) | Auto memory |
| Stable conventions: code style, directory and output layout, naming, evaluation settings | Project `CLAUDE.md` for repo-wide rules (propose the edit as a diff); auto memory for the current line of work |
| Goal, current state, running jobs, awaiting judgment, next steps, open questions | HANDOVER.md |

Use auto memory by its own conventions (the memory instructions in your context) and update an existing file
rather than adding a near-duplicate. If auto memory is off or unavailable, list the lasting items in your
reply and ask where they should go; never fold them into HANDOVER.md.

## Workflow

Copy this checklist and tick it off:

```
Handover progress:
- [ ] 1. Target and plan announced
- [ ] 2. Corrections and rejections routed to their homes
- [ ] 3. Decisions and conventions verified and routed
- [ ] 4. HANDOVER.md written from the template
- [ ] 5. Verify loop passed
- [ ] 6. Loading checked, reply sent
```

**1. Target and plan.** Output path: `$ARGUMENTS` if given, else `<git root>/HANDOVER.md`
(`git rev-parse --show-toplevel`), else `./HANDOVER.md`. Tell the user which files you will write or replace
(HANDOVER.md, memory files, a proposed CLAUDE.md diff). Replacing HANDOVER.md is the point of this skill; if
the old one is not tracked by git, say that it will be lost. Read the old one only to catch items that are
still open, and re-verify any you keep.

**2. Corrections and rejections.** Scan the conversation for every user correction, rejection and "we already
tried that". Route each to its home. These are the mistakes the next session would repeat.

**3. Decisions and conventions.** Collect every decision the user agreed to, with its date and source (user
quote, commit, doc section). The current policy goes to "Goal & policy"; lasting ones go to their home.
Conventions too: the code style, layout and naming the work actually uses, grepped per rule 2.

**4. Write** HANDOVER.md from the template below. Keep it under ~100 lines: it is loaded at every session start,
so every line costs context. Write paths relative to the repo root, in backticks.

**5. Verify loop.** Repeat until everything passes:
- `"${CLAUDE_SKILL_DIR}/scripts/check_paths.sh" <HANDOVER.md>` lists backticked paths that do not exist
  (relative to the file's git root). Fix or drop each `MISSING` line; ignore non-paths such as branch names.
- Grep every function, class and flag named under Key pointers.
- Every Done and Running item has an output you just checked (`ls`, `git log`, the job queue's status).
- Nothing is copied from memory or a ledger; it is linked.
- Each correction from step 2 is in its home.

**6. Loading and reply.** HANDOVER.md helps only if something loads it. Grep `HANDOVER` in the project's
`CLAUDE.md`, `.claude/CLAUDE.md` and `CLAUDE.local.md`. If none loads it, propose adding `@HANDOVER.md` (path
relative to that CLAUDE.md) and do not add it unasked. Do not add hooks for this. Reply with: files written
(absolute paths), what went to memory or a ledger, what you could not verify, and the loading status.

## Template

All sections are required, in this order.

```md
# HANDOVER (YYYY-MM-DD, branch <branch>, HEAD <short sha>, <clean | N uncommitted files>)

## Read first
- <memory file / ledger entry / CLAUDE.md section>: why it matters for the next step (one line each)

## Goal & policy
- The goal in 1-2 lines.
- Current agreed policy (date, source: user quote / commit / doc section).
- Explicitly rejected: <idea> (link to its home)

## State
- Done: <what> -> `<output path>` / <commit>
- Running: <task id>, `<log path>`, what to do when it finishes (only if running now)
- Awaiting user judgment: `<exact path to compare>` and what to look at
- Blocked: <what>, on <what>

## Next steps
1. <concrete step> (approved | proposed, needs approval)

## Open questions
- Measured and assumed kept apart; contradictions between sources listed, not resolved.

## Key pointers
- `<path>` (section, `file::function`, flags): why it matters
```
