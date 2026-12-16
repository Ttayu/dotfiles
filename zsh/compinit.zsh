# Completion system init. Called deferred from plugins.toml, before plugins that call compdef.
_dotfiles_compinit() {
  local dir=${XDG_CACHE_HOME:-$HOME/.cache}/zsh
  [[ -d $dir ]] || mkdir -p $dir
  autoload -Uz compinit && compinit -d $dir/zcompdump
}
