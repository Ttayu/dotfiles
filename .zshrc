# Interactive shell. Machine-specific settings go to ~/.zshrc.local.
DOTFILES=${${(%):-%x}:A:h}

source $DOTFILES/zsh/options.zsh
source $DOTFILES/zsh/compinit.zsh

(( $+commands[sheldon] )) && eval "$(sheldon source)"
if (( ! $+functions[zsh-defer] )); then  # no sheldon yet (fresh machine): load everything now
  zsh-defer() { "$@" }
  _dotfiles_compinit
fi

# Deferred, in this order; alias.zsh last.
for f in $DOTFILES/zsh/{mise,completions,fzf,history,jump,bindkey,alias}.zsh(N); do
  zsh-defer source $f
done
unset f

[[ -r ~/.zshrc.local ]] && source ~/.zshrc.local
