---
name: slide-media
description: Makes the videos and figures a slide manuscript asks for — side-by-side comparison videos aligned by frame index, crops/zooms, frame montages, mask overlays and graphs — and checks each output's frame count, fps and size with bundled ffprobe scripts. Use when the user asks to make or fix a figure or video for slides, or to fulfil 作図依頼 blocks in docs/SLIDES_*.md — "作図依頼を作って", "スライド用の比較動画", "スライドに載せる動画を作って".
when_to_use: Plots or videos that are not for slides use ordinary tools, not this skill.
allowed-tools:
  - Bash(ffprobe *)
  - Bash("${CLAUDE_SKILL_DIR}/scripts/probe.sh" *)
  - Bash("${CLAUDE_SKILL_DIR}/scripts/verify.sh" *)
---

# Slide media

1. Panels show the same source frame: align by frame index, never by time. A video is done only when
   `verify.sh` passes on it.
2. Never overwrite: write where the request's `out` says, else the default below; replace an existing
   file only when the user asked to redo that file, and say so.
3. Check that the output is technically right; whether it supports the claim is the user's call. Hand it
   over as image-evaluation-handoff describes (if available): paths and what to look at, no verdict.

Request syntax (`作図依頼` keys `claim`, `sources`, `layout`, `labels`, `frames`, `crop`, `out`) and the
`図表` line that replaces a fulfilled request: `${CLAUDE_SKILL_DIR}/../experiment-slides/format.md`. Without that
file, ask the user for the same fields.

## Requirements

- FFmpeg 4.1 or newer with ffprobe (tested on 9.1; `xstack`, used for grids, arrived in 4.1). Check
  `ffmpeg -hide_banner -version | head -1`; if missing, stop and ask the user to install FFmpeg.
- Labels need `drawtext` (FFmpeg built with libfreetype): `ffmpeg -hide_banner -filters | grep -w drawtext`.
  Without it, run stack.sh with `--no-labels` and draw labels with OpenCV (`cv2.putText`).
- Non-ASCII labels need a font with those glyphs: `--font "$(fc-match -f '%{file}' 'sans:lang=ja')"`.
- Overlays and graphs: Python through uv, e.g. `uv run --with opencv-python-headless --with numpy python x.py`,
  `uv run --with matplotlib python x.py`.

## Scripts

Run them as `"${CLAUDE_SKILL_DIR}/scripts/<name>"`; there is no need to read them.

| script | does | prints |
|---|---|---|
| `probe.sh FILE...` | decodes each file and counts its frames | `frames=N fps=NUM/DEN size=WxH FILE` per file |
| `verify.sh OUT --frames N [--fps R] [--size WxH]` | compares OUT with the expected values | `ok …` (exit 0) or one `FAIL field: got … want …` per mismatch (exit 1) |
| `stack.sh -o OUT [options] IN...` | side-by-side video (one input: a labelled cut), then runs verify.sh | as verify.sh |

stack.sh options: `-f A-B` source frames (0-based, inclusive; default all frames of the shortest input) ·
`-r FPS` (default: first input's average rate, so the first panel plays at real speed; probe.sh's fps is
r_frame_rate, which can read 1000/1 for a variable-rate recording, and stack.sh warns above 120) ·
`-H PX` panel height (default: smallest input, so no panel is enlarged) · `-l LABEL` once per input (default `dir/file`; each panel also shows its source frame number) ·
`--crop X,Y,W,H` fractions of each frame, enlarged with nearest-neighbour · `--pad` pad to the tallest
input instead of scaling (keeps native pixel scale) · `--lossless` · `--font FILE` · `--no-labels` ·
`--replace`.

## Workflow

Copy and tick:

```
- [ ] 1. Read the request; ask if claim, sources or layout are unclear
- [ ] 2. Probe every source
- [ ] 3. Decide output path and expected frames / fps / size; tell the user the path
- [ ] 4. Render
- [ ] 5. Verify loop until ok
- [ ] 6. Look at one frame: layout, labels, crop
- [ ] 7. Update the manuscript and report
```

**Step 3.** Output path: the request's `out`; else `<folder of the first source>/slide_figures/<name>.<ext>`,
next to the experiment outputs, which usually stay out of git (large media should not go into `docs/`).
Expected frames: `B-A+1` for a range (B clipped to the shortest source), 1 for a still.

**Step 5.** Run `verify.sh` (stack.sh runs it itself). On `FAIL`, fix, re-render, verify again:

| symptom | cause | fix |
|---|---|---|
| one frame more or fewer | range end treated as exclusive | ranges are inclusive: `B-A+1` frames |
| frames dropped or duplicated | inputs not on one timestamp grid, or no output rate | per input `settb=1/FPS,setpts=N`, output `-r FPS` (what stack.sh does) |
| "not divisible by 2" | yuv420p needs even sizes | `scale=-2:H` with even H, or `pad=ceil(iw/2)*2:…` |

**Step 6.** `ffmpeg -v error -y -i OUT -vf "select=eq(n\,K)" -frames:v 1 /tmp/<name>_check.png`, then view it:
panel order, labels readable (boxes mean a missing font), crop shows the requested region. Fix and go back
to step 4 if not. This checks the craft, not the claim.

**Step 7.** If the output fulfils a `作図依頼`, replace the whole block with a `図表` line (path, frames,
region, what to watch; syntax in format.md) and show the diff. Report the path, the frame range and what
to look at.

## Recipes

Encoding for anything you render: `-c:v libx264 -crf 18 -pix_fmt yuv420p -an` (CRF 18 is visually
near-lossless for x264; yuv420p plays in PowerPoint and browsers). If the output feeds further processing:
`-c:v libx264rgb -crf 0` (exactly lossless; most players cannot show it).

- **Side by side, cut, crop/zoom**: stack.sh.
- **Grid C×R**: one stack.sh row per line with the same `-H`, then stack the rows, padding narrower ones to
  the widest width W: `[1:v]pad=W:ih:(ow-iw)/2:0[r1];[0:v][r1]vstack=inputs=2:shortest=1`, output `-r FPS`.
  Expected frames: the shortest row.
- **Frame montage** (a still shows the point better):
  `ffmpeg -v error -i IN -vf "drawtext=text='frame %{eif\:n\:d}':fontsize=24:fontcolor=white:box=1:boxcolor=black@0.6:x=8:y=8,select='eq(n\,A)+eq(n\,B)+eq(n\,C)',tile=3x1" -frames:v 1 OUT.png`.
  `drawtext` comes before `select` so the labels show source frame numbers. Verify with `--frames 1`.
- **Mask overlay** (OpenCV script): source left, overlay right. Inside each mask blend
  `(1-a)*frame + a*colour` with `a = 0.5` (equal weight keeps the texture under the mask visible and the
  colour unmistakable; change it only on request), outline the mask actually used, write the frame index
  and mask coverage (% of pixels) on the frame, add a legend row. Re-encode with the settings above, verify.
- **Graph** (matplotlib): if a chart-design skill such as dataviz is available, follow it. Otherwise:
  before/after panels share axes ranges and colours; events the claim depends on (phase changes,
  window boundaries, restarts) are shaded bands with a legend entry; axes carry units. Save PNG at
  200 dpi (a 6.4-inch figure becomes 1280 px wide, sharp on a full-width slide); check the size with
  probe.sh.

## Scripts you write

Anything beyond one ffmpeg command goes in a script: where the project keeps such scripts, else next to the
output (`make_<name>.py` or `.sh`), with a docstring saying what it shows and how to rerun it. If the project
keeps such scripts in its tests folder
as `test_*.py`, put all work under `if __name__ == "__main__":`: pytest imports every `test_*.py` while
collecting and would otherwise render media.
