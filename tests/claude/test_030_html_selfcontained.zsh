#!/usr/bin/env zsh
# Behavior: claude/skills/create-html-doc/scripts/check_selfcontained.sh passes an HTML file that
# loads nothing from outside itself and reports the line of each reference that does.
# Each case file is line 1 `<!doctype html>`, then the snippet from line 2.
#
# | case             | snippet                                                         | expect           |
# |------------------|-----------------------------------------------------------------|------------------|
# | template         | the skill's template.html as is                                 | exit 0           |
# | script-src       | <script src="https://cdn.example.com/x.js">                     | exit 1, line 2   |
# | stylesheet-link  | <link rel="stylesheet" href="https://cdn.example.com/x.css">    | exit 1, line 2   |
# | import           | <style>@import url("https://fonts.example.com/f.css")</style>   | exit 1, line 2   |
# | url-http         | <div style="background:url(http://example.com/bg.png)">         | exit 1, line 2   |
# | module-import    | <script type="module">import m from "https://..."</script>      | exit 1, line 2   |
# | relative-path    | <img src="figure.png">                                          | exit 1, line 2   |
# | split-tag        | <img alt=""  /  src="https://example.com/a.png">                | exit 1, line 2   |
# | srcset-mixed     | <img srcset="data:... 1x, https://example.com/a.png 2x">          | exit 1, line 2   |
# | script-compare   | <script> / for (i=0;i<n;i++) { / fetch("https://...") / } / </script> | exit 1, line 4 |
# | script-reopen    | <script>a()</script><script> / fetch("https://...") / </script>         | exit 1, line 3 |
# | script-not-tags  | <script> / for (i=0;i<n;i++) { const src = x[i] } / if (i <n && load("https://...")) run(() => 1) / </script> | exit 1, line 4 |
# | data-uri         | <img src="data:image/png;base64,...">                           | exit 0           |
# | spaced-data-uri  | <img src=" data:image/png;base64,... ">                         | exit 0           |
# | fragment         | <use href="#dot"/> and fill="url(#g)"                           | exit 0           |
# | hyperlink        | <a href="https://example.com/spec">                             | exit 0           |
# | escaped-sample   | <code>&lt;script src="https://..."&gt; @import url(https://...) | exit 0           |
# | missing-file     | (none)                                                          | exit 2           |
source ${${(%):-%x}:A:h:h}/zsh/lib.zsh
skill=$SBX_REPO/claude/skills/create-html-doc
tmp=$(mktemp -d)

mk() { print -rl -- '<!doctype html>' "${@[2,-1]}" > $tmp/$1.html }  # mk NAME LINE...
run() {  # run FILE -> "exit=N lines=L1,L2" (reported line numbers)
  local out rc
  out=$($skill/scripts/check_selfcontained.sh $1 2>/dev/null); rc=$?
  local -a nums=(${(f)"$(print -r -- $out | sed -n "s|^$1:\([0-9]*\):.*|\1|p")"})
  print -r -- "exit=$rc lines=${(j:,:)nums}"
}

mk script-src '<script src="https://cdn.example.com/x.js"></script>'
mk stylesheet-link '<link rel="stylesheet" href="https://cdn.example.com/x.css">'
mk import '<style>@import url("https://fonts.example.com/f.css");</style>'
mk url-http '<div style="background:url(http://example.com/bg.png)"></div>'
mk module-import '<script type="module">import m from "https://cdn.example.com/m.js";</script>'
mk relative-path '<img src="figure.png" alt="">'
mk split-tag '<img alt=""' '  src="https://example.com/a.png">'
mk srcset-mixed '<img srcset="data:image/png;base64,iVBORw0KGgo= 1x, https://example.com/a.png 2x" alt="">'
mk script-compare '<script>' 'for (let i=0;i<n;i++) {' '  fetch("https://example.com/a.json")' '}' '</script>'
mk script-reopen '<script>a()</script><script>' '  fetch("https://example.com/x")' '</script>'
mk script-not-tags '<script>' 'for (i=0;i<n;i++) { const src = x[i] }' 'if (i <n && load("https://cdn.example.com/x.js")) run(() => 1)' '</script>'
mk data-uri '<img src="data:image/png;base64,iVBORw0KGgo=" alt="">'
mk spaced-data-uri '<img src=" data:image/png;base64,iVBORw0KGgo= " alt="">'
mk fragment '<svg><use href="#dot"/><path fill="url(#g)" d="M0 0h1"/></svg>'
mk hyperlink '<a href="https://example.com/spec">spec</a>'
mk escaped-sample '<pre><code>&lt;script src="https://cdn.example.com/x.js"&gt; @import url(https://cdn.example.com/a.css)</code></pre>'

check "template" "$(run $skill/template.html)" "exit=0 lines="
for c in script-src stylesheet-link import url-http module-import relative-path split-tag srcset-mixed; do
  check $c "$(run $tmp/$c.html)" "exit=1 lines=2"
done
check script-compare "$(run $tmp/script-compare.html)" "exit=1 lines=4"
check script-reopen "$(run $tmp/script-reopen.html)" "exit=1 lines=3"
check script-not-tags "$(run $tmp/script-not-tags.html)" "exit=1 lines=4"
for c in data-uri spaced-data-uri fragment hyperlink escaped-sample; do
  check $c "$(run $tmp/$c.html)" "exit=0 lines="
done
check missing-file "$(run $tmp/none.html)" "exit=2 lines="

[[ $tmp == /tmp/* ]] && rm -rf $tmp
print -r -- "--- $SBX_FAILS failure(s)"
exit $(( SBX_FAILS > 0 ))
