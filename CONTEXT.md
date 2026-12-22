# C++23 guide — continuation checkpoint

**V25 is the latest edition.** The reader wants the everyday language and standard library taught together. Lead with concrete idiomatic code, then explain why it works and when to choose it. Give major topics room to develop. Avoid setup tutorials, repeated comparisons with C and an emphasis on specialist tricks. Keep prior editions intact. Use the existing project tools; the reader does not want software installed.

Treat a reader’s example of missing coverage as evidence of a broader gap. Review adjacent everyday tasks independently. Check whether a programmer can actually write the code from the example: declarations and definitions, construction and use, success and failure, ownership and invalidation, inputs and outputs. Keep the front page and navigation organized by what the reader needs to do. Specific library names belong with their examples and in the index. A mention in a table is not a worked example.

```sh
git clone https://github.com/a100t/cpp23-guide.git
cd cpp23-guide
```

### V25 authoring · class operations and member calls

`construction.txt` and `interfaces.txt` add pp. 142–153. `classes.py` checks the explicit object accessor with mutable and const receivers, both lvalues and rvalues. `this auto&` alone can bind a const rvalue; the exercise and worked example include a deleted overload for that case. Preserve the separate checks when changing the signature.

```sh
python authoring/cpp-v25/classes.py
python authoring/cpp-v25/audit25.py
```

MinGW GCC 14.2 verified 150 programs, 122 edits, 25 exercise pairs, 18 probes, 27 type and overload checks and the six generic diagnostic pairs. The audit checked 237 pages, 4,858 internal links, 387 names and 78 syntax readings. N4950 references: [initialization order](https://timsong-cpp.github.io/cppwp/n4950/class.base.init), [copy and move](https://timsong-cpp.github.io/cppwp/n4950/class.copy.ctor), [deduction](https://timsong-cpp.github.io/cppwp/n4950/temp.deduct.call), [conversion operators](https://timsong-cpp.github.io/cppwp/n4950/class.conv.fct) and [dispatch during construction](https://timsong-cpp.github.io/cppwp/n4950/class.cdtor).

### V24 authoring · deduction and lifetime

The new chapters are pp. 130–141; their decision tables are pp. 152–153. `authoring/cpp-v24/depth.py` assembles the additions from `deduction.txt` and `lifetimes.txt`. `forms.txt` contains additional substitutions checked with `-fsyntax-only`, including attempts to borrow through a deleted rvalue getter. The exercise about a captured view changes living storage in place so the mistake is observable without a dangling read.

```sh
python authoring/cpp-v24/depth.py
python authoring/cpp-v24/audit24.py
```

MinGW GCC 14.2 verified 138 programs, 110 edits, 23 exercise pairs, 17 probes and 12 new compile-only checks. The audit checked 217 pages, 4,378 internal link regions, 355 names and 66 syntax readings. C++23 rules: [decltype](https://timsong-cpp.github.io/cppwp/n4950/dcl.type.decltype), [temporaries](https://timsong-cpp.github.io/cppwp/n4950/class.temporary), [range-for](https://timsong-cpp.github.io/cppwp/n4950/stmt.ranged), [dangling](https://timsong-cpp.github.io/cppwp/n4950/range.dangling) and [views::all](https://timsong-cpp.github.io/cppwp/n4950/range.all).

### V23 authoring · generic interfaces

`authoring/cpp-v23/generic.txt` covers aggregate deduction, nested types, constrained callbacks, dependent member templates, explicit lambda type parameters and folds (pp. 124–129). `rejections.txt` adds one rejected line, one accepted replacement, a diagnostic fragment and an explanation for each topic. The builder checks both substitutions with `-fsyntax-only` inside the actual program. `edits.txt` contains separate changes that compile and run. The index titles now use computed topic ranges.

```sh
python authoring/cpp-v23/generic.py
python authoring/cpp-v23/audit23.py
```

MinGW GCC 14.2 checked 126 standalone programs, 98 edits, 21 pairs of exercise implementations, 17 boundary or type checks and six diagnostic pairs. The new checks use `vector<bool>`, move-only values and const spans. The audit verifies 197 pages, 3,912 link regions, 321 terms, 54 syntax readings, embedded files and the offline corrections. Related N4950 sections: [alias templates](https://timsong-cpp.github.io/cppwp/n4950/temp.alias), [predicate](https://timsong-cpp.github.io/cppwp/n4950/concept.predicate), [subviews](https://timsong-cpp.github.io/cppwp/n4950/span.sub) and [folds](https://timsong-cpp.github.io/cppwp/n4950/expr.prim.fold).

### V22 authoring · keys and records

`authoring/cpp-v22/records.txt` adds projected lookup, two-field ordering, key/value views, deduplication in arrival order, safe key replacement and map merge (pp. 118–123). `edits.txt` supplies the alternate lines and outputs, `terms.txt` the lookup terms and `decoder.txt` the new syntax readings. The final exercise checks the destination and source after a merge. The task map is shared between PDF and HTML.

```sh
python authoring/cpp-v22/records.py
python authoring/cpp-v22/audit22.py
```

GCC 14.2 verified 120 programs, 92 edits, 13 boundary probes and 20 exercise pairs. The audit covered 188 pages, 3,718 link regions, 300 terms, 48 syntax readings and offline navigation and downloads. Reference checks: N4950 [membership](https://timsong-cpp.github.io/cppwp/n4950/alg.contains), [element views](https://timsong-cpp.github.io/cppwp/n4950/range.elements.overview) and [node handles](https://timsong-cpp.github.io/cppwp/n4950/container.node.overview).

### V21 authoring · rules and counterexamples

The v20 page numbers are stable. `authoring/cpp-v21/review.txt` updates explanations, `contrasts.txt` adds 56 one-line experiments and `probes.txt` supplies 13 independent boundary programs built against the same declarations. The MinGW GCC 14.2 check covered 114 programs, 86 edits, the probes and 19 exercise pairs. The audit verifies one changed line per archived pair, output, rendered panels, 178 pages and offline interactions.

```sh
python authoring/cpp-v21/checked.py
python authoring/cpp-v21/audit21.py
```

Selected rule checks against the C++23 working draft N4950: [list initialization](https://timsong-cpp.github.io/cppwp/n4950/dcl.init.list), [binary search partition](https://timsong-cpp.github.io/cppwp/n4950/lower.bound), [vector invalidation](https://timsong-cpp.github.io/cppwp/n4950/vector.modifiers), [string handles](https://timsong-cpp.github.io/cppwp/n4950/string.require), [optional observers](https://timsong-cpp.github.io/cppwp/n4950/optional.observe), [dispatch](https://timsong-cpp.github.io/cppwp/n4950/variant.visit) and [clock period](https://timsong-cpp.github.io/cppwp/n4950/time.clock.steady). The probes include a partitioned but unsorted array and a simulated seconds-resolution clock.

### V20 authoring · task map and daily operations

`authoring/cpp-v20/edition.py` groups all 19 chapters by task for both front pages. The first 84 topics retain their numbers. `text.txt`, `collections.txt`, `types.txt`, `sequences.txt` and `io.txt` supply 30 more worked examples, pp. 88–117. `edits.txt` gives an exact replacement line, the edited result and why it changed. `writing.py` adds five exercises. Decision tables are pp. 118–127, practice and answers pp. 128–166, syntax pp. 167–172 and A–Z pp. 173–178.

```sh
python authoring/cpp-v20/release20.py
python authoring/cpp-v20/audit20.py
```

Use the v18 dependencies. The build checks all 114 programs and 30 edits with GCC 14.2. Example 110 and its edit run in separate temporary directories; the harness checks file contents and a second run against existing names. The other programs use the shared compiler cache. The 19 solution/near-miss pairs have 76 cases per set, with 26 failures across the flawed implementations. MinGW does not provide the Linux sanitizer run.

`audit20.py --book` checks the standalone source, 178 PDF pages, 3,501 internal link regions, task map, listings, comparisons, exercises, index and ZIP. `--site` checks offline navigation, downloads, syntax inputs, answer reveals and layouts down to 320 px. Without a flag it runs both. The generated HTML and `index.html` are identical. Build this edition last.

### V19 authoring · syntax and A–Z lookup

The first 125 page numbers follow v18. `authoring/cpp-v19/signs.txt` supplies six groups of six excerpts (pp. 126–131); each expression must occur verbatim in its topic’s source. `terms.txt` maps 192 names and concepts to topics, **not** page numbers. The first name on each line selects the topic’s A–Z return tab (pp. 132–137). The builder adds the lookup links, clarifies several lesson notes and regenerates the standalone Typst, PDF, HTML, ZIP and `index.html`.

```sh
python authoring/cpp-v19/lookup.py
python authoring/cpp-v19/audit19.py
```

Use the v18 dependencies. The audit accepts `--book` (PDF and archive) or `--site` (offline Chrome). MinGW GCC 14.2 verified 84 programs and the v18 exercise set. The audit checked 137 pages, 2,666 internal link regions, the visible decoder and index labels, linked examples, embedded downloads and navigation at 320, 360, 390, 820 and 1280 px with JavaScript disabled. Rebuild the newest edition last to set `index.html`.

### V18 authoring · independent writing

The first 96 pages preserve v17 destinations. The practice index is p. 97, the exercises pp. 98–111 and the answers pp. 112–125. `authoring/cpp-v18/0*.txt` supplies the contract, code with the missing part marked by `«…»`, any test helper, four calls with two expected results, the near-miss substitution and the explanations. `practice.py` generates the same C++ test harness for all three versions. Starter files intentionally stop at a `#error` until completed. The offline site works without scripts.

```sh
python authoring/cpp-v18/release18.py
python authoring/cpp-v18/audit18.py
```

The Windows GCC 14.2 check verified the 84 original programs and all 14 solution/near-miss pairs. The 56 calls passed the reference solutions and exposed 19 incorrect results across the 14 flawed versions. The audit checks the PDF, ZIP, browser navigation and embedded download contents.

### V17 authoring · two more chapters

`authoring/cpp-v17/extra.txt` adds twelve complete examples, including two-variant visitation, type-erased values, hashing, queues and error recovery. The catalogue supplies the previous 72 topics and their stable page numbers, plus revised related-topic and decision links. Page 85 demonstrates `std::visit<double>` with two variants. The decision tables are pp. 88–96.

```sh
python authoring/cpp-v17/render.py
python authoring/cpp-v17/check17.py
```

GCC 14.2 checked 84 examples. The audit covers 96 pages, 1,712 link regions, 168 exact excerpts, all archive sources, offline downloads and syntax checks.

### V16 authoring · core field guide

`authoring/cpp-v16/content.py` assembles a new sequence from the six numbered lesson files, `examples.txt`, and selected complete programs from earlier editions. Each lesson names an example, two verbatim extracts, a rule and a related topic. `lookup.txt` supplies the 90 decision entries. Keep `scores.txt` next to program 62 when running the examples. Use the compiler, font packages and browser dependencies documented below.

```sh
python authoring/cpp-v16/guide16.py
python authoring/cpp-v16/audit.py
```

The audit checks all PDF panels, targets, ZIP sources, browser downloads, exercises and narrow screens with JavaScript disabled. GCC 14.2 on MinGW verified the 72 examples. Compiler cache hits require matching code, output, toolchain and flags. Linux sanitizer verification is a separate environment check.

### V15 authoring · writing paths

The archived practice edition adds six paths to the v14 material. Run `authoring/cpp-v15/publish15.py --final` to rebuild it and `authoring/cpp-v15/verify15.py` to audit it. Builders of older editions also regenerate the home page, so rebuild the latest edition last.

### V14 authoring · apply the rules

The first 44 pages preserve v13’s topics, tested examples and decision tables. The exercise index is p. 45, with 12 problems on pp. 46–57. `authoring/cpp-v14/0*.txt` uses `«…»` for missing bodies and four input/target/edited-result triples. The PDF, standalone HTML and ZIP all use these records. The downloadable `work.cpp` files intentionally require replacing the `#error` marker. Each `answer.cpp` contains its own four executable checks.

```sh
python authoring/cpp-v14/release.py --final
python authoring/cpp-v14/verify.py
```

The Windows GCC 14.2 run covered 96 complete program variants, all four cases against both versions of each exercise and 12 answer harnesses. `verify.py` also checks downloaded bytes, answer reveals, the 180 syntax prompts, all 48 task decisions and PDF page bounds.

### V13 authoring · tested contrasts

The first 38 pages preserve the v12 topic and symbol destinations. Each topic gains a short worked idiom and a tested one-edit comparison. The six linked decision tables on pp. 39–44 cover 48 common choices. The source inputs in `authoring/cpp-v13/0*.txt` use `---` to separate declarations from the function body, and `==` before the expected output, rule, edit and second explanation. The ZIP supplies the full translation units. `choose.txt` contains the decision tables. No external reference PDF is needed for the build.

```sh
python authoring/cpp-v13/publish.py --final
python authoring/cpp-v13/quality.py
```

Use the v12 dependencies plus GCC 14.2 with matching libstdc++. The compiler cache and checks are shared with v5. All 72 runnable variants passed on Windows MinGW GCC 14.2. The site is self-contained HTML/CSS; tests use Chrome offline with JavaScript disabled.

### V12 authoring · syntax only

Edit `authoring/cpp-v12/01-*.txt` through `06-*.txt`. Each sheet has five code/gloss pairs. `«…»` marks the tokens to recall. A leading `>` supplies shared declarations, `<` closes a definition and `!` supplies an author-only type check. Each C++ file in the ZIP is one coherent translation unit. The compiler checks syntax and types, without linking or running the fragments.

```sh
python authoring/cpp-v12/build.py --final
python authoring/cpp-v12/quality.py
```

Use the v10 font packages, Python dependencies and Typst installation described below. Set `CXX` for GCC and `BROWSER_CHANNEL=chrome` to use an existing Chrome. The site stays self-contained and script-free. Write mode checks the target spelling, tolerates spacing around tokens and accepts selected equivalents. The default `index.html` and versioned HTML must match. The 38-page PDF contains two indices and 36 syntax sheets.

### V11 authoring · teach writing first

The reader specifically wants to learn to write modern C++ from a blank file, then read older code by working backwards. The first task is learning the language. Use the v10 quizzes and v8 reference later. Keep the examples short and use one unfamiliar idea at a time. The selection represents everyday programming tasks, not a measured percentage of repositories.

Each lesson in `authoring/cpp-v11/0*.txt` contains the worked source, example I/O, three exact excerpts, rule, independent task, hint, reasoning, test cases and solution. `«…»` marks what the learner must write. The generator removes that region to make the starter. `~` marks empty data and `!missing` an absent file. The final project in `stockroom/` is the reference solution. Its header is supplied to learners. `kit.md` and `check.py` run in the extracted kit. The course requires Python 3.10+, the v10 build dependencies and a C++23 compiler.

```sh
python authoring/cpp-v11/site_v11.py
python authoring/cpp-v11/quality.py
```

The builder generates the practice ZIP, 40-page PDF, Typst source and self-contained HTML, then uses the same HTML for `index.html`. `Setup` downloads the ZIP from the offline page itself. The website uses no JavaScript. The compiler runs on the learner’s machine. The verification run covered 30 demos, 30 solutions and the final project (156 total executions), including an explicit check that another implementation can pass and a boundary mistake fails. Use `BROWSER_CHANNEL=chrome` if using installed Chrome. `authoring/cpp-v11/tests/` is generated and ignored; edit the actual inputs instead.

### V10 authoring

Keep v9's tested source inputs in place. The v10 assembler uses its 30 programs and six project files, then adds six standalone programs covering the project boundaries. All 36 topics have their own complete code, prediction, gap, three true/false statements and walkthrough. The HTML contains no scripts or external dependencies. `interactions.js` is a Playwright test only. Each exercise has a direct fragment such as `#fill-3`, `#predict-3`, `#review-3` or `#study-3`.

Edit `authoring/cpp-v10/miniatures.txt` for new programs, `fills.txt` and `solutions.txt` for completion options and explanations, and `reasoning*.txt` for prediction distractors, value traces, insights and checkbox feedback. Each alternative is compiled. Expected compiler errors are enumerated in `lessons.py`; review substitutions for safety before changing them. `project-traces.txt` adds traces to the six project files. `build.py` generates the additional comparisons on pp. 59–64 from the same inputs.

Use the compiler, Typst and Python dependencies below, plus the two font packages at build time. Their WOFF2 files and OFL notices are embedded by `web.py`.

```sh
npm install --prefix .venv --ignore-scripts --no-audit --no-fund @fontsource-variable/manrope@5.3.2 @fontsource-variable/jetbrains-mono@5.3.1
python authoring/cpp-v10/build.py --final
python authoring/cpp-v10/check.py
```

`web.py` alone regenerates the website. The HTML snapshot and `index.html` are identical. Use `check.py --book` or `check.py --web` for a targeted check. On Windows set `BROWSER_CHANNEL=chrome` to use installed Chrome. The v10 checks ran with MinGW-w64 GCC 14.2 and Chrome offline with JavaScript disabled. Linux sanitizer verification still needs Linux. Preserve all earlier snapshots.

### V9 authoring

The reader asked for less prose, clearer code and practical fluency. V9 is a lookup-first manual; v8 is the longer reference. Prefer specific names, meaningful before/after data and narrow interfaces. Keep explanations below the exact lines they explain. Avoid commentary in the C++ itself. The first 30 programs average about 64 words of explanation each, including the edit.

Keep the website independent. `reader.html`, `exercises.txt` and `workbench.py` generate one script-free HTML document with all graphics, styles and code inline. `index.html` is the entry point; `cpp23-v9.html` is the identical versioned snapshot. Exercise gaps use `«…»` to mark the correct fragment of a verified program. CSS `:has()` and native input patterns drive feedback and progress. The browser checks exercise all completions and predictions with JavaScript disabled. Use `lookup.txt` for the manual’s A–Z terms; the comparison tables come from the lesson metadata.

Edit `authoring/cpp-v9/01-*.txt` through `05-*.txt` for the independent programs. Use `files.txt` and the actual `timebox/` C++ sources for the project. The three solutions are small substitutions in `project.py`; those same substitutions are applied to the tested project, the ZIP and the displayed solution page. Preserve the originals when making future editions.

```sh
python authoring/cpp-v9/assemble.py --final
python authoring/cpp-v9/quality.py
```

Use the v7 browser dependencies below plus Ninja and CMake 3.20+. The renderer reuses the v5 color, artwork and sizing helpers. Plain `assemble.py` updates only the v9 source and PDF. `--final` checks all 60 single-file variants and builds the Timebox project at four stages, checking CTest, CLI output, failure exits and the three requests. The initial `requests` failures are intentional. The exporter packages the original and completed projects and renders the offline reader. `quality.py` checks the PDF against the tested listings, compares the ZIP and uses Playwright offline. Verification used MinGW GCC 14.2 on Windows, without Linux sanitizers.

### V8 authoring

The first 242 pages keep v7 page numbers. Page 243 is the workshop hub, then pp. 244–255 contain the four three-step routes. Edit `authoring/cpp-v8/data.txt` and `pipelines.txt`. The `1a`–`12a` ids determine workshop order. The related lesson and both links to earlier rules use **v5 numbers** mapped by `cpp-v6/guide.py`. Build from the root using the Python, GCC, Typst and font setup below. Reuse the v7 Python dependencies and browser setup.

```sh
python authoring/cpp-v8/workshop.py
python authoring/cpp-v6/quality.py 8
python authoring/cpp-v6/buildcheck.py 8
python authoring/cpp-v7/test_practice.py 8
python authoring/cpp-v8/test_workshop.py
```

V8 passed 438 working variants on MinGW GCC 14.2: 195 originals, 163 edits, 32 repairs and 48 review variants. Another 32 edits produced the expected diagnostics. The ZIP and offline deck include all 470 C++ files. The PDF has 255 pages, 267 bookmarks and 4,269 internal link regions. The core audit checks the first 183 lessons; the workshop audit checks the last 12. Linux ASan/UBSan verification remains outstanding. Use `workshop.py` and `buildcheck.py 8` on Linux in a clean working copy for that run; the former regenerates the v8 distribution.

### V7 authoring

V7 takes the v6 snapshot, adds the practice menu on p. 218 and 24 predictions on pp. 219–242. Each `drills.txt` row supplies two distractors. The correct choice comes from the tested program, and the PDF reuses its full code via Typst metadata. The offline HTML embeds the syntax-highlighted programs and expected results. Download the file before opening it; GitHub displays HTML as source.

```sh
python -m pip install pygments playwright
python -m playwright install chromium
python authoring/cpp-v7/practice.py
python authoring/cpp-v6/quality.py 7
python authoring/cpp-v6/buildcheck.py 7
python authoring/cpp-v7/test_practice.py
```

Set `BROWSER_CHANNEL=chrome` to use an installed Chrome instead of downloading Chromium. The offline browser test compares all variants with the ZIP and exercises search, saved questions, answer checks and mobile widths.

### V6 authoring

V6 integrates two new lessons per chapter. Numeric references in `authoring/cpp-v6/lessons*.txt` and `terms.txt` use v5 numbers. IDs such as `3a` and `3r` mean feature and review. Review records add a symptom and a line containing the input token, control input and common result, then the probe input and its two different results. The authoring tools reuse the v5 compiler harness, cache and diagnostics. Keep existing snapshots intact.

```sh
python authoring/cpp-v6/assemble.py --final
python authoring/cpp-v6/quality.py
python authoring/cpp-v6/buildcheck.py
```

Without `--final`, assembly renders a preview in `authoring/cpp-v6/`. To check just the code run `python authoring/cpp-v6/guide.py`. V6 passed 414 working variants on Windows GCC 14.2 (183 programs, 151 edits, 32 repairs, 48 review variants), plus 32 prescribed rejections. The 217-page PDF has 229 bookmarks, 549 annotated excerpts and 3,722 internal link regions. `buildcheck.py` requires the printed build inputs to match v5 and exercises them using the v5 driver. Linux sanitizer verification still needs a Linux environment.

## What the reader wants

- “Okay. Continue improving on it, iteration by iteration.”
- “The explanations should be under the code snippets, like, everything revolves around the code snippets.”
- Teach enough idiomatic, correct, performant C++23 to **read real codebases and write C++ confidently**. Explain what unfamiliar syntax means, which rule is operating and what changes if you edit a line. Decode older idioms alongside modern equivalents.
- Assume familiarity with C-family syntax, systems fundamentals, allocation, stack versus heap and Big O. Skip elementary programming tutorials, generic advice and constant comparisons with C.
- Prefer concrete, independently runnable programs to large projects. Keep CMake and ecosystem coverage minimal. Prioritize the language, standard library, ownership, lifetimes, correctness and costs.
- Keep the PDF attractive and readable on a phone. One continuous, variable-height page per lesson, **complete highlighted program first**, then output or compile-time checks, explanation, three highlighted excerpts with explanations directly underneath, a tested one-edit experiment and a linked follow-up. Use `<cassert>` only where teaching assertions, `NDEBUG` and internal invariants.
- Preserve earlier editions. Each new release gets its own standalone editable Typst file and PDF, with no Typst packages or companion project required. Check factual accuracy, output, edits, typography, links and navigation.

## What is here

| Edition | Files | Status |
| --- | --- | --- |
| v1 | `cpp23.typ`, `cpp23.pdf`, `examples/`, `cpp23-examples.zip` | 100 pages, 90 lessons |
| v2 | `cpp23-v2.typ`, `cpp23-v2.pdf` | 145 pages, 130 runnable examples |
| v3 | `cpp23-v3.typ`, `cpp23-v3.pdf` | 150 pages, 132 programs |
| v4 | `cpp23-v4.typ`, `cpp23-v4.pdf` | 153 pages, 135 programs, 405 excerpts, 135 edits |
| v5 | `cpp23-v5.typ`, `cpp23-v5.pdf`, `cpp23-v5-examples.zip` | 186 pages, 159 programs, 477 excerpts, 159 edits, 32 repairs, 12 cases |
| v6 | `cpp23-v6.typ`, `cpp23-v6.pdf`, `cpp23-v6-examples.zip` | 217 pages, 183 programs, 12 code reviews, 204 A–Z entries |
| v7 | `cpp23-v7.typ`, `cpp23-v7.pdf`, `cpp23-v7.html`, `cpp23-v7-examples.zip` | 242 pages, 24 predictions and an offline deck |
| v8 | `cpp23-v8.typ`, `cpp23-v8.pdf`, `cpp23-v8.html`, `cpp23-v8-examples.zip` | 255 pages, 195 programs, 585 excerpts, 4 workshops |
| v9 | `cpp23-v9.typ`, `cpp23-v9.pdf`, `cpp23-v9.html`, `cpp23-v9-examples.zip` | 51 pages, 30 standalone programs, 6 project files, 36 completion exercises |
| v10 | `cpp23-v10.typ`, `cpp23-v10.pdf`, `cpp23-v10.html`, `cpp23-v10-examples.zip` | 64 pages, 36 standalone programs, 42 traces, 108 interactive quizzes |
| v11 | `cpp23-v11.typ`, `cpp23-v11.pdf`, `cpp23-v11.html`, `cpp23-v11-examples.zip` | 40 pages, 30 lessons, 30 independent assignments, 1 multi-file project |
| v12 | `cpp23-v12.typ`, `cpp23-v12.pdf`, `cpp23-v12.html`, `cpp23-v12-examples.zip` | 38 pages, 36 sheets, 180 forms and 30 symbol readings |

V4 was verified with GCC 14.2 and matching libstdc++: 135 base programs, 103 successful edits, 31 intentional compiler rejections and 1 intentional linker failure. GCC, sanitizer and CMake examples, `-DNDEBUG` behavior and five overload outcomes were checked. PDF QA found 165 bookmarks, 1,690 internal link regions, 4 external destinations and minimum sizes of 11.56 pt for programs and 12.59 pt for excerpts.

V4 SHA-256 for preservation:

```text
ef60cbbf12c94c965fa4e20b37a754e8115c27c562979d7b139d46f73fb5786a  cpp23-v4.pdf
ecc8fb244a954fcd3c22929aaa160d0b822a6f1c2c9da36a44a48385d42be130  cpp23-v4.typ
```

## V5 contents and verification

Each of the 12 chapters adds one focused feature (`a`) and one case study (`b`) with two links to earlier lessons. The cover is p. 1, map p. 2, essentials pp. 3–5, chapters pp. 6–161, chapter indices pp. 162–173, error finder pp. 174–175, case index p. 176 and references pp. 177–186. The error finder jumps directly to “Change one thing”; the diagnostic panel links back to the exact finder row.

The last eight lessons are in `authoring/cpp-v5/new03.txt`:

| Chapter | Feature | Case study | Pages |
| --- | --- | --- | --- |
| 9 · Templates & constraints | `template<auto>` and per-specialization state | Search jobs with a predicate and member pointers | 121–122 |
| 10 · Inside a codebase | Caller locations through wrappers | Read a length-prefixed frame | 134–135 |
| 11 · Time & concurrency | What `call_once` considers success | Drain a queue on shutdown | 147–148 |
| 12 · Interfaces & cost | `views::as_rvalue` and move-only elements | Sort indices instead of records | 160–161 |

On Windows with MinGW-w64 GCC 14.2.0 (UCRT, POSIX threads) and matching libstdc++, 159 originals, 127 successful edits and 32 repaired versions compiled and ran. The other 32 edits produced the expected diagnostic excerpts: 31 compiler errors and one linker error (p. 123). The GCC and CMake examples with the MinGW link note, `-DNDEBUG` behavior and five overload outcomes also passed. This MinGW toolchain lacks ASan and UBSan; the Linux sanitizer checks have not been run for the full v5 edition.

The strict Typst 0.15.1 render passed `quality.py`: 198 bookmarks, 2,386 internal link regions and four external addresses. The narrowest program, excerpt and repair type sizes were 11.56, 12.59 and 11.54 pt respectively. The ZIP contains 350 C++ files checked against the lesson and repair inputs, a linked index and per-page results.

### Lesson format

Each `@@` header uses ` │ ` as a separator. Related-page numbers and the two case-study links use **v4 page numbers** or new IDs such as `9a`; `page()` in `assemble.py` remaps them. Keep code lines at most 42 characters and each side of an edit at most 36. The `==` delimiter precedes 11 lines of output, teaching text, excerpts, edit and note; copy an existing record for the exact format. Use literal `\n` for embedded line breaks, `~` for a deletion in the replacement field and `=` for unchanged output. Select a unique edit target. The current new-lesson path expects a successful edited program.

## Authoring and verification

- `authoring/cpp-v5/assemble.py` reads **`cpp23-v4.typ`** plus `authoring/cpp-v4/programs.json`, adds `new*.txt`, `repairs.txt`, `repair.typ` and `index.typ`, and emits standalone source, PDF and `lessons.json`. Edit the inputs, not the generated snapshot. Keep the `cpp-v4` and `cpp-v5` directories as siblings.
- `cxx.py` runs the C++ checks; `repairs.py` validates diagnostics, replacements and repaired programs. Success markers and diagnostics in `tests/` are keyed by content, compiler version, target and flags. Delete this local cache for a cold check or after changing libraries. Run Python without `-O`.
- `authoring/cpp-v4/` contains the earlier assembler (`inline.py`, based on v3), lesson inputs, `programs.json`, and the v4 verification scripts. There is **no need to regenerate v4** to work on v5. `inline.py --final` overwrites v4.

### New machine

Run commands **from the repository root**. The original machine used Linux x86-64, Python 3.12, Typst 0.15.1, Ubuntu Sans, Ubuntu Mono, PyMuPDF, GCC 14.2 with matching libstdc++ and CMake. The checked-in PDFs can be read directly. To render a snapshot from Typst alone:

```sh
typst compile cpp23-v5.typ preview.pdf
```

To edit and assemble, install Typst and both font families, then set up Python:

```sh
python3 -m venv .venv
source .venv/bin/activate
python -m pip install pymupdf
python authoring/cpp-v5/assemble.py
python authoring/cpp-v5/view.py 2 7 44 174 176
```

The default assembly is a preview; it can run without a compiler. On Linux install GCC 14.2, its matching standard library, ASan and UBSan. Use `g++-14` on PATH or set `CXX` to the compiler executable. The exact diagnostic fragments are compiler- and library-version-sensitive. The optional `authoring/cpp-v4/deps.py` bootstrap is specific to Ubuntu x86-64 with apt metadata. CMake is needed only for `buildcheck.py`.

On Windows use MinGW-w64 GCC 14.2 with its `bin` directory first on PATH, CMake and Ninja. The scripts default to `g++`, add `-lstdc++exp` and explicitly report the unavailable sanitizer checks. For portable font installation, set `TYPST_FONT_PATHS` to a directory containing the Ubuntu Sans and Ubuntu Mono variable fonts (Ubuntu 24.04 `fonts-ubuntu`).

```sh
python authoring/cpp-v5/cxx.py
python authoring/cpp-v5/assemble.py --check
```

The first command collects the intentional diagnostics. `--check` verifies diagnostic excerpts and checks all successful programs, edits and repairs with C++23, warnings, pthreads and libstdc++ assertions, plus ASan and UBSan on Linux. It does not render the PDF. For a full build and audit:

```sh
python authoring/cpp-v5/assemble.py --final
python authoring/cpp-v5/buildcheck.py
python authoring/cpp-v5/quality.py
python authoring/cpp-v5/view.py f 1 2 121 122 134 135 147 148 160 161 174 175 176 186
```

`--final` includes the checks, requires 159 programs and enables strict Typst assertions. It writes **`cpp23-v5.typ`, `cpp23-v5.pdf` and `cpp23-v5-examples.zip`** at the root. `examples.py` packages the tested sources using PDF bookmarks as the index. `buildcheck.py` exercises the printed builds, assertions and overload table. `quality.py` compares the rendered panels and ZIP with the tested sources, checks bounds, bookmarks, case links and error-finder destinations, and rasterizes every page.

To finish the outstanding Linux verification **without regenerating the release files**, run `assemble.py --check` and `buildcheck.py` on Linux against this checkout. A preview updates `lessons.json`, so audit the final PDF before starting a different draft.
