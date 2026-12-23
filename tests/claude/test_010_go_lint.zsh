#!/usr/bin/env zsh
# Behavior: claude/hooks/go_lint.sh formats the edited .go and reports what go vet and golangci-lint still find.
# PATH holds only go, gofmt and jq, so goimports and golangci-lint are missing on purpose; "linter scope" adds
# a fake golangci-lint that prints its arguments.
#
# | case            | edited file                       | expect                                            |
# |-----------------|-----------------------------------|---------------------------------------------------|
# | not go          | notes.txt                         | exit 0, no output                                 |
# | gofmt fallback  | badly formatted main.go           | formatted by gofmt, exit 0                        |
# | sub package     | sub/x.go with a bad Printf format | exit 2, diagnostic names sub/x.go                 |
# | linter scope    | sub/x.go                          | golangci-lint gets ./sub, not ./sub/...           |
source ${${(%):-%x}:A:h:h}/zsh/lib.zsh
hook=$SBX_REPO/claude/hooks/go_lint.sh
tmp=$(mktemp -d)
mkdir -p $tmp/bin $tmp/lint $tmp/m/sub
for c in go gofmt jq; do ln -s ${commands[$c]:A} $tmp/bin/$c; done
print -r -- $'#!/bin/sh\necho "sub/x.go:1:1: args=$*"' > $tmp/lint/golangci-lint && chmod +x $tmp/lint/golangci-lint
print 'module example.com/m\n\ngo 1.21' > $tmp/m/go.mod
print 'package main\nfunc main()  {   }' > $tmp/m/main.go
print 'package sub\n\nimport "fmt"\n\nfunc F() { fmt.Printf("%d", "x") }' > $tmp/m/sub/x.go
print note > $tmp/m/notes.txt

err() {  # err FILE [PATH prefix] -> the hook's stderr
  print -r -- "{\"tool_input\":{\"file_path\":\"$1\"}}" | PATH=${2:+$2:}$tmp/bin:/usr/bin:/bin bash $hook 2>&1 >/dev/null
}
run() {  # run FILE -> "exit=N" and stderr lines matching the file
  local out rc
  out=$(err $1)
  rc=$?
  print -r -- "exit=$rc${out:+ $(print -r -- $out | grep -c "${1:t}:[0-9]")}"
}

check "not go" "$(run $tmp/m/notes.txt)" "exit=0"
check "gofmt fallback" "$(run $tmp/m/main.go) $(grep -cx 'func main() {}' $tmp/m/main.go)" "exit=0 1"
check "sub package" "$(run $tmp/m/sub/x.go)" "exit=2 1"
check "linter scope" "$(err $tmp/m/sub/x.go $tmp/lint | grep -c 'args=run --new-from-rev=HEAD ./sub$')" 1

[[ $tmp == /tmp/* ]] && rm -rf $tmp
print -r -- "--- $SBX_FAILS failure(s)"
exit $(( SBX_FAILS > 0 ))
