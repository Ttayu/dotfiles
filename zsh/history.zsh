# Ctrl-R: fzf over every pane's commands ($HISTFILE); ↑/^P keep this shell's own list.
# The file is read into a temporary history list (fc -p) that is dropped on return without saving.
(( $+functions[fzf-history-widget] )) || return

fzf-history-all-widget() {
  [[ -r $HISTFILE ]] || { zle fzf-history-widget; return }
  fc -p -a $HISTFILE  # push and read the file; popped automatically when this function returns
  unset HISTFILE      # so the pop does not write the temporary list back
  zle fzf-history-widget
}
zle -N fzf-history-all-widget
bindkey '^R' fzf-history-all-widget
