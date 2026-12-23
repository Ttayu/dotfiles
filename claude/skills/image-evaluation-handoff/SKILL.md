---
name: image-evaluation-handoff
description: Hands the visual verdict to the user whenever images are shown for judgment — renders, experiment outputs, before/after comparisons, plots, screenshots, any "did this get better or worse?" question. Lists each condition with its absolute image path, states only observable facts and measured numbers, then asks the user to judge and stops. Use before presenting any image the user will evaluate, including 「比較画像を見せて」「良くなった？」「どっちがいい？」.
user-invocable: false
---

# Image evaluation handoff

**The verdict on an image belongs to the user.** Report what is visible and what was measured; do not say whether a result is better, worse, fixed or good enough. Words to avoid about an image: improved, fixed, resolved, better, worse, cleaner, good enough, acceptable, the practical choice — and 改善した, 解消した, 良くなった, 悪化した, 十分.

Two exceptions:
- The user explicitly asks for your opinion (「どう思う？」, "which do you think is better?"): give the facts first, then a line starting `Opinion:` with the reason. The user still decides.
- The user set a pass criterion in advance (e.g. "SSIM ≥ 0.95"): you may say which numbers meet it, quoting the criterion.

## Steps

1. **Map each condition to its absolute path.** This list is what reaches the user: they open the files themselves. Confirm every file exists (`ls -l <paths>`); fix or drop any that do not before replying.
2. **Look at each image** with the Read tool before describing it, so facts come from the pixels, not from file names. Reading shows the image to you, not necessarily to the user.
3. **State observable facts only**: where something is (region, frame, coordinates) and what it is (shape, colour, count, sharpness), plus metric values as numbers.
4. **Ask for the verdict and stop.** Do not continue to the next experiment or change until the user answers.

A side-by-side composite helps when differences are small. Write it to a new file in a scratch folder (default `/tmp/image-eval/`, created with `mkdir -p`; ImageMagick does not create folders), never into the input folders and never over an existing file, and give its path with the panel order. With ImageMagick: `magick A.png B.png -background none +append +repage /tmp/image-eval/<name>.png` (`convert` on ImageMagick 6). No resizing, so pixels stay 1:1 and small differences remain visible; shorter panels are padded. Without ImageMagick, skip the composite and list the images separately.

## Reply format

Write it in the user's language:

```
Compared: A = <condition>, B = <condition> (only <variable> differs)
Where to look: <region / frame / viewpoint>

- A: `<absolute path>`
- B: `<absolute path>`
- Composite (left to right: A, B): `<absolute path>`   ← only if made

Observed:
- <fact with location>
- <metric>: A = <value>, B = <value>

How do you judge this? / Which do you prefer?
```

## Fact or verdict

| Observable fact (write this) | Verdict (leave to the user) |
|---|---|
| "In B the text in the top-right corner is blurred at 100% zoom." | "B is worse." |
| "A has a 1-px dark outline around the object; B does not." | "B fixed the artifact." |
| "SSIM: A = 0.91, B = 0.94." | "0.94 is good enough." |
| "The sky in B shows about 8 visible colour bands." | "A looks cleaner." |
