# Interactive shell. Machine-specific settings go to ~/.zshrc.local.
DOTFILES=${${(%):-%x}:A:h}

source $DOTFILES/zsh/options.zsh
source $DOTFILES/zsh/compinit.zsh  # before plugins that call compdef
(( $+commands[sheldon] )) && eval "$(sheldon source)"
for f in $DOTFILES/zsh/{mise,completions,fzf,history,jump,bindkey,alias}.zsh; do source $f; done
unset f

if [[ -r ~/.zshrc.local ]]; then source ~/.zshrc.local; fi
