# compinit -C on a cached dump; the dump and the generated completions are rebuilt daily in the background.

# Temp files outside fpath, then mv: other shells never read a half-written file.
_dotfiles_rebuild_completions() {
  (( $+commands[uv] )) && uv generate-shell-completion zsh >| $1/uv.$$ && mv -f $1/uv.$$ $1/completions/_uv
  (( $+commands[mise] )) && mise completion zsh >| $1/mise.$$ && mv -f $1/mise.$$ $1/completions/_mise
  compinit -i -d $1/zcompdump.$$ && mv -f $1/zcompdump.$$ $1/zcompdump  # -i: no compaudit prompt
  rm -f $1/*.$$(N)
}

() {
  local dir=${XDG_CACHE_HOME:-$HOME/.cache}/zsh
  local -a fresh=($dir/zcompdump(N.mh-24))
  [[ -d $dir/completions ]] || (umask 022; mkdir -p $dir/completions)  # compaudit rejects group-writable fpath dirs
  fpath=(
    $dir/completions
    ${SHELDON_DATA_DIR:-$HOME/.local/share/sheldon}/repos/github.com/zsh-users/zsh-completions/src(N-/)
    $fpath
  )
  autoload -Uz compinit
  if [[ ! -e $dir/zcompdump ]]; then
    _dotfiles_rebuild_completions $dir 2>/dev/null
  elif (( ! $#fresh )); then
    _dotfiles_rebuild_completions $dir &>/dev/null &!
  fi
  compinit -C -d $dir/zcompdump
}
