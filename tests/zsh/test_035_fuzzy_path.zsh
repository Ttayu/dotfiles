#!/usr/bin/env zsh
# Rules of ^S fuzzy path completion (pure functions in zsh/completions.zsh).
source ${${(%):-%x}:A:h}/lib.zsh
fns=$(zsh -f -i -c "source $SBX_REPO/zsh/completions.zsh 2>/dev/null; functions _fpc_split _fpc_format")
eval $fns

# Behavior 1: split the word before the cursor into (raw word, unquoted dir prefix, query).
# | LBUFFER          | raw          | prefix   | query |
split_cases=(
  'vim src/conf'      'src/conf'    'src/'     'conf'
  'vim ~/do'          '~/do'        '~/'       'do'
  'vim foo'           'foo'         ''         'foo'
  'vim '              ''            ''         ''
  'vim my\ dir/fi'    'my\ dir/fi'  'my dir/'  'fi'
  "vim 'my dir/fi"    "'my dir/fi"  'my dir/'  'fi'
)
for lb raw prefix query in "${split_cases[@]}"; do
  _fpc_split "$lb"
  check "split [$lb]" "${(j:|:)reply}" "$raw|$prefix|$query"
done

# Behavior 2: text inserted for (prefix, selected path): shell-quoted, a leading ~/ kept expandable.
# | prefix    | selected        | inserted                  |
format_cases=(
  'src/'      'conf.py'         'src/conf.py'
  '~/'        'docs/'           '~/docs/'
  ''          'foo.py'          'foo.py'
  'my dir/'   'file one.txt'    'my\ dir/file\ one.txt'
  '~/'        'my dir/'         '~/my\ dir/'
)
for prefix sel want in "${format_cases[@]}"; do
  check "format [$prefix][$sel]" "$(_fpc_format "$prefix" "$sel")" "$want"
done
print -r -- "--- $SBX_FAILS failure(s)"; exit $(( SBX_FAILS > 0 ))
