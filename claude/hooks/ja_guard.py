#!/usr/bin/env python3
"""Stop hook: block a turn whose prose (code / inline code / URLs / paths removed) is mostly English and ask for a
Japanese rewrite. Checks the assistant text after the last user-side entry, plus last_assistant_message because the
transcript may not have the final message yet. The rewrite this hook asked for is not re-checked."""

import json
import re
import sys

MIN_LETTERS = 200  # ignore short replies
MAX_JA_RATIO = 0.15  # Japanese chars / (Japanese chars + ASCII letters)
REASON = "直前の応答が英語でした"

hook = json.load(sys.stdin)
try:  # no transcript file, e.g. with `claude -p --no-session-persistence`
    with open(hook.get("transcript_path") or "", "rb") as f:
        lines = f.read().splitlines()
except OSError:
    lines = []

texts = []
for raw in reversed(
    lines
):  # parse only the current turn: transcripts grow to hundreds of MB
    try:
        e = json.loads(raw)
    except json.JSONDecodeError:
        continue
    msg = e.get("message") or {}
    content = msg.get("content")
    # A user entry with string content is a prompt, a notification or hook feedback; tool results are lists.
    if e.get("type") == "user" and isinstance(content, str):
        if content.startswith("Stop hook feedback") and REASON in content:
            sys.exit(0)
        break
    if e.get("type") == "assistant" and isinstance(content, list):
        texts += [b.get("text", "") for b in content if b.get("type") == "text"]
text = "\n".join(reversed(texts))
last = hook.get("last_assistant_message") or ""
if last not in text:
    text += "\n" + last
text = re.sub(r"```.*?```", " ", text, flags=re.DOTALL)
text = re.sub(r"`[^`]*`", " ", text)
text = re.sub(
    r"https?://\S+|(?:~|\.{0,2})?/[\w./-]+", " ", text, flags=re.ASCII
)  # \w must not eat Japanese

ja = len(re.findall(r"[぀-ヿ㐀-鿿ｦ-ﾟ]", text))
letters = len(re.findall(r"[A-Za-z]", text))
if letters >= MIN_LETTERS and ja / (ja + letters) < MAX_JA_RATIO:
    print(
        json.dumps(
            {
                "decision": "block",
                "reason": f"{REASON}（日本語の文字 {ja} / 英字 {letters}）。同じ内容を日本語で書き直してください。",
            },
            ensure_ascii=False,
        )
    )
