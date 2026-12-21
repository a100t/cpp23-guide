# C++23 · How the language works

A phone-width, code-first guide to reading and writing modern C++.

**[Read v7](cpp23-v7.pdf)** · [Editable Typst](cpp23-v7.typ) · [Examples ZIP](cpp23-v7-examples.zip) · [Offline practice](cpp23-v7.html)

Each lesson starts with a complete program. Predict the result, follow three highlighted excerpts, then change one thing. If the edit fails, compare the diagnostic with the repair on the same page.

- **Start reading:** the map is on p. 2; three short programs on pp. 3–5 introduce the vocabulary.
- **Debug an edit:** the error finder on pp. 198–199 jumps to 32 failed edits, including a missing definition at link time.
- **Try a case study:** p. 200 links to 12 programs, from parsing a frame to draining a work queue. Each links back to two earlier lessons.
- **Look up syntax or build commands:** pp. 201–210 cover symbols, lifetimes, C++23 features, older spellings, overloads and builds.
- **Review code that compiles:** p. 211 links to 12 logic and cost bugs. Each fix faces two more inputs: one that masks the bug and one that reveals it.
- **Find a name:** the A–Z lookup on pp. 212–217 links 204 terms to their programs.
- **Predict before reading:** start on p. 218 for 24 challenges. Check your answer, read the explanation, then jump to the next question.

For offline practice, download the HTML file and open it in a browser. Keep the PDF beside it for lesson links. Search by page, topic or code, copy a complete variant, and reveal the result when ready. Missed questions go to **Try again** in that browser.

The optional ZIP follows the PDF page numbers. For example, `p168/main.cpp` drains the queue and prints `8`; `p168/edit.cpp` drops the pending work and prints `0`. Compile one file at a time. `rejected.cpp` files are deliberately broken; `repair.cpp` shows the working change. On review pages, compare `control-before.cpp` and `control-after.cpp`, then repeat with the `probe` pair.

## Editions

| Edition | PDF | Standalone source | Status |
| --- | --- | --- | --- |
| 7 | [PDF](cpp23-v7.pdf) | [Typst](cpp23-v7.typ) | 24 predictions · [Practice](cpp23-v7.html) · [ZIP](cpp23-v7-examples.zip) |
| 6 | [PDF](cpp23-v6.pdf) | [Typst](cpp23-v6.typ) | 183 programs, 12 reviews, 204 lookup terms · [ZIP](cpp23-v6-examples.zip) |
| 5 | [PDF](cpp23-v5.pdf) | [Typst](cpp23-v5.typ) | 159 programs, 477 excerpts, 159 edits · [ZIP](cpp23-v5-examples.zip) |
| 4 | [PDF](cpp23-v4.pdf) | [Typst](cpp23-v4.typ) | 135 programs |
| 3 | [PDF](cpp23-v3.pdf) | [Typst](cpp23-v3.typ) | 132 programs |
| 2 | [PDF](cpp23-v2.pdf) | [Typst](cpp23-v2.typ) | 130 examples |
| 1 | [PDF](cpp23.pdf) | [Typst](cpp23.typ) | [Companion examples](examples/) · [ZIP](cpp23-examples.zip) |

To render a snapshot with Typst 0.15.1, Ubuntu Sans and Ubuntu Mono:

```sh
typst compile cpp23-v7.typ preview.pdf
```

The [authoring notes](CONTEXT.md) describe the editorial brief, source inputs, compiler checks and PDF audit.
