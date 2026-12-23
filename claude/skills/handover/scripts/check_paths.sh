#!/usr/bin/env bash
# Usage: check_paths.sh FILE [ROOT]
# Prints "MISSING <path>" for each `backticked` path in FILE that does not exist; exit 1 if any.
# Relative paths resolve from ROOT (default: git root of FILE, else FILE's directory).
# A span counts as a path when it has no spaces or placeholders and contains "/" or ends in a
# common file extension; suffixes ::name, #anchor and :line are dropped, a leading @ (import) too.
file=$1
[[ -f $file ]] || { echo "usage: check_paths.sh FILE [ROOT]" >&2; exit 2; }
dir=$(cd "$(dirname "$file")" && pwd -P)
root=${2:-$(git -C "$dir" rev-parse --show-toplevel 2>/dev/null || echo "$dir")}
ext='md|py|sh|zsh|bash|js|ts|tsx|go|rs|c|cc|cpp|h|hpp|lua|toml|yaml|yml|json|jsonl|txt|log|csv|ipynb|html|cfg|ini'
bad='[[:space:]<>{}$*?]'  # placeholders, globs, commands with arguments
missing=0
while IFS= read -r p; do
  p=${p#@}
  [[ -z $p || $p == -* || $p == *://* || $p =~ $bad ]] && continue
  [[ $p =~ ^([^:#]+)(::.*|#.*|(:[0-9]+)+)?$ ]] || continue
  p=${BASH_REMATCH[1]}
  [[ $p == */* || $p =~ \.($ext)$ ]] || continue
  case $p in
    "~/"*) t=$HOME/${p#"~/"} ;;
    /*) t=$p ;;
    *) t=$root/$p ;;
  esac
  [[ -e $t ]] || { echo "MISSING $p"; missing=1; }
done < <(grep -o '`[^`]*`' "$file" | tr -d '`' | sort -u)
exit $missing
