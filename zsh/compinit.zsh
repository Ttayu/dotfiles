# Completion system init. Called deferred from plugins.toml, before plugins that call compdef.
# Generated completions (uv, mise) are cached and rebuilt weekly; the dump is fully
# checked at most once a day (compinit -C otherwise).

# _dotfiles_cached_completion DIR NAME GENERATOR...: write DIR/_NAME from GENERATOR if missing or older than 7 days
_dotfiles_cached_completion() {
  local file=$1/_$2 fresh=($1/_$2(N.md-7))
  (( $+commands[$3] && ! $#fresh )) || return 0
  "${@[3,-1]}" >| $file 2>/dev/null || rm -f $file
  rm -f $1/../zcompdump  # new completion: force a full compinit
}

_dotfiles_compinit() {
  local dir=${XDG_CACHE_HOME:-$HOME/.cache}/zsh
  [[ -d $dir/completions ]] || (umask 022; mkdir -p $dir/completions)  # fpath dirs must not be group-writable (compaudit)
  _dotfiles_cached_completion $dir/completions uv uv generate-shell-completion zsh
  _dotfiles_cached_completion $dir/completions mise mise completion zsh
  fpath=(
    $dir/completions
    ${SHELDON_DATA_DIR:-$HOME/.local/share/sheldon}/repos/github.com/zsh-users/zsh-completions/src(N-/)
    $fpath
  )
  local fresh=($dir/zcompdump(N.mh-24))
  autoload -Uz compinit
  if (( $#fresh )); then compinit -C -d $dir/zcompdump; else compinit -d $dir/zcompdump; fi
}
