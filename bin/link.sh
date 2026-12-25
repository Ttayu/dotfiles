#!/usr/bin/env zsh
# Link this repository's files into $HOME. Safe to re-run: correct links are left alone, a wrong
# symlink is replaced, and a real file or directory is first moved to <name>.bak.<timestamp>, or out of
# ~/.claude for an agent, hook or skill.
set -euo pipefail
repo=${0:A:h:h}

links=(
  .commit_template .gitignore_global .globalrc .Rprofile .tmux.conf .zshenv .zshrc
  .config/glaze_wm .config/iTerm2 .config/key_remap .config/nvim .config/nvim-lua
  .config/ranger .config/vscode .config/wezterm
  .config/mise/config.toml .config/sheldon/plugins.toml
)

ts=$(date +%Y%m%d%H%M%S)
link() {  # link SRC DST LABEL BACKUP: BACKUP is where a real DST is moved before linking
  [[ -L $2 && $(readlink $2) == $1 ]] && return
  mkdir -p ${2:h}
  if [[ -e $2 && ! -L $2 ]]; then
    mkdir -p ${4:h}
    mv $2 $4
    print -r -- "backup $3 -> ${4/#$HOME/~}"
  fi
  ln -sfn $1 $2
  print -r -- "link   $3"
}

for p in $links; do
  link $repo/$p $HOME/$p "~/$p" $HOME/$p.bak.$ts
done

# claude/<x> -> ~/.claude/<x> one by one, so skills and files that are not in the repo stay.
for p in CLAUDE.md settings.json; do
  link $repo/claude/$p $HOME/.claude/$p "~/.claude/$p" $HOME/.claude/$p.bak.$ts
done
# What these links replace goes out of ~/.claude: a <skill>.bak folder in ~/.claude/skills would load as a
# second skill.
for src in $repo/claude/{agents,hooks,skills}/*(N); do
  p=${src#$repo/claude/}
  link $src $HOME/.claude/$p "~/.claude/$p" $HOME/.local/share/dotfiles-backup/$ts/claude/$p
done
