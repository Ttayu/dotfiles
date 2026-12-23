#!/usr/bin/env zsh
# Behavior: claude/hooks/py_lint.sh fixes, formats and reports what is left, with the tools that are installed.
# x.py has an unused import (F401) and an undefined name (F821, not fixable); outside git unless noted.
#
# | case                | PATH has    | expect                                                   |
# |---------------------|-------------|----------------------------------------------------------|
# | no ruff             | jq          | exit 0, no output, file unchanged                        |
# | ruff, no ty         | jq, ruff    | F821 reported, exit 2                                    |
# | unused import kept  | jq, ruff    | `import os` stays (it may be used by the next edit), F401 reported |
# | unformatted at HEAD | jq, ruff    | committed `x=1` + new line: file left as is, exit 0      |
source ${${(%):-%x}:A:h:h}/zsh/lib.zsh
hook=$SBX_REPO/claude/hooks/py_lint.sh
tmp=$(mktemp -d)
mkdir -p $tmp/bin $tmp/ruffbin $tmp/repo
ln -s ${commands[jq]:A} $tmp/bin/jq
ln -s ${commands[ruff]:A} $tmp/ruffbin/ruff
hook_err() {  # hook_err FILE PATH-prefix -> the hook's stderr, then "exit=N"
  print -r -- "{\"tool_input\":{\"file_path\":\"$1\"}}" | PATH=$2:/usr/bin:/bin bash $hook 2>&1 >/dev/null
  print -r -- "exit=$?"
}

print -rn -- $'import os\n\nprint(undefined_name)\n' > $tmp/x.py
check "no ruff" "$(hook_err $tmp/x.py $tmp/bin) $(grep -c '^import os' $tmp/x.py)" "exit=0 1"
out=$(hook_err $tmp/x.py $tmp/bin:$tmp/ruffbin)
check "ruff, no ty" "$(print -r -- $out | grep -c F821) ${out##*$'\n'}" "1 exit=2"
check "unused import kept" "$(grep -c '^import os' $tmp/x.py) $(print -r -- $out | grep -c F401)" "1 1"

print -r -- 'x=1' > $tmp/repo/y.py
git -C $tmp/repo init -q && git -C $tmp/repo add y.py && git -C $tmp/repo -c user.name=t -c user.email=t@t commit -qm init
print -r -- 'y=2' >> $tmp/repo/y.py
check "unformatted at HEAD" "$(hook_err $tmp/repo/y.py $tmp/bin:$tmp/ruffbin) $(tr '\n' ' ' < $tmp/repo/y.py)" "exit=0 x=1 y=2 "

[[ $tmp == /tmp/* ]] && rm -rf $tmp
print -r -- "--- $SBX_FAILS failure(s)"
exit $(( SBX_FAILS > 0 ))
