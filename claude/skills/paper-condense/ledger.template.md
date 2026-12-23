# Paper ledger

One line per paper, newest first, maintained by the paper-condense skill against [criteria.md](criteria.md).
A paper already listed is edited in place, never added twice. 使えない lines stay.

Format (five fields separated by ` | `):

`- [problems] Short name (year, arXiv id) | verdict: mechanism or reason | conditions | URL | checked YYYY-MM-DD`

- problems: ids from criteria.md the paper addresses, `-` for none
- verdict: `使える: <mechanism>`, `検証する価値あり: <mechanism>; diagnostic: <check>`, `使えない: <reason>`,
  or `判定保留: no criteria`
- conditions: inputs; feed-forward or per-instance; online or offline; resolution; speed with hardware
  ("not stated" where the paper is silent)
- a later experiment that overturns the verdict appends `(disproved by <experiment ref>, YYYY-MM-DD)`

## Lines

<!-- Example lines for a fictional streaming speech-to-text project. Delete them when creating the real ledger. -->
- [P2] ExampleStream (2025, arXiv 2501.xxxxx) | 使える: caches encoder states across chunks, so each chunk costs constant time | audio only; feed-forward; online, 160 ms chunks; 16 kHz; 120 ms per chunk on 1 CPU core (baseline 450 ms) | https://arxiv.org/abs/2501.xxxxx | checked 2026-01-15
- [P3] ExampleGate (2024, arXiv 2406.xxxxx) | 検証する価値あり: voice-activity gate before decoding suppresses text in silence; diagnostic: run the gate on the existing silence test set with the current model (2 h, no training) | audio only; feed-forward; online; 16 kHz; not stated | https://arxiv.org/abs/2406.xxxxx | checked 2026-01-15
- [-] ExampleXL (2025, arXiv 2503.xxxxx) | 使えない: needs a GPU at inference (hard exclusion), gains only on clean read speech | audio only; feed-forward; offline; 16 kHz; 8x A100 for training, not stated for inference | https://arxiv.org/abs/2503.xxxxx | checked 2026-01-15
