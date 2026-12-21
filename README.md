# C++23 · Syntax

**[Syntax PDF](cpp23-v12.pdf)** · [Offline Read / Write](https://github.com/a100t/cpp23-guide/raw/refs/heads/main/cpp23-v12.html) · [C++ snippets](cpp23-v12-examples.zip) · [Typst](cpp23-v12.typ)

180 C++ forms. Jump by topic on p. 1 or symbol on p. 2. In the offline edition, **Write** hides the key tokens. **All 180** puts every spelling on one searchable page.

```cpp
auto copy = row;
auto& alias = row;
const auto& view = row;
```

| PDF pages | Syntax |
| --- | --- |
| 03–08 | `T&`, `T* const`, `decltype`, `{}`, `using`, structured bindings |
| 09–14 | `-> T`, `(*fn)`, `.*`, `->*`, lambda captures, forwarding |
| 15–20 | Designators, constructor lists, `= delete`, ref qualifiers, operators |
| 21–26 | Template arguments, deduction guides, dependent names, `requires`, folds |
| 27–32 | Containers, spans, projections, range pipelines, strings, smart pointers |
| 33–38 | `optional`, `expected`, `variant`, constant evaluation, casts, format fields |

## Editions

| Edition | PDF | Standalone source | Status |
| --- | --- | --- | --- |
| 12 | [PDF](cpp23-v12.pdf) | [Typst](cpp23-v12.typ) | Syntax · 36 sheets · [Read / Write](cpp23-v12.html) · [ZIP](cpp23-v12-examples.zip) |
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
typst compile cpp23-v12.typ preview.pdf
```

The [authoring notes](CONTEXT.md) describe the editorial brief, source inputs, compiler checks and PDF audit.
