#!/usr/bin/env bash
# PostToolUse(Edit|Write): ruff fixes, then ruff format (fixes can need reformatting), then ty fixes on the edited
# .py; remaining diagnostics go to Claude (exit 2). Without ruff it does nothing; ty is skipped when not installed.
f=$(jq -r '.tool_input.file_path // empty')
[[ $f == *.py && -f $f ]] && command -v ruff >/dev/null || exit 0
cd "$(dirname "$f")" || exit 0
# Skip files that were not ruff-formatted at HEAD (e.g. upstream code), so an edit never reformats a whole file.
if head=$(git show "HEAD:./$(basename "$f")" 2>/dev/null); then
  ruff format --check -q --stdin-filename "$f" - <<<"$head" >/dev/null 2>&1 || exit 0
fi
ruff check -q --fix --unfixable F401 "$f" >/dev/null  # keep an import added just before the code that uses it
ruff format -q "$f"
out=$({
  ruff check -q --output-format concise "$f"
  if command -v ty >/dev/null; then ty check --fix --output-format concise "$f" 2>&1; fi
} | grep -E ':[0-9]+:[0-9]+: ' | head -20)
[[ -z $out ]] && exit 0
echo "Lint/type diagnostics left in $f (some may predate this edit; fix the ones in code you touched):" >&2
echo "$out" >&2
exit 2
