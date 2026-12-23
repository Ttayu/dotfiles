#!/usr/bin/env bash
# PreToolUse(Bash): block bare python/pip so Claude goes through uv (exit 2 = block, stderr goes to Claude).
# awk reads the command as shell words, split into simple commands at ; & | ( ) ` and newlines, and
# checks each command word: the first word after VAR=value assignments, the reserved words
# if then do while until else elif ! { } and the prefixes env, time, timeout (and its duration),
# xargs, nohup, nice, exec with their options. Blocked: python, python3, python3.12, pip, pip3, ...
# Not blocked: paths (.venv/bin/python, /usr/bin/python3), uv run python, uv pip, uvx.
# Quoted text, heredoc bodies, comments and redirection targets are never command words.
# Known limits (pass unchecked): code inside quotes ("$(python ...)", bash -c '...', env -S '...'),
# eval, other wrappers (sudo, command, stdbuf, find -exec, ...), aliases and functions, long options
# with a separate value (xargs --max-args 1 python), backticks inside an array literal, and << inside
# $(( )) taken as a heredoc. Known false blocks: a case pattern or a function named python/pip at the
# start of a command (`python) ...`, `python() { ...; }`).
# Plain POSIX awk, no character classes or {n} intervals, so mawk 1.3.3 runs it.
cmd=$(jq -r '.tool_input.command // empty')
if awk -v sq="'" '
function sep() { cw = 1; pre = ""; optend = skip = dur = redir = 0 }
function endword() { if (inw) word(w); w = ""; inw = 0 }
function word(x) {
  if (hdword) { hd[++nhd] = x; hdtab[nhd] = hdstrip; hdword = 0; return }
  if (redir) { redir = 0; return }
  if ((arr && !asub) || !cw) return
  if (skip) { skip--; return }
  if (pre != "" && !optend && x ~ /^-./) {
    if (x == "--") optend = 1
    else if (x !~ /^--/)  # getopt: the first option that takes a value ends the cluster (-rn 1, -uVAR)
      for (k = 2; k <= length(x); k++) if (index(argopts[pre], substr(x, k, 1))) { skip = (k == length(x)); break }
    return
  }
  if (dur) { dur = 0; return }
  if (x ~ /^[A-Za-z_][A-Za-z0-9_]*=/ || index(reserved, " " x " ")) return
  if (x in argopts) { pre = x; optend = 0; dur = (x == "timeout"); return }
  if (x ~ /^(python|pip)[0-9.]*$/) { found = 1; exit }
  cw = 0
}
BEGIN {
  sep(); reserved = " if then do while until else elif ! { } "
  # prefix -> its short options that take the next word as their value
  argopts["env"] = "uCS"; argopts["time"] = ""; argopts["timeout"] = "ks"; argopts["xargs"] = "adEILnPs"
  argopts["nohup"] = ""; argopts["nice"] = "n"; argopts["exec"] = "a"
}
body {  # heredoc bodies: skip lines up to each pending delimiter in turn
  l = $0; if (hdtab[ihd]) sub(/^\t+/, "", l)
  if (l == hd[ihd] && ++ihd > nhd) body = nhd = 0
  next
}
{
  line = $0; len = length(line)
  for (i = 1; i <= len; i++) {
    c = substr(line, i, 1)
    if (q != "") {  # inside quotes everything is data; double and ANSI-C quotes take backslash escapes
      if (c == (q == "$" ? sq : q)) q = ""
      else if (c == "\\" && q != sq) w = w substr(line, ++i, 1)
      else w = w c
      continue
    }
    if (c == "\\") {
      if (i == len) cont = 1
      else { w = w substr(line, ++i, 1); inw = 1 }
      continue
    }
    if (c == sq || c == "\"") { q = c; inw = 1; continue }
    if (c == "$" && substr(line, i + 1, 1) == sq) { q = "$"; inw = 1; i++; continue }
    if (c == "#" && !inw) break
    if (c == " " || c == "\t") { endword(); continue }
    if (c == "<" || c == ">" || (c == "&" && substr(line, i + 1, 1) == ">")) {
      if (w ~ /^[0-9]+$/) { w = ""; inw = 0 } else endword()  # the 2 of 2>file is not a word
      if (substr(line, i, 3) == "<<<") { i += 2; redir = 1 }
      else if (substr(line, i, 2) == "<<") { i++; hdstrip = (substr(line, i + 1, 1) == "-"); i += hdstrip; hdword = 1 }
      else { while (substr(line, i + 1, 1) ~ /[<>&|]/) i++; redir = 1 }
      continue
    }
    if (c == "(" && w ~ /=$/) { endword(); arr = 1; continue }  # a=(...) is an array, not a subshell
    if (c == "(" && arr) { endword(); sep(); asub++; continue }  # $( ) inside an array runs commands
    if (c == ")" && arr) { endword(); if (asub) { asub--; sep() } else arr = 0; continue }
    if (c == ";" || c == "&" || c == "|" || c == "(" || c == ")" || c == "`") { endword(); sep(); continue }
    w = w c; inw = 1
  }
  if (q != "") { w = w "\n"; next }  # a newline inside quotes belongs to the word
  if (cont) { cont = 0; next }        # backslash-newline joins the lines
  endword(); sep()
  if (nhd) { body = 1; ihd = 1 }
}
END { exit (found ? 0 : 1) }
' <<<"$cmd"; then
  echo "Blocked: use uv instead of bare python/pip (uv run python ..., uv run --no-project python ..., uv add / uv pip)." >&2
  exit 2
fi
exit 0
