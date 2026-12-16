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
[[ -r ~/.zshenv.local ]] && source ~/.zshenv.local
