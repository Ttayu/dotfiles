#!/usr/bin/env zsh
# Link this repository's files into $HOME. Safe to re-run: correct links are left alone, a wrong
# symlink is replaced, and a real file or directory is first moved to <name>.bak.<timestamp>.
set -euo pipefail
repo=${0:A:h:h}

links=(
  .commit_template .gitignore_global .globalrc .Rprofile .tmux.conf .zshenv .zshrc
  .config/glaze_wm .config/iTerm2 .config/key_remap .config/nvim .config/nvim-lua
  .config/ranger .config/vscode .config/wezterm
  .config/mise/config.toml .config/sheldon/plugins.toml
)

ts=$(date +%Y%m%d%H%M%S)
for p in $links; do
  src=$repo/$p dst=$HOME/$p
  [[ -L $dst && $(readlink $dst) == $src ]] && continue
  mkdir -p ${dst:h}
  if [[ -e $dst && ! -L $dst ]]; then
    mv $dst $dst.bak.$ts
    print -r -- "backup ~/$p.bak.$ts"
  fi
  ln -sfn $src $dst
  print -r -- "link   ~/$p"
done
