---
name: experiment-slides
description: Writes and updates slide manuscripts (docs/SLIDES_*.md, Marp-compatible markdown) that explain each problem along seven axes (症状→指標→因子→機序→介入 or 対処→副作用) and close it with 考察, with every number taken from experiment logs, and checks them for consistency. Use when the user asks to put experiment results into slides or to write, restructure or check a slide manuscript — "スライドにまとめて", "スライド原稿", "進捗報告のスライド", "SLIDES を更新して".
when_to_use: Also when an experiment has just finished in a repository that has docs/SLIDES_*.md, to propose (not make) a slide update. Figures and videos for the slides belong to slide-media, speaking scripts to talk-script.
argument-hint: "[manuscript or topic] [what to add]"
allowed-tools: Bash(uv run --no-project python "${CLAUDE_SKILL_DIR}/scripts/check_manuscript.py" *)
---

# Experiment slides

1. Edit a manuscript only when the user asked for slide work. If you are here because an experiment
   finished, propose the update in one sentence and stop.
2. Every number comes from a log or script output read in this session and is cited in the slide's
   `Source:` comment. Anything else is `[TODO: …]` or an estimate marked `見積` / `est.`.
3. Each `未確定` item is stated once, in the 考察 of its problem, and no other slide asserts its answer.

Syntax (naming, language pairs, `図表` / `作図依頼`, markers, template) is in [format.md](format.md),
shared with slide-media and talk-script. Read it before writing.

Request: $ARGUMENTS

## Choose the file

- Update the `docs/SLIDES_<topic>.md` that matches the request; if several could, ask which.
- If none exists, say "creating docs/SLIDES_<topic>.md" and start from the template in format.md.
  Never overwrite another file, and never start a second manuscript for the same talk.

## Story shape: one problem = 3–4 slides along the seven axes

| Slide | Items | Content |
|---|---|---|
| 1 | 症状 + 指標 | What goes wrong and under which conditions, shown as a figure; the number that stands for it, and what that number misses. Open with one 仕組み sentence (how the system works here) if the audience needs it |
| 2 | 因子 + 機序 | The candidate factors, each marked 疑い, 確認済み or 除外済み; the causal path from the factor to the symptom, marked the same way; the experiment that tested it (script path) |
| 3 | 介入 or 対処, 副作用, 考察 | What changed and why: 介入 if it treats the factor or the mechanism, 対処 if it treats the symptom, or if the mechanism is not stated or is 除外済み. The metric before and after as a figure, and why it moved: through the 機序 of slide 2, or another way. What else moved, cost included. Then what is confirmed, what is 未確定, what comes next |

No axis is left out: one that was not measured is a `[TODO: …]`, one that is `unknown` in the run record, or an
`unexplained:` line of it, is a `未確定` item. A factor or mechanism that is still 疑い keeps that mark on its slide, and the question it leaves open is a
`未確定` item in 考察. When 副作用 needs its own figure, 副作用 + 考察 is a fourth slide.
Use more slides only when one slide would need two figures. Detailed numbers and rejected approaches go to
appendix slides. Every problem keeps this shape, so the deck reads as one story.

## Writing rules

- Titles are plain claims ("症状：キャッシュを切るとレイテンシが 2 倍になる"), without slide numbers or codenames.
- A title plus 2–4 bullets carries the claim; detailed numbers go to the `Source:` comment or the appendix.
- A comparison says what information each side gets; if it is not the same, the slide says so.
- Cross-reference by section title, not slide number, while the order still changes.
- Figures: if a suitable file exists, a `図表` line that says what to watch; otherwise a `作図依頼` block.
  Title and summary slides need none.

## Workflow

Copy and tick:

```
- [ ] 1. Read format.md, the manuscript (if any) and the logs/outputs the request is about
- [ ] 2. Choose or create the file
- [ ] 3. Write the slides; gaps become [TODO: …]; disproved ideas move to the appendix
- [ ] 4. Consistency loop until it passes
- [ ] 5. Report
```

**Step 4: consistency loop**

1. Run `uv run --no-project python "${CLAUDE_SKILL_DIR}/scripts/check_manuscript.py" docs/SLIDES_<topic>.md`
   (needs uv and Python 3.9+, standard library only). It prints `error` lines (missing figure files,
   malformed `図表` / `作図依頼`, titles without their language-2 line, markers outside format.md) and
   `open` lines (`[TODO: …]`, `未確定`, open `作図依頼`).
2. Fix every error and run it again until it exits 0.
3. Then check what the script cannot: for each `未確定` line it lists, search the deck for a sentence
   that asserts the answer; every problem has the same shape; each number still matches its source.
4. If step 3 changed anything, go back to 1.

**Step 5: report**

- What changed, by slide title.
- The open lines from the last check run. Offer to make open `作図依頼` figures with slide-media.
- A slide edit never starts experiments; name the ones the open items would need.
