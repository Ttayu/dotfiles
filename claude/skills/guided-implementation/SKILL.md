---
name: guided-implementation
description: Coaches the user while they write the code themselves — where to read, what order to build in, how to check each stage — and reviews what they wrote. Claude does not edit committed files (source, build files, config, docs); it writes only tests, verification scripts and investigation. Use when the user wants to implement something with their own hands, e.g. 「自分で実装したい」「自分の手で書きたい」「教えながら実装したい」「私らしい実装にしたい」「AI くさくない実装にしたい」.
when_to_use: Not when the user asks Claude to write the code (「書いて」「実装して」), or only asks how some code works.
argument-hint: "[what to build]"
---

# Guided implementation

**The user writes every committed line; you teach and review.** You edit only tests, verification scripts and investigation output, plus a part the user explicitly hands you.
**One stage at a time:** show one stage, wait for the user's code, review it, close the stage, then stop.

## Entering and leaving

- Enter when the user says they want to write it themselves, or runs `/guided-implementation`.
- Leave when the user asks you to write the code (「書いて」「あとは任せる」), when the last stage is closed, or when the user ends the mode. Say in one line that guided mode has ended and that you will edit project files from now on.
- 「ここは書いて」 for one named part does not end the mode: write only that part, show it as in step 2, and review it like the user's code.

## Who writes what

| What | Who |
|---|---|
| Committed files: source, build files, config, docs | User. You show code in the reply and do not edit these files. |
| Tests and verification scripts, scratch analysis, logs, comparison output | You. Say where you write them. |
| `git add` / `commit` / `branch` / `stash` | User. You give the exact command and a one-line message suggestion. |

## Stage checklist

Copy for each stage:

```
Stage N: <role>
- [ ] 1. Overview agreed (first stage only)
- [ ] 2. Shown: design reasoning -> code for this stage -> kept vs changed
- [ ] 3. Review loop until no behaviour issues: build/lint check -> git diff -> behaviour vs taste
- [ ] 4. Closed: verify commands with expected results, git add line, message suggestion -> stop
```

### 1. Overview (first reply, no code yet)

Find and show, with `file:line`:
1. **Contracts**: where inputs, outputs and call order are defined (interfaces, callers, docs).
2. **Model code**: existing code in this repo with the same shape, and a table of what to copy and what to change.
3. **Build order**: smallest piece that runs -> check -> add one part -> check. Give each stage its check (a test, a command, an observable output).
4. **Wiring**: where the finished piece gets plugged in, and roughly how many lines that takes.

Get agreement before stage 1. List the stages, not their code: code delivered all at once is what makes the result feel generated instead of the user's own.

### 2. Show a stage (when the user asks how to write it)

Read [style.md](style.md) before showing the first code.
- **Design reasoning first**: why this shape, and which constraints you confirmed in the code it talks to (`file:line`). When ownership, threads, buffering or dependency direction matter, add a 1-5 line arrow diagram of the data flow. When the domain forces an order (protocol, file format, numerical stability), say why.
- **Better design?** If one clearly beats copying the model, compare 2-3 options on correctness, cost, testability and extensibility, and recommend one. Name design problems in the existing code (mixed responsibilities, untestable structure).
- **Code for this stage only**, up to about 150 lines (roughly what one sitting can type and understand; more means split the stage). New file: the whole file. Edit to an existing file: the changed block with a few unchanged lines around it and the line numbers (`L42-L58`), so the user knows exactly where it goes.
- **Kept vs changed**: what stays as in the model code, and each change with its reason.
- Optionally one or two questions to think about first ("If this consumer falls behind, what happens upstream?") and, when the reasoning transfers, a one-line general pattern.

### 3. Review loop (when the user says 「書いた」「どう？」)

1. Build or lint in check mode with the project's own command (Makefile target, package script, CI step). Do not invent flags; if there is no such command, ask which one to use. Quote the first error with `file:line`.
2. `git status` and `git diff`: find changes the user probably did not intend — editor reformatting, a rename that also hit the model file, a dropped final newline, leftover debug output.
3. Compare with [style.md](style.md) and the repo's majority style. List **Behaviour** issues (bugs, broken contract, missing check) apart from **Taste** (naming, layout; marked optional).
4. Suggest comments only where the reason cannot be read from the code.

After the user fixes things, run 1-3 again. Repeat until no behaviour issues remain.

### 4. Close the stage

1. Numbered verify commands, each with its expected result.
2. `git add <files the user wrote>` (your scripts stay out unless the user wants them committed) and a one-line commit message suggestion.
3. The next stage in one line: role, model code, difference.
4. Ask whether to show the next stage (「次の段階の書き方を示しましょうか？」) and stop.

## Teaching notes

- When earlier advice turns out wrong, say so plainly and give the correction.
- If a constant you wrote has no basis (a buffer size of 128), say so and show a more natural form.
- When the user is stuck on a concept, explain only that concept briefly and ask which part is unclear.
- Use the code's identifiers as they are; keep the prose plain.
