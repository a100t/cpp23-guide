# C++23 · How the language works

A phone-width, code-first guide to reading and writing modern C++.

**[Field manual](cpp23-v9.pdf)** · [Examples and project](cpp23-v9-examples.zip) · [Download Workbench](https://github.com/a100t/cpp23-guide/raw/refs/heads/main/cpp23-v9.html) · [Typst](cpp23-v9.typ)

**Workbench:** open `index.html` in a modern browser. Fill in 36 code gaps, predict 30 outputs or switch between original and edited programs. Hints, session progress and dark mode work offline with just HTML and CSS. Each gap checks one spelling against a tested solution.

**Field manual · 51 pages.** Jump to a term on pp. 50–51 or compare the effects of one-line changes on pp. 45–49. Each comparison links to its full program.

| Pages | What to practice |
| --- | --- |
| 3–8 | Trace a call. Which object actually changed? |
| 9–14 | Find the owner. How long is a borrow valid? |
| 15–20 | Count, search, filter and rank real records. |
| 21–26 | Read callbacks, templates and virtual interfaces. |
| 27–32 | Parse input, return errors and protect a shared update. |
| 33–41 | Build [Timebox](authoring/cpp-v9/timebox/), a command-line report tool. Make three changes against executable requirements. |
| 42–44 | Decode syntax and jump to a worked example. |
| 45–51 | Compare 30 pairs of results and look up 72 terms. |

The examples ZIP includes both the starter and completed versions of Timebox.

**For deeper reference:** [v8](cpp23-v8.pdf) has 195 programs, a diagnostic finder (p. 198), code reviews (p. 211), A–Z lookup (p. 212), prediction challenges (p. 218) and workshops (p. 243).

## Editions

| Edition | PDF | Standalone source | Status |
| --- | --- | --- | --- |
| 9 | [PDF](cpp23-v9.pdf) | [Typst](cpp23-v9.typ) | Field manual · 30 programs + Timebox · [Workbench](cpp23-v9.html) · [ZIP](cpp23-v9-examples.zip) |
| 8 | [PDF](cpp23-v8.pdf) | [Typst](cpp23-v8.typ) | 195 programs, 585 excerpts, 4 workshops · [Practice](cpp23-v8.html) · [ZIP](cpp23-v8-examples.zip) |
| 7 | [PDF](cpp23-v7.pdf) | [Typst](cpp23-v7.typ) | 24 predictions · [Practice](cpp23-v7.html) · [ZIP](cpp23-v7-examples.zip) |
| 6 | [PDF](cpp23-v6.pdf) | [Typst](cpp23-v6.typ) | 183 programs, 12 reviews, 204 lookup terms · [ZIP](cpp23-v6-examples.zip) |
| 5 | [PDF](cpp23-v5.pdf) | [Typst](cpp23-v5.typ) | 159 programs, 477 excerpts, 159 edits · [ZIP](cpp23-v5-examples.zip) |
| 4 | [PDF](cpp23-v4.pdf) | [Typst](cpp23-v4.typ) | 135 programs |
| 3 | [PDF](cpp23-v3.pdf) | [Typst](cpp23-v3.typ) | 132 programs |
| 2 | [PDF](cpp23-v2.pdf) | [Typst](cpp23-v2.typ) | 130 examples |
| 1 | [PDF](cpp23.pdf) | [Typst](cpp23.typ) | [Companion examples](examples/) · [ZIP](cpp23-examples.zip) |

To render a snapshot with Typst 0.15.1, Ubuntu Sans and Ubuntu Mono:

```sh
typst compile cpp23-v9.typ preview.pdf
```

The [authoring notes](CONTEXT.md) describe the editorial brief, source inputs, compiler checks and PDF audit.
