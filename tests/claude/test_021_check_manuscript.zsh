#!/usr/bin/env zsh
# Behavior: claude/skills/experiment-slides/scripts/check_manuscript.py checks one manuscript in
# <tmp>/docs/ against format.md; paths resolve against <tmp>, where only results/fig.png exists.
# Output is compared without the "path:" prefix; the last field is the exit status.
#
# | case                 | slide body                                       | expect                          |
# |----------------------|--------------------------------------------------|---------------------------------|
# | clean                | title pair, 図表 to an existing file              | 0 errors, exit 0                |
# | figure missing       | 図表 to a path that does not exist                | error names the path, exit 1    |
# | figure no watch text | 図表 with a path but nothing after it             | error, exit 1                   |
# | title unpaired       | `# title` without `## ...` next                  | error, exit 1                   |
# | request open         | 作図依頼 with all required keys                   | one open item with out + claim  |
# | request bad key      | 作図依頼 without out, with an unknown key         | one error for each, exit 1      |
# | markers              | [TODO: x] pair, 未確定：y / bare TBD pair         | 3 open / 2 errors               |
# | markers 未定義        | `# 原因：未定義動作で落ちる` title pair           | 0 errors, exit 0                |
# | markers code span    | bullet pair citing `docs/TODO.md`                | 0 errors, exit 0                |
# | code fence           | missing 図表 inside a ``` block                   | ignored, exit 0                 |
# | two figures          | 図表 twice on one slide; once each on two slides  | error on the 2nd line / 0 errors |
source ${${(%):-%x}:A:h:h}/zsh/lib.zsh
py=$SBX_REPO/claude/skills/experiment-slides/scripts/check_manuscript.py
tmp=$(mktemp -d)
mkdir -p $tmp/docs $tmp/results && : >$tmp/results/fig.png
T=$'# 題\n## Title\n'
run() {  # run BODY -> findings without "path:", then "exit=N"
  print -r -- $'---\nmarp: true\n---\n'"$1" >$tmp/docs/SLIDES_t.md
  uv run --no-project python $py $tmp/docs/SLIDES_t.md | sed "s|^$tmp/docs/SLIDES_t.md:||"
  print -r -- "exit=$pipestatus[1]"
}

check "clean" "$(run "$T"$'図表：`results/fig.png` — the left panel')" $'0 error(s), 0 open item(s)\nexit=0'
check "figure missing" "$(run "$T"$'図表：`results/none.png` — x')" \
  $'6: error: figure not found: results/none.png\n1 error(s), 0 open item(s)\nexit=1'
check "figure no watch text" "$(run "$T"$'図表：`results/fig.png`' | head -1)" \
  "6: error: 図表 needs \`path\` — what to watch"
check "title unpaired" "$(run $'# 題\n- a\n  a' | head -1)" \
  "4: error: title without its language-2 line (## ...) right after"
check "request open" "$(run "$T"$'作図依頼：\n- claim: c\n- sources: `results/fig.png`\n- layout: graph\n- out: `results/o.png`')" \
  $'6: open: 作図依頼 -> results/o.png: c\n0 error(s), 1 open item(s)\nexit=0'
check "request bad key" "$(run "$T"$'作図依頼：\n- claim: c\n- sources: `results/fig.png`\n- layout: graph\n- size: big')" \
  $'6: error: 作図依頼 missing key(s): out\n6: error: 作図依頼 unknown key(s): size\n6: open: 作図依頼 -> ?: c\n2 error(s), 1 open item(s)\nexit=1'
check "markers" "$(run "$T"$'- [TODO: x]\n  [TODO: x]\n- 未確定：y\n  Open: y\n- TBD' | grep -c open:) $(run "$T"$'- TBD\n  TBD' | tail -2 | head -1)" \
  "3 2 error(s), 0 open item(s)"
check "markers 未定義" "$(run $'# 原因：未定義動作で落ちる\n## Cause: undefined behavior crashes')" $'0 error(s), 0 open item(s)\nexit=0'
check "markers code span" "$(run "$T"$'- see `docs/TODO.md`\n  see `docs/TODO.md`')" $'0 error(s), 0 open item(s)\nexit=0'
check "code fence" "$(run "$T"$'```\n図表：`results/none.png` — x\n```' | tail -1)" "exit=0"
fig=$'図表：`results/fig.png` — x'
check "two figures" "$(run "$T$fig"$'\n'"$fig" | head -1) / $(run "$T$fig"$'\n\n---\n\n'"$T$fig" | tail -2 | head -1)" \
  "7: error: more than one figure line on this slide (format.md: at most one) / 0 error(s), 0 open item(s)"

[[ $tmp == /tmp/* ]] && rm -rf $tmp
print -r -- "--- $SBX_FAILS failure(s)"
exit $(( SBX_FAILS > 0 ))
