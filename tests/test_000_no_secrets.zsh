#!/usr/bin/env zsh
# Fail if tracked, untracked (not ignored) or staged files contain company/secret strings.
# Patterns (one ERE per line) live outside the repo so they are never published.
# Usage: zsh tests/test_000_no_secrets.zsh [repo]
repo=${1:-${${(%):-%x}:A:h:h}}
patterns=${DOTFILES_SECRET_PATTERNS:-$HOME/.config/dotfiles/secret-patterns}
[[ -r $patterns ]] || { print "WARN no pattern file: $patterns"; exit 2 }

hits=$(git -C $repo grep --untracked -n -I -i -E -f $patterns; git -C $repo grep --cached -n -I -i -E -f $patterns)
if [[ -n $hits ]]; then
  print -r -- $hits | sort -u
  print "FAIL secrets found"; exit 1
fi
print "ok   no secrets in tracked/staged files"
