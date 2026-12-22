#!/usr/bin/env zsh
# Set up a machine: links, mise and its tools, zsh plugins, tmux plugin manager, git config.
# Safe to re-run. No sudo. Put proxy/CA settings in ~/.zshenv.local first (zsh/local.example.zsh).
set -euo pipefail
repo=${0:A:h:h}

$repo/bin/link.sh
# Network steps in a new zsh: it reads the linked ~/.zshenv, so ~/.zshenv.local's proxy/CA apply.
zsh -c 'set -euo pipefail
  [[ -x ~/.local/bin/mise ]] || curl -fsSL https://mise.run | sh
  ~/.local/bin/mise install
  ~/.local/bin/mise exec -- sheldon lock
  [[ -d ~/.tmux/plugins/tpm ]] || git clone https://github.com/tmux-plugins/tpm ~/.tmux/plugins/tpm'
git config --global core.excludesFile ~/.gitignore_global
git config --global commit.template ~/.commit_template
if [[ $(uname) == Darwin ]]; then
  tic -xe tmux-256color $repo/tmux-256color.info  # macOS has no tmux-256color terminfo
fi
