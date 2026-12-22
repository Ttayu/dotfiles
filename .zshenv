# Environment for every zsh, scripts included. Keep it fast: no subprocesses.
# Machine-specific values (proxy, caches, mirrors) go to ~/.zshenv.local.
skip_global_compinit=1  # Ubuntu's global compinit; ours is cached (zsh/compinit.zsh)
export EDITOR=nvim NVIM_APPNAME=nvim-lua
typeset -gU path
path=(
  $HOME/.local/bin(N-/)
  $HOME/.local/share/mise/shims(N-/)
  $HOME/.local/share/$NVIM_APPNAME/mason/bin(N-/)
  /opt/homebrew/bin(N-/) /opt/homebrew/sbin(N-/)
  $path
)
export FZF_DEFAULT_OPTS="--height 40% --reverse --border"
export FZF_CTRL_T_COMMAND="rg --files --no-ignore --hidden --follow --glob '!.git/*'"
export FZF_CTRL_T_OPTS="--preview 'bat --color=always --style=header,grid --line-range :100 {}'"
export FZF_ALT_C_OPTS="--preview 'tree -C {} | head -200'"
if [[ -r ~/.zshenv.local ]]; then source ~/.zshenv.local; fi
