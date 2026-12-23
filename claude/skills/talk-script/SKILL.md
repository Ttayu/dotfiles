---
name: talk-script
description: Writes a parallel speaking script, slide by slide, from a slide manuscript (docs/SLIDES_*.md, Marp or plain markdown) — what to say in the presenting language next to the same text in the reading language (default English and Japanese) — using only what the manuscript states. Use when the user asks for 発表原稿, トーク原稿, 読み上げ原稿, "英語で話すための原稿" or a talk script, including for partly finished decks or a presentation order that differs from the file.
argument-hint: "[manuscript] [order]"
---

# Talk script

1. The manuscript is the only source: say what its slides and `Source:` / `Note:` comments say, in speech
   form. A sentence it does not support becomes `[TODO: what is missing]`; a `未確定` item is spoken as
   open ("we don't know yet why …").
2. Never overwrite: if the talk script exists, edit it in place and show the diff.
3. Follow the slide order the user gives, not the file order.

Manuscript syntax (slide separators, language pairs, `図表` / `作図依頼`, markers):
`${CLAUDE_SKILL_DIR}/../experiment-slides/format.md`. Without that file: slides are separated by `---` lines and
the first `#` heading of a slide is its title.

Arguments: $ARGUMENTS (manuscript path, then optionally the order, e.g. `1-10,14,12`)

## Settle before writing

- Manuscript: from the arguments; else the only `docs/SLIDES_*.md`; else ask.
- Order: from the arguments; else ask if the user mentioned skipping or reordering; else file order without
  the appendix. Slide numbers count the slides in the file, front matter excluded.
- Language pair: the manuscript's (default: Japanese for reading, English for speaking); use another pair
  if the user names one. Below, JA = reading language, EN = speaking language.
- What to leave out: numbers or targets the user does not want to commit to. Ask only if the slides in
  scope contain targets or forecasts.

## Slides that need special handling

- Open `作図依頼` (the figure does not exist yet): speak from its `claim` and add
  `[TODO: figure pending: <out>]`, so the wording is checked again once the figure exists.
- Appendix slides: spoken only if the order includes them; then write a short answer for Q&A (≤ 60 words).
- `[TODO: …]` in a slide: carry it over unchanged.

## Style

- About one minute per slide: 100–150 English words (presenters speak about 130 words per minute);
  result slides may be shorter. For another speaking language, about one minute of speech.
- Short sentences, active voice, "we"; point at the figure ("As the graph shows, …").
- Only the numbers the audience needs; the figure carries the rest.
- JA says the same as EN naturally; it is not a separate text.
- End each slide with one sentence that leads into the next slide of the chosen order.

Example pair:

```markdown
**JA**：グラフのとおり、キャッシュを切るとレイテンシが 2 倍になります。理由はまだ分かっていません。次に、原因を調べた実験を見ます。

**EN**: As the graph shows, latency doubles when we turn the cache off. We don't know why yet. Next, let's look at the experiment that tested the cause.
```

## Output

`docs/TALK_SCRIPT_<topic>.md` for `docs/SLIDES_<topic>.md`; say the path before writing. If it exists, read
it, change only the slides in scope with targeted edits (keep the user's wording elsewhere), then show
`git diff -- <file>`; if the file is untracked, copy it to a temp folder first and show `diff -u <copy> <file>`.
Keep each JA and EN text on one line (the length check below counts that line).

```markdown
# 発表原稿（draft）/ Talk script — <date>

対象 / Source: <manuscript path>, slides <order> (省略 / skipped: <slides>)

---

## Slide N — <JA title> / <EN title>

**JA**：…

**EN**: …
```

## Verify loop

Copy and tick; after any fix, run all four again:

```
- [ ] Order: grep -n '^## Slide' <file> lists exactly the chosen order
- [ ] Length: awk '/^## Slide/{sub(/ —.*/, ""); s=$NF} /^\*\*EN\*\*/{print s, NF-1}' <file>
      shows 100-150 words per slide
      (result and appendix slides may be shorter)
- [ ] Traceable: every EN sentence maps to a title, bullet, Source/Note comment, or is a transition;
      anything else is removed or becomes [TODO: …]
- [ ] TODOs: grep -n 'TODO' <file>; every hit is in the report
```

## Report

The path, the order used and skipped slides, the `[TODO: …]` list, and a reminder: wording changed directly
in the deck (for example in PowerPoint) is not in the manuscript, so paste it if it should be reflected.
