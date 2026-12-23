#!/usr/bin/env zsh
# Behavior: every skill and agent under claude/ has YAML frontmatter that parses and a description that
# fits the 1,536-character listing cap (description + when_to_use). `claude plugin validate` passes
# unparseable YAML (e.g. an unquoted "key: value" inside a description), and Claude Code then loads the
# file with empty metadata, so the description is lost.
#
# | case                     | expect                              |
# |--------------------------|-------------------------------------|
# | parser ran               | one result per file (uv or PyYAML missing fails here) |
# | per file                 | parses, description fits: ok        |
source ${${(%):-%x}:A:h:h}/zsh/lib.zsh
files=($SBX_REPO/claude/skills/*/SKILL.md(N) $SBX_REPO/claude/agents/*.md(N))
results=(${=$(uv run -q --no-project --with pyyaml python - $files <<'EOF'
import sys, yaml
for path in sys.argv[1:]:
    text = open(path).read()
    try:
        meta = yaml.safe_load(text.split("---")[1]) if text.startswith("---") else None
        desc = (meta or {}).get("description") or ""
        size = len(desc) + len((meta or {}).get("when_to_use") or "")
        print(path, "ok" if desc and size <= 1536 else f"description-missing-or-{size}-chars")
    except yaml.YAMLError as e:
        print(path, "yaml-error:" + str(e).splitlines()[0].replace(" ", "_"))
EOF
)})
check "one result per file (the parser ran)" $(( ${#results} / 2 )) ${#files}
for f r in $results; do check "${f#$SBX_REPO/}" "$r" ok; done
print -r -- "--- $SBX_FAILS failure(s)"
exit $(( SBX_FAILS > 0 ))
