// C++23 — a pocket field guide. Build with: typst compile cpp23-v2.typ
// Typeset with Typst 0.15.1, Ubuntu Sans and Ubuntu Mono. No packages needed.
// Each card below has a fixed page number and one independent C++ program.
// Terms near the end supply the searchable hints for each linked index row.
#set document(
  title: "C++23 · Reading and writing modern C++ · Second edition",
  description: "A language-first field guide. Each lesson is an independent C++23 program.",
  keywords: ("C++23", "C++", "programming", "field guide"),
)
#let ink = rgb("#102638")
#let deep = rgb("#0d2031")
#let paper = rgb("#fcfbf7")
#let muted = rgb("#465e6b")
#let rule = rgb("#c8d7d5")
#let aqua = rgb("#81ebcc")
#let teal = rgb("#006c60")
#let orange = rgb("#ff976e")
#let lilac = rgb("#bfaef8")
#let pale = rgb("#e9f2f0")
#let sans = ("Ubuntu Sans", "Ubuntu", "Noto Sans")
#let mono = ("Ubuntu Mono", "Liberation Mono")
#let w = 320pt
#let ht = 588pt
#let margin = 19pt
#let cw = w - 2 * margin
#set page(width: w, height: ht, fill: paper,
  margin: (x: margin, top: 18pt, bottom: 42pt))
#set text(font: sans, lang: "en", size: 13.1pt, fill: ink, weight: 435)
#set par(leading: 6.5pt, spacing: 9pt, justify: false)
#show strong: set text(weight: 740)
#show raw.where(block: false): it => {
  set text(font: mono, fill: teal, size: 1.135em, weight: 530, ligatures: false)
  set smartquote(enabled: false)
  text(it.text)
}
#let pad(n) = if n < 10 { "0" + str(n) } else { str(n) }
#let small(s, color: teal) = text(size: 9.6pt, weight: 740, tracking: .85pt,
  fill: color, upper(s))
#let title(s, size: 26pt) = text(size: size, weight: 795, tracking: -.65pt, s)
#let hair(c: rule) = line(length: 100%, stroke: .68pt + c)
#let kick(s) = block(above: 11pt, below: 6pt, small(s))
#let mark(c: teal) = box(width: 15pt, height: 10pt, baseline: 1pt, {
  for i in range(3) {
    place(top + left, dx: (3 - i * 1.5) * 1pt, dy: i * 4pt,
      polygon(fill: c, (0pt, 2.1pt), (1.2pt, 0pt), (12pt, 0pt), (10.8pt, 2.1pt)))
  }
})

#let chapters = (
  "The language in use", "Values & lifetimes", "Collections & text",
  "Algorithms & ranges", "Classes & ownership", "Errors & boundaries",
  "Generic code", "Reading unfamiliar code", "Time & concurrency",
  "Practical performance", "Subtle language rules", "Patterns in real APIs",
  "Code review",
)
#let page-link(p, body) = link((page: p, x: 0pt, y: 0pt), body)
#let first(c) = 3 + (c - 1) * 10
#let index-page(c) = 133 + calc.floor((c - 1) / 2)
#let nav(p) = {
  let c = calc.clamp(calc.floor((p - 3) / 10) + 1, 1, chapters.len())
  set text(size: 10.6pt, fill: muted, weight: 630)
  let target(p, body) = page-link(p, block(width: 100%, height: 30pt,
    above: 0pt, below: 0pt, align(horizon, body)))
  set block(above: 0pt, below: 0pt)
  hair()
  grid(columns: (56pt, 65pt, 1fr, auto), align: (left + horizon, left + horizon, left + horizon, right + horizon),
    target(2, [#mark()#h(4pt)Map]),
    target(if p >= 133 {133} else {index-page(c)}, [Topics]),
    target(140, [Symbols]),
    text(font: mono, size: 11.4pt, [#text(fill: ink, weight: 700, pad(p))#h(3pt)/#h(3pt)145]))
}
// Two TextMate palettes keep syntax and indentation selectable in the PDF.
#let theme(dark) = {
  let colors = if dark {
    ("EDF6F9", "CBB8FF", "8AEAD2", "FFD697", "FFAB89", "AAC1D3", "86D7FF")
  } else {
    ("112D40", "62459C", "006B61", "8F480D", "AA3A26", "465F70", "155587")
  }
  let scopes = (
    "", "keyword, storage, entity.name.tag", "entity.name.function, support.function, variable.function",
    "string, constant.other.placeholder", "constant.numeric, constant.language, constant.character",
    "comment, punctuation.definition.comment", "entity.name.type, support.type, support.class, storage.type",
  )
  let items = (scopes.enumerate().map(((i, scope)) => {
    let key = if i == 0 {""} else {"<key>scope</key><string>" + scope + "</string>"}
    "<dict>" + key + "<key>settings</key><dict><key>foreground</key><string>#" + colors.at(i) + "</string></dict></dict>"
  })).join()
  bytes("<?xml version=\"1.0\" encoding=\"UTF-8\"?><plist version=\"1.0\"><dict><key>name</key><string>Guide</string><key>settings</key><array>" + items + "</array></dict></plist>")
}
#let night = theme(true)
#let day = theme(false)
#let listing(it, dark: true) = {
  let lines = it.text.split("\n")
  let longest = calc.max(..lines.map(l => l.clusters().len()), 1)
  let size = calc.min(if lines.len() >= 17 {11.95pt} else if lines.len() >= 13 {12.25pt} else {12.65pt}, (cw - 23pt) / (longest * .56))
  assert(size >= 11.25pt, message: "Shorten this listing: " + it.text)
  block(fill: if dark {ink} else {pale}, width: 100%, radius: 7pt,
      inset: (x: 11pt, y: 10pt), breakable: false, above: 10pt, below: 10pt, {
    set text(font: mono, size: size, weight: 435, ligatures: false,
      fill: if dark {paper} else {ink})
    set par(leading: if lines.len() >= 17 {5.95pt} else if lines.len() >= 13 {6.4pt} else {7.1pt})
    it
  })
}
#set raw(theme: night)
#show raw.where(block: true): it => listing(it, dark: it.theme != day)
#let light(it) = {set raw(theme: day); it}
#let keys(..rows) = {
  set text(size: 12.7pt)
  set par(leading: 4.8pt)
  block(above: 10pt, below: 8pt, grid(
    columns: (auto, 1fr), column-gutter: 10pt, row-gutter: 8pt,
    ..rows.pos().flatten()))
}
#let note(tag, body) = {
  block(width: 100%, above: 10pt, below: 0pt, breakable: false, inset: (left: 10pt, y: 1pt),
    stroke: (left: 2.5pt + teal), {
      set text(size: 12.7pt)
      set par(leading: 4.9pt)
      text(weight: 755, fill: teal, tag + "  ")
      body
    })
}
#let gap = [#v(8pt)#v(1fr)]
#let strip(..items) = {
  let cells = items.pos()
  block(above: 10pt, below: 10pt, grid(columns: (1fr,) * cells.len(), gutter: 4pt,
    ..cells.enumerate().map(((i, cell)) => block(
      radius: 4pt, width: 100%, fill: (pale, rgb("#d6f6ec"), rgb("#ece7fc"), rgb("#ffe6db")).at(calc.rem(i, 4)),
      inset: (x: 2pt, y: 7pt), align(center, text(size: 12.3pt, weight: 615, cell))))))
}
#let jump(p, name) = page-link(p, text(fill: teal, weight: 655, name + " → " + pad(p)))
#let capline(left, right) = block(width: 100%, above: 0pt, below: 15pt,
  grid(columns: (1fr, auto), align: horizon, [#mark()#h(6pt)#left], right))
#show heading: set block(above: 0pt, below: 0pt)
#show heading: set text(font: sans, size: 1em, weight: 435)
#let heading-line(name) = {
  let width = measure(title(name)).width
  let size = calc.min(26pt, 26pt * ((cw - 2pt) / width))
  assert(size >= 21pt, message: "Shorten this title: " + name)
  title(name, size: size)
}
#let card(p, name, intro) = {
  let c = 1 + calc.floor((p - 3) / 10)
  let i = 1 + calc.rem(p - 3, 10)
  pagebreak(weak: true)
  let chapter = chapters.at(c - 1)
  let chapter-head = page-link(index-page(c), small(pad(c) + "   /   " + chapter))
  let progress = box(baseline: 1.4pt, {
    for j in range(1, 11) {
      if j != 1 {h(2.1pt)}
      box(width: if i == j {11pt} else {4pt}, height: 4pt, radius: 1.5pt,
        fill: if j <= i {teal} else {rule})
    }
  })
  let top-row = capline(chapter-head, progress)
  if i == 1 {heading(level: 1, top-row); v(15pt)} else {top-row}
  context heading(level: 2, heading-line(name))
  metadata((chapter: c, number: i, page: p, name: name))
  v(9pt)
  block(above: 0pt, below: 10pt, intro)
}
// The cover illustration is built from projected rectangles in three planes.
#let stack-art() = {
  let project(x, y, z) = ((141 + (x - y)) * 1pt, (102 + (x + y) * .49 - z) * 1pt)
  let face(col, z, ..pts) = place(top + left, polygon(fill: col,
    ..pts.pos().map(p => project(p.at(0), p.at(1), z))))
  let beam(p, q, col, thick: .58pt, dash: "solid") = {
    place(top + left, line(start: p, end: q, stroke: (paint: col, thickness: thick, dash: dash)))
  }
  let slab(wid, z, thick, topc, lc, rc) = {
    let a = project(-wid, -wid, z)
    let b = project(wid, -wid, z)
    let c = project(wid, wid, z)
    let d = project(-wid, wid, z)
    let b1 = project(wid, -wid, z - thick)
    let c1 = project(wid, wid, z - thick)
    let d1 = project(-wid, wid, z - thick)
    place(top + left, polygon(fill: lc, d, c, c1, d1))
    place(top + left, polygon(fill: rc, b, c, c1, b1))
    place(top + left, polygon(fill: topc, a, b, c, d))
  }
  let plus(x, y, z) = {
    let pts = ((-6,-21),(6,-21),(6,-6),(21,-6),(21,6),(6,6),(6,21),(-6,21),(-6,6),(-21,6),(-21,-6),(-6,-6))
    face(ink, z, ..pts.map(p => (p.first() + x, p.last() + y)))
  }
  block(width: cw, height: 248pt, {
    for k in range(-3, 4) {
      let off = 21 * k
      for sign in (-1, 1) {
        beam((0pt, (119 + off - sign * 69) * 1pt), (282pt, (119 + off + sign * 69) * 1pt), rgb("#264356"))
      }
    }
    for x in (25, 141, 257) {
      beam((x * 1pt, 32pt), (x * 1pt, 212pt), rgb("#638294"), dash: "dashed")
    }
    slab(58, -51, 13, aqua, rgb("#45bda9"), rgb("#219183"))
    slab(58, -4, 13, orange, rgb("#f0744d"), rgb("#c74936"))
    for shift in (0, 47) {
      for i in (0, 9, 18) {
        beam(project(58, 22 + i, -10 - shift), project(58, 26 + i, -10 - shift), ink, thick: 3.1pt)
      }
    }
    slab(58, 43, 13, lilac, rgb("#9584d6"), rgb("#6f62a8"))
    plus(-24, 0, 43)
    plus(24, 0, 43)
    for pt in ((18, 52), (266, 182), (239, 28), (50, 212)) {
      let (x, y) = pt
      beam(((x - 4) * 1pt, y * 1pt), ((x + 4) * 1pt, y * 1pt), aqua, thick: 1.3pt)
      beam((x * 1pt, (y - 4) * 1pt), (x * 1pt, (y + 4) * 1pt), aqua, thick: 1.3pt)
    }
  })
}
#[
  #set page(fill: deep, margin: (x: margin, y: 24pt))
  #set text(fill: paper)
  #mark(c: aqua)#h(7pt)#small("Pocket field guide", color: aqua)
  #h(1fr)#text(font: mono, size: 11.5pt, fill: aqua, "// edition 02")
  #v(22pt)
  #text(size: 87pt, weight: 800, tracking: -3.8pt)[C++#text(fill: aqua)[23]]
  #v(4pt)
  #text(size: 18.3pt, weight: 590, tracking: -.4pt)[Reading & writing modern C++]
  #v(1fr)
  #stack-art()
  #v(1fr)
  #hair(c: rgb("#466172"))
  #v(7pt)
  #set text(size: 13.5pt, weight: 650)
  #page-link(3, [Start reading  #text(fill: aqua)[→]])#h(1fr)#page-link(2, [Explore the map  #text(fill: aqua)[→]])
]
#set page(footer: context nav(here().page()), footer-descent: 23%)

#let result(s) = block(inset: (x: 10pt, y: 7pt), radius: 4pt, width: 100%, fill: pale, [
  #small("Output")#h(10pt)#text(font: mono, weight: 510, size: 12.5pt, s)
])
#let ref(p) = page-link(p, text(fill: teal, weight: 665, "p. " + str(p)))
#capline(small("Navigation"), page-link(142, small("Headers  →", color: muted)))
#heading(level: 1, title("Pick a starting point"))
#v(9pt)
Tap a chapter, browse the #page-link(133)[*topic index*] or look up an operator in the #page-link(140)[*symbol guide*].
#v(1fr)
#for (j, ch) in chapters.enumerate() {
  let c = j + 1
  let start = first(c)
  page-link(start, block(width: 100%, inset: (y: 7.8pt), above: 0pt, below: 0pt, stroke: (top: .65pt + rule), [
      #text(font: mono, fill: teal, weight: 650, pad(c))#h(10pt)
      #text(weight: 665, ch)#h(1fr)
      #text(font: mono, size: 11.7pt, fill: muted, pad(start) + "–" + pad(start + 9))
    ]))
}
#gap
*First pass:* 01–06, then #jump(123, "Code review"). \
#jump(139, "C++23 tour") · #jump(143, "Build") · #jump(145, "Tips")
#gap
#note("One page, one file.")[Each lesson stands alone. Copy its code into `main.cpp`. A passing `assert` is silent. See #ref(3) to run it.]

// 01 · The language in use
#card(3, "Run a single example", [Save the dark panel as `main.cpp`. Each lesson is a separate file, including its own headers.])
```cpp
#include <iostream>

int main() {
    int cups{3};
    std::cout << "Cups: " << cups
              << '\n';
}
```
#gap
#kick("Linux shell · GCC with C++23 support")
#light(```sh
g++ -std=c++23 -Wall -Wextra \
    -pthread main.cpp -o demo
./demo
# Cups: 3
```)
#gap
#keys(
  ([`#include`], [Bring in declarations from a header.]),
  ([`main`], [Entry point. Reaching its end returns 0 for success.]),
  ([`std::`], [Find a name in the standard library namespace. `cout` is the output stream.]),
  ([`<<`], [Send each value to standard output. `'\n'` ends the line.]),
)
#gap
#note("GCC 14.2 tested.")[`-std` selects C++23, `-W` flags enable warnings, `-pthread` enables threads and `-o` names the executable. Check library support on #ref(139).]

#card(4, "Read a function", [Find the name. Look left for the result, inside the parentheses for inputs, then trace the braces.])
```cpp
#include <cassert>
#include <cstddef>
#include <vector>

std::size_t count_hot(
    const std::vector<int>& xs) {
    std::size_t hits{};
    for (int x : xs) {
        if (x >= 30) ++hits;
    }
    return hits;
}

int main() {
    std::vector<int> t{29, 30, 35};
    assert(count_hot(t) == 2);
}
```
#gap
#keys(
  ([`size_t`], [Unsigned integer type for sizes. `{}` starts `hits` at zero.]),
  ([`const … &`], [Borrow the vector (a growable array of `int`s) without copying or editing it.]),
  ([`x : xs`], [Visit each reading. `++hits` adds one when the test passes.]),
)
#gap
#note("Try it.")[Change `>=` to `>`. Now only 35 counts. The test in `assert` is false, so the program aborts. See #ref(61).]

#card(5, "Give values a type", [Read each declaration as *type, name, initializer*. A semicolon ends the declaration.])
```cpp
#include <cassert>
#include <string>

int main() {
    int count{};       // zero
    double price{2.5};
    bool paid{false};
    char grade{'A'};
    std::string city{"Oslo"};
    const auto fee = price * count;

    assert(fee == 0 && !paid);
    assert(grade == 'A');
    assert(city.size() == 4);
}
```
#gap
#keys(
  ([`auto`], [Deduce a type. `double` × `int` here produces a floating-point `double`.]),
  ([`const`], [You can’t assign to `fee` later.]),
  ([`'A'`], [One character. Double quotes instead give a string literal.]),
  ([`//`], [Comment through end of line. `/* … */` can span lines.]),
)
#gap
#note("Write it.")[Prefer `int n{};` to an uninitialized local `int n;`. Braces reject narrowing: `int n{2.5};` is ill-formed. `int n = 2.5;` discards the fraction.]

#card(6, "Do the math first", [The operands select the arithmetic. Assigning an integer quotient to a `double` comes too late.])
```cpp
#include <cassert>
#include <utility>
#include <vector>

int main() {
    int a{7}, b{2};
    double x = a / b;
    auto y = static_cast<double>(a) / b;
    assert(x == 3.0 && y == 3.5);
    assert(a % b == 1);

    std::vector<int> v{10, 20};
    int i = -1;
    assert(std::cmp_less(i, v.size()));
}
```
#gap
#strip([`7 / 2` \ 3], [`-7 / 2` \ −3], [`7 % 2` \ 1])
Integer division truncates toward zero. `%` gives the remainder. A cast makes the conversion explicit.
#gap
#note("Index check.")[A plain `i < v.size()` can turn −1 into a huge unsigned value. `cmp_less` compares the actual values. Still require `i >= 0` before indexing. For overflow see #ref(62).]

#card(7, "Choose a branch", [`bool` holds `true` or `false`. Zero tests false. Built-in `&&` (and) and `||` (or) stop once the answer is known.])
```cpp
#include <iostream>

bool multiple(unsigned n, unsigned d) {
    return d != 0 && n % d == 0;
}

int main() {
    unsigned d{0};
    if (d == 0 || d > 10) {
        std::cout << "skip ";
    } else {
        std::cout << 20 / d;
    }
    std::cout << (multiple(6, d)
                      ? "yes" : "no");
}
```
#gap
#result("skip no")
`d != 0` fails, so the remainder operation is never evaluated. `test ? a : b` evaluates exactly one arm. The parentheses here group that expression before stream insertion.
#gap
#note("Predict.")[Set `d` to 3. You get `6yes` with no space. `=` assigns, `==` compares, `!=` means unequal and `!` negates a condition.]

#card(8, "Name the choices", [Use `enum class` for a closed vocabulary. It keeps names scoped and avoids implicit conversion to integers.])
```cpp
#include <cassert>

enum class Key { up, next, down };

int delta(Key k) {
    using enum Key;
    switch (k) {
    case up:
    case next: return 1;
    case down: return -1;
    }
    return 0;
}

int main() {
    assert(delta(Key::next) == 1);
}
```
#gap
#keys(
  ([`using enum`], [Make the enumerator names visible in this scope.]),
  ([`case up:`], [An empty case shares the following action. `return` exits the function; `break` exits just the switch.]),
)
#gap
#note("In the wild.")[A switch can fall through into the next case after doing work. Use `[[fallthrough]];` to mark that intention. A `default` handles unmatched values.]

#card(9, "Follow a loop", [Prefer a range loop for elements. Use an index for positions, `while` for a stopping condition.])
```cpp
#include <cassert>
#include <vector>

int main() {
    std::vector<int> v{2, -1, 4, 0, 9};
    int sum{};
    for (int x : v) {
        if (x == 0) break;
        if (x < 0) continue;
        sum += x;
    }
    assert(sum == 6);

    for (int i = 0; i < 2; ++i) v[i]++;
    while (!v.empty()) v.pop_back();
    assert(v.empty());
}
```
#gap
#strip([2 → 2], [−1 → skip], [4 → 6], [0 → stop])
`continue` skips to the next iteration. `break` leaves the loop. `sum += x` adds into `sum`. `pop_back()` removes the last element.
#gap
#note("Classic for.")[Initialize once, test before each pass, update even after `continue`. `++i` yields the new value; `i++` yields the old one. Here the results are discarded.]

#card(10, "Which function runs?", [A declaration tells callers how to call. A definition supplies a body. Overloads share a name.])
```cpp
#include <cassert>

int scale(int x, int by = 2);

int scale(int x, int by) {
    return x * by;
}
auto scale(double x) -> double {
    return x / 100.0;
}

int main() {
    assert(scale(5) == 10);
    assert(scale(5, 3) == 15);
    assert(scale(50.0) == 0.5);
}
```
#gap
#keys(
  ([`scale(5)`], [Exact `int` match. The omitted second argument defaults to 2.]),
  ([`scale(50.0)`], [Exact `double` match beats a conversion to `int`.]),
  ([`-> double`], [Trailing return type. The result type is explicit.]),
)
#gap
#note("Rule.")[Return type alone can’t distinguish overloads. `void reset();` returns no value.]

#card(11, "Scope versus lifetime", [Scope determines where a name works. Lifetime determines when its object exists.])
```cpp
#include <iostream>

namespace app {
    constexpr int limit = 8;
    int next() {
        static int last{};
        return ++last;
    }
}

int main() {
    int limit{3};
    {
        int id = app::next();
        std::cout << id << app::limit;
    }
    std::cout << limit << app::next();
}
```
#gap
#result("1832")
`app::` selects names in the namespace. Its `constexpr` variable needs a constant initializer. The local `limit` is a separate object. `id` dies at the inner closing brace.
#gap
#note("Two calls.")[The local `static` persists. Output is 1, 8, 3, 2 without separators. Initialization is thread-safe; later increments are not. See #ref(86).]

#card(12, "Before the compiler", [The preprocessor expands macros and selects text. `#if` can hide code that wouldn’t compile in the current language mode.])
```cpp
#include <iostream>
#include <version>

#if defined(__cpp_lib_print)
#include <print>
#endif

int main() {
#if defined(__cpp_lib_print)
    std::println("ready");
#else
    std::cout << "ready\n";
#endif
}
```
#gap
#result("ready")
`<version>` advertises library features. The C++23 branch uses `println`, which appends a newline. `#ifdef NAME` is short for `#if defined(NAME)`. A build may supply `-DNAME`.
#gap
#note("Read macros twice.")[`#define SQR(x) ((x)*(x))` repeats its argument. `SQR(++i)` has unsequenced writes and undefined behavior. Prefer a function, often `constexpr` (#ref(68)).]

// 02 · Values & lifetimes
#card(13, "A copy or an alias?", [After `auto`, look for `&`. Which names refer to the same object?])
```cpp
#include <cassert>

int main() {
    int score{7};
    auto copy = score;
    auto& alias = score;
    const auto& view = score;

    ++copy;
    alias += 3;
    assert(score == 10);
    assert(view == score && copy == 8);
    assert(&alias == &score);
}
```
#gap
#strip([`copy` \ 8], [`score`, `alias` \ 10], [`view` sees \ 10])
`alias` is another name for `score`. You can’t rebind it. Assigning to it writes to `score`. `view` is read-only through that name; it still observes changes made elsewhere.
#gap
#note("Deduction.")[Plain `auto x = view;` produces a new `int`, dropping the reference and top-level `const`. With a vector this could copy every element; with a view type it copies the view.]

#card(14, "Read a pointer", [A pointer can be null or point elsewhere later. `&x` takes an address. `*p` accesses the object there.])
```cpp
#include <cassert>

int main() {
    int x{4}, y{8};
    int* p = &x;
    *p = 5;
    p = &y;
    assert(x == 5 && *p == 8);

    const int* a = &x;
    a = &y;
    int* const b = &x;
    *b = 6;
    assert(*a == 8 && x == 6);
    p = nullptr;
    assert(!p);
}
```
#gap
#keys(
  ([`const int*`], [Pointer to const int. Reassign `a`, but don’t write through it. `int const*` means the same.]),
  ([`int* const`], [Const pointer to int. Write through `b`, but don’t reassign it.]),
)
#gap
#note("Two checks.")[Is the pointer non-null? Does it still point to a live object you may access? `if (p)` answers only the first question.]

#card(15, "Read the parameters", [Which calls can change the caller’s data?])
```cpp
#include <cassert>

struct User { int points{}; };
void reward(User& u, int n) {
    u.points += n;
}
bool wins(const User& u) {
    return u.points >= 10;
}
void reset(User* p) {
    if (p) p->points = 0;
}
int main() {
    User ada;
    reward(ada, 12);
    assert(wins(ada));
    reset(&ada);
    reset(nullptr);
    assert(ada.points == 0);
}
```
#gap
#keys(
  ([`int n`], [Small input, passed by value.]),
  ([`const User&`], [Required read-only borrow.]),
  ([`User&`], [Required writable borrow.]),
  ([`User*`], [Optional borrow here. `p->points` means `(*p).points`.]),
)
#gap
#note("Ownership.")[These are conventions. In older code a raw pointer can transfer ownership. Check who allocates and who releases it.]

#card(16, "When does it die?", [A temporary usually dies at the end of its full expression. Saving a pointer into it doesn’t keep it alive.])
```cpp
#include <cassert>
#include <string>

std::string greet() { return "hi"; }

int main() {
    auto own = greet();
    const auto& ref = greet();
    const char* p = own.c_str();
    assert(ref == own && *p == 'h');

    // Bad: dangling after this line
    // auto q = greet().c_str();
}
```
#gap
#keys(
  ([`own`], [Owns a string until scope exit.]),
  ([`ref`], [Direct binding here extends this temporary’s lifetime to that of `ref`.]),
  ([`p`], [Borrows from `own`. Mutations may invalidate it.]),
)
#gap
#note("Undefined behavior.")[Reading through the dangling `q` would have no defined outcome. Returning `const std::string&` to a local has the same lifetime problem. Return the string by value.]

#card(17, "Arrays lose their size", [An array has a fixed bound. In most expressions it converts to a pointer to its first element.])
```cpp
#include <array>
#include <cassert>
#include <iterator>

int first(const int xs[]) {
    return xs[0];
}

int main() {
    int a[]{3, 4, 5};
    auto p = a;
    assert(std::size(a) == 3);
    assert(first(p) == 3);
    assert(*(p + 1) == 4);

    std::array b{3, 4, 5};
    auto c = b;
    c[0] = 9;
    assert(b.front() == 3);
}
```
#gap
In a parameter, `const int xs[]` becomes `const int*`. `first` needs at least one element. `p + 1` advances one element. Stay within the array or one past it; never dereference that last boundary.
#gap
#note("Prefer.")[`std::array<int, 3>` keeps its size and copies as a value. For a function that should accept several kinds of buffers, use a span.]

#card(18, "Borrow a buffer", [`std::span` carries a pointer and an extent for contiguous elements. Pass this small view by value.])
```cpp
#include <cassert>
#include <span>
#include <vector>

void clear(std::span<int> xs) {
    for (int& x : xs) x = 0;
}

int main() {
    int a[]{3, 4, 5, 6};
    auto all = std::span{a};
    clear(all.subspan(1, 2));
    assert(a[1] == 0 && a[2] == 0);

    std::vector<int> v{7, 8};
    clear(v);
    assert(v[0] == 0);
}
```
#gap
#strip([3], [4 → 0], [5 → 0], [6])
`subspan(1, 2)` covers two elements from offset one. Bounds must fit. Don’t assume a runtime check in C++23.
#gap
#note("Const.")[`std::span<const int>` protects elements. `const std::span<int>` fixes the view but permits writes.]

#card(19, "Text has several types", [A string literal is an array with a trailing zero. A C string ends at the first zero. A C++ string knows its length.])
```cpp
#include <cassert>
#include <cstring>
#include <string>

int main() {
    const char a[] = "A\0B";
    auto p = a;
    std::string one{p};
    std::string three{p, 3};

    assert(sizeof a == 4);
    assert(std::strlen(p) == 1);
    assert(one.size() == 1);
    assert(three.size() == 3);
    assert(three[2] == 'B');
}
```
#gap
#strip([`'A'`], [`'\0'`], [`'B'`], [`'\0'`])
`a` has an explicit zero and a final terminator. The pointer-only constructor scans to the first zero. Supplying a count preserves embedded zeros.
#gap
#note("Literal trap.")[`auto s = "Ada";` gives a `const char*`. Comparing two such pointers with `==` compares addresses. Use `std::string` or `std::string_view` for text equality.]

#card(20, "Own text or view it?", [`std::string_view` borrows characters. The owner must stay alive and its storage must remain valid.])
```cpp
#include <cassert>
#include <string>
#include <string_view>

int main() {
    std::string file{"log.txt"};
    std::string_view path = file;
    auto stem = path.substr(0, 3);
    auto copy = file.substr(0, 3);

    file[0] = 'L';
    assert(stem == "Log");
    assert(copy == "log");
}
```
#gap
#strip([`file` \ Log.txt], [`stem` \ Log], [`copy` \ log])
`path.substr` creates a view. `file.substr` creates a string. Writing `std::string_view bad = file.substr(0, 3);` would leave a view into a dead temporary.
#gap
#note("At a C API.")[`stem.data()` points into `"Log.txt"`. For a terminated `"Log"`, make an owning string and pass its `c_str()`.]

#card(21, "Moving is permission", [`std::move` is a cast. A constructor or assignment can then take resources from the source. Here `T` stands for `std::string`.])
```cpp
#include <cassert>
#include <string>
#include <utility>

int main() {
    std::string a{"message"};
    std::string b = a;
    std::string c = std::move(a);

    assert(b == "message" && c == b);
    a = "ready";
    assert(a.size() == 5);
}
```
#gap
#keys(
  ([`a`], [An *lvalue*: identifies an object we expect to keep using. `b` copies it.]),
  ([`std::move(a)`], [An *xvalue*: we may reuse its resources. It’s an rvalue, so `c` uses the `T&&` move constructor.]),
)
After the move `a` is valid but its contents are unspecified. Reassign it; don’t assume empty.
#gap
#note("Cost.")[A move can still copy bytes, especially for short strings. Moving a `const` string generally calls the copy constructor: a mutable `T&&` can’t bind to it.]

#card(22, "Return a value", [Creating a new object? Return it by value rather than filling an output parameter.])
```cpp
#include <cassert>
#include <vector>

std::vector<int> pair_of(int x) {
    return std::vector<int>{x, x};
}
std::vector<int> squares() {
    std::vector<int> out;
    for (int i = 1; i <= 3; ++i)
        out.push_back(i * i);
    return out;
}

int main() {
    auto v = squares();
    assert(v.back() == 9);
    assert(pair_of(4).size() == 2);
}
```
#gap
`std::vector<int>{x, x}` is a *prvalue*. It builds the same-type result directly, guaranteed since C++17. For the named local `out` this is optional: *named return value optimization* (NRVO).
#gap
#note("Prefer.")[`return out;` allows NRVO and moves this vector if NRVO isn’t used. `return std::move(out);` prevents NRVO. Never return a reference to `out`.]

// 03 · Collections & text
#card(23, "Start with a vector", [For a resizable sequence, start with contiguous storage and fast indexing. Distinguish size from capacity.])
```cpp
#include <cassert>
#include <vector>

int main() {
    std::vector<int> a(3, 7);
    std::vector<int> b{3, 7};
    assert(a.size() == 3);
    assert(b.size() == 2);
    b.reserve(8);
    b.push_back(9);
    b[1] = 4;
    b.resize(4);
    assert(b.at(3) == 0);
    assert(b.capacity() >= 8);
}
```
#gap
#strip([`(3, 7)` \ 7, 7, 7], [`{3, 7}` \ 3, 7], [Final `b` \ 3, 4, 9, 0])
Parentheses choose count and value here. Braces choose elements. `reserve` requests capacity: room before reallocation. `resize` changes how many elements exist.
#gap
#note("Bounds.")[Indices start at zero and must be below `size()`. `b.at(4)` throws. `b[4]` is undefined despite spare capacity.]

#card(24, "Iterators are positions", [Read `[begin, end)` as “from the first position up to, but excluding, the boundary.”])
```cpp
#include <algorithm>
#include <cassert>
#include <vector>

int main() {
    std::vector<int> v{10, 20, 30};
    auto it = std::find(
        v.begin(), v.end(), 20);
    if (it != v.end()) {
        *it = 21;
        ++it;
    }
    assert(it == v.begin() + 2);
    auto pos = std::ranges::find(v, 99);
    assert(pos == v.end());
}
```
#gap
#strip([`begin` \ 10], [index 1 \ 21], [`it` \ 30], [`end` \ stop])
Dereference with `*it`, advance with `++it`. A failed search returns the end. Don’t dereference that position. An empty range has `begin() == end()`.
#gap
#note("Two dialects.")[Classic algorithms take iterator pairs. Ranges algorithms also accept whole ranges. Their end marker, a *sentinel*, can have a different type from the iterator.]

#card(25, "Know what invalidates", [When vector growth reallocates storage, all references, pointers and iterators to its elements become invalid.])
```cpp
#include <cassert>
#include <vector>

int main() {
    std::vector<int> v{1, 2, 4};
    auto i = v.size() - 1;
    v.push_back(7);
    assert(v[i] == 4);

    auto it = v.begin();
    while (it != v.end()) {
        if (*it % 2 == 0)
            it = v.erase(it);
        else ++it;
    }
    assert(v.size() == 2);
}
```
#gap
An index survives this append because existing elements keep their order. Erasing invalidates positions at and after the erased element, including the old `end()`. Use the returned iterator.
#gap
#note("Write it today.")[Prefer `std::erase_if(v, even)` with a predicate (#ref(33)). Repeated shifts can cost quadratic time.]

#card(26, "Choose by operation", [A queue is first in, first out. A stack is last in, first out. Both restrict how you access their underlying container.])
```cpp
#include <cassert>
#include <initializer_list>
#include <queue>
#include <stack>

int main() {
    std::queue<int> q;
    std::stack<int> s;
    for (int x : {3, 1, 2}) {
        q.push(x);
        s.push(x);
    }
    assert(q.front() == 3);
    assert(s.top() == 2);
    q.pop();
    assert(q.front() == 1);
}
```
#gap
#keys(
  ([`deque`], [Both ends fast. Indexed, but not contiguous. Default for both adaptors above.]),
  ([`list`], [Linked nodes. Useful for splicing or stable positions; no indexing.]),
  ([`priority_queue`], [Largest on top by default. In `<queue>`.]),
)
#gap
#note("Precondition.")[Check for empty before accessing or popping an unknown queue. `pop()` removes; it doesn’t return the element.]

#card(27, "Look up a key", [A map stores one value for each unique key. Decide whether a missing key should be created.])
```cpp
#include <cassert>
#include <map>
#include <string>

int main() {
    std::map<std::string, int> counts;
    ++counts["tea"];
    ++counts["tea"];
    counts.try_emplace("tea", 8);

    if (auto it = counts.find("tea");
        it != counts.end()) {
        assert(it->second == 2);
    }
    assert(!counts.contains("milk"));
    assert(counts.size() == 1);
}
```
#gap
#keys(
  ([`[]`], [Inserts a missing key. Here its integer starts at zero.]),
  ([`try_emplace`], [Construct a mapped value only if missing. Existing 2 survives.]),
  ([`find`], [An iterator to a key/value pair or `end()`. `first` is the key.]),
)
#gap
#note("Scope.")[In `if (init; condition)`, `it` lives through both branches. For a required key, `at` throws if absent instead of inserting.]

#card(28, "Order or hash?", [Sets store unique keys. Here `insert(7).second` tells us whether the key was new.])
```cpp
#include <cassert>
#include <set>
#include <unordered_set>

int main() {
    std::set<int> ids{7, 4, 7};
    auto pos = ids.lower_bound(5);
    assert(pos != ids.end());
    assert(*pos == 7);

    std::unordered_set<int> seen;
    seen.reserve(10);
    bool fresh = seen.insert(7).second;
    assert(fresh && seen.contains(7));
}
```
#gap
#keys(
  ([`set`, `map`], [Sorted keys. Logarithmic lookup. `lower_bound` finds the first key not less than the target here.]),
  ([`unordered_set` \ `unordered_map`], [Hash tables. Average constant lookup, worst linear. Iteration order isn’t a sorting rule.]),
)
#gap
#note("Rehash.")[Rebuilding buckets invalidates iterators but preserves references to elements. Equivalent keys must hash equally.]

#card(29, "Unpack a result", [A structured binding names parts of a pair, tuple, array or suitable class. Check the `&` before the brackets.])
```cpp
#include <cassert>
#include <map>
#include <tuple>
#include <utility>

int main() {
    std::map<int, int> m;
    auto [it, added] = m.emplace(7, 3);
    assert(added && it->first == 7);
    for (auto& [id, n] : m)
        n += id;
    assert(m.at(7) == 10);

    std::pair p{5, 9};
    int x{};
    std::tie(x, std::ignore) = p;
    assert(x == 5);
}
```
#gap
`emplace` returns an iterator and an insertion flag. The range loop binds to each stored pair. The map key is const, but `n` refers to the writable value. Removing `&` would update a copy.
#gap
#note("Older code.")[`std::tie` targets existing variables. `auto [a, b] = p;` declares names for parts of a copy. Prefer `const auto&` to inspect costly entries.]

#card(30, "Slice without copying", [A delimiter search gives an index or `npos`. Test for failure before adding one to the index.])
```cpp
#include <cassert>
#include <string_view>

int main() {
    std::string_view s{"  id=42"};
    while (s.starts_with(' '))
        s.remove_prefix(1);

    auto at = s.find('=');
    if (at != s.npos) {
        auto key = s.substr(0, at);
        auto val = s.substr(at + 1);
        assert(key == "id");
        assert(val == "42");
    }
    assert(s.contains('='));  // C++23
}
```
#gap
#strip([0 \ `i`], [1 \ `d`], [2 \ `=`], [3 \ `4`], [4 \ `2`])
`remove_prefix` moves the view’s start, not the characters. `substr(pos, count)` takes a length, not an end index. Omit the count for the rest.
#gap
#note("Boundary.")[A position equal to the size yields an empty suffix. A position beyond it throws. UTF-8 indices here are bytes, not user-visible characters.]

#card(31, "Read tokens or lines", [`>>` parses formatted values. `getline` reads up to a delimiter and discards that delimiter.])
```cpp
#include <cassert>
#include <sstream>
#include <string>

int main() {
    std::istringstream in{
        "2\nred fox\n"};
    int n{};
    std::string line;
    if (!(in >> n)) return 1;

    std::getline(in, line);
    assert(line.empty());
    std::getline(in, line);
    assert(n == 2 && line == "red fox");
}
```
#gap
#strip([Read `n` \ 2], [First line \ empty], [Next line \ red fox])
The first call sees the newline left by `>>`. If all leading whitespace is disposable, use `std::getline(in >> std::ws, line)` instead.
#gap
#note("Read loop.")[Use `while (std::getline(in, line))`. Testing `!in.eof()` before reading misses other failures and can process stale data. A final line without a newline can still succeed.]

#card(32, "Format the output", [C++20’s `<format>` builds strings. C++23’s `<print>` writes formatted output directly.])
```cpp
#include <format>
#include <print>

int main() {
    auto s = std::format(
        "{}: {:04} @ {:.2f}",
        "tea", 7, 2.5);
    std::print("{} ", s);
    std::println("{{{:x}}}", 255);
}
```
#gap
#result("tea: 0007 @ 2.50 {ff}")
#keys(
  ([`{}`], [Use the next argument.]),
  ([`{:04}`], [Pad an integer with zeros to width four.]),
  ([`{:.2f}`], [Fixed-point with two decimal places.]),
  ([`{:x}`], [Lowercase hexadecimal.]),
  ([`{{` / `}}`], [Literal opening / closing brace.]),
)
#gap
#note("In stream code.")[`std::fixed` and `std::setprecision(2)` persist on the stream. `std::setw` usually affects one field. Prefer `'\n'` when you don’t need the flush that `std::endl` also performs.]

// 04 · Algorithms & ranges
#card(33, "Decode a lambda", [Read `[captures] (parameters) { body }`. A lambda expression creates a callable object that can carry state.])
```cpp
#include <cassert>
#include <vector>

int main() {
    int limit{5};
    auto over = [limit](int x) {
        return x > limit;
    };
    auto live = [&limit](int x) {
        return x > limit;
    };
    limit = 10;
    assert(over(7) && !live(7));

    std::vector<int> v{6, 11};
    std::erase_if(v, live);
    assert(v.size() == 1);
}
```
#gap
#strip([`[limit]` \ saved 5], [`[&limit]` \ sees 10], [`v` \ keeps 6])
`live` is a *predicate*: a callable used as a yes/no test. `[]` captures nothing. `[=]` and `[&]` default to copy and reference for captured locals.
#gap
#note("Escaping callbacks.")[A reference capture doesn’t keep its object alive. Prefer explicit captures. `mutable` lets a lambda modify its own non-const saved copies.]

#card(34, "Ask the range", [Choose the algorithm that matches the question. A boolean answer shouldn’t require building a collection.])
```cpp
#include <algorithm>
#include <cassert>
#include <ranges>

namespace r = std::ranges;

int main() {
    int v[]{3, 0, -1, 5};
    auto neg = [](int x) {
        return x < 0;
    };
    auto it = r::find_if(v, neg);
    assert(it != r::end(v) && *it == -1);
    assert(r::any_of(v, neg));
    assert(!r::all_of(v, neg));
    assert(r::count_if(v, neg) == 1);
    assert(r::contains(v, 0)); // C++23
}
```
#gap
#keys(
  ([`r::`], [A namespace alias for `std::ranges`.]),
  ([`find_if`], [Get the first match. The `&&` protects the dereference on failure.]),
  ([`count_if`], [Inspect the entire range. For presence alone use `any_of` or `contains`.]),
)
#gap
#note("Predict.")[On an empty range `any_of` is false, `none_of` and `all_of` are true. There’s no counterexample to “all elements pass.”]

#card(35, "Order by a field", [A comparator defines the order. A projection selects what to compare. They are separate arguments.])
```cpp
#include <algorithm>
#include <cassert>
#include <string_view>

struct Row {
    std::string_view name;
    int rank;
};

int main() {
    Row v[]{{"Jo", 2}, {"Bo", 1},
            {"Li", 2}};
    std::ranges::stable_sort(
        v, {}, &Row::rank);
    assert(v[1].name == "Jo");
}
```
#gap
#strip([Bo \ 1], [Jo \ 2], [Li \ 2])
`&Row::rank` is a pointer to a member. The algorithm compares ranks. `{}` requests the default ascending comparator. `stable_sort` keeps ties in input order; `sort` needn’t.
#gap
#note("Strict weak order.")[An item never precedes itself. Order must be transitive, as must ties. Use `<`, not `<=`. For descending numbers pass `std::greater{}` from `<functional>`.]

#card(36, "Search sorted data", [`lower_bound` finds the first position *not less than* the target. That’s also a possible insertion point.])
```cpp
#include <algorithm>
#include <cassert>
#include <vector>

int main() {
    std::vector<int> v{2, 4, 4, 8};
    auto it = std::ranges::lower_bound(
        v, 5);
    assert(it != v.end() && *it == 8);
    v.insert(it, 5);
    assert(std::ranges::binary_search(
        v, 5));
}
```
#gap
#strip([2], [4], [4], [5 ↙], [8])
Search with the same ordering used to sort. An exact hit needs `it != v.end() && *it == 5`. Here that’s false: the first integer at least 5 is 8.
#gap
#note("Cost.")[Logarithmic comparisons don’t make insertion cheap. The vector still shifts the suffix. On a `std::map`, use its member `lower_bound`; a generic algorithm may walk linearly to reach midpoints.]

#card(37, "Write transformed values", [A transform produces one output per input. The caller supplies the output position.])
```cpp
#include <algorithm>
#include <cassert>
#include <iterator>
#include <vector>

int main() {
    std::vector<int> v{2, 3, 4};
    std::vector<int> squares;
    squares.reserve(v.size());
    std::ranges::transform(
        v, std::back_inserter(squares),
        [](int n) { return n * n; });
    assert(squares.size() == 3);
    assert(squares.back() == 16);
}
```
#gap
#strip([2 → 4], [3 → 9], [4 → 16])
An output iterator from `back_inserter` turns assignments into calls to `push_back`. Preallocating space with `reserve` avoids repeated growth without creating elements.
#gap
#note("What would break?")[Replacing the inserter with `squares.begin()` here would write through the end of an empty vector. Call `resize` first if you want to overwrite existing elements.]

#card(38, "Fold into one result", [A left fold feeds each result into the next operation, working from left to right. The initial value matters.])
```cpp
#include <algorithm>
#include <cassert>
#include <functional>
#include <iterator>
#include <numeric>

int main() {
    double v[]{0.5, 1.5, 2.0};
    auto x = std::accumulate(
        std::begin(v), std::end(v), 0.0);
    auto y = std::ranges::fold_left(
        v, 0.0, std::plus{});
    assert(x == 4.0 && y == x);
}
```
#gap
#strip([0 + 0.5 \ 0.5], [0.5 + 1.5 \ 2.0], [2 + 2 \ 4.0])
Classic `accumulate` uses the seed’s type for its accumulator. Change *its* seed to `0`: conversions to `int` produce 0, 1, 3 at successive steps.
#gap
#note("Modern spelling.")[C++23 `fold_left` deduces its accumulator from the operation’s result. `std::plus{}` applies `+`. Don’t substitute `reduce` if reordering would affect the answer.]

#card(39, "Erase the unused tail", [Older algorithms can rearrange elements but can’t shrink a container. Find the logical end, then erase the tail.])
```cpp
#include <algorithm>
#include <cassert>
#include <vector>

int main() {
    std::vector<int> v{4, 0, 1, 4, 2, 2};
    auto last = std::remove(
        v.begin(), v.end(), 0);
    assert(v.size() == 6);
    v.erase(last, v.end());

    std::ranges::sort(v);
    auto tail = std::ranges::unique(v);
    v.erase(tail.begin(), tail.end());
    assert((v == std::vector{1, 2, 4}));
}
```
#gap
#strip([Remove 0 \ 4, 1, 4, 2, 2], [Sort \ 1, 2, 2, 4, 4], [Dedupe \ 1, 2, 4])
`remove` compacts survivors. The tail values are unspecified. `unique` only collapses adjacent duplicates. Sorting first changes the order.
#gap
#note("Write it today.")[Replace `remove` plus `erase` with `std::erase(v, 0)`. Extra parentheses keep commas in the braced list inside one `assert` macro argument.]

#card(40, "Read a lazy pipeline", [Pipe a range into an adaptor with `|`. Views describe how to produce elements as the consumer asks for them.])
```cpp
#include <iostream>
#include <ranges>

namespace vw = std::views;

int main() {
    auto even = [](int x) {
        return x % 2 == 0;
    };
    auto square = [](int x) {
        return x * x;
    };
    auto xs = vw::iota(1, 10)
        | vw::filter(even)
        | vw::transform(square)
        | vw::take(2);
    for (int n : xs)
        std::cout << n << ';';
}
```
#gap
#result("4;16;")
`iota(1, 10)` generates 1 through 9. `filter` keeps even inputs. `transform` squares values on access. `take` exposes at most two results.
#gap
#note("Cost.")[No intermediate vectors. But a view isn’t a cache: even repeated dereferencing can repeat a transformation. Keep these functions free of side effects.]

#card(41, "Zip, index, collect", [Three C++23 additions: pair up inputs, attach indices and materialize a range as an owning container.])
```cpp
#include <cassert>
#include <ranges>
#include <vector>

namespace vw = std::views;

int main() {
    int a[]{4, 6, 8}, b[]{1, 3};
    for (auto [x, y] : vw::zip(a, b))
        x += y;

    auto out = a | vw::take(2)
        | std::ranges::to<std::vector>();
    for (auto [i, n] :
         vw::enumerate(out))
        assert(n == a[i]);
    assert((out == std::vector{5, 9}));
    assert(a[2] == 8);
}
```
#gap
#strip([4 + 1 \ 5], [6 + 3 \ 9], [Unpaired \ 8])
`zip` stops at the shortest input. Its tuple here holds references, so `x += y` writes to `a` even with `auto`. `enumerate` starts at zero.
#gap
#note("Ownership.")[`to` creates a vector of integers independent of `a`. A vector of views would still need live backing storage.]

#card(42, "Who owns the range?", [A pipeline can borrow its input, own it, or generate values. The call site determines which happens.])
```cpp
#include <algorithm>
#include <cassert>
#include <ranges>
#include <vector>

auto first_two() {
    return std::vector{3, 5, 7}
        | std::views::take(2);
}

int main() {
    auto xs = first_two();
    assert(*xs.begin() == 3);
    auto pos = std::ranges::find(xs, 5);
    assert(pos != xs.end() && *pos == 5);
}
```
#gap
The temporary vector is moved into an owning view. If you instead named a local vector `v` and returned `v | std::views::take(2)`, the pipeline would borrow the dead local.
#gap
#note("A useful diagnostic.")[`std::ranges::find(std::vector{3}, 3)` returns `std::ranges::dangling`, not an iterator. The temporary owner is going away. The library can’t diagnose a view you already left dangling.]

// 05 · Classes & ownership
#card(43, "Group related data", [An aggregate lets clients initialize its members directly. Use one when the fields can vary independently.])
```cpp
#include <cassert>

struct Point {
    double x{};
    double y{};
    void shift(double dx) {
        x += dx;
    }
};

int main() {
    Point p{.x = 2, .y = 3};
    Point q{.y = 5};
    p.shift(q.y);
    assert(p.x == 7 && q.x == 0);
}
```
#gap
Designated initializers name members in declaration order. You can skip fields but can’t reorder them. Here `q.x` uses its default member initializer. A member function like `shift` doesn’t by itself prevent aggregate initialization.
#gap
#note("Convention.")[`struct` defaults to public access and inheritance, `class` to private. Both support methods, constructors and private data. Prefer private state when only some combinations are valid.]

#card(44, "Build a valid object", [The constructor’s colon starts a list of member initializers. Build a level that can’t exceed its limit.])
```cpp
#include <algorithm>
#include <cassert>

class Level {
    unsigned limit_;
    unsigned value_;
public:
    explicit Level(unsigned n,
                   unsigned cap = 10)
        : limit_(cap),
          value_(std::min(n, limit_)) {}
    auto get() const { return value_; }
};

int main() {
    Level volume{14};
    assert(volume.get() == 10);
}
```
#gap
#strip([`limit_` \ 10], [`value_` \ 10], [Body \ `{}`])
Bases come first, then members in declaration order. The order after the colon can’t change that. `limit_` must exist before `value_` reads it.
#gap
#note("Explicit.")[`Level volume{14};` works, but `Level volume = 14;` cannot silently convert an integer. `public:` marks the client-facing operations.]

#card(45, "Read method qualifiers", [Look after `)`. Which object may call the method? What does the call promise?])
```cpp
#include <cassert>

class Box {
    int n_{};
public:
    int get() const noexcept {
        return this->n_;
    }
    int& value() & { return n_; }
    static Box empty() { return {}; }
};

int main() {
    Box b = Box::empty();
    b.value() = 9;
    const Box c = b;
    assert(c.get() == 9);
}
```
#gap
#keys(
  ([`this`], [Pointer to the current object. `Box::empty()` is static: it needs no object and has no `this`.]),
  ([`const`], [Can call on a const object. No writes through `this` to ordinary fields.]),
  ([`noexcept`], [If an exception escapes, the program terminates.]),
  ([`value() &`], [Needs a mutable lvalue box. `int&` permits assignment. `Box{}.value()` is rejected. A trailing `&&` would require an rvalue.]),
)

#card(46, "Operators are functions", [Look for `operator` when a class participates in a comparison, stream expression or arithmetic.])
```cpp
#include <compare>
#include <iostream>

struct Date {
    int year, month, day;
    auto operator<=>(const Date&) const
        = default;

    friend std::ostream& operator<<(
        std::ostream& s, const Date& d) {
        return s << d.year << '/'
            << d.month << '/' << d.day;
    }
};
int main() {
    Date a{2025, 12, 31}, b{2026, 1, 1};
    if (a < b) std::cout << b << '\n';
}
```
#gap
#result("2026/1/1")
The defaulted three-way comparison checks members in declaration order, stopping at the first difference. Here it also supplies equality. The compiler can use `<=>` to implement `<`.
#gap
#note("Friend.")[This `operator<<` is a nonmember with access to private fields. Returning the same stream by reference allows the next insertion. See lookup on #ref(78).]

#card(47, "Cleanup follows scope", [*RAII*: resource acquisition is initialization. The destructor releases the acquired resource.])
```cpp
#include <iostream>

struct Trace {
    char id;
    ~Trace() { std::cout << id; }
};
void work(bool skip) {
    Trace a{'A'};
    {
        Trace b{'B'};
        if (skip) return;
    }
    std::cout << '!';
}

int main() { work(true); }
```
#gap
#result("BA")
#strip([Build A], [Build B], [End B], [End A])
`~Trace` runs at destruction. Locals are destroyed in reverse construction order on scope exit, including during exception unwinding. Pass `false` and you get `B!A`.
#gap
#note("Real resources.")[A vector releases storage, a file stream closes a file, and a lock guard unlocks a mutex. An apparently unused local may be essential.]

#card(48, "Give ownership away", [Prefer a value. For a separately allocated object with one owner, consider `std::unique_ptr`.])
```cpp
#include <cassert>
#include <memory>
#include <utility>

struct Job { int id; };

int run(std::unique_ptr<Job> job) {
    return job ? job->id : -1;
}

int main() {
    auto p = std::make_unique<Job>(7);
    Job* observer = p.get();
    auto q = std::move(p);
    assert(!p && observer == q.get());
    int id = run(std::move(q));
    assert(!q && id == 7);
}
```
#gap
#strip([`p` \ owns], [`q` \ owns], [`job` \ owns], [After call \ gone])
Moving the handle leaves the source empty but doesn’t move the `Job`. After the final call statement, `observer` dangles. `get()` never transferred ownership.
#gap
#note("Old code.")[Pair `new T` with `delete`, `new T[n]` with `delete[]`. Prefer `make_unique` or a vector for automatic cleanup.]

#card(49, "Copy, move, destroy", [*Rule of zero:* let members define how an object copies, moves and cleans up. No custom special member functions needed.])
```cpp
#include <cassert>
#include <concepts>
#include <memory>
#include <utility>
#include <vector>

struct Image { std::vector<int> data; };
struct Token { std::unique_ptr<int> p; };

int main() {
    Image a{{1, 2}};
    Image b = a;
    b.data[0] = 7;
    assert(a.data[0] == 1);
    static_assert(!std::copyable<Token>);
    Token x{std::make_unique<int>(4)};
    Token y = std::move(x);
    assert(*y.p == 4);
}
```
#gap
The vector gives `Image` an independent copy. The unique pointer makes `Token` move-only. `Image b = a;` constructs; `b = a;` would assign to an existing object.
#gap
#note("Rule of five.")[A user-declared destructor suppresses implicit moves. Review both constructors and both assignments for copy and move. `= default` requests the compiler’s version; `= delete` forbids an operation.]

#card(50, "Share only if necessary", [The last `shared_ptr` owner releases the object. A `weak_ptr` observes without keeping it alive.])
```cpp
#include <cassert>
#include <memory>

struct Node {
    std::shared_ptr<Node> child;
    std::weak_ptr<Node> parent;
};

int main() {
    auto root = std::make_shared<Node>();
    auto leaf = std::make_shared<Node>();
    root->child = leaf;
    leaf->parent = root;
    if (auto p = leaf->parent.lock())
        assert(p == root);
    root.reset();
    assert(leaf->parent.expired());
}
```
#gap
#strip([Root → leaf \ owning], [Leaf → root \ observing])
`lock()` returns a strong owner or an empty pointer if expired. `p` dies before `reset()` drops the last owner of the root. Two owning edges would keep the cycle alive.
#gap
#note("Cost.")[Reference counting can introduce contention. It doesn’t protect the data. Borrow by reference if the callee doesn’t need to extend lifetime.]

#card(51, "Follow virtual dispatch", [`Square` publicly inherits `Shape`. A virtual call through a base pointer or reference selects the implementation by runtime type.])
```cpp
#include <cassert>
#include <memory>

struct Shape {
    virtual int area() const = 0;
    virtual ~Shape() = default;
};
struct Square final : Shape {
    int side{3};
    int area() const override {
        return side * side;
    }
};

int main() {
    std::unique_ptr<Shape> p =
        std::make_unique<Square>();
    assert(p->area() == 9);
}
```
#gap
#keys(
  ([`= 0`], [Pure virtual function. `Shape` is abstract: no standalone instance.]),
  ([`override`], [The compiler checks that a base virtual is really overridden.]),
  ([`final`], [Here, no further derivation.]),
  ([`virtual ~`], [Ensures deleting through this base pointer also runs the derived destructor.]),
)

#card(52, "Hiding versus overriding", [A derived declaration can hide *all* base overloads of the same name. `using` restores them to the candidate set.])
```cpp
#include <cassert>

struct Base {
    virtual ~Base() = default;
    virtual int id() const { return 1; }
    int tag(int) const { return 3; }
};
struct Child : public Base {
    using Base::tag;
    int tag(double) const { return 4; }
    int id() const override { return 2; }
};
int main() {
    Child c;
    Base copy = c;
    const Base& ref = c;
    assert(copy.id() == 1);
    assert(ref.id() == 2);
    assert(c.tag(0) == 3);
}
```
#gap
`copy` is a new `Base`. Copying just the base part is *slicing*. `ref` still names the `Child`, so the virtual call finds `Child::id`.
#gap
#note("Predict.")[Remove `using Base::tag;`. Lookup now finds only `Child::tag(double)`: the integer converts and the last result becomes 4. No virtual dispatch is involved in that choice.]

// 06 · Errors & boundaries
#card(53, "A value may be absent", [Use `std::optional<T>` when “nothing” is a normal result and callers don’t need a reason.])
```cpp
#include <cassert>
#include <optional>
#include <span>

std::optional<int> first_even(
    std::span<const int> xs) {
    for (int n : xs)
        if (n % 2 == 0) return n;
    return std::nullopt;
}

int main() {
    int a[]{3, 0, 4};
    auto n = first_even(a);
    assert(n && *n == 0);
    n.reset();
    assert(n.value_or(-1) == -1);
}
```
#gap
`if (n)` tests for a value, not for a nonzero integer. `reset` destroys the contained value. `nullopt` denotes absence.
#gap
#keys(
  ([`*n`, `n->`], [Require a value. Check first.]),
  ([`n.value()`], [Throws `bad_optional_access` if empty.]),
  ([`n.value_or(x)`], [Returns a value or fallback. `x` is evaluated even on success.]),
)

#card(54, "Return a reason", [C++23 `std::expected<T, E>` holds a successful `T` or an error `E`.])
```cpp
#include <cassert>
#include <expected>

enum class Error { zero, too_big };
using Port =
    std::expected<unsigned, Error>;

[[nodiscard]] Port check(unsigned n) {
    using enum Error;
    if (!n) return std::unexpected(zero);
    if (n > 65535)
        return std::unexpected(too_big);
    return n;
}

int main() {
    auto n = check(0);
    assert(!n);
    assert(n.error() == Error::zero);
    assert(check(443).value() == 443);
}
```
#gap
`Port` is a type alias. `std::unexpected` selects the error. `if (n)` tests success. `[[nodiscard]]` asks for a warning if a result is ignored.
#gap
#note("Contract.")[`*n` requires success; `n.error()` requires failure. `value()` throws on failure. No success payload? Use `std::expected<void, Error>`.]

#card(55, "Parse all the digits", [`std::from_chars` reports both where it stopped and whether conversion succeeded. Check both.])
```cpp
#include <cassert>
#include <charconv>
#include <optional>
#include <string_view>
#include <system_error>

std::optional<int> parse(
    std::string_view s) {
    if (s.empty()) return std::nullopt;
    auto end = s.data() + s.size();
    int n{};
    auto [p, ec] = std::from_chars(
        s.data(), end, n);
    if (ec != std::errc{} || p != end)
        return std::nullopt;
    return n;
}
int main() {
    assert(parse("42") == 42);
    assert(!parse("42x"));
    assert(!parse(" 42"));
}
```
#gap
The pointer pair is a half-open range. For `"42x"`, `ec == std::errc{}` (no error) but `p` points at `x`. Integer parsing doesn’t skip whitespace. Overflow reports `result_out_of_range`.

#card(56, "Chain fallible steps", [C++23 adds chaining to `optional` and introduces `expected`. A failure skips later success steps.])
```cpp
#include <cassert>
#include <expected>

using Result = std::expected<int, int>;
Result half(int n) {
    if (n % 2) return std::unexpected(n);
    return n / 2;
}
int inc(int i) { return i + 1; }

int main() {
    auto x = half(12).and_then(half)
                     .transform(inc);
    auto y = half(10).and_then(half)
                     .transform(inc);
    assert(x && *x == 4);
    assert(!y && y.error() == 5);
}
```
#gap
#strip([Success \ 12 → 6 → 3 → 4], [Failure \ 10 → 5 → error 5])
`and_then` passes the value to `half`, which returns another `expected` with the same error type. `transform` wraps a plain value. The error 5 skips `inc`.
#gap
#note("On failure.")[`or_else` returns a replacement result with the same value type. `transform_error` translates an `expected` error.]

#card(57, "Trace an exception", [A throw unwinds scopes on the way to a matching handler. What happens to `g`?])
```cpp
#include <cassert>
#include <exception>
#include <stdexcept>

struct Guard {
    bool& closed;
    ~Guard() { closed = true; }
};

int main() {
    bool done{};
    try {
        Guard g{done};
        throw std::invalid_argument(
            "negative count");
    } catch (const std::exception& e) {
        assert(done);
        assert(*e.what() == 'n');
    }
}
```
#gap
Unwinding destroys `g`, setting `done`. `what()` gives the message. Catch by const reference to avoid slicing. Put specific handlers first. `throw;` inside a handler rethrows the original exception.
#gap
#note("Boundary.")[An exception escaping `noexcept` terminates the program. Keep destructors non-throwing.]

#card(58, "One of several types", [A `std::variant` tracks its active alternative. Use an enum for labels; a variant can carry different payloads.])
```cpp
#include <cassert>
#include <string>
#include <variant>

int main() {
    using Cell =
        std::variant<int, std::string>;
    Cell c = 42;
    if (auto p = std::get_if<int>(&c))
        assert(*p == 42);

    c = std::string{"OK"};
    assert(!std::get_if<int>(&c));
    auto size = std::visit(
        [](const auto& x) {
            return sizeof(x);
        }, c);
    assert(size == sizeof(std::string));
}
```
#gap
`get_if` returns null on mismatch. `std::get<int>(c)` would now throw `bad_variant_access`. This `visit` needs the same result type and value category for each alternative (#ref(118)).
#gap
#note("Predict.")[Does storing `"longer"` change the result? No. `sizeof` measures the string object, not the character storage it may own. See #ref(77).]

#card(59, "Read a file defensively", [Separate opening, reading and end of file. This example tries to read its own source; it also handles a missing source file.])
```cpp
#include <filesystem>
#include <fstream>
#include <string>

int main() {
    namespace fs = std::filesystem;
    fs::path path{__FILE__};
    std::ifstream in{path};
    if (!in) return 1;

    std::string line;
    while (std::getline(in, line)) {
        if (line.starts_with("#include"))
            return 0;
    }
    if (in.bad() || !in.eof()) return 2;
    return 3;
}
```
#gap
#keys(
  ([`__FILE__`], [Source name from the preprocessor. Run beside the file if it’s relative.]),
  ([`0` / `1`], [Found an include / couldn’t open.]),
  ([`2` / `3`], [Read failed / reached EOF without a match.]),
)
#gap
#note("Paths.")[`fs::path{"data"} / "ids.txt"` joins components. Filesystem operations such as `file_size` have throwing and `std::error_code` overloads. Check the operation itself; files can change.]

#card(60, "Decode a bit mask", [Independent flags occupy different bits. Use unsigned values. Parenthesize bit tests before comparing.])
```cpp
#include <cassert>
#include <utility>

enum class Mode : unsigned {
    read = 1u << 0, write = 1u << 1,
    run = 1u << 2
};

int main() {
    using enum Mode;
    auto f = std::to_underlying(read)
           | std::to_underlying(write);
    assert((f & 1u) != 0);
    f &= ~2u;
    f ^= std::to_underlying(run);
    assert(f == 0b101);
}
```
#gap
#strip([Set bits \ `011`], [Clear write \ `001`], [Toggle run \ `101`])
C++23 `to_underlying` yields the enum’s underlying integer. `|` combines, `&` masks, `~` complements, `^` toggles. `0b101`, `0x5` and `5` are equal.
#gap
#note("Shift counts.")[`1u << n` shifts a one left by `n` places. The count must be nonnegative and below the promoted left operand’s bit width.]

#card(61, "Check the right thing", [Use an ordinary branch for bad input. Reserve assertions for assumptions whose failure indicates a bug.])
```cpp
#include <cassert>
#include <cmath>
#include <optional>

[[nodiscard]]
std::optional<double> root(double x) {
    if (!(x >= 0)) return std::nullopt;
    auto y = std::sqrt(x);
    assert(y >= 0);
    return y;
}

int main() {
    auto a = root(9);
    if (!a || *a != 3) return 1;
    return root(-1).has_value() ? 2 : 0;
}
```
#gap
`!(x >= 0)` also rejects an unordered NaN on systems that support it. The output check in `main` still runs with `-DNDEBUG`, which disables `assert`.
#gap
#note("Never hide work.")[Don’t write `assert(save());` if saving must happen. Call `save()` separately and handle failure. `static_assert` instead checks a constant expression while compiling.]

#card(62, "Check before overflow", [Unsigned arithmetic wraps modulo a power of two. Signed integer overflow is undefined behavior. Check before adding.])
```cpp
#include <cassert>
#include <limits>
#include <optional>
#include <utility>

using U = unsigned;
constexpr U max_u =
    std::numeric_limits<U>::max();

std::optional<U> add(U a, U b) {
    if (b > max_u - a)
        return std::nullopt;
    return a + b;
}

int main() {
    assert(add(max_u - 2, 2) == max_u);
    assert(!add(max_u, 1));
    assert(!std::in_range<U>(-1));
}
```
#gap
`max_u - a` is the remaining headroom. For unsigned multiplication check `a != 0 && b > max_u / a` before multiplying. `in_range` asks if an integer conversion can preserve the value.
#gap
#note("Read the type.")[`long long z = i * j;` still multiplies two `int`s first. Widen an operand first and ensure the result fits even in the wider type.]

// 07 · Generic code
#card(63, "Substitute a type", [Pick a call site and replace each template parameter with its deduced type. Then read the ordinary function left behind.])
```cpp
#include <cassert>
#include <string>

template<class T>
T twice(T x) { return x + x; }

auto add(auto a, auto b) {
    return a + b;
}

int main() {
    assert(twice(3) == 6);
    auto s = twice(std::string{"ha"});
    assert(s == "haha");
    assert(twice<double>(3) == 6.0);
    assert(add(1, 2.5) == 3.5);
}
```
#gap
#keys(
  ([`class T`], [Here `typename T` means the same. `T` need not be a class.]),
  ([`twice<double>`], [Choose `T` explicitly; convert the argument.]),
  ([`auto` inputs], [Each introduces an independent type parameter. Two `T` inputs would require consistent deduction.]),
)
#gap
#note("Why not")[`twice("ha")`? The literal decays to a pointer here. Two pointers can’t be added. `std::string` supplies concatenation.]

#card(64, "Types inside types", [A template can take types and values. Each specialization is its own type.])
```cpp
#include <array>
#include <cassert>
#include <cstddef>
#include <utility>

template<class T, std::size_t N>
struct Row {
    using value_type = T;
    std::array<T, N> cells{};
};

int main() {
    using Triple = Row<int, 3>;
    Triple t;
    Triple::value_type n = t.cells[0];
    std::pair p{n, 2.5};
    assert(p.first == 0);
}
```
#gap
#strip([`T` \ int], [`N` \ 3], [`cells` \ 0, 0, 0])
`using` creates an alias. `Triple::value_type` is the nested alias `int`. The `::` selects a name belonging to a type, just as `std::` selects one from a namespace.
#gap
#note("CTAD.")[Class template argument deduction gives `p` type `std::pair<int, double>` from the arguments.]

#card(65, "Filter the overloads", [A concept names a requirement. Constraints decide which overloads may participate before a body is instantiated.])
```cpp
#include <concepts>

template<std::integral T>
constexpr bool even(T x) {
    return x % 2 == 0;
}

constexpr auto half(
    std::floating_point auto x) {
    return x / 2;
}

int main() {
    static_assert(even(4));
    static_assert(half(3.0) == 1.5);
    static_assert(!std::integral<float>);
}
```
#gap
#keys(
  ([`integral`], [Includes built-in integer types, even `bool`.]),
  ([`floating_point`], [Matches `float`, `double` and other floating-point types.]),
  ([`static_assert`], [Requires a true constant expression. No runtime test.]),
)
#gap
#note("Decode.")[The first constraint could also be written `template<class T> requires std::integral<T>` before the function. `even(4.0)` fails that constraint even though the value is whole.]

#card(66, "Read a requires block", [In a requires-expression, read each line as a question about a hypothetical value. No element is accessed.])
```cpp
#include <concepts>
#include <cstddef>
#include <vector>

template<class T>
concept Sized = requires(const T& x) {
    typename T::value_type;
    { x.size() } ->
        std::convertible_to<std::size_t>;
};

template<class T> requires Sized<T>
auto length(const T& x) {
    return x.size();
}

int main() {
    static_assert(!Sized<int>);
    std::vector<int> v;
    return length(v) == 0 ? 0 : 1;
}
```
#gap
Check for a nested type, then a `size()` result convertible to `std::size_t`. The arrow constrains; it doesn’t cast.
#gap
#note("Two jobs.")[`requires(condition)` as a clause constrains a declaration. `requires(parameters) { … }` produces a boolean. You can meet both in `requires requires …`.]

#card(67, "Decode old constraints", [In older code, a requirement may hide inside a return type. Start with the boolean test.])
```cpp
#include <cassert>
#include <type_traits>

template<class T>
std::enable_if_t<
    std::is_integral_v<T>, T>
twice(T n) { return n + n; }

int main() {
    using X = const int&;
    using Y = std::remove_cvref_t<X>;
    static_assert(
        std::is_same_v<Y, int>);
    assert(twice(5) == 10);
}
```
#gap
When the test is true, `enable_if_t` gives `T`. Otherwise this substitution removes the candidate. *SFINAE* means “substitution failure is not an error.” Ordinary errors inside the body generally still fail compilation.
#gap
#keys(
  ([`_t` / `_v`], [Usually nested `::type` / `::value` in shorthand.]),
  ([`cvref`], [Const, volatile and reference qualifiers.]),
)
#gap
#note("Modern form.")[Put `template<std::integral T>` above `T twice(T n)` and include `<concepts>`.]

#card(68, "When does it run?", [A `constexpr` function *can* run during compilation. Ordinary calls to a `consteval` function must be constant expressions.])
```cpp
#include <string>

constexpr int twice(int n) {
    return 2 * n;
}
consteval int limit() { return 12; }

auto text(const auto& x) {
    if constexpr (requires { x.str(); })
        return x.str();
    else
        return std::to_string(x);
}

int main() {
    static_assert(twice(6) == limit());
    int n{7};
    auto s = text(twice(n));
    return s == "14" ? 0 : 1;
}
```
#gap
The assertion requires constant evaluation. The call with `n` doesn’t. C++23 `if consteval` tests for constant evaluation, not compiler optimization.
#gap
#note("Branch selection.")[For `int`, the test for `x.str()` fails. `if constexpr` discards that branch when instantiating `text`. Ordinary `if` needs both to compile.]

#card(69, "What decltype keeps", [`decltype` inspects a type without evaluating the expression. Parentheses can change the answer.])
```cpp
#include <cassert>
#include <vector>

decltype(auto) first(auto& v) {
    return v.at(0);
}

int main() {
    int n{5};
    decltype(n) copy = n;
    decltype((n)) alias = n;
    ++alias;
    assert(n == 6 && copy == 5);

    std::vector<int> v{2};
    first(v) = 9;
    assert(v[0] == 9);
}
```
#gap
An unparenthesized name or member access such as `p.x` gives the declared type. For other expressions of type `T`: lvalue `(n)` gives `T&`, xvalue `std::move(n)` gives `T&&`, prvalue `5` gives `T`.
#gap
#note("At a return.")[`decltype(auto)` keeps the reference from `at`; plain `auto` would copy. With `decltype(auto)`, `return (local);` can dangle where `return local;` gives a value.]

#card(70, "Forward an argument", [A deduced `T&&` can be a forwarding reference. The parameter’s *name* is always an lvalue expression here.])
```cpp
#include <cassert>
#include <utility>

int pick(const int&) { return 1; }
int pick(int&&)      { return 2; }

template<class T>
int relay(T&& x) {
    return pick(std::forward<T>(x));
}

int main() {
    int n{7};
    assert(relay(n) == 1);
    assert(relay(7) == 2);
}
```
#gap
#keys(
  ([`relay(n)`], [`T` is `int&`. Applying `&&` to `int&` collapses to `int&`. A single `&` wins.]),
  ([`relay(7)`], [`T` is `int`. Parameter type `int&&`. Forwarding restores an rvalue.]),
)
`pick(x)` would select 1 both times. `pick(std::move(x))` would select 2 both times for these inputs.
#gap
#note("When to use it.")[Forward in a generic wrapper. `int&&` is fixed, not forwarding. Neither is `const T&&`. Prefer simpler value or reference inputs for ordinary functions.]

#card(71, "Read the dots", [A parameter pack carries zero or more arguments. `...` may declare, expand or fold a pack.])
```cpp
#include <cassert>
#include <string>
#include <utility>

template<class... Ts>
auto sum(Ts... xs) {
    return (0 + ... + xs);
}
template<class T, class... Args>
T make(Args&&... xs) {
    return T(std::forward<Args>(xs)...);
}
int main() {
    assert(sum(2, 3, 4) == 9);
    assert(sum() == 0);
    auto s = make<std::string>(3, 'x');
    assert(s == "xxx");
}
```
#gap
#strip([0 + 2 \ 2], [2 + 3 \ 5], [5 + 4 \ 9])
The fold groups additions to the left. The seed handles an empty pack. `sizeof...(xs)` gives the number of arguments at compile time.
#gap
#note("Expansion.")[Each argument in `xs` is forwarded with its own type in `Args`. The string constructor gets a count and a character.]

#card(72, "An explicit this", [C++23 lets a member name its object parameter. One definition can serve both mutable and const objects.])
```cpp
#include <cassert>
#include <concepts>

struct Box {
    int n{};
    auto& value(this auto& self) {
        return self.n;
    }
};

int main() {
    Box b;
    b.value() = 7;
    const Box& c = b;
    using R = decltype(c.value());
    static_assert(
        std::same_as<R, const int&>);
    assert(c.value() == 7);
}
```
#gap
#strip([`b.value()` \ `int&`], [`c.value()` \ `const int&`])
`self` is deduced from the object before the dot. Use `self.n` inside the function; there is no implicit `this`.
#gap
#note("Lifetime.")[`this auto&` rejects `Box{}.value()`, so callers can’t borrow from that temporary.]

// 08 · Reading unfamiliar code
#card(73, "Untangle a declarator", [Start at the name, respect parentheses, then read outward. Introduce a `using` alias if the shape is hard to hold in your head.])
```cpp
#include <cassert>

int inc(int x) { return x + 1; }
int neg(int x) { return -x; }

int main() {
    int (*f)(int) = &inc;
    assert(f(3) == 4);

    using Fn = int (*)(int);
    Fn ops[]{inc, neg};
    assert(ops[1](3) == -3);

    int a[]{4, 5, 6};
    int (&row)[3] = a;
    assert(row[2] == 6);
}
```
#gap
#keys(
  ([`(*f)`], [`f` is a pointer. The following `(int)` makes its target a function returning `int`.]),
  ([`Fn ops[]`], [Array of function pointers. Older spelling: `int (*ops[])(int)`.]),
  ([`(&row)[3]`], [Reference to an array of three integers. Its bound is preserved.]),
)
#gap
#note("Contrast.")[`int* f(int);` declares a function returning a pointer. `typedef int (*Fn)(int);` is the older alias syntax.]

#card(74, "Choose a callback type", [Will you store different callable types together or just call one now?])
```cpp
#include <cassert>
#include <functional>
#include <memory>

int call(const auto& f, int x) {
    return std::invoke(f, x);
}

int main() {
    int by{3};
    std::function<int(int)> add =
        [by](int x) { return x + by; };
    assert(call(add, 4) == 7);

    std::move_only_function<int()> get =
        [p = std::make_unique<int>(8)] {
            return *p;
        };
    assert(get && get() == 8);
}
```
#gap
`int(int)` means one `int` in, one out. `std::function` hides the callable type but needs a copyable target. C++23 `move_only_function` accepts this lambda that owns `p`.
#gap
#note("Choice.")[Prefer templates for immediate calls. Calling an empty `std::function` throws. Calling an empty `move_only_function` is undefined.]

#card(75, "Wrap a C resource", [A legacy pointer might own its target. Find the matching release function before deciding how to represent it.])
```cpp
#include <cassert>
#include <cstdlib>
#include <cstring>
#include <memory>

int main() {
    auto release = [](void* p) noexcept {
        std::free(p);
    };
    using Block = std::unique_ptr<
        void, decltype(release)>;
    Block mem{std::malloc(4), release};
    if (!mem) return 1;
    std::memcpy(mem.get(), "cat", 4);
    assert(std::memcmp(
        mem.get(), "cat", 4) == 0);
}
```
#gap
`malloc` returns a `void*` to storage or null. `memcpy` copies four bytes including the terminator; `memcmp` returns zero for equal bytes. The second template argument names the deleter’s type. Destruction calls `free`, not `delete`.
#gap
#note("At a C boundary.")[`extern "C"` requests C language linkage. It doesn’t specify ownership. For new text use `std::string`.]

#card(76, "Read the cast", [A named cast tells you what conversion the author requested. Ask what the compiler checks and what the caller must prove.])
```cpp
#include <cassert>

struct Base { virtual ~Base() {} };
struct Info : Base { int id{7}; };

int id(Base& b) {
    if (auto p = dynamic_cast<Info*>(&b))
        return p->id;
    return -1;
}

int main() {
    Info x;
    Base y;
    assert(id(x) == 7 && id(y) == -1);
    assert(static_cast<int>(3.75) == 3);
}
```
#gap
#keys(
  ([`dynamic_cast`], [Checked downcast of a polymorphic object. Failure gives null, or `bad_cast` for references.]),
  ([`static_cast`], [Explicit conversion. A base-to-derived downcast with it lacks that runtime check.]),
  ([`const_cast`], [Can remove const access restrictions. Writing an originally const object is still undefined.]),
)
#gap
#note("Legacy.")[Prefer a named cast to `(int)x`. A C-style cast can hide several conversions.]

#card(77, "Inspect the bytes", [Object size includes padding. Alignment restricts the addresses at which an object may be placed. Neither defines a portable file format.])
```cpp
#include <cassert>
#include <cstddef>
#include <span>

struct Row { char tag; int n; };

int main() {
    Row rows[]{{'x', 7}, {'y', 9}};
    auto bytes = std::as_bytes(
        std::span{rows});
    assert(bytes.size() == sizeof rows);
    static_assert(sizeof(Row) >=
        sizeof(char) + sizeof(int));
    static_assert(alignof(Row) >=
        alignof(int));
}
```
#gap
`sizeof rows` counts storage for both objects. `as_bytes` borrows the representation as a span of const bytes. Padding, integer widths and byte order can differ between machines.
#gap
#note("Low-level code.")[`reinterpret_cast` doesn’t create objects or make arbitrary typed access valid. `std::bit_cast` in `<bit>` copies bits between same-size trivially copyable types; the result must have a valid representation.]

#card(78, "Why does swap work?", [Unqualified calls may search namespaces associated with argument types. This is *argument-dependent lookup* (ADL).])
```cpp
#include <cassert>
#include <utility>

namespace app {
    struct Token {
        int id;
        friend void swap(Token& a,
                         Token& b) {
            std::swap(a.id, b.id);
        }
    };
}

int main() {
    app::Token x{2}, y{7};
    using std::swap;
    swap(x, y);
    assert(x.id == 7 && y.id == 2);
}
```
#gap
`using std::swap;` supplies a fallback. ADL finds the nonmember friend via `app::Token`. With equally good conversions this nontemplate beats the standard template.
#gap
#note("Modern.")[`std::ranges::swap(x, y)` considers ADL customizations. A direct `std::swap(x, y)` is qualified and skips ADL.]

#card(79, "A pointer to a member", [`&Row::id` identifies a member, not a particular object’s address. Supply an object when using it.])
```cpp
#include <cassert>
#include <functional>

struct Row {
    int id;
    int plus(int n) const {
        return id + n;
    }
};

int main() {
    Row r{7};
    Row* p = &r;
    int Row::*field = &Row::id;
    auto fn = &Row::plus;
    assert(r.*field == 7);
    assert(p->*field == 7);
    assert((r.*fn)(3) == 10);
    assert(std::invoke(fn, r, 3) == 10);
}
```
#gap
`.*` uses an object, `->*` a pointer. Parenthesize the bound member function before calling it. `std::invoke` handles both ordinary callables and member pointers.
#gap
#note("Connection.")[The projection in `std::ranges::sort(rows, {}, &Row::id)` uses the same mechanism to extract the integer from each row. See #ref(35).]

#card(80, "Know which file owns it", [Each preprocessed source file forms a translation unit. Several may include the same header.])
```cpp
#include <cassert>

// Normally in a guarded header:
namespace cfg {
    inline constexpr int limit = 8;
    extern int count;
    int remaining();
}

// Normally in one .cpp:
int cfg::count = 3;
int cfg::remaining() {
    return limit - count;
}

int main() {
    assert(cfg::remaining() == 5);
}
```
#gap
`extern` declares `count`; its definition supplies storage. `inline` allows matching definitions across units under the one-definition rule. It doesn’t force inlining. Namespace-scope `static` keeps a function local to its unit.
#gap
#note("Headers.")[An include guard or widely supported `#pragma once` avoids repeated inclusion in a unit. Templates usually live in headers so callers can instantiate them.]

#card(81, "The second template", [In generic code the parser sometimes needs help deciding what a nested name means.])
```cpp
#include <cassert>

struct Source {
    using value_type = int;
    template<class T>
    T read() const { return T{7}; }
};

template<class S>
auto fetch(const S& s) {
    using V = typename S::value_type;
    return s.template read<V>();
}

int main() {
    assert(fetch(Source{}) == 7);
}
```
#gap
#keys(
  ([`typename`], [Marks a dependent qualified name as a type. Some contexts, including this alias, already imply a type.]),
  ([`.template`], [Tells the parser that `<` starts template arguments rather than a less-than comparison.]),
)
#gap
#note("Substitute.")[Here `S` is `Source`, so `V` is `int`. The last line calls `read<int>()`. The same disambiguator can follow `->` or `::` in dependent code.]

#card(82, "Recognize CRTP", [In `struct D : Base<D>`, the derived type passes itself to its base template. This is the *curiously recurring template pattern*.])
```cpp
#include <cassert>

template<class D>
struct Twice {
    int doubled() const {
        auto& self =
            static_cast<const D&>(*this);
        return self.value() * 2;
    }
};

struct Score : Twice<Score> {
    int value() const { return 7; }
};

int main() {
    Score s;
    assert(s.doubled() == 14);
}
```
#gap
`Score` inherits `doubled`. Substitute `Score` for `D`: the base casts its own subobject back to the enclosing `Score`. The call to `value` is selected at compile time.
#gap
#note("Precondition.")[The cast relies on being part of a suitable derived object. Don’t call it on a standalone `Twice<Score>`. In new code a free function or explicit object member (#ref(72)) may avoid this cast.]

// 09 · Time & concurrency
#card(83, "Make time explicit", [A duration is a length of time. A time point is a position on one particular clock’s timeline.])
```cpp
#include <cassert>
#include <chrono>

namespace ch = std::chrono;
using namespace std::chrono_literals;

int main() {
    auto delay = 1s + 250ms;
    auto start = ch::steady_clock::now();
    auto deadline = start + delay;
    auto whole =
        ch::duration_cast<ch::seconds>(
            delay);
    ch::duration<double> secs = delay;
    assert(deadline - start == 1250ms);
    assert(whole.count() == 1);
    assert(secs.count() == 1.25);
}
```
#gap
#keys(
  ([`steady_clock`], [Monotonic. Good for elapsed time and timeouts.]),
  ([`system_clock`], [Wall time, subject to adjustment. Good for timestamps.]),
  ([`duration_cast`], [Conversion to integral seconds here truncates toward zero.]),
)
#gap
#note("Unit check.")[`count()` strips the unit. Keep durations typed in your API and convert at the boundary. A narrow `using` for literals is preferable to importing all of `std`.]

#card(84, "Who joins the thread?", [`std::jthread` starts work here. Joining means waiting for the thread to finish. Which line waits?])
```cpp
#include <cassert>
#include <thread>

int main() {
    int result{};
    {
        std::jthread worker{[&result] {
            result = 6 * 7;
        }};
        // Independent work can go here.
    }
    assert(result == 42);
}
```
#gap
#strip([Start], [Write], [Join ends], [Read])
At the inner `}`, the `jthread` destructor requests stop and joins. This worker ignores stop. Joining orders the write before the read. Without that ordering, a read and a write to the same ordinary `int` from different threads would race: undefined behavior.
#gap
#note("In older code.")[Destroying a joinable `std::thread` terminates the program even if its work finished. Look for `join()` or a joining wrapper. Captured references must stay valid through the last access.]

#card(85, "Guard an invariant", [A mutex lets only one thread at a time enter a protected region. Guard reads as well as writes.])
```cpp
#include <cassert>
#include <mutex>
#include <thread>
class Counter {
    mutable std::mutex m_;
    int n_{};
public:
    void add() {
        std::lock_guard lock{m_};
        ++n_;
    }
    int get() const {
        std::lock_guard lock{m_};
        return n_;
    }
};
int main() {
    Counter c;
    std::jthread t{[&] { c.add(); }};
    c.add();
    t.join();
    assert(c.get() == 2);
}
```
#gap
`mutable` lets `get() const` lock. The guard unlocks on scope exit. Return a snapshot, not a reference that escapes the lock.
#gap
#note("Name the guard.")[`std::lock_guard{m_};` unlocks at the semicolon.]

#card(86, "One atomic operation", [Two atomic operations don’t automatically form one indivisible operation. A counter needs a read–modify–write.])
```cpp
#include <atomic>
#include <cassert>
#include <thread>

int main() {
    std::atomic<int> hits{};
    auto work = [&] {
        using enum std::memory_order;
        for (int i = 0; i < 1000; ++i)
            hits.fetch_add(1, relaxed);
    };
    {
        std::jthread a{work};
        std::jthread b{work};
    }
    assert(hits.load() == 2000);
}
```
#gap
*Bad:* `hits.store(hits.load() + 1);`
#strip([A reads \ 7], [B reads \ 7], [A stores \ 8], [B stores \ 8])
Two separate atomic operations can lose updates. Atomic `++hits` works. The scope joins both threads before the final load.
#gap
#note("Relaxed.")[Enough for this counter. It doesn’t publish other data (#ref(122)). `volatile` isn’t thread synchronization.]

#card(87, "Wait on a predicate", [A condition variable wakes waiters. Shared state tells them whether they can proceed.])
```cpp
#include <cassert>
#include <condition_variable>
#include <mutex>
#include <thread>

int main() {
    std::mutex m;
    std::condition_variable cv;
    int value{};
    std::jthread t{[&] {
        {
            std::lock_guard lock{m};
            value = 42;
        }
        cv.notify_one();
    }};
    std::unique_lock lock{m};
    cv.wait(lock, [&] {
        return value != 0;
    });
    assert(value == 42);
}
```
#gap
`unique_lock` permits unlocking and relocking. If the predicate is false, `wait` atomically unlocks and starts waiting. It relocks before checking again, even after a spurious wakeup.
#gap
#note("If the worker ran first?")[The predicate is already true. The caller won’t sleep. The state remembers the event, not the notification.]

#card(88, "Retrieve a future", [A `std::future<T>` is a handle to a result. Find the operation that waits for the result and the place that handles errors.])
```cpp
#include <cassert>
#include <future>

int main() {
    auto f = std::async(
        std::launch::async,
        [](int n) { return n * n; },
        12);
    auto g = std::async(
        std::launch::deferred,
        [] { return 21; });
    int a = f.get();
    int b = g.get();
    assert(a == 144 && b == 21);
}
```
#gap
#keys(
  ([`async`], [Run on a separate thread.]),
  ([`deferred`], [Run on the caller of the first non-timed wait or `get`.]),
  ([No policy], [Implementation chooses between those policies.]),
  ([`get()`], [Wait, return the value or rethrow the stored exception. Consumes this future.]),
)
#gap
#note("Hidden wait.")[Destroying the last future for an unfinished `std::async` thread can block. Keeping the handle matters if you want overlap.]

#card(89, "Stop is cooperative", [A `jthread` can pass a stop token to a worker. Requesting cancellation doesn’t interrupt arbitrary work.])
```cpp
#include <cassert>
#include <condition_variable>
#include <mutex>
#include <stop_token>
#include <thread>

int main() {
    std::mutex m;
    std::condition_variable_any cv;
    bool stopped{};
    auto wait = [&](std::stop_token s) {
        std::unique_lock lock{m};
        stopped = !cv.wait(lock, s,
            [] { return false; });
    };
    std::jthread t{wait};
    t.request_stop();
    t.join();
    assert(stopped);
}
```
#gap
This wait supports stop tokens. Since the predicate is always false, only cancellation ends the wait. It works even if stop was requested before the thread reached `wait`.
#gap
#note("Real queue.")[The predicate might test `!queue.empty()`. The return value reports whether the predicate holds. Don’t remove an item if the wait returned false.]

#card(90, "Recognize suspension", [A coroutine can suspend and resume. C++23 `std::generator` produces values on demand in the consuming thread.])
```cpp
#include <generator>
#include <iostream>

std::generator<int> down(int n) {
    while (n > 0) {
        co_yield n;
        --n;
    }
}

int main() {
    for (int x : down(3))
        std::cout << x;
}
```
#gap
#result("321")
#keys(
  ([`co_yield`], [Offer a value and suspend this generator until iteration resumes.]),
  ([`co_await`], [In other coroutine types, consult an awaitable. The call may suspend; no thread switch is implied.]),
  ([`co_return`], [Finish a coroutine, possibly providing a result.]),
)
#gap
#note("Lifetime.")[`n` lives in the coroutine state. A reference parameter would still borrow. A caller’s temporary may die before iteration.]

#card(91, "Initialize once", [Function-local statics initialize once on first use when dynamic initialization is needed. Concurrent callers wait for that initialization.])
```cpp
#include <cassert>
#include <string>
#include <thread>

const std::string& banner() {
    static const auto s =
        std::string(32, '*');
    return s;
}

int main() {
    const std::string* p{};
    std::jthread t{[&] {
        p = &banner();
    }};
    const auto& b = banner();
    t.join();
    assert(p == &b && b.size() == 32);
}
```
#gap
Both calls get the same object. It persists beyond the function call. The worker’s assignment to `p` is a separate operation: we still join before reading `p`.
#gap
#note("Limits.")[This guarantee covers initialization, not future mutation. Keep shared data immutable when possible. `std::call_once` with a shared `std::once_flag` is the explicit alternative for a one-time action.]

#card(92, "Acquire two locks", [Locking A then B in one thread and B then A in another risks deadlock. Acquire the group together.])
```cpp
#include <cassert>
#include <mutex>

struct Bin {
    std::mutex m;
    unsigned n{};
};
bool transfer(Bin& a, Bin& b) {
    if (&a == &b) return false;
    std::scoped_lock both{a.m, b.m};
    if (!a.n || b.n >= 10) return false;
    --a.n;
    ++b.n;
    return true;
}
int main() {
    Bin a, b;
    a.n = 1;
    bool ok = transfer(a, b);
    assert(ok && !a.n && b.n == 1);
}
```
#gap
The address check avoids locking one nonrecursive mutex twice. `scoped_lock` uses deadlock avoidance for the group. Early returns release both locks.
#gap
#note("Contract.")[Each bin holds at most 10. All concurrent users must honor its lock.]

// 10 · Practical performance
#card(93, "Avoid work first", [Find the highest score without sorting. Big O bounds how work grows with input size `n`, not elapsed seconds.])
```cpp
#include <algorithm>
#include <cassert>
#include <optional>
#include <span>

std::optional<int> peak(
    std::span<const int> xs) {
    if (xs.empty()) return std::nullopt;
    return std::ranges::max(xs);
}

int main() {
    int xs[]{-4, -2, -9};
    assert(peak(xs) == -2);
    assert(!peak({}));
}
```
#gap
#keys(
  ([`O(1)`], [Constant work, like reading `size()`.]),
  ([`O(log n)`], [Repeatedly halve a search space.]),
  ([`O(n)`], [This scan: exactly `n - 1` comparisons on nonempty input.]),
  ([`O(n log n)`], [Comparison bound for `std::sort`, which also rearranges the data.]),
)
#gap
#note("Need the winning object?")[For expensive objects, `max_element` returns an iterator rather than copying the winner. Check against the end and preserve the owner’s lifetime.]

#card(94, "Make copies visible", [Which loop copies an element on every pass? Count invocations of the copy constructor.])
```cpp
#include <cassert>

struct Item {
    inline static int copies{};
    int n{};
    Item() = default;
    Item(const Item& x) : n(x.n) {
        ++copies;
    }
};

int main() {
    Item xs[3];
    for (auto x : xs) ++x.n;
    assert(Item::copies == 3);
    assert(xs[0].n == 0);
    for (auto& x : xs) ++x.n;
    assert(Item::copies == 3);
    assert(xs[0].n == 1);
}
```
#gap
#strip([`auto` \ copy], [`auto&` \ edit], [`const auto&` \ inspect])
`inline static` shares one counter. `Item(const Item&)` runs per element in the first loop.
#gap
#note("Don’t overcorrect.")[Copy small scalars by value. These counts illustrate semantics, not elapsed time.]

#card(95, "Plan vector growth", [When you know the final count, reserve once. Then construct elements from their arguments.])
```cpp
#include <cassert>
#include <string>
#include <vector>

int main() {
    std::vector<std::string> bars;
    bars.reserve(4);
    auto capacity = bars.capacity();

    for (unsigned i = 1; i <= 4; ++i)
        bars.emplace_back(i, '*');

    assert(bars.capacity() == capacity);
    assert(bars.back() == "****");
}
```
#gap
`emplace_back(i, '*')` constructs each string in place. For an existing value, `push_back` is often clearer. Reserving vector storage doesn’t reserve each string’s storage.
#gap
#keys(
  ([*Growth*], [Amortized constant: constant per append over a long sequence. One growth may relocate all elements.]),
  ([*Bound*], [No reallocation for appends up to the reserved capacity.]),
)
#gap
#note("Avoid.")[`reserve(size() + 1)` on every iteration can defeat geometric growth. A non-throwing move can help relocation; don’t promise `noexcept` unless it’s true.]

#card(96, "Choose a data layout", [A hot loop reads prices but never reads names. Which data has to travel together?])
```cpp
#include <array>
#include <cassert>
#include <numeric>
#include <string_view>
struct Product {
    std::string_view name;
    int cents;
};

int main() {
    Product rows[]{{"tea", 30},
                   {"cake", 70}};
    int sum{};
    for (const auto& r : rows)
        sum += r.cents;
    std::array prices{30, 70};
    auto n = std::accumulate(
        prices.begin(), prices.end(), 0);
    assert(sum == n && n == 100);
}
```
#gap
An array of records keeps fields of one item together. A dense price column packs more prices into the same storage and may make a scan more cache-friendly. A vector of pointers only packs the pointers together.
#gap
#note("Trade-off.")[Columns must stay aligned by index. Start with records and profile before splitting.]

#card(97, "Don’t compute it twice", [A common pipeline transforms an element, tests the result, then transforms it again on dereference. A loop can reuse the result explicitly.])
```cpp
#include <cassert>
#include <vector>

int main() {
    int xs[]{-3, 1, 4};
    std::vector<int> kept;
    for (int x : xs) {
        const int square = x * x;
        if (square >= 9)
            kept.push_back(square);
    }
    assert((kept == std::vector{9, 16}));
}
```
#gap
#strip([−3 → 9 \ keep], [1 → 1 \ skip], [4 → 16 \ keep])
In `transform(f) | filter(pred)`, filtering needs the transformed value to test it. Asking the resulting iterator for the accepted element can run `f` again. Here multiplication is cheap; parsing a record may not be.
#gap
#note("Choose the operation.")[Use a direct loop for a costly intermediate or several related outputs. For independent, cheap operations a lazy view is often clearer. Don’t assume either spelling is faster without measuring.]

#card(98, "Look up without a copy", [Keep owning strings in a map, but search with a borrowed slice. A transparent comparator allows mixed key types.])
```cpp
#include <cassert>
#include <functional>
#include <map>
#include <string>
#include <string_view>

int main() {
    std::map<std::string, int,
             std::less<>> prices{
        {"tea", 30}, {"cake", 70}
    };
    std::string_view row{"tea:3"};
    auto key = row.substr(0, 3);
    auto it = prices.find(key);
    assert(it != prices.end());
    assert(it->second == 30);
}
```
#gap
`std::less<>` can compare a `string` and a `string_view` directly. No temporary owning string is needed just for lookup. The map owns its keys; `key` need live only through the search.
#gap
#note("Two limits.")[Tree lookup still costs logarithmic comparisons, each potentially inspecting many characters. For heterogeneous hash lookup you need both a transparent hash and transparent equality.]

#card(99, "Build text in one place", [For repeated appends, grow one owning string. For small fixed messages, prefer `std::format` when it reads better.])
```cpp
#include <cassert>
#include <string>
#include <string_view>

int main() {
    std::string_view parts[]{
        "tea", "rice", "pear"
    };
    std::string out;
    out.reserve(16);
    for (auto part : parts) {
        if (!out.empty()) out += ',';
        out.append(part);
    }
    assert(out == "tea,rice,pear");
}
```
#gap
`out = out + std::string{part}` can copy the growing prefix each time. For equally sized parts, total copying can grow quadratically. `append` reuses available storage. A small view is cheap to copy.
#gap
#note("Edge case.")[The example assumes nonempty parts. To preserve empty leading fields, test whether this is the first *element*, not whether the output is empty. See #ref(130).]

#card(100, "Select without sorting", [Need the middle element by rank? `nth_element` puts one position where a full sort would put it.])
```cpp
#include <algorithm>
#include <cassert>
#include <vector>

int main() {
    std::vector v{8, 1, 5, 2, 9};
    auto mid = v.begin() + 2;
    std::ranges::nth_element(v, mid);
    assert(*mid == 5);
    assert(v[0] <= *mid && v[1] <= *mid);
    assert(v[3] >= *mid && v[4] >= *mid);
}
```
#gap
#strip([1 and 2 \ either order], [5 \ fixed], [8 and 9 \ either order])
This algorithm uses a linear number of comparisons on average. It rearranges the input but doesn’t guarantee any order within each partition. Don’t depend on a particular permutation.
#gap
#note("Pick the right result.")[For an odd nonempty sequence of numbers, the element at `size()/2` after selection is the median. For a sorted prefix, consider `partial_sort`. If input order matters, account for making a copy.]

#card(101, "Own an allocation arena", [`std::pmr` lets a container use a chosen memory resource. It must outlive its users.])
```cpp
#include <array>
#include <cassert>
#include <cstddef>
#include <memory_resource>
#include <vector>

int main() {
    alignas(int)
    std::array<std::byte, 256> buf;
    std::pmr::monotonic_buffer_resource
        pool{buf.data(), buf.size()};
    std::pmr::vector<int> v{&pool};
    v.reserve(8);
    for (int i = 0; i < 8; ++i)
        v.push_back(i);
    assert(v.back() == 7);
}
```
#gap
#strip([Destroy `v`], [Release pool], [End buffer])
`alignas(int)` requests alignment suitable for integers. The pool uses these bytes first, then can request more upstream. A monotonic resource keeps old blocks until bulk release, even as the vector grows.
#gap
#note("Use case.")[Many allocations with one lifetime. Don’t return `v`: its allocator would point to a dead resource. Measure first.]

#card(102, "Measure useful work", [Start by counting the operation you want to eliminate. Here the question is how many records a search inspects.])
```cpp
#include <algorithm>
#include <cassert>
#include <vector>

int main() {
    std::vector<int> v(1000, 0);
    v.front() = 1;
    int calls{};
    auto positive = [&](int x) {
        ++calls;
        return x > 0;
    };
    auto n = std::count_if(
        v.begin(), v.end(), positive);
    assert(n == 1 && calls == 1000);
}
```
#gap
The classic, sequential `count_if` applies the predicate exactly once per element. Asking for a count to implement “is any positive?” wastes the opportunity to stop at the first hit. Use `any_of`.
#gap
#note("For timing.")[Profile an optimized build such as `-O2`. Use realistic sizes, misses and hit positions. Keep setup and logging outside the timed region; consume and verify results. Repeat, compare distributions and inspect surprising speedups for eliminated work.]

// 11 · Subtle language rules
#card(103, "Braces and overloads", [List initialization often favors an `initializer_list` constructor. Braces are more than a spelling choice.])
```cpp
#include <cassert>
#include <initializer_list>

struct Pick {
    int which;
    Pick(int, int) : which{1} {}
    Pick(std::initializer_list<int>)
        : which{2} {}
};

int main() {
    Pick a(3, 7);
    Pick b{3, 7};
    assert(a.which == 1);
    assert(b.which == 2);
    auto x{7};
    auto y = {7};
    assert(x == *y.begin());
}
```
#gap
`a` uses two integers, `b` a list. `auto x{7}` deduces `int`. `auto y = {7}` deduces `std::initializer_list<int>`. Its backing elements are const. Don’t return a list into a local backing array.
#gap
#note("Parse it.")[`Widget w();` declares a function. `Widget w{};` constructs an object if supported.]

#card(104, "An explicit truth test", [A type can support `if (x)` without silently converting to a number. Look for `explicit operator bool()`.])
```cpp
#include <cassert>
#include <type_traits>

struct Handle {
    int id{-1};
    explicit operator bool() const {
        return id >= 0;
    }
};

int main() {
    Handle h{0};
    if (!h) return 1;
    bool ok{h};
    assert(ok);
    static_assert(
        !std::is_convertible_v<Handle,
                               bool>);
}
```
#gap
`operator bool` names the conversion’s target; there’s no separate return type before the name. A condition can use this explicit conversion. Direct initialization `bool ok{h}` works too.
#gap
#note("Predict.")[`bool ok = h;` would fail: this requires an implicit conversion. Conversely, `if (std::optional<bool>{false})` enters the branch because the optional contains a value.]

#card(105, "Zero is not nullptr", [In old C++ a literal zero can act as a null pointer constant. It’s still an `int` for overload resolution.])
```cpp
#include <cassert>
#include <cstddef>

int route(int) { return 1; }
int route(const char*) { return 2; }

int main() {
    const char* p = nullptr;
    auto n = nullptr;
    std::nullptr_t empty = n;
    assert(p == empty);
    assert(route(0) == 1);
    assert(route(nullptr) == 2);
}
```
#gap
`route(0)` has an exact integer match. `nullptr` has its own type, `std::nullptr_t`. It converts to the pointer parameter but not to `int` here. Old `NULL` is a macro whose expansion varies.
#gap
#note("Template trap.")[Deduction for `template<class T> void f(T*)` can’t infer `T` from `nullptr` alone. Supply a typed pointer, or specify the intended type explicitly with `f<int>(nullptr)`.]

#card(106, "Auto can keep a proxy", [Plain `auto` drops top-level references, but the copied object might itself refer to another object. `vector<bool>` is the classic example.])
```cpp
#include <cassert>
#include <vector>

int main() {
    std::vector<bool> bits{true, false};
    auto proxy = bits[0];
    bool saved = bits[0];
    proxy = false;
    assert(!bits[0] && saved);

    for (auto&& b : bits)
        b = true;
    assert(bits[1]);
}
```
#gap
#strip([`proxy` \ writes a bit], [`saved` \ independent])
Bits may be packed, so non-const indexing supplies a proxy object instead of `bool&`. Its assignment operator updates the bit. `auto&&` can bind both to an ordinary element reference and to a temporary proxy in a generic loop.
#gap
#note("Choose.")[Use `bool` when you need a snapshot. A retained proxy can dangle after reallocation. If ordinary byte references matter, consider `std::vector<unsigned char>` and account for the storage cost.]

#card(107, "Who owns the loop input?", [A range-for with an initializer gives the owner a name and a lifetime covering the entire loop.])
```cpp
#include <cassert>
#include <string>
#include <string_view>

std::string make() { return "abc"; }

std::string_view tail(
    const std::string& s) {
    return std::string_view{s}.substr(1);
}

int main() {
    std::string out;
    for (auto s = make();
         char c : tail(s))
        out += c;
    assert(out == "bc");
}
```
#gap
The initializer `auto s = make()` runs once. The view from `tail(s)` borrows the string until the loop finishes. The initializer syntax works from C++20.
#gap
#note("Version boundary.")[C++23 extends many temporaries in the range initializer through the loop. It cannot rescue a view returned into a callee’s by-value parameter. Naming the owner makes the relationship clear across versions.]

#card(108, "Read a byte as a byte", [A plain `char` may be signed. The C character classification functions accept `EOF` or a value representable as `unsigned char`.])
```cpp
#include <cassert>
#include <cctype>
#include <string_view>

bool digit(char c) {
    return std::isdigit(
        static_cast<unsigned char>(c));
}

int main() {
    assert(digit('7') && !digit('x'));
    std::u8string_view word = u8"café";
    assert(word.size() == 5);
}
```
#gap
#strip([c \ 1 byte], [a \ 1 byte], [f \ 1 byte], [é \ 2 bytes])
The cast avoids passing a negative `char` outside the allowed domain. The `u8` literal has `char8_t` code units. Here the precomposed é takes two UTF-8 code units.
#gap
#note("Text boundary.")[Byte classification isn’t Unicode processing. For Unicode case folding, normalization or user-perceived character boundaries, use a Unicode library. In particular, don’t lowercase UTF-8 one byte at a time.]

#card(109, "Compare approximations", [Choose tolerances in the problem’s units. Here assume measurements of magnitude below a million.])
```cpp
#include <algorithm>
#include <cassert>
#include <cmath>

bool close(double a, double b) {
    if (a == b) return true;
    if (!std::isfinite(a) ||
        !std::isfinite(b)) return false;
    double scale = std::max(
        std::abs(a), std::abs(b));
    return std::abs(a - b) <=
        std::max(1e-9, 1e-6 * scale);
}

int main() {
    assert(close(0.1 + 0.2, 0.3));
    assert(close(0.0, 1e-10));
    assert(!close(1.0, 1.1));
}
```
#gap
The absolute tolerance handles values near zero. The relative term scales with the larger magnitude. Choose both for your data.
#gap
#note("Not an ordering.")[“Close enough” needn’t be transitive. Don’t use it for hash key equality or to define ties for sorting.]

#card(110, "Don’t guess the order", [Precedence decides grouping. Sequencing decides which evaluations must finish before others start.])
```cpp
#include <array>
#include <cassert>

int digits(int a, int b) {
    return 10 * a + b;
}
int main() {
    int n{1};
    std::array a{n++, n++};
    assert(a[0] == 1 && a[1] == 2);
    int left = n++;
    int right = n++;
    assert(digits(left, right) == 34);
}
```
#gap
#keys(
  ([`{n++, n++}`], [Left to right. Postfix increment yields the old value.]),
  ([`digits(n++, n++)`], [Since C++17 one argument finishes before the other, in either order.]),
  ([`n++ + n++`], [Unsequenced modifications to the same scalar: undefined behavior.]),
)
#gap
#note("Habit.")[If order matters, use separate statements. Parentheses alone don’t impose evaluation order.]

#card(111, "Find the specialization", [A class template can specialize a general definition. Look for a pattern after the name.])
```cpp
#include <concepts>

template<class T>
struct Element {
    using type = T;
};
template<class T>
struct Element<T*> {
    using type = T;
};

template<class T>
using Value = typename Element<T>::type;

int main() {
    static_assert(std::same_as<
        Value<int*>, int>);
    static_assert(std::same_as<
        Value<const int*>, const int>);
}
```
#gap
`Element<T*>` specializes the pointer case. For `const int*`, `T` is `const int`. The alias exposes that nested type. Nonpointers use the primary definition.
#gap
#note("Look nearby.")[`template<>` marks an explicit specialization. Functions can’t be partially specialized. Use overloads or constraints.]

#card(112, "When a call copies state", [A lambda with captures is an object. Passing the callable by value can create an independent state machine.])
```cpp
#include <cassert>
#include <functional>

int invoke_once(auto f) { return f(); }

int main() {
    auto next = [n = 0]() mutable {
        return ++n;
    };
    int a = invoke_once(next);
    int b = invoke_once(next);
    int c = invoke_once(std::ref(next));
    int d = next();
    assert(a == 1 && b == 1);
    assert(c == 1 && d == 2);
}
```
#gap
#strip([Copy A \ 1], [Copy B \ 1], [Original \ 1], [Original \ 2])
`mutable` permits changing the captured counter. `std::ref` makes a copyable wrapper that refers back to `next`, so the third call updates the original.
#gap
#note("Lifetime.")[`std::ref` doesn’t own its target. You’ll also see it passing a reference through a thread constructor that stores arguments by value.]

// 12 · Patterns in real APIs
#card(113, "Read the integer width", [Do two 8-bit numbers produce an 8-bit sum? Look at the type of the expression.])
```cpp
#include <cassert>
#include <climits>
#include <concepts>
#include <cstdint>

int main() {
    static_assert(CHAR_BIT == 8);
    using U8 = std::uint8_t;
    U8 x{250}, y{10};
    auto sum = x + y;
    static_assert(std::same_as<
        decltype(sum), int>);
    assert(sum == 260);
    auto low = static_cast<U8>(sum);
    assert(low == 4);
}
```
#gap
#strip([8 bits \ 250], [Add as `int` \ 260], [8 bits \ 4])
Both operands promote to `int`, which covers the whole `U8` range. Converting back takes the sum modulo 256. `CHAR_BIT` counts bits per byte.
#gap
#note("Widths.")[Exact-width types are optional. Minimums: `int` 16 bits, `long` 32, `long long` 64. `1'000ULL` is an unsigned long long literal.]

#card(114, "Expand a logging macro", [A call that prints the spelling of its argument probably uses the preprocessor. Read the replacement text before tracing execution.])
```cpp
#include <iostream>

#define SHOW(x) do { \
    std::cout << #x << " = " \
              << (x) << '\n'; \
} while (false)

int main() {
    int n{3};
    if (n > 0)
        SHOW(n + 1);
    else
        SHOW(n);
}
```
#gap
#result("n + 1 = 4")
`#x` turns the argument tokens into a string literal. `(x)` evaluates the expression once here. A backslash at the end of a line continues the definition. `##` in other macros joins tokens.
#gap
#note("Why the loop?")[A `do` body runs before its test. Here it runs once. The caller’s semicolon completes a single statement that fits before `else`. For ordinary computation prefer a typed function.]

#card(115, "Find the hidden class", [A forward declaration names a type before its definition. A pointer needs only the name here.])
```cpp
#include <cassert>
#include <memory>

class Meter {
    struct Impl;
    std::unique_ptr<Impl> p;
public:
    Meter();
    ~Meter();
    int read() const;
};
struct Meter::Impl { int n{7}; };
Meter::Meter()
    : p(std::make_unique<Impl>()) {}
Meter::~Meter() = default;
int Meter::read() const { return p->n; }

int main() {
    Meter m;
    assert(m.read() == 7);
}
```
#gap
*Pimpl*: a pointer to an implementation. A header can keep `Impl` incomplete. `Meter::` introduces definitions outside the class.
#gap
#note("Why wait?")[The default deleter needs the complete `Impl`, so define the destructor after `Impl`. For moves see #ref(126).]

#card(116, "Follow a double pointer", [A C-style API can write a pointer into the caller’s variable. Who owns the text?])
```cpp
#include <cassert>
#include <cstring>
#include <string_view>

bool after_colon(const char* s,
                 const char** out) {
    auto p = std::strchr(s, ':');
    if (!p) return false;
    *out = p + 1;
    return true;
}

int main() {
    const char* tail{};
    bool ok = after_colon("id:7", &tail);
    assert(ok && tail);
    std::string_view s{tail};
    assert(s == "7");
}
```
#gap
`s` must be a C string. `out` points to the writable pointer `tail`. `strchr` finds the first colon or returns null. `*out = p + 1` makes `tail` point to the `'7'` in the literal. Failure leaves `tail` alone.
#gap
#note("Modern API.")[Return `std::optional<std::string_view>` instead. It still borrows the text.]

#card(117, "Follow a virtual hook", [Which implementation runs? Which default argument does it get?])
```cpp
#include <cassert>

struct Base {
    virtual ~Base() = default;
    int run() const { return step(); }
protected:
    virtual int step(int n = 2) const {
        return n;
    }
};

struct Task : Base {
    int step(int n = 4) const override {
        return 3 * n;
    }
};
int main() {
    Task t;
    assert(t.run() == 6);
    assert(t.step() == 12);
}
```
#gap
`protected` hides the hook from callers of `Base` but lets derived classes use it. `Task` makes its override public. Both calls run the override.
#gap
#note("Defaults are static.")[`Base::run` sees the default 2; the direct call sees 4. Prefer one default on the public wrapper.]

#card(118, "Read a visitor", [An object with `operator()` can be called like a function. Overload it for each alternative.])
```cpp
#include <cassert>
#include <string_view>
#include <variant>

using Text = std::string_view;
struct Describe {
    Text operator()(int n) const {
        return n == 0 ? "zero" : "other";
    }
    Text operator()(Text s) const {
        return s;
    }
};

int main() {
    std::variant<int, Text> v{0};
    Describe f;
    assert(std::visit(f, v) == "zero");
    v = Text{"hi"};
    assert(std::visit(f, v) == "hi");
}
```
#gap
`f(0)` calls `f.operator()(0)`. `visit` uses the active alternative. Both overloads return views into literals here.
#gap
#note("Review.")[A new `double` alternative could convert to `int`. To reject unintended matches, add `void operator()(auto) const = delete;`.]

#card(119, "Can you iterate twice?", [A stream produces a single-pass input range. Collect it only if later operations need stored values or stronger iterators.])
```cpp
#include <cassert>
#include <ranges>
#include <sstream>
#include <vector>

namespace r = std::ranges;

int main() {
    std::istringstream in{"4 1 6"};
    auto xs = r::istream_view<int>{in};
    using R = decltype(xs);
    static_assert(r::input_range<R>);
    static_assert(!r::forward_range<R>);
    auto v = r::to<std::vector>(xs);
    assert(v.size() == 3 && v[2] == 6);
}
```
#gap
#keys(
  ([*Input*], [Read and advance. Don’t rely on a second pass. Reading `xs` consumes the stream.]),
  ([*Forward*], [Repeated passes are supported.]),
  ([*Bidirectional*], [Also step backward, as in a list.]),
  ([*Random access*], [Jump by an offset in constant time. Needed for `sort`.]),
  ([*Contiguous*], [Also adjacent in memory. A vector of integers qualifies; a deque doesn’t.]),
)

#card(120, "Take and clear", [Does moving a message out of an optional make it empty?])
```cpp
#include <cassert>
#include <optional>
#include <string>
#include <utility>

int main() {
    std::optional<std::string> pending{
        "first"};
    auto a = std::move(pending);
    assert(a == "first");
    assert(pending.has_value());

    pending = "next";
    auto b = std::exchange(
        pending, std::nullopt);
    assert(b == "next" && !pending);
}
```
#gap
#strip([After move \ engaged], [After exchange \ empty])
Moving an optional here moves its string. The source still contains a valid string with unspecified contents.
#gap
#note("Read the verb.")[`std::exchange(x, y)` moves out the old value, replaces it with `y` and returns the old value. This isn’t atomic.]

#card(121, "Commit only on success", [The strong exception guarantee leaves the destination unchanged on failure. How?])
```cpp
#include <cassert>
#include <stdexcept>
#include <vector>

using Error = std::invalid_argument;
using Data = std::vector<int>;
void replace(Data& dst, Data next) {
    for (int n : next)
        if (n < 0)
            throw Error("negative");
    dst.swap(next);
}

int main() {
    Data v{7};
    try {
        replace(v, {2, -1});
        return 1; // expected a throw
    } catch (const Error&) {
        assert(v == Data{7});
    }
    replace(v, {3});
    assert(v == Data{3});
}
```
#gap
Build and validate before touching `dst`. Here `swap` exchanges storage without throwing. The local destroys the old contents.
#gap
#note("Contrast.")[The basic guarantee promises valid state and no leaks. Original data may be lost.]

#card(122, "Publish a result", [An atomic flag can make an earlier write visible to a reader. Memory order matters.])
```cpp
#include <atomic>
#include <cassert>
#include <thread>

int main() {
    using enum std::memory_order;
    int result{};
    std::atomic<bool> ready{false};
    std::jthread writer{[&] {
        result = 42;
        ready.store(true, release);
        ready.notify_one();
    }};
    ready.wait(false, acquire);
    assert(result == 42);
}
```
#gap
#strip([Write 42], [Release], [Acquire], [Read 42])
`wait(false, …)` waits for a change. Its acquire sees the release and synchronizes with it. The write to `result` therefore happens before the read, even before joining.
#gap
#note("Why not relaxed?")[Waking alone doesn’t publish `result`. Relaxed operations would leave a data race. For one result a future (#ref(88)) is often simpler.]

// 13 · Code review. Predict the change before trying it.
#card(123, "Review: a saved name", [A function gets a temporary string and returns the first word. Is it safe to change the return type to `std::string_view`?])
```cpp
#include <cassert>
#include <string>
#include <string_view>

[[nodiscard]] std::string
first_word(std::string_view s) {
    auto end = s.find(' ');
    return std::string{s.substr(0, end)};
}

int main() {
    auto name = first_word(
        std::string{"Ada Lovelace"});
    assert(name == "Ada");
    assert(first_word("Lin") == "Lin");
}
```
#gap
#strip([Input \ temporary], [Slice \ borrowed], [Result \ owns Ada])
`find` gives `npos` for `"Lin"`. As a substring count that means “take the rest.” The caller’s temporary survives the call but dies at the semicolon.
#gap
#note("Verdict.")[Keep the owning return. Returning just `s.substr(0, end)` as a view would leave `name` dangling. The literal test might still pass because literals have static storage duration.]

#card(124, "Review: a callback", [The callback escapes the method that creates it. Does capturing `this` preserve the object?])
```cpp
#include <cassert>
#include <string>

struct Notice {
    std::string text;

    auto later() const {
        return [message = text] {
            return message.size();
        };
    }
};

int main() {
    auto f = Notice{"saved"}.later();
    assert(f() == 5);
}
```
#gap
`message = text` initializes a member of the closure by copying the string. The temporary `Notice` dies before `f()` runs. The closure owns what it needs.
#gap
#keys(
  ([`[this]`], [Copies a pointer. Reading `text` through it later would dangle here.]),
  ([`[*this]`], [Copies the enclosing object. Can be expensive and still copies its borrowed members as borrows.]),
)
#gap
#note("Review.")[Choose live state or a snapshot. Keeping the owner alive with a `shared_ptr` may create a cycle (#ref(50)).]

#card(125, "Review: take and store", [Why take a string by value? Count the copies and moves for these two calls.])
```cpp
#include <cassert>
#include <string>
#include <utility>

struct Tag {
    std::string name;
    explicit Tag(std::string s)
        : name(std::move(s)) {}
};

int main() {
    std::string s{"tea"};
    Tag a{s};
    Tag b{std::move(s)};
    assert(a.name == "tea");
    assert(b.name == a.name);
}
```
#gap
#strip([`a` \ copy, move], [`b` \ move, move])
By value works well when you always need your own string. The parameter name is an lvalue, so move it into the member. A temporary can initialize the parameter directly.
#gap
#note("Trade-off.")[A const reference plus a member copy saves one move for lvalue callers, but copies even from rvalues.]

#card(126, "Review: move-only API", [Why can declaring a destructor break a previously working move?])
```cpp
#include <cassert>
#include <memory>
#include <utility>

struct Box {
    std::unique_ptr<int> p;
    Box() = default;
    ~Box() = default;
    Box(const Box&) = delete;
    Box& operator=(const Box&) = delete;
    Box(Box&&) noexcept = default;
    Box& operator=(Box&&) noexcept
        = default;
};

int main() {
    Box a;
    a.p = std::make_unique<int>(7);
    Box b = std::move(a);
    assert(!a.p && *b.p == 7);
}
```
#gap
A user-declared destructor suppresses implicit moves, even when defaulted. The pointer can’t be copied. Here both moves are restored explicitly.
#gap
#note("Best edit.")[Remove all six special member declarations. The implicit destructor is public. The pointer supplies the desired policy.]

#card(127, "Review: count backward", [Why can `for (auto i = v.size()-1; i >= 0; --i)` run off the front? Remove the arithmetic when you only need the elements.])
```cpp
#include <cassert>
#include <ranges>
#include <string>
#include <string_view>

std::string reverse(std::string_view s) {
    std::string out;
    out.reserve(s.size());
    for (char c : s
         | std::views::reverse)
        out += c;
    return out;
}

int main() {
    assert(reverse("cat") == "tac");
    assert(reverse("").empty());
}
```
#gap
On typical platforms the old index is unsigned. The test `i >= 0` is always true. Zero minus one wraps to a large value, even on the first pass for empty input.
#gap
#note("Need positions?")[Start at `v.size()`, test `i > 0`, then decrement *before* using `v[i]`. This example reverses bytes, not Unicode characters.]

#card(128, "Review: the smaller value", [Would changing `auto` to `const auto&` avoid a copy safely? Look up the return type before deciding.])
```cpp
#include <algorithm>
#include <cassert>
#include <string>

int main() {
    auto s = std::min(
        std::string{"tea"},
        std::string{"rice"});
    assert(s == "rice");

    int a{7}, b{9};
    const auto& r = std::min(a, b);
    a = 3;
    assert(r == 3);
}
```
#gap
The two-argument overload returns `const T&` to the selected argument. `s` takes a safe copy while the temporaries still exist. A reference in its place would dangle after the declaration.
#gap
#strip([`s` \ owns rice], [`r` \ aliases a])
#gap
#note("Why no extension?")[A reference returned through a function doesn’t re-extend the argument’s lifetime. In the second call, `a` and `b` already outlive the use of `r`. The selection isn’t recomputed when `a` changes.]

#card(129, "Review: a tie-breaker", [“Sort by team, then by number.” Why is `a.team < b.team || a.id < b.id` a broken comparator?])
```cpp
#include <algorithm>
#include <cassert>
#include <tuple>

struct Row { int team, id; };

int main() {
    Row v[]{{2, 1}, {1, 9}, {1, 3}};
    std::ranges::sort(v,
        [](const Row& a, const Row& b) {
            return std::tie(a.team, a.id)
                < std::tie(b.team, b.id);
        });
    assert(v[0].id == 3);
    assert(v[1].id == 9);
    assert(v[2].team == 2);
}
```
#gap
#strip([Team 1 \ ID 3], [Team 1 \ ID 9], [Team 2 \ ID 1])
The broken comparator says `(2,1)` precedes `(1,9)` by ID and the reverse by team. That violates the sorting contract.
#gap
#note("Why tie works.")[The tuples hold references. Lexicographic comparison consults the second field only when the first fields tie. No key copies are needed.]

#card(130, "Review: empty fields", [A loop that inserts a delimiter only when its output is nonempty can lose a leading empty field. Base the separator on positions.])
```cpp
#include <cassert>
#include <ranges>
#include <string>
#include <string_view>

int main() {
    std::string_view fields[]{
        "", "tea", "", "rice", ""
    };
    auto text = fields
        | std::views::join_with(',')
        | std::ranges::to<std::string>();
    assert(text == ",tea,,rice,");
}
```
#gap
#strip([5 fields], [4 boundaries], [4 commas])
C++23 `join_with` flattens a sequence of ranges and inserts the separator between adjacent ranges. Empty elements still have boundaries. `to` then stores the characters in a string.
#gap
#note("Check the contract.")[One empty field and zero fields both yield an empty string. And an embedded comma needs quoting if you’re implementing CSV. A join operation alone isn’t a file-format encoder.]

#card(131, "Review: a lazy fallback", [Why does `cached.value_or(load())` still call the expensive loader on a cache hit? Compare the call sites below.])
```cpp
#include <cassert>
#include <optional>

int main() {
    int calls{};
    auto load = [&] {
        ++calls;
        return 7;
    };
    std::optional<int> cached{0};
    int a = cached.value_or(load());
    assert(a == 0 && calls == 1);

    auto b = cached.or_else([&] {
        return std::optional{load()};
    });
    assert(b == 0 && calls == 1);
}
```
#gap
All arguments are evaluated before a function body runs. `value_or` receives the *result* of `load()`. C++23 `or_else` receives a callable and invokes it only when the optional is empty.
#gap
#note("Try it.")[Replace the initializer `{0}` with `{}` for absence and update the checks. Both results become 7, and `calls` finishes at 2. For a plain value, `cached ? *cached : load()` is also lazy.]

#card(132, "Read the whole contract", [Which duplicate wins? How long must the input live? Estimate the worst-case work.])
```cpp
#include <algorithm>
#include <cassert>
#include <optional>
#include <span>
#include <string_view>

struct Job {
    std::string_view name;
    int id;
};
[[nodiscard]] std::optional<int>
lookup(std::span<const Job> jobs,
       std::string_view name) {
    auto it = std::ranges::find(
        jobs, name, &Job::name);
    if (it == jobs.end())
        return std::nullopt;
    return it->id;
}
int main() {
    Job a[]{{"run", 7}, {"run", 8}};
    assert(lookup(a, "run") == 7);
    assert(!lookup(a, "stop"));
}
```
#gap
#note("Answer.")[First match wins. Jobs and text need only outlive the call. The optional owns its integer. Worst case: a full scan with up to one string comparison per job.]

// Back matter: each row links to the page top, not into the middle of a listing.
#let tabs(names, start, active) = {
  grid(columns: (1fr,) * names.len(), column-gutter: 4pt,
    ..names.enumerate().map(((i, name)) => page-link(start + i,
      block(width: 100%, radius: 4pt, fill: if i == active {teal} else {pale},
        inset: (y: 6.5pt), align(center,
          text(size: 10.8pt, fill: if i == active {white} else {ink}, weight: 680, name))))))
}
#let terms = (
  ("main", "vector<int>", "auto", "cmp_less", "&&  ||  ?:",
    "enum class", "break", "overload", "static", "#if"),
  ("auto&", "int* const", "T& / T*", "temporary", "array",
    "span", "strlen", "string_view", "move", "NRVO"),
  ("reserve", "begin / end", "erase", "queue / stack", "map",
    "set", "auto [a,b]", "substr", "getline", "println"),
  ("[&] / [=]", "find_if", "stable_sort", "lower_bound", "transform",
    "fold_left", "unique", "views", "ranges::to", "dangling"),
  ("struct", "explicit", "const noexcept", "operator<=>", "RAII",
    "unique_ptr", "rule of zero", "weak_ptr", "override", "slicing"),
  ("optional", "expected", "from_chars", "and_then", "catch",
    "variant", "ifstream", "to_underlying", "assert", "in_range"),
  ("template", "CTAD", "concept", "requires", "SFINAE",
    "constexpr", "decltype(auto)", "forward", "Args...", "this auto&"),
  ("typedef", "function", "free", "dynamic_cast", "sizeof",
    "ADL", "invoke", "extern", "typename", "Base<T>"),
  ("chrono", "jthread", "lock_guard", "fetch_add", "wait",
    "async", "stop_token", "co_yield", "call_once", "scoped_lock"),
  ("O(n)", "auto&", "emplace_back", "locality", "filter",
    "less<>", "append", "nth_element", "pmr", "count_if"),
  ("initializer_list", "operator bool", "nullptr_t", "vector<bool>", "for (init; …)",
    "char8_t", "tolerance", "n++", "template<>", "ref"),
  ("uint8_t", "#define", "Pimpl", "const char**", "protected",
    "operator()", "input_range", "exchange", "swap", "acquire"),
  ("string_view", "[this]", "move", "= delete", "reverse",
    "min", "tie", "join_with", "or_else", "projection"),
)
#let index-label(id, name) = block(width: 100%, inset: (bottom: 7pt), above: 0pt, below: 0pt, [
  #text(font: mono, size: 13pt, weight: 660, fill: teal, id)#h(9pt)
  #text(weight: 765, size: 15pt, name)
])
#let index-row(p, name, term) = page-link(p, block(
  width: 100%, above: 0pt, below: 0pt, inset: (y: 4.75pt, left: 3pt),
  stroke: (top: .52pt + rule), [
    #text(size: 12.35pt, weight: 485, name)#h(1fr)
    #text(size: 11.8pt, font: mono, weight: 465, fill: muted, term)
    #box(width: 24pt, align(right, text(size: 11.7pt, font: mono, weight: 655, fill: teal, pad(p))))
  ]))
#let index-group(c, subjects) = {
  index-label(pad(c), chapters.at(c - 1))
  for s in subjects.filter(s => s.value.chapter == c) {
    let v = s.value
    index-row(v.page, v.name, terms.at(c - 1).at(v.number - 1))
  }
}
#let tour() = {
  index-label("23", "What’s new in C++23?")
  index-row(32, "Formatted output", "println")
  index-row(38, "Combine a sequence", "fold_left")
  index-row(41, "Pair, index and collect", "zip / enumerate")
  index-row(54, "Return a value or an error", "expected")
  index-row(56, "Chain success paths", "and_then")
  index-row(72, "Deduce the object type", "this auto&")
  index-row(74, "Store a callback", "move_only_function")
  index-row(90, "Generate lazily", "generator")
  index-row(130, "Join with a delimiter", "join_with")
  index-row(131, "Defer a fallback", "or_else")
}
#context {
  let subjects = query(metadata)
  assert(subjects.len() == 130, message: "Check topic count.")
  for s in subjects {
    let v = s.value
    assert(s.location().page() == first(v.chapter) + v.number - 1,
      message: "Check pagination before: " + v.name)
  }
  for i in range(7) {
    pagebreak()
    capline(small("Find a topic"), small("Index   /   " + str(i + 1) + " of 7", color: muted))
    let ch = 2 * i + 1
    let tail = ch == chapters.len()
    heading(level: 1, title(if tail {"Review & C++23 tour"} else {
      "Chapters " + pad(ch) + "–" + pad(ch + 1)
    }, size: 23pt))
    gap
    index-group(ch, subjects)
    gap
    if tail {tour()} else {index-group(ch + 1, subjects)}
    gap
    if tail {
      link("https://en.cppreference.com/w/cpp/compiler_support/23.html",
        text(size: 11.8pt, fill: teal, weight: 630, "Check compiler and library support ↗"))
      gap
    }
    tabs(("01–02", "03–04", "05–06", "07–08", "09–10", "11–12", "13+"), 133, i)
  }
}

#let lookup(..rows) = {
  set text(size: 12.25pt)
  set par(leading: 4pt)
  for (code, meaning, p) in rows.pos() {
    page-link(p, block(width: 100%, above: 0pt, below: 0pt, inset: (y: 6.4pt),
      stroke: (top: .6pt + rule),
      grid(columns: (91pt, 1fr, 17pt), align: (left + horizon, left + horizon, right + horizon),
        column-gutter: 6pt, code, meaning,
        text(size: 11.2pt, font: mono, weight: 630, fill: muted, pad(p)))))
  }
}
#let ref-tabs(i) = tabs(("Signs I", "Signs II", "Headers", "Build", "Errors", "Next"), 140, i)
#pagebreak()
#capline(small("Quick reference"), small("Symbols   /   I", color: muted))
#heading(level: 1, title("Read the punctuation"))
#v(10pt)
The same symbol can have several jobs. Read the surrounding expression, then tap the row.
#gap
#lookup(
  ([`int& r`], [Reference to an integer], 13),
  ([`&x`], [Take an address], 14),
  ([`[&x]`], [Capture by reference], 33),
  ([`a & b`], [Bitwise AND], 60),
  ([`a && b`], [Short-circuit logical AND], 7),
  ([`Widget&&`], [Rvalue reference], 21),
  ([`T&& x`], [Can forward a deduced argument], 70),
  ([`get() &`], [Lvalue ref-qualifier], 45),
  ([`int* p`], [Pointer to an integer], 14),
  ([`*p`], [Dereference a pointer], 14),
  ([`*it`], [Element at an iterator], 24),
  ([`*result`], [Access a successful value], 54),
  ([`obj.x`], [Member of an object], 43),
  ([`ptr->x`], [Member via pointer], 15),
  ([`auto f()->T`], [Trailing return type], 10),
  ([`&Row::id`], [Pointer to a member], 79),
  ([`p->*field`], [Apply a member pointer], 79),
  ([`int (*f)(int)`], [Function pointer], 73),
)
#gap
#ref-tabs(0)

#pagebreak()
#capline(small("Quick reference"), small("Symbols   /   II", color: muted))
#heading(level: 1, title("Recognize the pattern"))
#gap
#lookup(
  ([`app::id`], [Qualified name], 11),
  ([`v[i]`], [Index an element], 23),
  ([`[a, b] = …`], [Binding after `auto`], 29),
  ([`[=](int x)`], [Lambda, copy by default], 33),
  ([`[[nodiscard]]`], [Attribute on a declaration], 54),
  ([`x ? a : b`], [Conditional expression], 7),
  ([`for(int x:xs)`], [Range loop over `xs`], 9),
  ([`X() : n(0)`], [Member initializer], 44),
  ([`D : public B`], [Public inheritance], 52),
  ([`~X()`], [Destructor], 47),
  ([`= default`], [Request generated body], 49),
  ([`= delete`], [Forbid this overload], 126),
  ([`virtual … = 0`], [Pure virtual member], 51),
  ([`a <=> b`], [Three-way comparison], 46),
  ([`out << x`], [Stream insertion], 3),
  ([`1u << n`], [Left shift], 60),
  ([`v | filter`], [Range adaptor pipeline], 40),
  ([`Args...`], [Expand a parameter pack], 71),
  ([`#if`], [Preprocessor condition], 12),
  ([`this auto&`], [Explicit object parameter], 72),
)
#gap
#ref-tabs(1)

#pagebreak()
#capline(small("Quick reference"), small("Headers", color: muted))
#heading(level: 1, title("Which header?"))
#v(9pt)
Include what you use. Many types match their header: `std::vector` lives in `<vector>`. Here are less obvious ones.
#gap
#keys(
  ([`<algorithm>`], [`sort`, `find_if`, `ranges::min`, `ranges::fold_left`]),
  ([`<numeric>`], [`accumulate`, `iota`]),
  ([`<ranges>`], [`views::filter`, `views::iota`, `ranges::to`]),
  ([`<iterator>`], [`back_inserter`, `next`, `ssize`]),
  ([`<utility>`], [`move`, `forward`, `pair`, `exchange`, `to_underlying`]),
  ([`<memory>`], [Smart pointers and factories]),
  ([`<functional>`], [`function`, `invoke`, `greater`, `ref`, `move_only_function`]),
  ([`<cstddef>`], [`size_t`, `ptrdiff_t`, `byte`]),
  ([`<cstdint>`], [`int64_t`, `uint32_t` if available]),
  ([`<limits>`], [`numeric_limits`]),
  ([`<stdexcept>`], [`runtime_error`, `out_of_range`]),
  ([`<charconv>`], [`from_chars`, `to_chars`]),
  ([`<sstream>`], [`istringstream`, `ostringstream`]),
  ([`<fstream>`], [`ifstream`, `ofstream`]),
  ([`<type_traits>`], [`is_same_v`, `remove_cvref_t`]),
  ([`<thread>`], [`jthread`, `this_thread`]),
  ([`<mutex>`], [`scoped_lock`, `lock_guard`, `unique_lock`, `call_once`]),
)
#gap
#note("Don’t rely on transitive includes.")[Another header may expose a name accidentally on just one implementation. #link("https://en.cppreference.com/w/cpp/header.html")[*Header list ↗*]]
#gap
#ref-tabs(2)

#pagebreak()
#capline(small("Quick reference"), small("Toolchain", color: muted))
#heading(level: 1, title("Just enough CMake"))
#v(9pt)
Normally use #ref(3). In a repository, find the target that compiles your file.
#kick("CMakeLists.txt · for page 3’s main.cpp")
```cmake
cmake_minimum_required(VERSION 3.20)
project(sample LANGUAGES CXX)

add_executable(demo main.cpp)
target_compile_features(demo
    PRIVATE cxx_std_23)
set_target_properties(demo PROPERTIES
    CXX_EXTENSIONS OFF)
```
#gap
#light(```sh
cmake -S . -B build \
    -DCMAKE_BUILD_TYPE=Debug \
    -DCMAKE_EXPORT_COMPILE_COMMANDS=ON
cmake --build build
./build/demo
```)
#gap
This requests at least C++23. `PRIVATE` sets a requirement on this target, `PUBLIC` also on consumers, `INTERFACE` only on consumers. Follow `target_link_libraries` to dependencies.
#gap
#note("Linux · Makefiles or Ninja.")[Look in `build/compile_commands.json` for the actual include paths, macros and language mode.]
#gap
#ref-tabs(3)

#pagebreak()
#capline(small("Quick reference"), small("Diagnostics", color: muted))
#heading(level: 1, title("Find the first real error"))
#v(9pt)
Suppose `ids` is a `std::vector<int>`. What’s wrong with `ids.push_back("7")`?
```text
error: no matching function for call to
  vector<int>::push_back(const char [2])
```
The literal is a character plus a terminator. Use `push_back(7)` or parse the text (#ref(55)).
#gap
#keys(
  ([*Compile*], [Trace “required from” notes to your call. Check names, headers, constraints and types.]),
  ([*Link*], [Undefined reference? Check the definition, namespace, qualifiers and linked target.]),
  ([*Runtime*], [Use debug symbols (`-g`). Trace a failing access back to the allocation and release.]),
)
#gap
#kick("Linux · GCC or Clang with sanitizers")
#light(```sh
g++ -std=c++23 -pthread -g -O1 \
    -fsanitize=address,undefined \
    -fno-omit-frame-pointer main.cpp
./a.out
```)
#gap
#note("Scope.")[These checks cover executed paths. For data races use `-fsanitize=thread` in a separate supported build.]
#gap
#ref-tabs(4)

#pagebreak()
#capline(small("Quick reference"), small("Reading paths", color: muted))
#heading(level: 1, title("Open an unfamiliar file"))
#v(9pt)
Start with a test or one call. Predict its output and follow the value until you can explain who owns it, what can fail and what work repeats.
#gap
#keys(
  ([*Find the type*], [Expand aliases. Substitute actual types. Follow overloads, lookup and virtual calls. \ #ref(10) · #ref(52) · #ref(63) · #ref(78)]),
  ([*Draw lifetimes*], [Mark owners and views. Check invalidation and callbacks that run later. \ #ref(16) · #ref(25) · #ref(42) · #ref(124)]),
  ([*Trace failure*], [Try empty or rejected input. Read the error type and cleanup path. \ #ref(27) · #ref(47) · #ref(54)]),
  ([*Count work*], [Count scans, copies, allocations and locks. Profile before redesigning. \ #ref(85) · #ref(93) · #ref(102)]),
)
#gap
#kick("When to go deeper")
For embedded code, check hardware rules and the binary interface (ABI). For concurrency, study the memory model. In frameworks, trace registration macros, generated code and the event loop. For `import` or `export module`, find the module interface.
#gap
#set text(size: 12.35pt, fill: teal, weight: 655)
#link("https://en.cppreference.com/w/cpp/language.html")[Language reference ↗]#h(1fr)
#link("https://en.cppreference.com/w/cpp/compiler_support/23.html")[C++23 support ↗]

#link("https://isocpp.github.io/CppCoreGuidelines/CppCoreGuidelines")[C++ Core Guidelines ↗]#h(1fr)
#page-link(2)[Return to map →]
#gap
#ref-tabs(5)
