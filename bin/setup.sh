#!/usr/bin/env zsh
# Set up a machine: mise and its tools, links, zsh plugins, tmux plugin manager, git config.
# Safe to re-run. No sudo. Put proxy/CA settings in ~/.zshenv.local first (zsh/local.example.zsh).
set -euo pipefail
repo=${0:A:h:h}

[[ -x ~/.local/bin/mise ]] || curl -fsSL https://mise.run | sh
$repo/bin/link.sh
zsh -c 'mise install && sheldon lock'  # a new zsh reads the linked ~/.zshenv (PATH, ~/.zshenv.local)
[[ -d ~/.tmux/plugins/tpm ]] || git clone https://github.com/tmux-plugins/tpm ~/.tmux/plugins/tpm
git config --global core.excludesFile ~/.gitignore_global
git config --global commit.template ~/.commit_template
if [[ $(uname) == Darwin ]]; then
  tic -xe tmux-256color $repo/tmux-256color.info  # macOS has no tmux-256color terminfo
fi
