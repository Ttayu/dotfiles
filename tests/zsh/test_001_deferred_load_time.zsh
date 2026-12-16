#!/usr/bin/env zsh
# Measurement (no pass/fail): time of .zshrc as a whole and of each deferred item, run synchronously.
# zsh-defer is replaced by a timing wrapper (sheldon's zsh-defer plugin is dropped from a copy of plugins.toml).
# Runs 3 times in one sandbox: run 1 has a cold completion cache, runs 2-3 are warm.
# Usage: zsh tests/zsh/test_001_deferred_load_time.zsh
source ${${(%):-%x}:A:h}/lib.zsh
sbx_init
mkdir $SBX/zdot $SBX/sheldon-config
sed '/^\[plugins.zsh-defer\]$/,/^$/d' $SBX_REPO/.config/sheldon/plugins.toml > $SBX/sheldon-config/plugins.toml
print -r -- "source $SBX_REPO/.zshenv" > $SBX/zdot/.zshenv
cat > $SBX/zdot/.zshrc <<EOF
zmodload zsh/datetime
zsh-defer() { local s=\$EPOCHREALTIME; "\$@"; printf '%7.1f ms  %s\n' \$(( (EPOCHREALTIME-s)*1000 )) "\${\${*//\$HOME/~}[1,90]}" >&2 }
_t0=\$EPOCHREALTIME
source $SBX_REPO/.zshrc
printf '%7.1f ms  TOTAL (.zshrc, all deferred items run now)\n' \$(( (EPOCHREALTIME-_t0)*1000 )) >&2
EOF
for i in 1 2 3; do
  print "## run $i"
  env $SBX_ENV ZDOTDIR=$SBX/zdot SHELDON_CONFIG_DIR=$SBX/sheldon-config zsh -i -c exit 2>&1 | sort -rn | head -8
done
sbx_finish >/dev/null
