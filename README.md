# C++23 · How the language works

A phone-width, code-first guide to reading and writing modern C++.

**[Read v5](cpp23-v5.pdf)** · [Editable Typst](cpp23-v5.typ) · [Download the examples](cpp23-v5-examples.zip)

Each lesson starts with a complete program. Predict the result, follow three highlighted excerpts, then change one thing. If the edit fails, compare the diagnostic with the repair on the same page.

- **Start reading:** the map is on p. 2; three short programs on pp. 3–5 introduce the vocabulary.
- **Debug an edit:** the error finder on pp. 174–175 jumps to 32 failed edits, including a missing definition at link time.
- **Try a case study:** p. 176 links to 12 programs, from parsing a frame to draining a work queue. Each links back to two earlier lessons.
- **Look up syntax or build commands:** pp. 177–186 cover symbols, lifetimes, C++23 features, older spellings, overloads and builds.

The optional ZIP follows the PDF page numbers. For example, `p148/main.cpp` drains the queue and prints `8`; `p148/edit.cpp` drops the pending work and prints `0`. Compile one file at a time. `rejected.cpp` files are deliberately broken; `repair.cpp` shows the working change.

## Editions

| Edition | PDF | Standalone source | Status |
| --- | --- | --- | --- |
| 5 | [PDF](cpp23-v5.pdf) | [Typst](cpp23-v5.typ) | 159 programs, 477 excerpts, 159 edits · [ZIP](cpp23-v5-examples.zip) |
| 4 | [PDF](cpp23-v4.pdf) | [Typst](cpp23-v4.typ) | 135 programs |
| 3 | [PDF](cpp23-v3.pdf) | [Typst](cpp23-v3.typ) | 132 programs |
| 2 | [PDF](cpp23-v2.pdf) | [Typst](cpp23-v2.typ) | 130 examples |
| 1 | [PDF](cpp23.pdf) | [Typst](cpp23.typ) | [Companion examples](examples/) · [ZIP](cpp23-examples.zip) |

To render a snapshot with Typst 0.15.1, Ubuntu Sans and Ubuntu Mono:

```sh
typst compile cpp23-v5.typ preview.pdf
```

The [authoring notes](CONTEXT.md) describe the editorial brief, source inputs, compiler checks and PDF audit.
