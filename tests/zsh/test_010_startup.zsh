#!/usr/bin/env zsh
# Behavior: a shell starts without errors and gets the common environment.
#
# | case            | condition                               | expect                                                  |
# |-----------------|-----------------------------------------|---------------------------------------------------------|
# | non-interactive | only .zshenv, minimal PATH              | EDITOR=nvim, mise shims on PATH                         |
# | interactive     | sandbox pane (a real tty)               | nothing on stderr, inc_append_history on, share_history off, mise activated (deferred) |
# | fresh machine   | empty HOME, no sheldon/mise on PATH     | nothing on stderr                                       |
# | stale dump      | completion dump 2 days old              | rebuilt (in the background) within 10 s                 |
# The interactive row needs a tty: without one, fzf's option restore fails on `zle`.
source ${${(%):-%x}:A:h}/lib.zsh
sbx_init

out=$(env -i HOME=$HOME PATH=/usr/bin:/bin zsh -c "source $SBX_REPO/.zshenv; print -r -- \$EDITOR \${path[(r)*/mise/shims]}")
check "non-interactive env" "$out" "nvim $HOME/.local/share/mise/shims"

sbx_tmux 1
sbx_keys 0 "setopt >| $SBX/opts" Enter
check "interactive: stderr" "$(<$SBX/stderr)" ""
check "interactive: inc_append_history on" "${${(f)"$(<$SBX/opts)"}[(r)incappendhistory]}" incappendhistory
check "interactive: share_history off" "${${(f)"$(<$SBX/opts)"}[(r)sharehistory]}" ""
print -r -- "print -r -- \${+functions[_mise_hook]} >| $SBX/mise" > $SBX/probe.zsh  # typed text must avoid brackets
sbx_keys 0 "source $SBX/probe.zsh" Enter
check "interactive: mise activated (deferred)" "$(<$SBX/mise)" 1

mkdir $SBX/home
err=$(env -i HOME=$SBX/home TERM=xterm-256color PATH=/usr/bin:/bin ZDOTDIR=$SBX_REPO zsh -i -c exit 2>&1)
check "fresh machine: stderr" "$err" ""

touch -d '2 days ago' $SBX/cache/zsh/zcompdump
env $SBX_ENV zsh -i -c exit 2>/dev/null
for (( n = 0; n < 100; n++ )); do fresh=($SBX/cache/zsh/zcompdump(N.mm-1)); (( $#fresh )) && break; sleep 0.1; done
check "stale dump: rebuilt" "$#fresh" 1

sbx_finish
