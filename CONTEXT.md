# C++23 guide — continuation checkpoint

**Paused for a computer change.** The latest complete release is **v4**. The next task, when asked to resume, is to finish **v5** from the work in `authoring/cpp-v5/`. All paths below are relative to the repository root. No prior chat or original temporary directory is needed.

```sh
git clone https://github.com/a100t/cpp23-guide.git
cd cpp23-guide
```

Suggested prompt for the next session:

> Read CONTEXT.md, inspect the existing v5 draft and resume the guide from that checkpoint. Finish the eight missing lessons and verify the whole edition before delivering cpp23-v5.typ and cpp23-v5.pdf. Preserve v1–v4.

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
| v5 | `authoring/cpp-v5/draft.typ`, `authoring/cpp-v5/draft.pdf` | **Incomplete**: 151 programs, 8 placeholders, 186 pages. The cover and map already show the planned final counts. |

V4 was verified with GCC 14.2 and matching libstdc++: 135 base programs, 103 successful edits, 31 intentional compiler rejections and 1 intentional linker failure. GCC, sanitizer and CMake examples, `-DNDEBUG` behavior and five overload outcomes were checked. PDF QA found 165 bookmarks, 1,690 internal link regions, 4 external destinations and minimum sizes of 11.56 pt for programs and 12.59 pt for excerpts.

V4 SHA-256 for preservation:

```text
ef60cbbf12c94c965fa4e20b37a754e8115c27c562979d7b139d46f73fb5786a  cpp23-v4.pdf
ecc8fb244a954fcd3c22929aaa160d0b822a6f1c2c9da36a44a48385d42be130  cpp23-v4.typ
```

## V5 work in progress

1. **Completed:** for every rejected edit, include a real GCC 14.2 diagnostic excerpt, a second edit that repairs the broken version, the repaired result and an explanation. All 32 repairs were tested. The two-page error finder links directly to the relevant “Change one thing” section. One case is a missing definition at link time, not a compiler rejection.
2. **In progress:** each of 12 chapters gets two additional runnable lessons: one focused feature (`a`) and one realistic case study (`b`) combining earlier rules, with two links back. Chapters 1–8 are written. Changes include initialization, conditional lvalues, member lifetimes, safe views, multidimensional subscripts, a scope guard, construction-time dispatch, callback ownership, text encoding, a job queue, `bind`, visitors, split views, sorted differences and `expected` chains.
3. **Checks so far:** the last v5 check passed 302 successful program variants: 151 originals, 119 successful edits, 32 repairs. This includes 238 unchanged programs/edits verified by v4's content-hash cache. The 32 deliberately broken variants were checked separately. Caches and toolchain binaries are local only; a fresh clone will recompile. The draft rendered with 190 bookmarks. Final strict compilation and full v5 PDF QA are still pending.

### Resume here

Add `authoring/cpp-v5/new03.txt`, following `new01.txt` and `new02.txt`:

| Chapter | IDs | Draft pages |
| --- | --- | --- |
| 9 · Templates & constraints | `9a`, `9b` | 121–122 |
| 10 · Inside a codebase | `10a`, `10b` | 134–135 |
| 11 · Time & concurrency | `11a`, `11b` | 147–148 |
| 12 · Interfaces & cost | `12a`, `12b` | 160–161 |

Topics are open. Check the existing chapter index first to avoid duplication. Each `@@` header uses the **` │ `** separator. Related-page numbers and the two case-study links use **v4 page numbers** or new IDs such as `9a`; `page()` in `assemble.py` remaps them. Keep code lines at most 42 characters and each side of an edit at most 36. The `==` delimiter precedes 11 lines of output, teaching text, excerpts, edit and note; copy an existing record for the exact format. Use literal `\n` for embedded line breaks, `~` for a deletion in the replacement field and `=` for unchanged output. Select a unique edit target. The current new-lesson path expects a successful edited program.

The draft has a 332 pt page width. The cover is p. 1, map p. 2, essentials pp. 3–5, 12 chapters of 13 lessons pp. 6–161, chapter indices pp. 162–173, error finder pp. 174–175, case index p. 176 and references pp. 177–186. Fixed-height pages are 636 pt tall. Check the case index when all 12 entries are present. Review reference links to the new topics, including `std::bind` and C++23 subscripts. Check that the two “In context” links on each case actually teach the named concepts.

## Authoring and verification

- `authoring/cpp-v5/assemble.py` reads **`cpp23-v4.typ`** plus `authoring/cpp-v4/programs.json`, adds `new*.txt`, `repairs.txt`, `repair.typ` and `index.typ`, and emits standalone source, PDF and `lessons.json`. Edit the inputs, not the generated snapshot. Keep the `cpp-v4` and `cpp-v5` directories as siblings.
- `cxx.py` runs the C++ checks; `repairs.py` validates diagnostics, replacements and repaired programs. The `tests/` directories cache binaries, diagnostics and success markers. Clear local caches after changing compilers. The scripts use Python assertions, so run without `-O`.
- `authoring/cpp-v4/` contains the earlier assembler (`inline.py`, based on v3), lesson inputs, `programs.json`, and the v4 verification scripts. There is **no need to regenerate v4** to work on v5. `inline.py --final` overwrites v4.

### New machine

Run commands **from the repository root**. The original machine used Linux x86-64, Python 3.12, Typst 0.15.1, Ubuntu Sans, Ubuntu Mono, PyMuPDF, GCC 14.2 with matching libstdc++ and CMake. The checked-in PDFs can be read directly. To render a snapshot from Typst alone:

```sh
typst compile authoring/cpp-v5/draft.typ preview.pdf
```

To edit and assemble, install Typst and both font families, then set up Python:

```sh
python3 -m venv .venv
source .venv/bin/activate
python -m pip install pymupdf
python authoring/cpp-v5/assemble.py
python authoring/cpp-v5/view.py 2 7 44 174 176
```

The default assembly is a preview; it can run without a compiler. For verification install GCC 14.2, its C++ standard library and sanitizer runtimes. Use `g++-14` on PATH or set `CXX` to the compiler executable. The exact diagnostic fragments are compiler- and library-version-sensitive. The original optional `authoring/cpp-v4/deps.py` bootstrap is specific to Ubuntu x86-64 with apt metadata; it downloads and extracts packages locally. The scripts can use that local compiler too. CMake is only needed for the printed build example.

```sh
python authoring/cpp-v5/cxx.py
python authoring/cpp-v5/assemble.py --check
```

The first command collects the intentional diagnostics. `--check` verifies diagnostic excerpts and checks successful programs, edits and repairs with C++23, warnings, pthreads, libstdc++ assertions, ASan and UBSan. It does not render the PDF. After all eight missing lessons are in place:

```sh
python authoring/cpp-v5/assemble.py --final
python authoring/cpp-v5/view.py f 1 2 121 122 134 135 147 148 160 161 174 175 176 186
```

`--final` requires 159 programs and enables strict Typst assertions. It writes **`cpp23-v5.typ` and `cpp23-v5.pdf`** at the root. Run `--check` separately. Target totals: 159 originals, 477 excerpts, 159 edits (127 successful and 32 rejected), 32 successful repairs and 12 cases.

**Remaining QA:** adapt `authoring/cpp-v4/quality.py` and `buildcheck.py` into v5-specific checks. Their filenames, JSON layouts, page counts, link destinations and panel counts are v4-specific. Check all displayed code, output, excerpts, edits, diagnostic and repair panels against tested sources. Validate bookmarks, index links and exact error-finder jump locations; inspect page bounds, mobile legibility, navigation, printed build commands, assertions and overload examples. Check `git diff` for accidental changes to earlier editions before delivery.
