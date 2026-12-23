---
name: create-html-doc
description: Writes one self-contained HTML document that explains a topic — technical explainer, tutorial, comparison table, flowchart — with inline CSS and SVG, light/dark mode and a table of contents, and checks it for external references with a bundled script.
argument-hint: "[topic] [output path]"
disable-model-invocation: true
allowed-tools: Bash("${CLAUDE_SKILL_DIR}/scripts/check_selfcontained.sh" *)
---

# Create a self-contained HTML document

- The result is one `.html` file that works offline and when copied on its own: every style, script, image, font and diagram is inline or a `data:` URI. Run the check script until it passes.
- Never overwrite an existing file. Report the absolute path at the end.

Request: $ARGUMENTS

## Defaults (ask only if audience or scope is unclear)

- Topic: from the request; if there is none, ask for it.
- Audience: engineers new to the topic. Ask when the topic is broad and the depth changes a lot by reader (e.g. "databases" with no reader named).
- Language: the language of the request; set `<html lang>` to match.
- Path: an output path in the request (a `.html` file or a directory) wins. Otherwise `docs/<slug>.html` under the git root (`git rev-parse --show-toplevel`), or under the current directory outside a repo. Slug: lowercase ASCII words joined by hyphens, e.g. `oauth-pkce-flow.html`.

## Workflow

Copy this checklist and tick it off:

```
- [ ] 1. Outline: sections, one figure or table per idea that needs one
- [ ] 2. Path: free (if taken, add -2, -3, ... before .html); tell the user the path; create docs/ if missing and say so
- [ ] 3. Write the file from template.html
- [ ] 4. Self-contained check: run, fix every reported line, re-run until it prints OK
- [ ] 5. Content check: every TOC link has a matching id; unverified claims are marked
- [ ] 6. Report
```

**Step 3: write.** Read `${CLAUDE_SKILL_DIR}/template.html` and keep its `<head>` and CSS; replace the placeholder sections, and write its fixed labels (Contents, Note, Unverified, Sources) in the document's language. It provides CSS variables with a `prefers-color-scheme` dark palette, a sticky table of contents that moves above the text on narrow screens, and styles for code, tables, figures and `.note` / `.warn` callouts.

- Diagrams and flowcharts: inline SVG drawn with `currentColor` or the CSS variables (so they follow dark mode), with a `<title>` and real `<text>` labels. No Mermaid or other diagram libraries: they need a script from a CDN.
- Formulas: MathML (`<math>`, rendered natively by current browsers), or Unicode with `<sub>`/`<sup>` for short ones. No MathJax or KaTeX.
- Images the user supplies: embed as `data:` URIs.
- JavaScript only when interaction adds something (tabs, a toggle); inline, no frameworks.
- Facts from sources the user gave take priority. Put a claim you could not verify in a `.warn` callout labelled "Unverified" instead of stating it as fact. List sources in the footer.

**Step 4: check.**

```bash
"${CLAUDE_SKILL_DIR}/scripts/check_selfcontained.sh" <file>.html
```

Exit 0 prints `OK: ...`. Exit 1 prints `file:line: reasons: text` for each line that loads something from outside the file (`src`/`href` on anything but `<a>`, relative paths included; `@import`; `url(...)`; http(s) URLs inside `<script>`). It does not see relative URLs that JavaScript builds (`fetch("data.json")`, `import("./m.js")`), so write none. Inline the resource or remove it, then run again. Links (`<a href>`) to outside pages are allowed: they are navigation, not dependencies.

**Step 6: report** in the user's language: the absolute path (`realpath <file>`), the section list in one line, and the check result.
