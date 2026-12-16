#!/usr/bin/env zsh
# Wiring: keys are bound to our widgets after deferred loading, and ^] moves the cursor in a real pane.
#
# | key  | widget                 |
# |------|------------------------|
# | ^X^E | edit-command-line      |
# | ^]   | jump-to-char           |
# | ^R   | fzf-history-all-widget |
# | ^S   | fuzzy-path-complete    |
source ${${(%):-%x}:A:h}/lib.zsh
sbx_init
print -r -- "for k in '^X^E' '^]' '^R' '^S'; bindkey \$k >> $SBX/bind.out" > $SBX/probe.zsh  # typed text must avoid quotes
sbx_tmux 1
sbx_keys 0 "source $SBX/probe.zsh" Enter
check "bindings" "$(<$SBX/bind.out)" '"^X^E" edit-command-line
"^]" jump-to-char
"^R" fzf-history-all-widget
"^S" fuzzy-path-complete'

sbx_keys 0 'echo oo xo' C-] o s X  # targets nearest first: 9->a 6->s 5->d 3->f
check "^] o s lands on the o at 6" "$(sbx_line 0)" "echo oXo xo"
sbx_keys 0 C-u C-] x  # empty line: ^] does nothing, so x is typed normally
check "^] on an empty line does nothing" "$(sbx_line 0)" "x"
sbx_finish
