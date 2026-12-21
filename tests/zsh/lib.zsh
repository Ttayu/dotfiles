# Sandbox helpers for zsh config tests. Source from a test script (zsh).
# Interactive shells run the repo's config (ZDOTDIR=repo) inside a private tmux server,
# with their own HISTFILE and sheldon data. sbx_finish fails if sandbox commands reached
# the real ~/.zsh_history (live shells keep appending, so size/mtime can't be compared)
# or if the real sheldon plugins.lock changed.

SBX_REPO=${${(%):-%x}:A:h:h:h}
SBX_FAILS=0
SBX_TMUX=(tmux -L sbx$$ -f /dev/null)
# Clean up even when interrupted: a leftover tmux server stops tmux-continuum's autosave in the real tmux.
trap '$SBX_TMUX kill-server 2>/dev/null; [[ -n $SBX ]] && rm -rf $SBX' EXIT
trap 'exit 130' INT TERM HUP

_sbx_state() {
  print -r -- "$(grep -a -c SBX-READY ~/.zsh_history)" \
    "$(sha256sum ~/.local/share/sheldon/plugins.lock 2>/dev/null)"
}

sbx_init() {
  SBX=$(mktemp -d)
  SBX_STATE=$(_sbx_state)
  cp -a ~/.local/share/sheldon $SBX/sheldon-data  # -a keeps modes; compaudit rejects group-writable fpath dirs
  print -r -- 'sed -i "1s/\$/ edited/" "$1"' > $SBX/fake-editor && chmod +x $SBX/fake-editor
  SBX_ENV=(
    ZDOTDIR=$SBX_REPO HISTFILE=$SBX/hist VISUAL=$SBX/fake-editor XDG_CACHE_HOME=$SBX/cache
    SHELDON_DATA_DIR=$SBX/sheldon-data SHELDON_CONFIG_DIR=$SBX_REPO/.config/sheldon
  )
  env $SBX_ENV sheldon lock >/dev/null 2>&1
}

# sbx_tmux N: start N panes running `zsh -i` (stderr to $SBX/stderr), wait until each shell is ready.
sbx_tmux() {
  local i cmd="env ${(j: :)${(@q)SBX_ENV}} zsh -i 2>>$SBX/stderr"
  $SBX_TMUX new-session -d -s t -x 160 -y 30 $cmd
  for (( i = 1; i < $1; i++ )); do $SBX_TMUX split-window -t t $cmd; done
  for (( i = 0; i < $1; i++ )); do _sbx_wait_ready $i || return 1; done
}

# alias.zsh is loaded last; its alias `cn` means startup is done. Typed text must avoid
# brackets and quotes (zsh-autopair inserts the closing pair).
_sbx_wait_ready() {
  local n
  for (( n = 0; n < 40; n++ )); do
    $SBX_TMUX send-keys -t t.$1 'alias cn >/dev/null && print SBX-READY' Enter  # no brackets: zsh-autopair would pair them
    sleep 0.5
    if $SBX_TMUX capture-pane -p -t t.$1 | grep -q '^SBX-READY$'; then
      $SBX_TMUX send-keys -t t.$1 clear Enter; sleep 0.3; return 0
    fi
  done
  print "FAIL pane $1 never became ready"; (( SBX_FAILS++ )); return 1
}

sbx_keys() { $SBX_TMUX send-keys -t t.$1 "${@[2,-1]}"; sleep 0.5 }
sbx_line() { $SBX_TMUX capture-pane -p -t t.$1 | grep '❯' | tail -1 | sed 's/^.*❯ *//' }

# check DESC ACTUAL EXPECTED
check() {
  if [[ $2 == $3 ]]; then print -r -- "ok   $1"
  else print -r -- "FAIL $1: got [$2] want [$3]"; (( SBX_FAILS++ )); fi
}

sbx_finish() {
  $SBX_TMUX kill-server 2>/dev/null
  [[ $(_sbx_state) == $SBX_STATE ]] || { print "FAIL real ~/.zsh_history or sheldon lock modified"; (( SBX_FAILS++ )) }
  print -r -- "--- $SBX_FAILS failure(s)"
  return $(( SBX_FAILS > 0 ))
}
