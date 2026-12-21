# Write modern C++23 · From a blank file

**[Read the 40-page course](cpp23-v11.pdf)** · [Download the offline lessons](https://github.com/a100t/cpp23-guide/raw/refs/heads/main/cpp23-v11.html) · [Practice kit](cpp23-v11-examples.zip) · [Editable Typst](cpp23-v11.typ)

Start at `main`. Each **Learn** page shows one complete program and explains the syntax. **Write** gives you a different task. The first exercises supply the surrounding code. Later you write the entire program.

## First 10 minutes

1. Open the downloaded HTML or `index.html` from a checkout. Choose **Setup** and extract the embedded practice kit.
2. In the extracted folder run `python check.py 01 --demo`. You need Python 3.10+ and a C++23 compiler. GCC 14.2 with its matching library was used here.
3. Switch to **Write**. Put your answer in `work/01.cpp`, save, then run `python check.py 01`. The checker compiles your code and compares behavior, so different solutions can pass.
4. Compare with `solutions/01.cpp` only after trying. The offline page provides a scratchpad; save your work locally before reloading.

## Course map

| Lessons | What you learn to write |
| --- | --- |
| 01–06 | Programs with values, console input, strings, conditions and loops |
| 07–12 | Functions and data models with structs, references, vectors and maps |
| 13–18 | Lookups, lambdas, sorting, enums, classes and templates |
| 19–24 | Pointers, borrowed views, ownership, interfaces and removal algorithms |
| 25–30 | File handling, parsing, typed errors, exceptions, formatting and threads |
| Project | [Stockroom](authoring/cpp-v11/stockroom/): an inventory CLI with a header, two source files and 12 behavior checks |

Use `python check.py project` to test your implementation. The project brief starts on p. 34. Pages 39–40 decode syntax and older idioms. The [practice instructions](authoring/cpp-v11/kit.md) cover compiler setup, custom files and expected behavior.

**After writing the basics:** [v10 Workbench](https://github.com/a100t/cpp23-guide/raw/refs/heads/main/cpp23-v10.html) has 108 independent quizzes with worked explanations.

**For deeper reference:** [v8](cpp23-v8.pdf) has 195 programs, a diagnostic finder (p. 198), code reviews (p. 211), A–Z lookup (p. 212), prediction challenges (p. 218) and workshops (p. 243).

## Editions

| Edition | PDF | Standalone source | Status |
| --- | --- | --- | --- |
| 11 | [PDF](cpp23-v11.pdf) | [Typst](cpp23-v11.typ) | Write C++23 · 30 assignments + Stockroom · [Lessons](cpp23-v11.html) · [ZIP](cpp23-v11-examples.zip) |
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
typst compile cpp23-v11.typ preview.pdf
```

The [authoring notes](CONTEXT.md) describe the editorial brief, source inputs, compiler checks and PDF audit.
