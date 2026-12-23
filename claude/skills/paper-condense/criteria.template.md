# Paper criteria

What the paper-condense skill judges papers against. The user owns this file: Claude drafts changes and
the user approves them. Example content below is for a fictional streaming speech-to-text project.

## Problems

Numbered so ledger lines can cite them. A paper is relevant only if its mechanism removes one of these.

- P1: word error rate on accented speech is about twice that on the standard test set
- P2: latency from audio chunk to text is above 300 ms on one CPU core
- P3: text is produced during silence or background noise

## Hard exclusions

Any one makes a paper 使えない.

- Needs a GPU or a network service at inference (the product runs offline on CPU-only devices)
- Needs per-speaker enrollment audio
- Code or weights under a license that forbids commercial use (the idea alone may still be judged)

## Runtime baseline

Current system: 450 ms per 160 ms audio chunk on one CPU core, measured with the project's latency benchmark.
Report each paper's speed next to this number, with the paper's hardware.

## Extra fields

Extracted for every paper in addition to the generic fields:

- Languages evaluated
- Model size (parameters)
- Chunk size or look-ahead, if streaming

## Policy notes

Decisions that change the verdict rules, each with date and source.

- Full-utterance (non-streaming) methods are not 使えない for that alone: judge whether the mechanism works
  on chunks. (user, YYYY-MM-DD)
- Fine-tuning on project data is acceptable for a diagnostic of 検証する価値あり if it takes under 2 GPU-hours.
  (user, YYYY-MM-DD)
