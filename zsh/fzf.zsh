# fzf key bindings and completion (^T, ^R, Alt-C). Options are in .zshenv; the script is cached (compinit.zsh).
(( $+commands[fzf] )) || return
() {
  local f=${XDG_CACHE_HOME:-$HOME/.cache}/zsh/fzf.zsh
  [[ -s $f ]] || { fzf --zsh >| $f.$$ && mv -f $f.$$ $f }
  source $f
}
