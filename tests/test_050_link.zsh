#!/usr/bin/env zsh
# Behavior: bin/link.sh links the repository into $HOME and is safe to re-run. claude/<x> goes to
# ~/.claude/<x>. A file at its top (CLAUDE.md, settings.json) is backed up beside itself like any other; an
# agent, hook or skill is moved out to ~/.local/share/dotfiles-backup/, because a <skill>.bak folder in
# ~/.claude/skills loads as a second skill.
#
# | case                 | before                                   | expect                                        |
# |----------------------|------------------------------------------|-----------------------------------------------|
# | missing              | nothing (parent dirs too)                | symlink to the repo                           |
# | real file            | a file with content                      | moved to <name>.bak.<ts>, symlinked           |
# | wrong symlink        | symlink to somewhere else                | replaced, no backup                           |
# | claude real file     | ~/.claude/CLAUDE.md is a real file       | moved to CLAUDE.md.bak.<ts> beside it, symlinked |
# | claude real skill    | ~/.claude/skills/handover is a real dir  | moved to dotfiles-backup/<ts>/claude/skills/, symlinked, no .bak in skills |
# | claude private skill | ~/.claude/skills/private (not in repo)   | left as is                                    |
# | second run           | everything linked                        | no output                                     |
source ${${(%):-%x}:A:h}/zsh/lib.zsh
home=$(mktemp -d)
mkdir -p $home/.config $home/.claude/skills/handover $home/.claude/skills/private
print old > $home/.tmux.conf
print old > $home/.claude/CLAUDE.md
print old > $home/.claude/skills/handover/SKILL.md
ln -s /nonexistent $home/.config/nvim
HOME=$home zsh $SBX_REPO/bin/link.sh >/dev/null

check "missing" "$(readlink $home/.zshrc) $(readlink $home/.config/mise/config.toml) $(readlink $home/.claude/settings.json)" \
  "$SBX_REPO/.zshrc $SBX_REPO/.config/mise/config.toml $SBX_REPO/claude/settings.json"
bak=($home/.tmux.conf.bak.*(N)) nvim_bak=($home/.config/nvim.bak.*(N))
check "real file" "$(cat $bak /dev/null) $(readlink $home/.tmux.conf)" "old $SBX_REPO/.tmux.conf"
check "wrong symlink" "$(readlink $home/.config/nvim) backups=$#nvim_bak" "$SBX_REPO/.config/nvim backups=0"
claude_bak=($home/.claude/CLAUDE.md.bak.*(N))
check "claude real file" "$(cat $claude_bak /dev/null) $(readlink $home/.claude/CLAUDE.md)" "old $SBX_REPO/claude/CLAUDE.md"
skill_bak=($home/.local/share/dotfiles-backup/*/claude/skills/handover/SKILL.md(N)) in_skills=($home/.claude/skills/*.bak*(N))
check "claude real skill" "$(cat $skill_bak /dev/null) $(readlink $home/.claude/skills/handover) in-skills=$#in_skills" \
  "old $SBX_REPO/claude/skills/handover in-skills=0"
check "claude private skill" "$([[ -d $home/.claude/skills/private && ! -L $home/.claude/skills/private ]] && print kept)" "kept"
check "second run" "$(HOME=$home zsh $SBX_REPO/bin/link.sh)" ""

[[ $home == /tmp/* ]] && rm -rf $home
print -r -- "--- $SBX_FAILS failure(s)"
exit $(( SBX_FAILS > 0 ))
