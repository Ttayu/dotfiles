# dotfiles

zsh (sheldon, mise), Neovim, tmux, WezTerm. Ubuntu/WSL first; macOS with Homebrew.

## Setup
```sh
git clone https://github.com/Ttayu/dotfiles.git ~/dotfiles
zsh ~/dotfiles/bin/setup.sh
```
`bin/setup.sh` installs mise and the tools in `.config/mise/config.toml`, links the files into `$HOME`
(`bin/link.sh`), installs the zsh plugins and tpm, and sets git's excludesFile and commit template.
It does not use sudo and can be re-run.

Behind a proxy, write the proxy and CA settings to `~/.zshenv.local` before running it.

## Machine-specific settings
`~/.zshenv.local`, `~/.zshrc.local` and `~/.config/mise/config.local.toml` are not in this repository;
see `zsh/local.example.zsh`.

## Links only
```sh
zsh ~/dotfiles/bin/link.sh
```
A real file or directory in the way is moved to `<name>.bak.<timestamp>`, an agent, hook or skill to
`~/.local/share/dotfiles-backup/<timestamp>/`.
