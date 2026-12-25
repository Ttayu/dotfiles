# Slide manuscript format

The one syntax for slide manuscripts. experiment-slides writes it, slide-media fulfils its figure requests,
talk-script reads it. Change it here only; `scripts/check_manuscript.py` enforces the mechanical parts.

## Contents
- Files and naming
- Rendering choice
- Slides and language pairs
- Figure lines: `図表` and `作図依頼`
- Markers
- Template

## Files and naming

- One manuscript per talk: `docs/SLIDES_<topic>.md`. `<topic>` is a short lowercase ASCII slug with `_`
  (`SLIDES_cache_latency.md`). Its talk script is `docs/TALK_SCRIPT_<topic>.md`.
- Paths written in a manuscript are relative to the repository root (the directory that holds `docs/`).

## Rendering choice

The file is Marp-compatible markdown (front matter `marp: true`), so a Marp viewer can preview it. The
default workflow rebuilds the deck by hand (for example in PowerPoint) from the manuscript; that is why
figure lines are plain-text instructions, not embedded media. If the user renders the deck with Marp
instead, add `![w:900](path)` under the `図表` line of a still image; Marp does not play video.

## Slides and language pairs

- A line `---` separates slides. The first block is the front matter.
- Every title and bullet is a pair: language 1 (for reading) then language 2 (for presenting). Default
  pair: Japanese then English. A manuscript keeps the pair it was started with.
  - Title: `# <language 1>` and on the next line `## <language 2>`.
  - Bullet: `- <language 1>`, then the language-2 line indented two spaces under it.
- Language 2 renders language 1 faithfully in short spoken sentences; neither side adds a claim.
- Sources and speaker notes go in one HTML comment at the end of the slide:

  ```markdown
  <!--
  Source: results/bench/cache_off.log (p50 lines), scripts/bench.sh
  Note: point at the jump first.
  -->
  ```
- Appendix slides come last; their titles start `# 付録：` / `## Appendix: `.

## Figure lines

At most one per slide, and only when the slide's claim rests on a figure. Frame numbers are 0-based
source frame indices; ranges `A-B` include both ends (the same numbering FFmpeg's `n` uses).

### `図表` — the figure exists

```markdown
図表：`results/denoise_v2/slide_figures/edges.mp4` — frames 120-180, lower left: the sign's lettering stays sharp
```

A backticked path, ` — `, then what to watch. For a video, start with the frame range and name the
region; for an image, say what to look at.

### `作図依頼` — a figure request

Open until slide-media makes the figure and replaces the whole block with a `図表` line pointing at `out`.

```markdown
作図依頼：
- claim: the new denoiser keeps edges that the baseline blurs
- sources: `results/baseline/out.mp4`, `results/denoise_v2/out.mp4`
- layout: side-by-side
- labels: "baseline", "denoise v2"
- frames: 120-180
- crop: 0,0.5,0.5,0.5
- out: `results/denoise_v2/slide_figures/edges.mp4`
```

| key | required | value | default |
|---|---|---|---|
| `claim` | yes | the one sentence the figure must support | — |
| `sources` | yes | backticked paths, comma-separated, in panel order (left to right) | — |
| `layout` | yes | `side-by-side`, `grid CxR`, `montage`, `crop`, `overlay` or `graph`, then optional details | — |
| `labels` | no | one quoted label per source | `dir/file` of each source |
| `frames` | no | `A-B`, or `A, B, C` for a montage | all frames |
| `crop` | no | `X,Y,W,H` as fractions of the frame (same region at any resolution), or `none` | `none` |
| `out` | yes | backticked output path | — |

No other keys. A request is one block: the `作図依頼：` line, then one `- key: value` line per key.

## Markers

| marker | meaning | cleared when |
|---|---|---|
| `[TODO: <what is missing>]` | a gap: missing number, figure, wording or decision. Never filled by a guess | the author fills it; no deck is built while any remain |
| `未確定：<item>` (language 2: `Open: <item>`) | a question the evidence does not settle yet; intended deck content, stated once in the 考察 of its problem | an experiment settles it |
| `見積` / `est.` followed by `(<assumption>)` | an estimated number, not a measurement | a measured number replaces it |

No other markers (no bare `TODO`, `TBD`, `未定`).

## Template

````markdown
---
marp: true
paginate: true
---

# 症状：キャッシュを切るとレイテンシが 2 倍になる
## Symptom: latency doubles when the cache is off

- 仕組み：リクエストは先にキャッシュを引き、外れたときだけ DB を読む
  How it works: each request checks the cache first and reads the database only on a miss
- 症状：キャッシュを切ると p50 が 2 倍になる
  Symptom: with the cache off, p50 latency doubles
- 指標：p50 レイテンシ。遅い側の外れ値は見えない
  Metric: p50 latency; it does not show the slow outliers

図表：`results/bench/cache_off_vs_on.png` — the p50 line from the 12:00 mark on

<!--
Source: results/bench/cache_off.log (p50 lines)
-->

---

# 因子：接続プールの大きさが疑わしい
## Factor: the connection pool size is the suspect

- 因子：接続プールの大きさ（疑い）、クエリの重さ（疑い）
  Factors: connection pool size (suspected), query cost (suspected)
- 機序（疑い）：外れたリクエストが接続を待ち、待ち時間がレイテンシに加わる
  Mechanism (suspected): requests that miss wait for a connection, and the wait adds to the latency
- [TODO: 接続待ち時間の実測]
  [TODO: measured connection wait]

作図依頼：
- claim: connection wait grows with load while query time stays flat
- sources: `results/bench/trace.csv`
- layout: graph x=requests per second, y=ms; two lines: wait, query
- out: `results/bench/slide_figures/wait_vs_query.png`

---

# 介入：接続待ちをなくすために接続プールを広げる
## Intervention: enlarge the connection pool to remove the wait

- 指標：[TODO: p50 の変更前と変更後]
  Metric: [TODO: p50 before and after]
- 理由：[TODO: 接続待ちが減った分だけ p50 が下がったか]
  Why: [TODO: did p50 fall by as much as the wait did]
- 副作用：[TODO: DB のメモリ使用量]
  Side effect: [TODO: memory use of the database]
- 考察：[TODO: 確認できたことと次の実験]。未確定：クエリの重さがどれだけ効くか
  Discussion: [TODO: what is confirmed and the next experiment]. Open: how much the query cost contributes

作図依頼：
- claim: p50 falls after the change by as much as the wait does
- sources: `results/bench/pool_size.csv`
- layout: graph x=pool size, y=ms; two lines: p50, wait
- out: `results/bench/slide_figures/p50_before_after.png`
````
