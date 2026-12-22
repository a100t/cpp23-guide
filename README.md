# C++23 · Modern idioms

**[Read v25](cpp23-v25.pdf)** · [Download the offline guide](https://github.com/a100t/cpp23-guide/raw/refs/heads/main/cpp23-v25.html) · [C++ programs and exercises](cpp23-v25-examples.zip) · [Typst](cpp23-v25.typ)

Start with the [task map](cpp23-v25.pdf#page=1) or look up a [name](cpp23-v25.pdf#page=232) or [syntax fragment](cpp23-v25.pdf#page=219). Each example shows the code and its output, then explains the lines that determine the result.

| What are you writing? | PDF pages |
| --- | --- |
| Functions and templates | [Arguments and returns](cpp23-v25.pdf#page=4) · [Generic code](cpp23-v25.pdf#page=58) · [Template signatures](cpp23-v25.pdf#page=124) |
| Classes | [Value types](cpp23-v25.pdf#page=10) · [Interfaces](cpp23-v25.pdf#page=100) · [Construction, copy and move](cpp23-v25.pdf#page=142) · [Member calls and overloads](cpp23-v25.pdf#page=148) |
| References and ownership | [Deduction and overloads](cpp23-v25.pdf#page=130) · [Ownership transfer](cpp23-v25.pdf#page=16) · [Temporary lifetimes](cpp23-v25.pdf#page=136) |
| Results | [Alternative states](cpp23-v25.pdf#page=40) · [Errors](cpp23-v25.pdf#page=46) · [Composing operations](cpp23-v25.pdf#page=82) |
| Data processing | [Containers](cpp23-v25.pdf#page=22) · [Queues](cpp23-v25.pdf#page=76) · [Editing sequences](cpp23-v25.pdf#page=106) · [Algorithms](cpp23-v25.pdf#page=28) · [Ranking](cpp23-v25.pdf#page=94) · [Keys and records](cpp23-v25.pdf#page=118) |
| Text, files and time | [Strings and views](cpp23-v25.pdf#page=34) · [Parsing](cpp23-v25.pdf#page=88) · [Formatting and conversions](cpp23-v25.pdf#page=64) · [Streams and clocks](cpp23-v25.pdf#page=112) |
| Callbacks and workers | [Callables](cpp23-v25.pdf#page=52) · [Concurrency](cpp23-v25.pdf#page=70) |

Open the downloaded HTML in a browser. **All code** makes all 150 examples searchable with Find. **Choose** compares alternatives. **Write** opens 25 standalone exercises. The guide runs offline without JavaScript.

### Use the examples

- **Compare two spellings.** The [decision tables](cpp23-v25.pdf#page=154) include [what `auto` preserves](cpp23-v25.pdf#page=164), [what keeps a borrow valid](cpp23-v25.pdf#page=165) and [which member runs](cpp23-v25.pdf#page=167). In 122 examples, **Change one line** shows how a single edit affects the output. The complete alternatives are in `edits/`.
- **Read a diagnostic.** On [pp. 124–129](cpp23-v25.pdf#page=124), compare a rejected line with a compiler-checked correction. See why `data.template first<N>()` needs the extra keyword and when two arguments must deduce the same type.
- **Write the function.** Pick an [exercise](cpp23-v25.pdf#page=168) and replace the `#error` line in its `practice/NN/work.cpp`. Four passing checks produce no output. Compare your implementation with `answer.cpp` and the deliberately flawed `miss.cpp`. [Solutions start on p. 194](cpp23-v25.pdf#page=194).
- **File examples.** Run example 62 beside `scores.txt`. Example 110 creates `scores-demo.txt` exclusively. Run it and its edited version in separate fresh directories to reproduce the printed results. The edit also creates `second-demo.txt`.

## Editions

| Edition | PDF | Standalone source | Status |
| --- | --- | --- | --- |
| 25 | [PDF](cpp23-v25.pdf) | [Typst](cpp23-v25.typ) | Class operations and member calls · [Offline](cpp23-v25.html) · [ZIP](cpp23-v25-examples.zip) |
| 24 | [PDF](cpp23-v24.pdf) | [Typst](cpp23-v24.typ) | Deduction, overloads and lifetime · [Offline](cpp23-v24.html) · [ZIP](cpp23-v24-examples.zip) |
| 23 | [PDF](cpp23-v23.pdf) | [Typst](cpp23-v23.typ) | Generic interfaces and compiler-checked corrections · [Offline](cpp23-v23.html) · [ZIP](cpp23-v23-examples.zip) |
| 22 | [PDF](cpp23-v22.pdf) | [Typst](cpp23-v22.typ) | Keys and records, 120 examples · [Offline](cpp23-v22.html) · [ZIP](cpp23-v22-examples.zip) |
| 21 | [PDF](cpp23-v21.pdf) | [Typst](cpp23-v21.typ) | Reviewed rules, 86 one-line experiments · [Offline](cpp23-v21.html) · [ZIP](cpp23-v21-examples.zip) |
| 20 | [PDF](cpp23-v20.pdf) | [Typst](cpp23-v20.typ) | Task map, 114 examples, 30 one-line experiments · [Offline](cpp23-v20.html) · [ZIP](cpp23-v20-examples.zip) |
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
typst compile cpp23-v25.typ preview.pdf
```

The [authoring notes](CONTEXT.md) describe the editorial brief, source inputs, compiler checks and PDF audit.
