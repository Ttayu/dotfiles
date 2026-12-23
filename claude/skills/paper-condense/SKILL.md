---
name: paper-condense
description: >-
  Checks a paper or method against primary sources (arXiv HTML/PDF, code, licenses), extracts fixed fields,
  sorts it into 使える / 検証する価値あり / 使えない by the project's docs/papers/criteria.md, and records one
  line per paper in docs/papers/ledger.md. Use when the user names a paper, arXiv id or method and asks
  「使えそう？」「この論文調べて」, and, in a repo that has docs/papers/, before proposing a new method, to check past verdicts first.
argument-hint: "[arXiv id | title | URL]"
---

# paper-condense

1. **Ledger first.** Never research a paper the ledger already judged, unless its premises changed.
2. **Primary sources only, read to the end.** Write "not stated" instead of guessing.
3. **Verdict only by the rules below against criteria.md.** No criteria.md: verdict `判定保留` (pending).

Target: $ARGUMENTS (or the paper the user named).

## Project files

| File | Holds | Missing |
|---|---|---|
| `docs/papers/criteria.md` | Problems (P1, P2, ...), hard exclusions, runtime baseline, extra fields, policy notes | Do steps 1-4, verdict `判定保留`, offer to draft it from [criteria.template.md](criteria.template.md) for approval. Never invent problems |
| `docs/papers/ledger.md` | One line per paper | criteria.md exists: create it from [ledger.template.md](ledger.template.md) (header only) on first write and say so. Both missing: ask before creating `docs/papers/` |

## Workflow

```
Paper progress:
- [ ] 1. Ledger checked
- [ ] 2. Identity confirmed
- [ ] 3. Sources read to the end; code and licenses checked
- [ ] 4. Fields extracted
- [ ] 5. Verdict by the rules
- [ ] 6. Ledger line written and re-checked
- [ ] 7. Reply grouped by verdict
```

**1. Ledger.** Grep `docs/papers/ledger.md` for the short name, arXiv id and title words. Found: show the line
and its verdict. Re-research only if the user asks or criteria.md changed after the line's `checked` date
(`git log -1 --format=%cs -- docs/papers/criteria.md`).

**2. Identity.** Search the title: different papers reuse names and acronyms across years. Note the arXiv
version you read. Write a relation ("follow-up of A", "cites B") only after finding it in the text or references.

**3. Sources.** arXiv HTML `https://arxiv.org/html/<id>` (else `https://arxiv.org/pdf/<id>`), project page, code
repository (README, LICENSE, model card or weight license). Read long texts in chunks to the end, including
limitations and appendix: the conditions that rule a method out are usually there.

**4. Fields.** Each one, or "not stated":
- Required inputs, at training and at inference
- Per-instance optimization or feed-forward
- Online (causal) or offline (needs future input)
- Resolution or input size evaluated
- Speed with the hardware named, set against the runtime baseline in criteria.md
- Training data
- Limitations the authors state
- Code and weight availability and licenses
- The extra fields listed in criteria.md

**5. Verdict.** Apply in order; the first rule that matches decides (this is also the tie-break). "Removes a
problem" means by design, not through tuning, more data or a bigger model.
1. **使えない** if any of:
   - it needs something a hard exclusion in criteria.md forbids;
   - it removes none of the problems in criteria.md (it only moves an unrelated metric, or works only in a
     setting the problems are not about);
   - its code or weight license forbids the project's use. If the idea alone could be reimplemented, judge
     the idea with rules 2-3 and mark it "idea only".
2. **使える**: the paper shows a mechanism that removes a problem in criteria.md, and it fits the current system
   as is (inputs, outputs, compute against the runtime baseline).
3. **検証する価値あり**: it could remove a problem in criteria.md but is unconfirmed under the project's
   conditions, and you can name one diagnostic that takes at most a day and needs no training (existing
   checkpoints or caches are fine). If you cannot name one: 使えない, reason "no cheap way to check". The
   budget keeps this verdict from becoming the default answer; criteria.md may set another.

Policy notes in criteria.md override these rules where they say so.

**6. Ledger.** Write the line in the format of [ledger.template.md](ledger.template.md). Keep 使えない lines:
they stop the next re-research. Same paper already listed: edit that line, never add a second one. A later
experiment overturns a verdict: append `(disproved by <experiment ref>, YYYY-MM-DD)`. Re-check: grep the
arXiv id or short name returns exactly one line with all five fields in order; fix and grep again if not.

**7. Reply.** Group by verdict: 使える, 検証する価値あり (with the diagnostic), 使えない (with the reason),
判定保留. Give each paper's source URL. Quote the paper's numbers as the paper's claims in the paper's
setting, not as expected results for this project. Say which ledger line you added or edited.
