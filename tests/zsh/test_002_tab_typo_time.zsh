#!/usr/bin/env zsh
# Measurement (no pass/fail): time of one Tab completion on a typo, per completion config.
# Each config changes ONE thing from the current zsh/completions.zsh. A widget bound to ^X^T
# times `zle complete-word` inside the sandbox shell. History is a copy of the real one.
# Usage: zsh tests/zsh/test_002_tab_typo_time.zsh [CONFIG_GLOB] [INPUT_INDEX...]  (e.g. "[EFGHI]*" 1)
source ${${(%):-%x}:A:h}/lib.zsh
sbx_init
cp ~/.zsh_history $SBX/hist
mkdir -p $SBX/proj $SBX/big
touch $SBX/proj/{train,test,eval}.py
for i in {1..20}; do touch $SBX/big/f${i}_{1..1000}.txt; done
cat > $SBX/timer.zsh <<EOF
zmodload zsh/datetime
_t_complete() { local s=\$EPOCHREALTIME; zle complete-word; print -r -- \$(( (EPOCHREALTIME-s)*1000 )) >> $SBX/times }
zle -N t-complete _t_complete
bindkey '^X^T' t-complete
EOF
completer=(_oldlist _complete _match _history _ignored _approximate _prefix)
no_approx=(${completer:#_approximate}) no_hist=(${completer:#_history})  # filter outside quotes
matchers=("''" "'m:{a-z}={A-Z}'" "'l:|=* r:|=*'")
typeset -A cfg=(
  A_current        "zstyle ':completion:*' completer $completer; zstyle ':completion:*' matcher-list $matchers"
  B_no_approximate "zstyle ':completion:*' completer $no_approx; zstyle ':completion:*' matcher-list $matchers"
  C_no_history     "zstyle ':completion:*' completer $no_hist; zstyle ':completion:*' matcher-list $matchers"
  D_no_substring   "zstyle ':completion:*' completer $completer; zstyle ':completion:*' matcher-list ${matchers[1,2]}"
  E_complete_only  "zstyle ':completion:*' completer _complete _ignored; zstyle ':completion:*' matcher-list $matchers"
  F_plus_match       "zstyle ':completion:*' completer _complete _ignored _match; zstyle ':completion:*' matcher-list $matchers"
  G_plus_history     "zstyle ':completion:*' completer _complete _ignored _history; zstyle ':completion:*' matcher-list $matchers"
  H_plus_approximate "zstyle ':completion:*' completer _complete _ignored _approximate; zstyle ':completion:*' matcher-list $matchers"
  I_plus_prefix      "zstyle ':completion:*' completer _complete _ignored _prefix; zstyle ':completion:*' matcher-list $matchers"
  J_B_without_oldlist "zstyle ':completion:*' completer _complete _match _history _ignored _prefix; zstyle ':completion:*' matcher-list $matchers"
  K_history_prefix   "zstyle ':completion:*' completer _complete _ignored _history _prefix; zstyle ':completion:*' matcher-list $matchers"
  L_approx_max1      "zstyle ':completion:*' completer _complete _ignored _approximate; zstyle ':completion:*:approximate:*' max-errors 1; zstyle ':completion:*' matcher-list $matchers"
  M_approx_nosubstr  "zstyle ':completion:*' completer _complete _ignored _approximate; zstyle ':completion:*' matcher-list ${matchers[1,2]}"
  P1_proposed        "zstyle ':completion:*' completer _oldlist _complete _match _ignored _prefix; zstyle ':completion:*' matcher-list $matchers"
  P2_proposed_nosub  "zstyle ':completion:*' completer _oldlist _complete _match _ignored _prefix; zstyle ':completion:*' matcher-list ${matchers[1,2]}"
)
for k in ${(k)cfg}; print -r -- $cfg[$k] > $SBX/cfg_$k.zsh
inputs=(gti "ls $SBX/proj/trian" "ls $SBX/big/zzqx")
(( $# > 1 )) && inputs=($inputs[$2])

sbx_tmux 1
sbx_keys 0 "source $SBX/timer.zsh" Enter
for k in ${(Mko)cfg:#${~${1:-*}}}; do
  sbx_keys 0 "source $SBX/cfg_$k.zsh" Enter
  for in in $inputs; do
    for r in 1 2; do
      local n=$(cat $SBX/times 2>/dev/null | wc -l) t=0
      $SBX_TMUX send-keys -t t.0 C-u $in C-x C-t
      while (( $(cat $SBX/times 2>/dev/null | wc -l) == n && t < 600 )); do sleep 0.1; (( t++ )); done
      (( t >= 600 )) && { print -r -- "$k  ${in//$SBX/\$SBX}  TIMEOUT(60s)"; $SBX_TMUX send-keys -t t.0 C-c; continue }
      printf '%-17s %-22s run%d %8.1f ms\n' $k "${in//$SBX/\$SBX}" $r $(tail -1 $SBX/times)
      $SBX_TMUX send-keys -t t.0 C-g C-u; sleep 0.3
    done
  done
done
sbx_finish >/dev/null
