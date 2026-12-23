#!/usr/bin/env bash
# Usage: check_selfcontained.sh FILE.html
# Checks that FILE.html loads nothing from outside itself.
#   exit 0  prints "OK: ..."
#   exit 1  prints "FILE:LINE: reasons: text" for each offending line
#   exit 2  usage error or missing file
#
# Allowed: data: URIs and in-page #fragments. <a href> is navigation, not a resource,
# so any link target is fine.
# Flagged:
#   - src, srcset, poster, data, href, xlink:href on any tag except <a> (script, img,
#     link rel=stylesheet, iframe, object, svg image/use, ...). Relative paths count too:
#     the file must still work when copied on its own.
#   - CSS in <style> blocks and in tag attributes: every @import, url(...) to anything else.
#   - Inside <script> blocks: any http(s):// URL (module imports, fetch), except the
#     http://www.w3.org/ namespace strings that createElementNS needs.
# Text outside tags (prose, escaped code samples) is not checked. A tag spread over
# several lines is reported at its first line.
# Any POSIX awk runs it, mawk 1.3.3 (Ubuntu <= 20.04) included: the program spells sets out
# ([ \t\f\r]) because that mawk has no [[:space:]]-style classes and would print a false OK.
set -u
[ $# -eq 1 ] || { echo "usage: $0 FILE.html" >&2; exit 2; }
[ -f "$1" ] || { echo "$0: no such file: $1" >&2; exit 2; }

awk -v file="$1" '
function inline_ref(v) { return v ~ /^(data:|#)/ }
function flag(w) { why[w] = 1 }
function css(s,   r, v) {
  if (s ~ /@import/) flag("@import")
  r = s
  while (match(r, /url\([^)]*\)/)) {
    v = substr(r, RSTART + 4, RLENGTH - 5); r = substr(r, RSTART + RLENGTH)
    sub(/^[ \t\f\r"\047]+/, "", v)
    if (!inline_ref(v)) flag("url()")
  }
}
function tag(t,   name, r, attr, v, part, j, k) {
  match(t, /^<[a-z0-9-]+/); name = substr(t, 2, RLENGTH - 1)
  r = t
  while (match(r, /[ \t\f\r](src|srcset|poster|data|href|xlink:href)[ \t\f\r]*=[ \t\f\r]*("[^"]*"|\047[^\047]*\047|[^ \t\f\r>]+)/)) {
    attr = substr(r, RSTART + 1, RLENGTH - 1); r = substr(r, RSTART + RLENGTH)
    v = attr; sub(/^[^=]*=[ \t\f\r]*["\047]?[ \t\f\r]*/, "", v)
    sub(/[ \t\f\r]*=.*/, "", attr)
    if (name == "a") continue
    if (attr == "srcset") {  # every candidate URL counts, not just the first; 1x, 200w are descriptors
      sub(/["\047]$/, "", v); k = split(v, part, /[ \t\f\r]+/)
      for (j = 1; j <= k; j++) if (part[j] !~ /^([0-9.]+[wx])?,?$/ && !inline_ref(part[j])) flag(attr)
    } else if (!inline_ref(v)) flag(attr)
  }
  css(t)
}
function last(s, t,   p, q) { p = 0; while ((q = index(substr(s, p + 1), t)) > 0) p += q; return p }
# Split a line into the text inside <script> blocks (scr) and the rest (html); return whether the line ends
# inside a block. Script text is never parsed as tags: in JS, < is an operator (i<n, a <b && c>d).
function split_script(s, inside,   p) {
  scr = html = ""
  while (s != "") {
    if (inside) {
      if (!(p = index(s, "</script"))) { scr = scr s; return 1 }
      scr = scr substr(s, 1, p - 1); s = substr(s, p); inside = 0
    } else {
      if (!match(s, /<script[^>]*>/)) { html = html s; return 0 }
      html = html substr(s, 1, RSTART + RLENGTH - 1); s = substr(s, RSTART + RLENGTH); inside = 1
    }
  }
  return inside
}
function check(line, n,   low, r, t, out, i, o, c, ends_inside) {
  low = tolower(line); split("", why)
  ends_inside = split_script(low, script)
  r = html
  while (match(r, /<[a-z][^>]*>?/)) { t = substr(r, RSTART, RLENGTH); r = substr(r, RSTART + RLENGTH); tag(t) }
  if (style || low ~ /<style/) css(low)
  t = scr; gsub(/http:\/\/www\.w3\.org\//, "", t)
  if (t ~ /https?:\/\//) flag("script-url")
  # the last <style or </style on the line decides whether the next line is inside the block
  o = last(low, "<style"); c = last(low, "</style"); if (o != c) style = (o > c)
  script = ends_inside
  out = ""
  for (i = 1; i <= nreasons; i++) if (reasons[i] in why) out = (out == "" ? "" : out ", ") reasons[i]
  # 200 chars locate the reference without flooding the output when a line holds a data: URI
  if (out != "") { bad = 1; printf "%s:%d: %s: %s\n", file, n, out, substr(line, 1, 200) }
}
BEGIN { nreasons = split("src srcset poster data href xlink:href @import url() script-url", reasons, " ") }
{
  line = (buf != "") ? buf " " $0 : $0
  n = (buf != "") ? start : FNR
  buf = ""
  # a tag still open at the end of the line continues on the next one (not inside <script>, where < is an operator)
  low = tolower(line); p = 0
  while (match(substr(low, p + 1), /<[a-z]/)) p += RSTART
  if (p && !script && index(substr(low, p), ">") == 0) { buf = line; start = n; next }
  check(line, n)
}
END {
  if (buf != "") check(buf, start)
  if (!bad) print "OK: " file " has no external references"
  exit bad
}' "$1"
