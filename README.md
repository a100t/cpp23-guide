# C++23 · Modern idioms

**[Read the guide](cpp23-v14.pdf)** · [Download the offline guide](https://github.com/a100t/cpp23-guide/raw/refs/heads/main/cpp23-v14.html) · [C++ programs](cpp23-v14-examples.zip) · [Typst](cpp23-v14.typ)

Pick a topic on p. 1 or a symbol on p. 2. Each sheet starts with a working idiom, its output and a one-line change. Jump to **Choose** on p. 39 to look up a decision by intent.

```cpp
std::vector<int> prices{5, 8};
auto& first = prices.front();
first += 2;
std::println("{} {}", first, prices[0]);
```

`7 7`. Remove the `&` and the same print shows `7 5`. Check the stored value as well as the local.

In the offline file, **Use** swaps between the two tested versions. **Forms** shows the underlying syntax. **Write** hides the key tokens. **Choose** lists tradeoffs by task.

**Apply** gives you 12 functions to implement. Pick a problem, download its standalone starter and replace the `#error` line. The four checks accept different implementations. Open the solution to compare the results of a single edit. The ZIP includes the same exercises in `37/` through `48/`.

| PDF pages | Syntax |
| --- | --- |
| 03–08 | `T&`, `T* const`, `decltype`, `{}`, `using`, structured bindings |
| 09–14 | `-> T`, `(*fn)`, `.*`, `->*`, lambda captures, forwarding |
| 15–20 | Designators, constructor lists, `= delete`, ref qualifiers, operators |
| 21–26 | Template arguments, deduction guides, dependent names, `requires`, folds |
| 27–32 | Containers, spans, projections, range pipelines, strings, smart pointers |
| 33–38 | `optional`, `expected`, `variant`, constant evaluation, casts, format fields |
| 39–44 | Parameters, returns, storage, maps, ranges and lifetime boundaries |
| 45–57 | Write the function: text, paths, range algorithms, ownership and concurrency |

## Editions

| Edition | PDF | Standalone source | Status |
| --- | --- | --- | --- |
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
typst compile cpp23-v14.typ preview.pdf
```

The [authoring notes](CONTEXT.md) describe the editorial brief, source inputs, compiler checks and PDF audit.
