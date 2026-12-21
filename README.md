# C++23 · How the language works

A phone-width, code-first guide to reading and writing modern C++.

**[Download Workbench](https://github.com/a100t/cpp23-guide/raw/refs/heads/main/cpp23-v10.html)** · [Field manual](cpp23-v10.pdf) · [Examples and project](cpp23-v10-examples.zip) · [Typst](cpp23-v10.typ)

**Workbench · 108 independent quizzes.** Download the single HTML file and open it in a modern browser, or open `index.html` from a checkout. No network, JavaScript or compiler required. Each topic has four activities:

- **Fill the gap:** choose a fragment, see it in the program and check its actual GCC result.
- **Predict:** read a complete program and explain its output before choosing an answer.
- **Check facts:** select every true statement. Check your choices to see why each statement is true or false.
- **Walkthrough:** trace the values, inspect three key lines and switch between original and edited code.

Open **All topics** to revisit a quiz. The score records correct selections in the current session. Try **Follow a virtual call** to see how two choices can print identical text but only one checks the intended interface.

**Field manual · 64 pages.** Jump to a term on pp. 50–51 or compare the effects of one-line changes on pp. 45–49. Each comparison links to its full program.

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
| 52–58 | Test six command-line decisions in standalone programs. |
| 59–64 | Compare 36 common mistakes with their corrections. |

The examples ZIP includes the quiz choices, their expected results and the starter and completed versions of Timebox. Files ending in `.cpp.txt` demonstrate intentional compiler errors.

**For deeper reference:** [v8](cpp23-v8.pdf) has 195 programs, a diagnostic finder (p. 198), code reviews (p. 211), A–Z lookup (p. 212), prediction challenges (p. 218) and workshops (p. 243).

## Editions

| Edition | PDF | Standalone source | Status |
| --- | --- | --- | --- |
| 10 | [PDF](cpp23-v10.pdf) | [Typst](cpp23-v10.typ) | 42 traces · 108 quizzes · [Workbench](cpp23-v10.html) · [ZIP](cpp23-v10-examples.zip) |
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
typst compile cpp23-v10.typ preview.pdf
```

The [authoring notes](CONTEXT.md) describe the editorial brief, source inputs, compiler checks and PDF audit.
