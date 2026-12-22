#!/usr/bin/env zsh
# Behavior: bin/link.sh links the repository into $HOME and is safe to re-run.
#
# | case          | before                     | expect                              |
# |---------------|----------------------------|-------------------------------------|
# | missing       | nothing (parent dirs too)  | symlink to the repo                 |
# | real file     | a file with content        | moved to <name>.bak.<ts>, symlinked |
# | wrong symlink | symlink to somewhere else  | replaced, no backup                 |
# | second run    | everything linked          | no output                           |
source ${${(%):-%x}:A:h}/zsh/lib.zsh
home=$(mktemp -d)
mkdir $home/.config
print old > $home/.tmux.conf
ln -s /nonexistent $home/.config/nvim
HOME=$home zsh $SBX_REPO/bin/link.sh >/dev/null

check "missing" "$(readlink $home/.zshrc) $(readlink $home/.config/mise/config.toml)" \
  "$SBX_REPO/.zshrc $SBX_REPO/.config/mise/config.toml"
bak=($home/.tmux.conf.bak.*(N)) nvim_bak=($home/.config/nvim.bak.*(N))
check "real file" "$(cat $bak /dev/null) $(readlink $home/.tmux.conf)" "old $SBX_REPO/.tmux.conf"
check "wrong symlink" "$(readlink $home/.config/nvim) backups=$#nvim_bak" "$SBX_REPO/.config/nvim backups=0"
check "second run" "$(HOME=$home zsh $SBX_REPO/bin/link.sh)" ""

[[ $home == /tmp/* ]] && rm -rf $home
print -r -- "--- $SBX_FAILS failure(s)"
exit $(( SBX_FAILS > 0 ))
