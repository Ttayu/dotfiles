#!/usr/bin/env zsh
# Behavior: ↑/^P show only this pane's commands; Ctrl-R searches every pane's commands (the file).
#
# | step                                   | expect                              |
# |----------------------------------------|-------------------------------------|
# | A: echo from_A, then B: echo own_B     |                                     |
# | B: ^P ^P                               | not A's command (B's own `clear`)   |
# | B: ^R from_A Enter                     | line is `echo from_A`               |
# | B: runs a command after using ^R       | it is saved to $HISTFILE (list popped) |
# | $HISTFILE across ^R                    | same inode and line count (no save) |
source ${${(%):-%x}:A:h}/lib.zsh
sbx_init
sbx_tmux 2
sbx_keys 0 'echo from_A' Enter
sbx_keys 1 'echo own_B' Enter
sbx_keys 1 C-p C-p
check "^P^P stays in own pane" "$(sbx_line 1)" "clear"

before=$(stat -c '%i' $SBX/hist):$(wc -l < $SBX/hist)
sbx_keys 1 C-u C-r; sleep 0.5
sbx_keys 1 from_A; sleep 0.5
sbx_keys 1 Enter
check "^R finds other pane's command" "$(sbx_line 1)" "echo from_A"
check "^R does not rewrite HISTFILE" "$(stat -c '%i' $SBX/hist):$(wc -l < $SBX/hist)" "$before"

sbx_keys 1 C-u "echo after_R" Enter
check "commands after ^R are saved" "$(grep -c after_R $SBX/hist)" 1
sbx_finish
