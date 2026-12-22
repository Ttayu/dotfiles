#!/usr/bin/env zsh
# Measurement (no pass/fail), in a real tmux pane: time to the first prompt and to mise activation,
# slowest sourced files, typeahead. Runs: no cache / warm / dump 2 days old.
# Usage: zsh tests/zsh/test_001_startup_time.zsh
source ${${(%):-%x}:A:h}/lib.zsh
sbx_init
mkdir $SBX/zdot
print -r -- "source $SBX_REPO/.zshenv" > $SBX/zdot/.zshenv
cat > $SBX/zdot/.zshrc <<EOF
zmodload zsh/datetime
_t0=\$EPOCHREALTIME
source() { local s=\$EPOCHREALTIME; builtin source "\$@"; printf '%7.1f ms  %s\n' \$(( (EPOCHREALTIME-s)*1000 )) "\${1/#\$HOME/~}" >> $SBX/files }
_mark() { print \$(( (EPOCHREALTIME-_t0)*1000 )) > $SBX/prompt_ms; precmd_functions=(\${precmd_functions:#_mark}) }
builtin source $SBX_REPO/.zshrc
unfunction source
precmd_functions+=(_mark)
zsh-defer -c 'print \$(( (EPOCHREALTIME-_t0)*1000 )) > $SBX/mise_ms'  # queued after mise activate
EOF
for i in 1 2 3; do
  rm -f $SBX/{prompt_ms,mise_ms,files}
  (( i == 3 )) && touch -d '2 days ago' $SBX/cache/zsh/zcompdump
  $SBX_TMUX new-session -d -s r$i -x 160 -y 30 "env ${(j: :)${(@q)SBX_ENV}} ZDOTDIR=$SBX/zdot TERM=tmux-256color zsh -i"  # TERM as in .tmux.conf
  $SBX_TMUX send-keys -t r$i 'print TYPEAHEAD-OK' Enter  # typed before the prompt is up
  for (( n = 0; n < 50; n++ )); do $SBX_TMUX capture-pane -p -t r$i | grep -q '^TYPEAHEAD-OK$' && break; sleep 0.1; done
  for (( m = 0; m < 50; m++ )); do [[ -s $SBX/mise_ms ]] && break; sleep 0.1; done
  printf 'run %d: prompt %7.1f ms   mise activated %7.1f ms   typeahead %s\n' $i $(<$SBX/prompt_ms) $(<$SBX/mise_ms) ${${n:#50}:+ran}${${(M)n:#50}:+LOST}
  (( i == 2 )) && { print -r -- '--- slowest sourced files'; sort -rn $SBX/files | head -8 }
  (( i == 3 )) && { print -r -- '--- screen (background rebuild started)'; $SBX_TMUX capture-pane -p -t r$i | grep . | head -4 }
  $SBX_TMUX kill-session -t r$i
done
sleep 3  # let run 3's background rebuild finish
sbx_finish >/dev/null
