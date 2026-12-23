#!/usr/bin/env zsh
# Behavior: claude/hooks/uv_guard.sh gets {"tool_input":{"command":CMD}} on stdin and exits 2 (block)
# when a simple command in CMD runs bare python/pip, else 0.
#
# | case             | command                                         | expect |
# |------------------|-------------------------------------------------|--------|
# | bare             | python x.py                                     | 2      |
# | pip family       | pip3 install x                                  | 2      |
# | assignment       | PYTHONPATH=. python x.py                        | 2      |
# | env              | env python3 x.py                                | 2      |
# | timeout          | timeout 5 python x.py                           | 2      |
# | xargs            | ls | xargs python                               | 2      |
# | option cluster   | xargs -rn 1 python x.py                         | 2      |
# | attached value   | env -uVAR python x.py                           | 2      |
# | reserved word    | if python -V; then echo y; fi                   | 2      |
# | substitution     | echo $(python -V)                               | 2      |
# | array substitution | files=($(python list.py))                     | 2      |
# | array element    | files=($(ls) python)                            | 0      |
# | after heredoc    | cat <<EOF / pip install x / EOF / python x.py   | 2      |
# | quoted ;         | git commit -m "fix; python path"                | 0      |
# | quoted |         | rg "foo|python " src                            | 0      |
# | quoted (         | echo "a (python 3)"                             | 0      |
# | heredoc body     | cat <<'EOF' >notes.txt / pip install x / EOF    | 0      |
# | venv path        | .venv/bin/python x.py                           | 0      |
# | absolute path    | /usr/bin/python3 x.py                           | 0      |
# | uv run           | uv run python x.py                              | 0      |
# | uv pip           | uv pip install x                                | 0      |
source ${${(%):-%x}:A:h:h}/zsh/lib.zsh
hook=$SBX_REPO/claude/hooks/uv_guard.sh
run() { jq -cn --arg c "$1" '{tool_input:{command:$c}}' | bash $hook 2>/dev/null; print -r -- $? }

cases=(
  'bare'          'python x.py'                                2
  'pip family'    'pip3 install x'                             2
  'assignment'    'PYTHONPATH=. python x.py'                   2
  'env'           'env python3 x.py'                           2
  'timeout'       'timeout 5 python x.py'                      2
  'xargs'         'ls | xargs python'                          2
  'option cluster' 'xargs -rn 1 python x.py'                   2
  'attached value' 'env -uVAR python x.py'                     2
  'reserved word' 'if python -V; then echo y; fi'              2
  'substitution'  'echo $(python -V)'                          2
  'array substitution' 'files=($(python list.py))'             2
  'array element' 'files=($(ls) python)'                       0
  'after heredoc' $'cat <<EOF\npip install x\nEOF\npython x.py' 2
  'quoted ;'      'git commit -m "fix; python path"'           0
  'quoted |'      'rg "foo|python " src'                       0
  'quoted ('      'echo "a (python 3)"'                        0
  'heredoc body'  $'cat <<\'EOF\' >notes.txt\npip install x\nEOF' 0
  'venv path'     '.venv/bin/python x.py'                      0
  'absolute path' '/usr/bin/python3 x.py'                      0
  'uv run'        'uv run python x.py'                         0
  'uv pip'        'uv pip install x'                           0
)
for name cmd want in $cases; do check $name "$(run $cmd)" $want; done

print -r -- "--- $SBX_FAILS failure(s)"
exit $(( SBX_FAILS > 0 ))
