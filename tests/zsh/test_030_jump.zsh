#!/usr/bin/env zsh
# Rule of the ^] label jump: where CHAR occurs, nearest to the cursor first (0-based, in characters).
source ${${(%):-%x}:A:h}/lib.zsh
eval "$(zsh -f -c "source $SBX_REPO/zsh/jump.zsh 2>/dev/null; functions _jump_targets")"

# | buffer             | cursor | char | targets  |
cases=(
  'git commit -m foo'  17       f      '14'
  'echo oo xo'         10       o      '9 6 5 3'
  'echo oo xo'         10       z      ''
  'echo oo xo'         0        o      '3 5 6 9'
  'echo 日本語のの'    10       の     '9 8'
)
for buf cur c want in "${cases[@]}"; do
  check "[$buf] cursor $cur char $c" "$(_jump_targets "$buf" $cur $c)" "$want"
done
print -r -- "--- $SBX_FAILS failure(s)"; exit $(( SBX_FAILS > 0 ))
