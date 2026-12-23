#!/usr/bin/env zsh
# Behavior: claude/hooks/ja_guard.py blocks a turn whose prose is mostly English (>= 200 letters, Japanese < 15%).
# EN = 300 English letters, JA = a Japanese sentence; "feedback" = a Stop hook feedback entry in the transcript.
#
# | case                     | transcript after the prompt     | last_assistant_message | expect |
# |--------------------------|---------------------------------|------------------------|--------|
# | final not yet written    | (nothing)                       | EN                     | block  |
# | no transcript file       | (file missing)                  | EN                     | block  |
# | after another hook       | EN, labbook feedback            | EN                     | block  |
# | rewrite this hook asked  | EN, ja_guard feedback           | EN                     | pass   |
# | earlier message counted  | EN, short JA                    | short JA               | block  |
# | written final not doubled| 60 JA chars, EN                 | EN                     | pass   |
# | Japanese                 | JA                              | JA                     | pass   |
# | English only in code     | (nothing)                       | EN in a code block     | pass   |
# | short English            | (nothing)                       | 150 English letters    | pass   |
# | Japanese after a slash   | (nothing)                       | 40 × "- settings/hooks/skillsの0番目を読み/書きしました" | pass |
source ${${(%):-%x}:A:h:h}/zsh/lib.zsh
hook=$SBX_REPO/claude/hooks/ja_guard.py
tmp=$(mktemp -d)
en=${(l:300::a:)}
ja='日本語で書いた応答です。'

entry() {  # entry user|assistant TEXT -> one transcript line
  if [[ $1 == user ]]; then
    jq -cn --arg t $2 '{type: "user", message: {content: $t}}'
  else
    jq -cn --arg t $2 '{type: "assistant", message: {content: [{type: "text", text: $t}]}}'
  fi
}

judge() {  # judge TRANSCRIPT LAST -> block|pass
  jq -cn --arg p $1 --arg m $2 '{transcript_path: $p, last_assistant_message: $m, stop_hook_active: true}' \
    | python3 $hook | grep -q '"block"' && print block || print pass
}
run() {  # run LAST [ENTRY...] -> block|pass, with the prompt and ENTRYs as the transcript
  local last=$1; shift
  { entry user 'do it'; for x in $@; do print -r -- $x; done } > $tmp/t.jsonl
  judge $tmp/t.jsonl $last
}

check "final not yet written" "$(run $en)" block
check "no transcript file" "$(judge $tmp/missing.jsonl $en)" block
check "after another hook" "$(run $en "$(entry assistant $en)" "$(entry user $'Stop hook feedback:\n[labbook] record it')")" block
check "rewrite this hook asked" "$(run $en "$(entry assistant $en)" "$(entry user $'Stop hook feedback:\n直前の応答が英語でした（日本語の文字 0 / 英字 300）。')")" pass
check "earlier message counted" "$(run $ja "$(entry assistant $en)" "$(entry assistant $ja)")" block
check "written final not doubled" "$(run $en "$(entry assistant ${(l:60::あ:)})" "$(entry assistant $en)")" pass
check "Japanese" "$(run $ja "$(entry assistant $ja)")" pass
check "English only in code" "$(run $'```\n'$en$'\n```')" pass
check "short English" "$(run ${(l:150::a:)})" pass
check "Japanese after a slash" "$(run "$(repeat 40 print -r -- '- settings/hooks/skillsの0番目を読み/書きしました')")" pass

[[ $tmp == /tmp/* ]] && rm -rf $tmp
print -r -- "--- $SBX_FAILS failure(s)"
exit $(( SBX_FAILS > 0 ))
