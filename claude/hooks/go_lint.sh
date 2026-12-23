#!/usr/bin/env bash
# PostToolUse(Edit|Write): goimports (gofmt without it) + go vet + golangci-lint (new issues only) on the edited .go;
# remaining diagnostics go to Claude (exit 2). Tools that are not installed are skipped.
f=$(jq -r '.tool_input.file_path // empty')
[[ $f == *.go && -f $f ]] || exit 0
dir=$(cd "$(dirname "$f")" && pwd -P) || exit 0
cd "$dir" || exit 0
if command -v goimports >/dev/null; then goimports -w "$f"; else gofmt -w "$f"; fi >/dev/null 2>&1
mod=$(go env GOMOD 2>/dev/null)
[[ -n $mod && $mod != /dev/null ]] || exit 0
root=$(cd "$(dirname "$mod")" && pwd -P) || exit 0
pkg=.${dir#"$root"}
cd "$root" || exit 0
out=$({
  go vet "$pkg" 2>&1
  if command -v golangci-lint >/dev/null; then golangci-lint run --new-from-rev=HEAD "$pkg" 2>&1; fi
} | grep -E ':[0-9]+:[0-9]+: ' | head -20)
[[ -z $out ]] && exit 0
echo "Lint/type diagnostics left in $f (some may predate this edit; fix the ones in code you touched):" >&2
echo "$out" >&2
exit 2
