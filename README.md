# C++23 · How the language works

A phone-width, code-first guide to reading and writing modern C++.

**[Read v4](cpp23-v4.pdf)** · [Editable Typst](cpp23-v4.typ) · [Resume work on v5](CONTEXT.md)

| Edition | PDF | Standalone source | Status |
| --- | --- | --- | --- |
| 5 | [Draft](authoring/cpp-v5/draft.pdf) | [Draft](authoring/cpp-v5/draft.typ) | Paused at 151 of 159 programs |
| 4 | [PDF](cpp23-v4.pdf) | [Typst](cpp23-v4.typ) | Latest complete edition, 135 programs |
| 3 | [PDF](cpp23-v3.pdf) | [Typst](cpp23-v3.typ) | 132 programs |
| 2 | [PDF](cpp23-v2.pdf) | [Typst](cpp23-v2.typ) | 130 examples |
| 1 | [PDF](cpp23.pdf) | [Typst](cpp23.typ) | [Companion examples](examples/) · [ZIP](cpp23-examples.zip) |

To render a snapshot with Typst 0.15.1, Ubuntu Sans and Ubuntu Mono:

```sh
typst compile cpp23-v4.typ preview.pdf
```

The [handoff](CONTEXT.md) covers the editorial brief, authoring files, verification commands and remaining work. For v5, edit the inputs under `authoring/cpp-v5/`; assembling the draft replaces its generated `.typ` and `.pdf`.
