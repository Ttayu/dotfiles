# The only place fzf's shell integration is loaded (^T, ^R, Alt-C). Options are in .zshenv.
(( $+commands[fzf] )) && source <(fzf --zsh)
