# fuzzy matching
# 0 -- vanilla completion (abc => abc)
# 1 -- smart case completion (abc => Abc)
# 2 -- word flex completion (abc => A-big-Car)
# 3 -- full flex completion (abc => ABraCadabra)
# zstyle ':completion:*' matcher-list '' \
#   'm:{a-z\-}={A-Z\_}' \
#   'r:[^[:alpha:]]||[[:alpha:]]=** r:|=* m:{a-z\-}={A-Z\_}' \
#   'r:|?=** m:{a-z\-}={A-Z\_}'
zstyle ':completion:*' matcher-list \
  '' \
  'm:{a-z}={A-Z}' \
  'l:|=* r:|=*'

# Set completion methods. Execute in specified order
zstyle ':completion:*' completer \
  _oldlist _complete _match _history _ignored _approximate _prefix

# Select completion candidates from menu
zstyle ':completion:*:default' menu select=2
# Cache completion candidates
zstyle ':completion:*' use-cache yes

export WORDCHARS='*?_.[]~-&;!#$%^(){}<>' 
zmodload zsh/complist
# Color file completion candidates
LS_COLORS="${LS_COLORS}:ow=01;34"; export LS_COLORS
zstyle ':completion:*:default' list-colors "${(s.:.)LS_COLORS}"

# Override _vim_files to add oil-ssh
_vim_files() {
  case $PREFIX in
    (+*) _files -P './' $* && return 0 ;;
    ((scp|http(|s)|(|s)ftp|oil-ssh):*) _urls ;;
    (*) _files $* ;;
  esac
  case $PREFIX in
    (+) _message -e 'start at a given line (default: end of file)' ;;
    (+<1->) _message -e 'line number' ;;
  esac
}

# Rewrite _urls (close scope with anonymous function)
() {
  autoload +X _urls 2>/dev/null
  local body="$functions[_urls]"
  # Replace only exact patterns (separated by surrounding characters)
  body="${body//\$scheme = \(scp\|sftp\)/\$scheme = (scp|sftp|oil-ssh)}"
  body="${body//\(http\(\|s\)\|\(\|s\)ftp\|scp\|gopher\)/(http(|s)|(|s)ftp|scp|gopher|oil-ssh)}"
  functions[_urls]="$body"
}

# ^S: fuzzy-complete the path before the cursor. One match is inserted directly, several open fzf.
# Nothing under the typed directory: search the current directory instead.

# _fpc_split LBUFFER: reply=(raw-word unquoted-dir-prefix query)
_fpc_split() {
  local -a words=(${(z)1})
  local raw=$words[-1]
  [[ -z $1 || $1 == *[[:space:]] ]] && raw=
  local token=${(Q)raw}
  [[ $raw == [\'\"]* && $token == $raw[1]* ]] && token=${(Q)${:-$raw$raw[1]}}  # unclosed quote
  if [[ $token == */* ]]; then reply=("$raw" "${token%/*}/" "${token##*/}"); else reply=("$raw" "" "$token"); fi
}

# _fpc_format PREFIX SELECTED: shell-quoted text to insert; a leading ~/ stays expandable
_fpc_format() {
  local p=$1$2
  if [[ $p == '~/'* ]]; then print -rn -- "~/${(q)p#\~/}"; else print -rn -- ${(q)p}; fi
}

# _fpc_candidates DIR QUERY: paths under DIR (relative, dirs end with /) fuzzily matching QUERY
_fpc_candidates() {
  local all=$(fd --type f --type d --hidden --exclude .git --exclude node_modules \
    --exclude .venv --exclude __pycache__ --base-directory $1 . 2>/dev/null)
  if [[ -n $2 ]]; then print -r -- $all | fzf --scheme=path --filter=$2; else print -r -- $all; fi
}

_fuzzy_path_complete() {
  emulate -L zsh
  _fpc_split $LBUFFER
  local raw=$reply[1] prefix=$reply[2] query=$reply[3]
  local -a hits=(${(f)"$(_fpc_candidates ${${prefix/#\~/$HOME}:-.} $query)"})
  (( $#hits )) || { prefix=; hits=(${(f)"$(_fpc_candidates . $query)"}) }
  (( $#hits )) || { zle -M "no match"; return 0 }
  local sel=$hits[1]
  if (( $#hits > 1 )); then
    sel=$(print -rl -- $hits | fzf --scheme=path --query=$query --height=40% --reverse) || { zle redisplay; return 0 }
  fi
  LBUFFER=${LBUFFER[1,-$#raw-1]}$(_fpc_format $prefix $sel)
  zle redisplay
}
zle -N fuzzy-path-complete _fuzzy_path_complete
bindkey '^S' fuzzy-path-complete  # not ^G: wezterm's leader key
