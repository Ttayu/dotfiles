#!/usr/bin/env zsh
# Neovim on this repo's nvim-lua config as NVIM_APPNAME=nvim-sbx, so its plugins, parsers and state live in
# ~/.local/share/nvim-sbx etc., not in ~/.local/share/nvim-lua. NV_VERSION=0.11.5 runs another Neovim via mise.
ln -sfn ${0:A:h:h:h}/.config/nvim-lua ${XDG_CONFIG_HOME:-$HOME/.config}/nvim-sbx
export NVIM_APPNAME=nvim-sbx
run=()
[[ -n $NV_VERSION ]] && run=(mise exec neovim@$NV_VERSION --)
exec $run nvim "$@"
