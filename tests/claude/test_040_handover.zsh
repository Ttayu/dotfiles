#!/usr/bin/env zsh
# Behavior: claude/skills/handover/scripts/check_paths.sh lists `backticked` paths in a note that do not exist.
# The note sits in sub/ of a git repo, so relative paths must resolve from the git root, not from sub/.
#
# | case             | spans in the note                                                      | expect          |
# |------------------|------------------------------------------------------------------------|-----------------|
# | exists           | `docs/a.md` `README.md` and absolute path of docs/a.md                 | not listed      |
# | missing          | `docs/gone.md` `nope.toml` `~/.check-paths-test-missing.md`            | listed          |
# | suffix dropped   | `src/x.py::Cls` `src/x.py:12` `docs/a.md#intro` `@docs/a.md`           | not listed      |
# | not a path       | `--flag` `uv run x.py` `HEAD` `<dir>/x.md` `https://e.x/a.md` `logs/*.log` | not listed  |
# | exit status      | some missing / none missing                                            | 1 / 0           |
source ${${(%):-%x}:A:h:h}/zsh/lib.zsh
script=$SBX_REPO/claude/skills/handover/scripts/check_paths.sh
tmp=$(mktemp -d)
mkdir -p $tmp/r/docs $tmp/r/src $tmp/r/sub
git -C $tmp/r init -q
touch $tmp/r/docs/a.md $tmp/r/src/x.py $tmp/r/README.md
ok='`docs/a.md` `README.md` `'$tmp/r/docs/a.md'` `src/x.py::Cls` `src/x.py:12` `docs/a.md#intro` `@docs/a.md`'
noise='`--flag` `uv run x.py` `HEAD` `<dir>/x.md` `https://e.x/a.md` `logs/*.log`'
print -r -- "- $ok"$'\n'"- $noise"$'\n'"- \`docs/gone.md\` \`nope.toml\` \`~/.check-paths-test-missing.md\`" > $tmp/r/sub/mixed.md
print -r -- "- $ok"$'\n'"- $noise" > $tmp/r/sub/clean.md

out=$(bash $script $tmp/r/sub/mixed.md); rc=$?
check "missing listed, others not" "$(print -r -- $out | LC_ALL=C sort | tr '\n' ' ')" \
  "MISSING docs/gone.md MISSING nope.toml MISSING ~/.check-paths-test-missing.md "
check "exit 1 when missing" $rc 1
out=$(bash $script $tmp/r/sub/clean.md); rc=$?
check "exit 0 and silent when none missing" "rc=$rc out=$out" "rc=0 out="

[[ $tmp == /tmp/* ]] && rm -rf $tmp
print -r -- "--- $SBX_FAILS failure(s)"
exit $(( SBX_FAILS > 0 ))
