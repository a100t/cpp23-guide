# C++23 · Modern idioms

**[Read v19](cpp23-v19.pdf)** · [Download the offline guide](https://github.com/a100t/cpp23-guide/raw/refs/heads/main/cpp23-v19.html) · [C++ programs and exercises](cpp23-v19-examples.zip) · [Typst](cpp23-v19.typ)

84 working examples, organized by what you need to write. Start with the map on p. 1, the full topic index on pp. 2–3 or the decision tables on pp. 88–96. Each example shows the code, the result, two annotated lines and the rule that determines when to use it.

Look up a name in [A–Z](cpp23-v19.pdf#page=132), or start with the [syntax decoder](cpp23-v19.pdf#page=126) if you only recognize the punctuation. For example, compare `Job&&` with `T&&`, or follow `using F::operator()...;` to a visitor built from lambdas. Each entry links to the working program.

Open the downloaded HTML in a browser. **All code** puts all examples on one page for browser search. **Choose** compares alternatives. Each topic includes a complete source download and a short **Write the expression** exercise.

**Write** gives you 14 standalone functions to complete. For example, [exercise 7](cpp23-v19.pdf#page=104) asks you to handle three command types with a visitor. Replace the `#error` line in `practice/07/work.cpp`, compile that one file and run it. Four passing checks produce no output. Compare with `answer.cpp` and the deliberately flawed `miss.cpp`.

| PDF pages | Topics |
| --- | --- |
| 4–21 | Initialization, argument passing, overloads, value types, RAII and ownership |
| 22–39 | Containers, algorithms, text, ranges and views |
| 40–45 | Optional values, `std::variant`, `std::get_if`, `std::visit`, stateful visitors and overloaded lambdas |
| 46–51 | `std::expected`, parsing, error chains, exceptions and invariants |
| 52–63 | Callables, virtual dispatch, templates, concepts and compile-time evaluation |
| 64–75 | File and stream I/O, formatting, time, conversions, threads, synchronization and cancellation |
| 76–81 | Tuples, fixed tables, runtime types, FIFO and priority queues, compound hash keys |
| 82–87 | Deduplication, batching, member invocation, multi-variant dispatch, error recovery, paths |
| 88–96 | 90 decisions: signatures, lifetimes, storage, ranges, declarations, callables, output and headers |
| 97–111 | Writing index and 14 problems, each with four concrete checks |
| 112–125 | Solutions, near misses and the input that reveals each mistake |
| 126–131 | Syntax decoder: 36 expressions taken from the programs |
| 132–137 | A–Z: 192 terms across all 84 examples |

## Editions

| Edition | PDF | Standalone source | Status |
| --- | --- | --- | --- |
| 19 | [PDF](cpp23-v19.pdf) | [Typst](cpp23-v19.typ) | Syntax decoder and A–Z lookup · [Offline](cpp23-v19.html) · [ZIP](cpp23-v19-examples.zip) |
| 18 | [PDF](cpp23-v18.pdf) | [Typst](cpp23-v18.typ) | 84 idioms + 14 writing problems · [Offline](cpp23-v18.html) · [ZIP](cpp23-v18-examples.zip) |
| 17 | [PDF](cpp23-v17.pdf) | [Typst](cpp23-v17.typ) | 84 idioms, 90 decisions · [Offline](cpp23-v17.html) · [ZIP](cpp23-v17-examples.zip) |
| 16 | [PDF](cpp23-v16.pdf) | [Typst](cpp23-v16.typ) | 72 idioms, 90 decisions · [Offline](cpp23-v16.html) · [ZIP](cpp23-v16-examples.zip) |
| 15 | [PDF](cpp23-v15.pdf) | [Typst](cpp23-v15.typ) | Six writing paths · [Offline](cpp23-v15.html) · [ZIP](cpp23-v15-examples.zip) |
| 14 | [PDF](cpp23-v14.pdf) | [Typst](cpp23-v14.typ) | 12 writing exercises, 48 checks · [Offline](cpp23-v14.html) · [ZIP](cpp23-v14-examples.zip) |
| 13 | [PDF](cpp23-v13.pdf) | [Typst](cpp23-v13.typ) | 36 idioms, 48 decisions · [Offline](cpp23-v13.html) · [ZIP](cpp23-v13-examples.zip) |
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
typst compile cpp23-v19.typ preview.pdf
```

The [authoring notes](CONTEXT.md) describe the editorial brief, source inputs, compiler checks and PDF audit.
