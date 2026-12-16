#!/usr/bin/env zsh
# Behavior: a shell starts without errors and gets the common environment.
#
# | case          | condition                                       | expect                                  |
# |---------------|-------------------------------------------------|-----------------------------------------|
# | non-interactive | only .zshenv, minimal PATH                    | EDITOR=nvim, mise shims on PATH         |
# | interactive   | sandbox `zsh -i` (sync part)                    | inc_append_history on, share_history off|
# | deferred      | sandbox tmux pane, after deferred loading       | nothing on stderr                       |
# | fresh machine | empty HOME, no sheldon/mise on PATH             | nothing on stderr                       |
source ${${(%):-%x}:A:h}/lib.zsh
sbx_init

out=$(env -i HOME=$HOME PATH=/usr/bin:/bin zsh -c "source $SBX_REPO/.zshenv; print -r -- \$EDITOR \${path[(r)*/mise/shims]}")
check "non-interactive env" "$out" "nvim $HOME/.local/share/mise/shims"

opts=$(env $SBX_ENV zsh -i -c setopt 2>$SBX/sync.err)
check "interactive: inc_append_history on" "${${(f)opts}[(r)incappendhistory]}" incappendhistory
check "interactive: share_history off" "${${(f)opts}[(r)sharehistory]}" ""
check "interactive: sync stderr" "$(<$SBX/sync.err)" ""

sbx_tmux 1
check "deferred: stderr" "$(<$SBX/stderr)" ""

mkdir $SBX/home
err=$(env -i HOME=$SBX/home TERM=xterm-256color PATH=/usr/bin:/bin ZDOTDIR=$SBX_REPO zsh -i -c exit 2>&1)
check "fresh machine: stderr" "$err" ""

sbx_finish
