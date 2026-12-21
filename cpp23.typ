// C++23 — a pocket field guide. Build with: typst compile cpp23.typ
// Fonts: Ubuntu Sans and Ubuntu Mono. No packages or network access needed.
#set document(
  title: "C++23 · A pocket guide to reading modern C++",
  description: "Examples, reading exercises, and a small command-line project.",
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
#let ht = 562pt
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
  "First steps", "Values & lifetimes", "Collections & text",
  "Algorithms & ranges", "Classes & ownership", "Errors & I/O",
  "Generic code", "Real projects", "Time & concurrency", "Code walk",
)
#let page-link(p, body) = link((page: p, x: 0pt, y: 0pt), body)
#let first(c) = 3 + (c - 1) * 9
#let index-page(c) = 93 + calc.floor((c - 1) / 2)
#let nav(p) = {
  let c = calc.clamp(calc.floor((p - 3) / 9) + 1, 1, chapters.len())
  set text(size: 10.6pt, fill: muted, weight: 630)
  let target(p, body) = page-link(p, block(width: 100%, height: 30pt,
    above: 0pt, below: 0pt, align(horizon, body)))
  set block(above: 0pt, below: 0pt)
  hair()
  grid(columns: (56pt, 65pt, 1fr, auto), align: (left + horizon, left + horizon, left + horizon, right + horizon),
    target(2, [#mark()#h(4pt)Map]),
    target(if p >= 93 {93} else {index-page(c)}, [Topics]),
    target(98, [Symbols]),
    text(font: mono, size: 11.4pt, [#text(fill: ink, weight: 700, pad(p))#h(3pt)/#h(3pt)100]))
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
  let size = calc.min(if lines.len() >= 14 {12.1pt} else {12.65pt}, (cw - 23pt) / (longest * .56))
  assert(size >= 11.25pt, message: "Shorten this listing: " + it.text)
  block(fill: if dark {ink} else {pale}, width: 100%, radius: 7pt,
      inset: (x: 11pt, y: 10.5pt), breakable: false, above: 10pt, below: 10pt, {
    set text(font: mono, size: size, weight: 435, ligatures: false,
      fill: if dark {paper} else {ink})
    set par(leading: if lines.len() >= 14 {6.2pt} else {7.1pt})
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
#let run(name) = block(above: 7pt, below: 3pt, [
  #small("Run")#h(6pt)#text(size: 11.5pt, font: mono, fill: muted, name)
])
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
#let lesson(c, i, name, intro) = {
  pagebreak(weak: true)
  let chapter = chapters.at(c - 1)
  let chapter-head = page-link(index-page(c), small(pad(c) + "   /   " + chapter))
  let progress = box(baseline: 1.4pt, {
    for j in range(1, 10) {
      if j != 1 {h(2.1pt)}
      box(width: if i == j {11pt} else {4pt}, height: 4pt, radius: 1.5pt,
        fill: if j <= i {teal} else {rule})
    }
  })
  let top-row = capline(chapter-head, progress)
  if i == 1 {heading(level: 1, top-row); v(15pt)} else {top-row}
  context heading(level: 2, heading-line(name))
  metadata((chapter: c, number: i, name: name))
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
    slab(58, -51, 13, lilac, rgb("#9584d6"), rgb("#6f62a8"))
    slab(58, -4, 13, orange, rgb("#f0744d"), rgb("#c74936"))
    for shift in (0, 47) {
      for i in (0, 9, 18) {
        beam(project(58, 22 + i, -10 - shift), project(58, 26 + i, -10 - shift), ink, thick: 3.1pt)
      }
    }
    slab(58, 43, 13, aqua, rgb("#45bda9"), rgb("#219183"))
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
  #h(1fr)#text(font: mono, size: 11.5pt, fill: aqua, "// 90 lessons")
  #v(22pt)
  #text(size: 87pt, weight: 800, tracking: -3.8pt)[C++#text(fill: aqua)[23]]
  #v(4pt)
  #text(size: 19.5pt, weight: 560, tracking: -.4pt)[Reading modern C++]
  #v(1fr)
  #stack-art()
  #v(1fr)
  #hair(c: rgb("#466172"))
  #v(7pt)
  #set text(size: 13.5pt, weight: 650)
  #page-link(3, [Start reading  #text(fill: aqua)[→]])#h(1fr)#page-link(2, [Explore the map  #text(fill: aqua)[→]])
]
#set page(footer: context nav(here().page()), footer-descent: 23%)
#capline(small("Navigation"), page-link(100, small("Headers  →", color: muted)))
#heading(level: 1, title("Pick a starting point"))
#v(9pt)
Tap a chapter, browse the #page-link(93)[*topic index*] or look up an operator in the #page-link(98)[*symbol guide*].
#v(1fr)
#for (j, ch) in chapters.enumerate() {
  let c = j + 1
  let start = first(c)
  page-link(start, block(width: 100%, inset: (y: 10.5pt), above: 0pt, below: 0pt, stroke: (top: .65pt + rule), [
      #text(font: mono, fill: teal, weight: 650, pad(c))#h(10pt)
      #text(weight: 665, ch)#h(1fr)
      #text(font: mono, size: 11.7pt, fill: muted, pad(start) + "–" + pad(start + 8))
    ]))
}
#gap
*Fast path:* read chapters 01–05, then trace an order through #jump(84, "Tally").
#gap
#note("Run")[marks a file in the companion examples. Short snippets omit headers and surrounding functions.]

// 01 / First steps
#let a = lesson.with(1)
#a(1, "Read one function", [Start at the name. Look left for the result, right for the inputs, then follow the braces.])
```cpp
int count_hot(
    const std::vector<int>& xs
) {
    int hits{};
    for (int x : xs) {
        if (x >= 30) ++hits;
    }
    return hits;
}
```
#gap
#keys(
  ([`int`], [Returns a whole number.]),
  ([`vector<int>`], [A growable sequence of integers.]),
  ([`const … &`], [Reads the caller’s vector without copying it.]),
  ([`int hits{}`], [Starts the counter at zero.]),
  ([`x : xs`], [Visit each reading, in order.]),
  ([`++hits`], [Adds one for each match.]),
)
#gap
#kick("Predict the result")
#light(```cpp
std::vector<int> t{29, 30, 35};
int n = count_hot(t);
```)
#note("Answer.")[`n` is 2. The test includes 30; `t` still contains all three readings.]

#a(2, "Build your first file", [A program starts in `main`. Save the file below, then run the two shell commands.])
#run("hello.cpp")
```cpp
#include <iostream>

int main() {
    int cups{3};
    std::cout << "Cups: " << cups
              << '\n';
}
```
#gap
#kick("Terminal · GCC on Linux")
#light(```sh
g++ -std=c++23 -Wall -Wextra \
    hello.cpp -o hello
./hello
# Cups: 3
```)
#gap
#keys(
  ([`#include`], [Brings in declarations from a header.]),
  ([`std::`], [Select a standard library name.]),
  ([`<<`], [Sends a value to the output stream.]),
  ([`'\n'`], [A newline. `std::endl` also flushes the stream.]),
)
#gap
#note("Exit status.")[Reaching the end of `main` returns 0 (success). Other functions that return a value need an explicit result.]

#a(3, "Initialize the value", [Read a declaration as *type, name, initial value*. Prefer a small scope and an initializer.])
```cpp
int count{};          // 0
double price{2.50};
bool paid{false};
char grade{'A'};
std::string city{"Oslo"};
auto literal = "Oslo"; // const char*
const int limit{100};
auto tax = 0.20;      // double
auto total = price * count;
```
#gap
`auto` asks the compiler to deduce a fixed type. `const` prevents reassignment here. Combine them: `const auto fee = price * tax;`
#gap
#kick("Similar spelling, different rules")
#light(```cpp
int x;           // uninitialized local
int y = 3.9;     // 3, loses fraction
// int z{3.9};   // error: narrowing

auto a = 42;     // int
auto b = 42u;    // unsigned int
auto c = 42.0f;  // float
```)
#gap
#note("Watch.")[An ordinary local `int x;` has no usable initial value. Reading it before assigning is undefined behavior in C++23.]

#a(4, "Arithmetic surprises", [The operands determine how arithmetic runs. The destination type comes too late.])
```cpp
int a{7}, b{2};
double x = a / b;    // 3.0
double y = static_cast<double>(a) / b;
// y == 3.5

int r = a % b;       // remainder: 1
int q = -7 / 2;      // -3, toward 0
```
#gap
#kick("A negative index meets an unsigned size")
#light(```cpp
std::vector<int> v{10, 20};
int i = -1;
// i < v.size() can be false!

if (i >= 0 && std::cmp_less(i, v.size()))
    std::cout << v[i];
```)
`size()` uses an unsigned type. A mixed comparison can convert −1 to a huge positive number. `std::cmp_less` from `<utility>` compares mathematical values.
#gap
#note("Limits.")[Unsigned arithmetic wraps modulo a power of two. Signed integer overflow is undefined. Widen *before* multiplying: `1LL * a * b`.]

#a(5, "Choose a branch", [Zero means false in a condition. AND (`&&`) and OR (`||`) skip the right side if the first decides.])
```cpp
bool valid(unsigned n, unsigned d) {
    return d != 0 && n % d == 0;
}
// valid(6, 3) → true
// valid(6, 0) → false, no division

auto label = valid(6, 3) ? "yes" : "no";
```
`test ? a : b` evaluates only the chosen arm. Use `==` to compare, `=` to assign and `!` to negate.
#gap
#kick("One value, several cases")
#light(```cpp
char key = 's';
int step{};
switch (key) {
case 's':
case 'S': step = 1; break;
case 'b': step = -1; break;
default:  step = 0;
}
```)
#gap
#note("Trace it.")[`'s'` falls through to the `'S'` code. `break` exits the switch. Remove the first `break` and the result becomes −1.]

#a(6, "Follow the loop", [Use a range loop for elements, an index for positions, and `while` for a stopping condition.])
```cpp
std::vector<int> v{2, -1, 4, 0, 9};
int sum{};
for (int x : v) {
    if (x == 0) break;
    if (x < 0) continue;
    sum += x;
}
```
#strip([2 → 2], [−1 → skip], [4 → 6], [0 → stop])
`continue` skips to the next iteration. `break` leaves the loop. `sum += x` adds into `sum`.
#gap
#light(```cpp
for (std::size_t i = 0; i < v.size();
     ++i) {
    v[i] += 1;  // first index is 0
}

while (!v.empty()) {
    v.pop_back();   // drop the last
}
```)
#gap
#note("Read a classic for.")[Initialize once; test before every iteration; run the update after the body, including on `continue`.]

#a(7, "Which function runs?", [A declaration gives the signature callers need. A definition supplies the body.])
```cpp
int scale(int x, int by = 2);

int scale(int x, int by) {
    return x * by;
}

double scale(double x) {
    return x / 100.0;
}
```
#gap
#light(```cpp
scale(5);       // int:    10
scale(5, 3);    // int:    15
scale(5.0);     // double: 0.05
```)
Overloads share a name. An exact match wins here. You can’t overload on return type alone.
#gap
#kick("Two more spellings")
#light(```cpp
auto twice(int n) -> int { return 2*n; }
void ping() { std::cout << "ping"; }
```)
#note("Decode.")[`-> int` is a trailing return type. `void` means the caller gets no value.]

#a(8, "Scope and storage", [Scope tells you where a name works. Lifetime tells you when its object exists.])
```cpp
namespace app {
    constexpr int limit = 8;

    int next_id() {
        static int last{};
        return ++last;
    }
}
```
#gap
#light(```cpp
int limit{3};
{
    int id = app::next_id();   // 1
    int limit{5};              // hides 3
    std::cout << limit;        // 5
}
// id is out of scope
std::cout << limit;            // 3
std::cout << app::limit;       // 8
std::cout << app::next_id();   // 2
```)
#gap
#keys(
  ([`::`], [Qualifies a name with its scope.]),
  ([`static`], [Here, one local persists across calls.]),
  ([`constexpr`], [Here, a compile-time constant.]),
)
#gap
#note("Output.")[`5382` with no spaces. The local `last` survives the return; each ordinary local `id` ends at its closing brace.]

#a(9, "Trace a tiny program", [Predict the output before running it. Mark every assignment to `best` on paper.])
#run("peak.cpp")
```cpp
#include <iostream>
#include <vector>

int main() {
    std::vector<int> xs{-4, -2, -9};
    if (xs.empty()) return 1;

    int best = xs.front();
    for (int x : xs) {
        if (x > best) best = x;
    }
    std::cout << best << '\n';
}
```
#gap
#kick("After each comparison")
#strip([−4 → −4], [−2 → −2], [−9 → −2])
The output is *−2*. Starting `best` at zero would invent a winner that isn’t in the input. The early return protects `front()` on an empty vector.
#gap
#note("Your turn.")[Find the minimum. Change `>` to `<` and predict *−9*. For a library version, look for `std::ranges::min(xs)` in `<algorithm>`; it too needs a nonempty range.]

// 02 / Values & lifetimes
#let b = lesson.with(2)
#b(1, "A copy or an alias?", [When a line begins with `auto`, look for an `&` before deciding which object will change.])
```cpp
int score{7};
auto copy = score;
auto& alias = score;
const auto& view = score;

++copy;
alias += 3;
// ++view;  // error: read-only access
```
#gap
#kick("Two objects, four names")
#strip([`copy` \ 8], [`score` = `alias` \ 10], [`view` sees \ 10])
`alias` is another name for `score`. You can’t rebind it. Assigning to `alias` writes through to `score`. `view` observes the change too.
#gap
#light(```cpp
const int n{4};
auto a = n;   // int, can change
auto& b = n;  // const int&
```)
#gap
#note("Cost.")[`auto v = big_vector;` copies its elements. `const auto& v = big_vector;` just borrows. Copying a view copies only the view.]

#b(2, "Read a pointer", [A pointer holds an address or a null value. A reference must be bound to an object here.])
```cpp
int x{4}, y{8};
int* p = &x;       // address of x
*p = 5;            // x is now 5
p = &y;            // point elsewhere
int n = *p;        // read y: 8

p = nullptr;
if (p) ++*p;       // skipped
```
#gap
#kick("Which part is const?")
#light(```cpp
const int* a = &x;
a = &y;            // OK
// *a = 6;         // error

int* const b = &x;
*b = 6;            // OK
// b = &y;         // error
```)
#gap
Read outward from the name: `a` is a pointer to const int; `b` is a const pointer to int. `int const*` means the same as `const int*`.
#gap
#note("Two checks.")[Is the pointer non-null? Is the object still alive? `if (p)` answers only the first question.]

#b(3, "Read the parameters", [Which functions can change the caller’s data?])
```cpp
struct User {
    std::string name;
    int points{};
};

void reward(User& u, int n) {
    u.points += n;
}
bool wins(const User& u) {
    return u.points >= 10;
}
void reset(User* p) {
    if (p) p->points = 0;
}
```
#gap
#light(```cpp
User ada{"Ada"};
reward(ada, 12);   // mutates ada
bool ok = wins(ada);  // true
reset(&ada);       // back to 0
reset(nullptr);    // no work
```)
#gap
#keys(
  ([`int n`], [Small input, passed by value.]),
  ([`const User&`], [Required, read-only borrow.]),
  ([`User&`], [Required, writable borrow.]),
  ([`User*`], [Nullable here. `p->x` means `(*p).x`.]),
)

#b(4, "When does it die?", [A local object usually dies on scope exit. A reference to that object then *dangles*.])
```cpp
// Broken: returns a dead reference.
const std::string& bad() {
    std::string s{"hi"};
    return s;
}
```
#gap
#kick("Return the object instead")
#light(```cpp
std::string greeting() {
    std::string s{"hi"};
    return s;
}

auto own = greeting();        // OK
const auto& ref = greeting(); // OK
```)
Binding `ref` directly to the returned temporary extends its lifetime to match `ref`. A reference returned by `bad()` can’t revive `s`.
#gap
#kick("A pointer does not extend lifetime")
#light(```cpp
auto p = greeting().c_str();
// dangling after the semicolon
```)
#gap
#note("Undefined behavior.")[C++ puts no requirements on the result. It may appear to work, crash, or change under optimization.]

#b(5, "Strings and views", [A `std::string` owns characters. A `std::string_view` borrows a sequence of them.])
```cpp
std::string file{"log.txt"};
std::string_view path = file;
auto stem = path.substr(0, 3);
auto copy = file.substr(0, 3);

file[0] = 'L';
// stem == "Log", copy == "log"
```
#gap
#strip([`file` \ Log.txt], [`stem` \ Log], [`copy` \ log])
The view stores a pointer and a length. Keep the underlying storage alive and stable. A view can end in the middle of a C string.
#gap
#light(```cpp
std::string_view ok = "Ada"; // literal
// Dangling: temporary std::string
std::string_view bad = file.substr(0, 3);

const char* c = file.c_str();
// null-terminated while valid
```)
#gap
#note("At a C API.")[`stem.data()` points into `"Log.txt"`, not a terminated `"Log"`. Make a `std::string` copy if the API expects a terminator.]

#b(6, "Borrow a sequence", [Use `<span>` for contiguous elements from an array, vector or other contiguous buffer.])
```cpp
void clear(std::span<int> xs) {
    for (int& x : xs) x = 0;
}

int data[]{3, 4, 5, 6};
auto all = std::span{data};
clear(all.subspan(1, 2));
```
#gap
#kick("Offset 1, length 2")
#strip([3], [4 → 0], [5 → 0], [6])
`subspan` slices without copying. Both the offset and length must fit. `data` still owns all four integers.
#gap
#light(```cpp
int sum(std::span<const int> xs) {
    int n{};
    for (int x : xs) n += x;
    return n;
}
std::vector<int> v{4, 5};
// sum(data) == 9; sum(v) == 9
```)
#gap
#note("Const goes inside.")[`const std::span<int>` fixes the view but still permits writes through it. `std::span<const int>` protects the elements.]

#b(7, "What move means", [`std::move` from `<utility>` is a cast. It gives the next operation permission to take resources.])
```cpp
std::string a{"a long message"};
std::string b = a;             // copy
std::string c = std::move(a);  // move

// b and c both say "a long message"
a = "ready";    // OK to reuse
```
#gap
A named variable like `a` is an *lvalue*. The cast produces an *xvalue*, an rvalue that can match a `T&&` overload. The constructor does the move.
#gap
#kick("Take a value, then store it")
#light(```cpp
struct Tag {
    std::string name;
    explicit Tag(std::string s)
        : name(std::move(s)) {}
};
Tag t{b};              // copy, move
Tag u{std::move(c)};   // move, move
```)
#gap
#note("Afterward.")[A moved-from `std::string` is valid but its contents are unspecified. Don’t assume empty. Moving from `const` often copies.]

#b(8, "Cleanup by scope", [*RAII*: resource acquisition is initialization. An object acquires a resource when constructed and releases it when destroyed.])
```cpp
void record(bool ready) {
    std::ofstream log{"run.txt"};
    if (!log) return;

    std::vector<int> data{1, 2};
    if (!ready) return;
    log << data.size() << '\n';
}
```
#gap
#kick("If ready is false and the file opened")
#strip([Open \ `log`], [Build \ `data`], [Destroy \ `data`], [Close \ `log`])
Locals are destroyed in reverse order of construction. Early return and exception unwinding both run destructors.
#gap
#light(```cpp
{
    std::lock_guard guard{mutex};
    update();   // may throw
}               // guard unlocks mutex
```)
#gap
#note("Reading cue.")[A variable that appears unused can still do the most important work in a scope. Look up its destructor, spelled `~Type()`.]

#b(9, "Find two hidden bugs", [Will `clean` remove a leading `#`? Is the result of `first` safe to use?])
```cpp
using Names = std::vector<std::string>;
void clean(Names& names) {
    for (auto s : names) {
        if (s.starts_with('#'))
            s.erase(0, 1);
    }
}

std::string_view first(const Names& v) {
    return v.front().substr(0, 3);
}
```
#gap
`clean` edits copies. `first` returns a view into a temporary string and assumes `v` isn’t empty.
#gap
#light(```cpp
// Fix the loop header:
for (auto& s : names) { /* ... */ }

std::string first(const Names& v) {
    if (v.empty()) return {};
    return v.front().substr(0, 3);
}
```)
#gap
#note("Check.")[With `{"#Ada"}`, cleaning then calling `first` now yields an owned `"Ada"`.]

// 03 / Collections & text
#let c = lesson.with(3)
#c(1, "Start with a vector", [Reach for `<vector>` first when the number of elements can change. Storage is contiguous.])
```cpp
std::vector<int> a(3, 7); // 7, 7, 7
std::vector<int> b{3, 7}; // 3, 7

b.reserve(8);     // space for at least 8
b.push_back(9);   // 3, 7, 9
b[1] = 4;         // 3, 4, 9
b.pop_back();     // 3, 4
b.resize(4);      // 3, 4, 0, 0
```
#gap
#strip([`[0]` \ 3], [`[1]` \ 4], [`[2]` \ 0], [`[3]` \ 0])
`size()` is 4. `capacity()` is at least 8. Reserved storage beyond `size()` is *not* a set of extra elements you can index.
#gap
#light(```cpp
auto n = b.at(1);     // 4
// b.at(4);           // throws
// b[4];              // undefined

std::vector<std::string> rows;
rows.emplace_back(3, '*'); // "***"
```)
#gap
#note("Construction.")[`push_back` adds a value. `emplace_back` forwards arguments to an element’s constructor in place.]

#c(2, "Iterators mark positions", [Most algorithms use a half-open interval: include `begin()`, stop just before `end()`.])
```cpp
std::vector<int> v{10, 20, 30};
auto it = std::find(
    v.begin(), v.end(), 20);

if (it != v.end()) {
    *it = 21;
    ++it;
    // *it is now 30
}
```
#gap
#kick("Positions after the increment")
#strip([`begin` \ 10], [\ 21], [`it` \ 30], [`end` \ stop])
An iterator behaves like a position you can advance. `*it` accesses the element. `end()` is a boundary; never dereference it.
#gap
#light(```cpp
// Same lookup using <algorithm>
auto pos = std::ranges::find(v, 99);
bool missing = pos == v.end(); // true
```)
#gap
#note("Empty range.")[If `begin() == end()`, there are no elements. Many ranges use a distinct *sentinel* type for the end test.]

#c(3, "When iterators break", [Vector reallocation invalidates all pointers, references and iterators into the old storage.])
```cpp
std::vector<int> v{1, 2, 3};
int& first = v.front();
v.push_back(4); // might reallocate
// ++first;     // not safe to assume
++v.front();     // fresh lookup
```
#gap
#kick("Erase while walking")
#light(```cpp
auto it = v.begin();
while (it != v.end()) {
    if (*it % 2 == 0)
        it = v.erase(it);
    else ++it;
}
// v is now {3}
```)
Vector erasure invalidates positions at and after the erased element. `erase` returns a fresh iterator to the next element or `end()`.
#gap
#light(```cpp
std::erase_if(v, [](int x) {
    return x % 2 == 0;
});
```)
#note("Cost.")[Repeated shifting can take quadratic time. `erase_if` compacts the vector once.]

#c(4, "Pick a container", [Choose based on the operations you repeat.])
```cpp
std::array<int, 3> rgb{4, 8, 9};
std::deque<int> tasks{2, 3};
tasks.push_front(1);  // 1, 2, 3

std::queue<int> q;
q.push(5);
int next = q.front();
q.pop();    // removes, returns void
```
#gap
#keys(
  ([`array<T,N>`], [Fixed length, contiguous.]),
  ([`vector<T>`], [Fast indexing. Amortized constant-time append.]),
  ([`deque<T>`], [Fast at both ends. Indexed, not contiguous.]),
  ([`list<T>`], [Linked nodes. Cheap splice; no indexing.]),
  ([`stack<T>`], [Last in, first out: `top()`.]),
  ([`queue<T>`], [First in, first out: `front()`.]),
  ([`priority_queue<T>`], [Largest on top by default. Header: `<queue>`.]),
)
#gap
#note("Read the type.")[`std::array<int, 3>` always has three elements; `std::vector<int>{3}` has one element whose value is 3.]

#c(5, "Look up a key", [A map associates each unique key with a value. A set stores just the keys.])
```cpp
std::map<std::string, int> counts;
++counts["tea"];    // inserts 0, then +1
++counts["tea"];    // 2

if (auto it = counts.find("tea");
    it != counts.end()) {
    std::cout << it->second;  // 2
}
```
The `if` initializer scopes `it` to the test and its branches. `it->first` is the key, `it->second` the mapped value.
#gap
#light(```cpp
bool seen = counts.contains("milk");
counts.try_emplace("tea", 8);  // kept 2
counts.at("tea") += 1;         // 3

std::set<int> ids{7, 7, 4};   // 4, 7
```)
#gap
#keys(
  ([`map`, `set`], [Sorted keys. Logarithmic lookup.]),
  ([`unordered_map` \ `unordered_set`], [Hash lookup: average constant, worst linear. No sorted order.]),
)
#gap
#note("Surprise.")[`counts["milk"]` inserts a missing key. Use `find` or `contains` for a read-only check.]

#c(6, "Unpack a result", [A structured binding gives names to the parts of a pair, tuple, array or suitable class.])
```cpp
std::map<int, std::string> m;
auto [it, added] = m.emplace(7, "Ada");
// added == true; it->second == "Ada"

for (auto& [id, name] : m) {
    name += "!";  // changes the map
    // id = 8;    // map keys are const
}
```
#gap
#kick("A copy unless you ask for a reference")
#light(```cpp
std::pair p{2, 9};
auto [x, y] = p;
x = 5;            // p.first is still 2
auto& [a, b] = p;
a = 6;            // p.first is now 6
```)
#gap
#kick("Older code · tying existing variables")
#light(```cpp
auto row = std::tuple{7, "Ada", true};
int id{};
bool active{};
std::tie(id, std::ignore, active) = row;
// id == 7, active == true
```)
#gap
#note("Distinction.")[`auto [x, y]` declares names. `std::tie(x, y)` targets existing variables.]

#c(7, "Slice text carefully", [A delimiter search returns an index or `npos`. Test for failure *before* computing the next index.])
```cpp
std::string_view s{"id=42"};
auto at = s.find('=');
if (at != std::string_view::npos) {
    auto key = s.substr(0, at);
    auto val = s.substr(at + 1);
    // key == "id", val == "42"
}
```
#gap
#strip([0 \ `i`], [1 \ `d`], [2 \ `=`], [3 \ `4`], [4 \ `2`])
`substr(pos, count)` takes a *length*, not an end position. An omitted count takes the rest. A starting position beyond the end throws.
#gap
#kick("Consume a prefix without copying")
#light(```cpp
std::string_view line{"  note.txt"};
while (line.starts_with(' '))
    line.remove_prefix(1);

bool txt = line.ends_with(".txt");
bool dot = line.contains('.'); // C++23
```)
#gap
#note("Text units.")[With UTF-8 in a `std::string`, `size()` counts bytes. Slicing at an arbitrary byte can split a character.]

#c(8, "Read a line or a token", [`>>` extracts a formatted value. `std::getline` reads through a delimiter and discards it.])
```cpp
std::istringstream in{"2\nred fox\n"};
int n{};
std::string line;

if (in >> n) {
    std::getline(in, line); // ""
    std::getline(in, line); // "red fox"
}
```
The first call sees the newline left by `>>`. If leading whitespace is disposable, use `std::getline(in >> std::ws, line)` instead.
#gap
#kick("Parse one record at a time")
#light(```cpp
std::string row;
while (std::getline(std::cin, row)) {
    std::istringstream fields{row};
    std::string item;
    int qty{};
    if (fields >> item >> qty)
        std::cout << item << ':' << qty
                  << '\n';
}
```)
#gap
#note("Input: tea 3 bags.")[Prints `tea:3`. Extra fields are ignored. Loop on the read itself; `!in.eof()` can still precede a failed read.]

#c(9, "Build a word counter", [Trace `"red blue red"` through the loop. Which word comes out first?])
#run("words.cpp")
```cpp
#include <iostream>
#include <map>
#include <sstream>
#include <string>

int main() {
    std::istringstream in{
        "red blue red"};
    std::map<std::string, int> freq;
    std::string word;
    while (in >> word) ++freq[word];
    for (const auto& [w, n] : freq)
        std::cout << w << ' ' << n
                  << '\n';
}
```
#gap
#kick("Output · key order")
#light(```text
blue 1
red 2
```)
New keys start at zero. `++` increments the count. The second loop borrows each entry.
#gap
#note("Try it.")[Use `std::cin` instead of `in`. The tokens `Red red red,` make three keys.]

// 04 / Algorithms & ranges
#let d = lesson.with(4)
#d(1, "Decode a lambda", [A lambda is a callable object. Read it as `[captures] (parameters) { body }`.])
```cpp
int limit{5};
auto over = [limit](int n) {
    return n > limit;
};
auto live = [&limit](int n) {
    return n > limit;
};

limit = 10;
bool a = over(7);  // true: saved 5
bool b = live(7);  // false: reads 10
```
#gap
#keys(
  ([`[]`], [No captures.]),
  ([`[=]` / `[&]`], [Capture locals by copy / reference by default.]),
  ([`[this]`], [Pointer to current object.]),
  ([`[p = std::move(p)]`], [Move into the capture.]),
)
#gap
#light(```cpp
auto next = [n = 0]() mutable {
    return ++n;    // edits saved copy
};
// next() → 1, next() → 2
```)
#gap
#note("Escaping callback?")[If it runs later, make sure every referenced object will still be alive.]

#d(2, "Ask the range", [In `<algorithm>`, a predicate is a callable used as a yes/no test. Start with the question.])
```cpp
std::vector<int> v{3, 0, -1, 5};
auto neg = [](int x) { return x < 0; };

namespace r = std::ranges;
auto it = r::find_if(v, neg);
if (it != v.end())
    std::cout << *it;   // -1
```
#gap
#light(```cpp
r::any_of(v, neg);    // true
r::all_of(v, neg);    // false
r::none_of(v, neg);   // false
r::count_if(v, neg);  // 1
r::count(v, 0);       // 1
```)
`r` aliases `std::ranges`. `find_if` stops at the first match; `count_if` checks every element.
#gap
#kick("Find by a field · projection")
#light(```cpp
struct Job { int id; };
std::vector<Job> jobs{{7}, {9}};
auto j = r::find(jobs, 9, &Job::id);
// j points to the second Job
```)
#note("Empty input.")[`any_of` is false. `none_of` and `all_of` are both true.]

#d(3, "Sort, then search", [A comparator defines order. A projection selects what to compare.])
```cpp
struct Row {
    std::string name;
    int rank;
};
std::vector<Row> v{
    {"Jo", 2}, {"Bo", 1}, {"Li", 2}
};
std::ranges::stable_sort(
    v, {}, &Row::rank);
```
#gap
#strip([Bo \ 1], [Jo \ 2], [Li \ 2])
`{}` means ascending here. `stable_sort` keeps ties in input order. Plain `sort` needn’t.
#gap
#light(```cpp
auto it = std::ranges::lower_bound(
    v, 2, {}, &Row::rank);
if (it != v.end() && it->rank == 2)
    std::cout << it->name;   // Jo
```)
`lower_bound` finds the first rank *at least* 2. Search with the same ordering you sorted by.
#gap
#note("Strict order.")[`less(x, x)` must be false. Use `<`, never `<=`. For descending numbers use `std::greater{}`.]

#d(4, "The erase–remove idiom", [Older algorithms rearrange the elements in a range but can’t shrink the owning container.])
```cpp
std::vector<int> v{2, 0, 4, 0};
auto tail = std::remove(
    v.begin(), v.end(), 0);
// size is still 4
v.erase(tail, v.end()); // size is 2
```
#gap
#kick("After remove, before erase")
#strip([`[0]` \ 2], [`[1]` \ 4], [`tail` \ ?], [`[3]` \ ?])
Only the prefix before `tail` is the result. Values in the tail are unspecified. For a vector in modern C++, just write `std::erase(v, 0)`.
#gap
#kick("Deduplicate · equal neighbors only")
#light(```cpp
std::vector<int> ids{4, 1, 4, 2, 2};
std::ranges::sort(ids);
auto rest = std::ranges::unique(ids);
ids.erase(rest.begin(), rest.end());
// 1, 2, 4
```)
#gap
#note("Predict.")[Skip the sort and only the adjacent pair collapses: `4, 1, 4, 2`. Sorting first trades original order for global deduplication.]

#d(5, "Transform and reduce", [Transform writes one result per input. A fold combines many values into one accumulator.])
```cpp
std::vector<int> v{2, 3, 4};
std::vector<int> squares;
std::ranges::transform(
    v, std::back_inserter(squares),
    [](int n) { return n * n; });
```
`std::back_inserter` from `<iterator>` turns each write into `push_back`. Writing at `squares.begin()` would require enough existing elements.
#gap
#strip([2 → 4], [3 → 9], [4 → 16])
#light(```cpp
// <numeric>
auto sum = std::accumulate(
    squares.begin(), squares.end(), 0);
// ((0 + 4) + 9) + 16 == 29
```)
#gap
#kick("C++23 · left fold")
#light(```cpp
auto total = std::ranges::fold_left(
    squares, 0, std::plus{});
```)
#gap
#note("Type trap.")[`accumulate` uses the seed’s type. For doubles use `0.0`, not `0`, or each step can discard the fractional part.]

#d(6, "Read a lazy pipeline", [Pipe a range into an adaptor with `|`. Views do the work as you iterate.])
```cpp
namespace vw = std::views;
std::vector<int> v{1, 2, 3, 4, 6};

auto first_two = v
    | vw::filter([](int n) {
          return n % 2 == 0;
      })
    | vw::transform([](int n) {
          return n * 10;
      })
    | vw::take(2);

for (int x : first_two)
    std::cout << x << ' ';
```
#gap
#keys(
  ([`filter`], [Keep even inputs: 2, 4, 6.]),
  ([`transform`], [Multiply by 10 on access.]),
  ([`take(2)`], [Expose at most two results: *20 40*.]),
)
#gap
#light(```cpp
for (int i : std::views::iota(2, 5))
    std::cout << i;  // 234
```)
#gap
#note("Lifetime.")[This pipeline borrows `v`. Don’t return it from a function where `v` is a local.]

#d(7, "C++23 range recipes", [Use `<ranges>` to pair, index or collect items. These additions need recent library support.])
```cpp
namespace vw = std::views;
std::vector<int> a{4, 6, 8};
std::vector<int> b{1, 3};
for (auto [x, y] : vw::zip(a, b))
    std::cout << x + y << ' '; // 5 9
```
`zip` ends at the shortest input. Each pair here contains references, so assigning `x` would change `a`.
#gap
#light(```cpp
for (auto [i, x] : vw::enumerate(a))
    std::cout << i << ':' << x << ' ';
// 0:4 1:6 2:8
```)
#gap
#kick("Collect values into a new owner")
#light(```cpp
auto out = a | vw::take(2)
    | std::ranges::to<std::vector>();
a[0] = 0;   // out still holds 4, 6
```)
#gap
#note("Fallback.")[No `ranges::to` yet? Create an empty vector and call `std::ranges::copy(view, std::back_inserter(out))`. For feature checks, see #jump(68, "Macros").]

#d(8, "A view can outlive data", [A view may borrow its source, own it, or generate values. Trace the owner before storing the result.])
```cpp
// Broken: xs is an lvalue, so the view
// refers to a local vector.
auto broken() {
    std::vector<int> xs{3, 5, 7};
    return xs | std::views::take(2);
}
```
#gap
#kick("C++23 · pass ownership to the view")
#light(```cpp
auto safe() {
    return std::vector{3, 5, 7}
        | std::views::take(2);
}
// The pipeline owns the moved vector.
```)
If the consumer needs a simple independent result, returning a vector by value also works.
#gap
#light(```cpp
auto pos = std::ranges::find(
    std::vector{1, 2, 3}, 2);
// pos is std::ranges::dangling
// *pos;  // compile error
```)
#gap
#note("Why?")[The temporary dies at the semicolon. The algorithm withholds an unsafe iterator.]

#d(9, "Rank the best scores", [Keep the two largest distinct scores. Predict what happens with only one distinct score.])
#run("scores.cpp")
```cpp
#include <algorithm>
#include <functional>
#include <iostream>
#include <ranges>
#include <vector>

int main() {
    std::vector v{6, 4, 9, 9, 6};
    std::ranges::sort(v, std::greater{});
    auto tail = std::ranges::unique(v);
    v.erase(tail.begin(), tail.end());

    for (int x : v | std::views::take(2))
        std::cout << x << '\n';
}
```
#gap
#kick("Trace")
#keys(
  ([`sort`], [`9 9 6 6 4`]),
  ([`unique`], [`9 6 4` followed by two unspecified values.]),
  ([`erase`], [`9 6 4` is the whole vector.]),
  ([`take(2)`], [Print 9 and 6, one per line.]),
)
#gap
#note("Edge cases.")[With `{5, 5}` the loop prints 5 once. With an empty `std::vector<int>` the loop runs zero times.]

// 05 / Classes & ownership
#let e = lesson.with(5)
#e(1, "Data or abstraction?", [Use a `struct` for related data. Reach for a `class` when operations must preserve a rule.])
```cpp
struct Point { double x{}, y{}; };

Point p{.x = 2, .y = 3};
Point q{.y = 5};   // x defaults to 0
p.x += q.y;        // p.x is 7
```
Designated initializers name aggregate members in declaration order. You can skip fields but can’t reorder them.
#gap
#light(```cpp
class Level {
    int value_{};
public:
    void up() {
        if (value_ < 10) ++value_;
    }
    int get() const { return value_; }
};
Level a;
// a.value_ = 20;  // private
```)
#gap
#note("Same machinery.")[`struct` defaults to public access and inheritance; `class` defaults to private. Both can have methods and constructors.]

#e(2, "Construct a valid object", [Before the constructor body runs, C++ builds bases, then data members in declaration order.])
```cpp
class Label {
    std::string text_;
    std::size_t bytes_;
public:
    explicit Label(std::string text)
        : text_(std::move(text)),
          bytes_(text_.size()) {}

    std::size_t size() const {
        return bytes_;
    }
};
```
#gap
#strip([`text_` \ "Hi"], [`bytes_` \ 2], [Body \ `{}`])
The colon starts a *member initializer list*. Each member is built directly. Putting `bytes_` first in the class would read `text_` before it exists.
#gap
#light(```cpp
std::string s{"Hi"};
Label a{s};      // direct: OK
// Label b = s;  // implicit: blocked
```)
#gap
#note("Why explicit?")[It prevents an accidental implicit conversion. `void draw(Label);` now requires `draw(Label{s})` instead of `draw(s)`.]

#e(3, "Read method qualifiers", [Read past the closing `)`. Qualifiers describe the object that can call a method and what the call promises.])
```cpp
class Box {
    int n_{};
public:
    int get() const noexcept {
        return this->n_;
    }
    int& value() & { return n_; }
    static Box empty() { return {}; }
};
```
#gap
#keys(
  ([`this`], [Pointer to the current object. Usually implicit.]),
  ([`const`], [Can call on a const object. Ordinary data members can’t be changed through `this`.]),
  ([`noexcept`], [An escaping exception terminates the program.]),
  ([`&` after `()`], [Here, requires a non-const lvalue box.]),
  ([`static`], [No `this`. Call through the class name.]),
)
#gap
#light(```cpp
Box b = Box::empty();
b.value() = 9;  // returns int&
const Box c = b;
int x = c.get();    // 9
// Box{}.value();   // temporary: error
```)

#e(4, "Operators are functions", [When `a < b` or `out << a` involves a class, look for a matching `operator` declaration.])
```cpp
struct Date {
    int year, month, day;
    auto operator<=>(const Date&) const
        = default;
};

Date a{2025, 12, 31}, b{2026, 1, 1};
bool earlier = a < b;  // true
bool same = a == b;    // false
```
With `<compare>`, the defaulted three-way comparison checks members in declaration order. Here it also supplies equality.
#gap
#kick("A free function · same namespace as Date")
#light(```cpp
std::ostream& operator<<(
    std::ostream& os, const Date& d) {
    return os << d.year << '/'
              << d.month << '/' << d.day;
}

// std::cout << b;  // 2026/1/1
```)
#gap
#note("Chaining.")[Each `<<` returns the stream for the next insertion. A `friend` declaration can grant a free function access to private fields.]

#e(5, "One owner at a time", [Use a value when you can. Use `std::unique_ptr<T>` from `<memory>` when ownership needs to move separately from the object.])
```cpp
struct Job { int id; };
auto job = std::make_unique<Job>(7);

Job* observer = job.get();  // borrows
auto next = std::move(job);
// job is null, next owns Job{7}
int id = observer->id;      // still 7
```
#gap
#strip([`job` \ null], [`next` \ owns Job], [`observer` \ sees Job])
Moving the smart pointer transfers ownership. It doesn’t move the `Job` itself.
#gap
#light(```cpp
void process(std::unique_ptr<Job> p) {
    if (p) std::cout << p->id;
}   // destroys the owned Job

// At the call site:
process(std::move(next));
// observer now dangles
```)
#gap
#note("Decode the API.")[Pass `Job&` to borrow a job, `Job*` for an optional borrow, `unique_ptr<Job>` to give ownership away.]

#e(6, "Copy, move, destroy", [*Rule of zero:* let members handle copying, moving and cleanup.])
```cpp
struct Image {
    std::vector<unsigned char> pixels;
};
Image a{{1, 2}};
Image b = a;          // independent copy
b = std::move(a);     // move assignment
```
#gap
#light(```cpp
struct Buffer {
    std::unique_ptr<int[]> data;
    Buffer() = default;
    ~Buffer() = default;
    Buffer(const Buffer&) = delete;
    Buffer& operator=(const Buffer&)
        = delete;
    Buffer(Buffer&&) noexcept = default;
    Buffer& operator=(Buffer&&) noexcept
        = default;
};
```)
`= delete` forbids an operation. `= default` requests the compiler’s version. The pointer alone would already make `Buffer` move-only.
#gap
#note("Rule of five.")[Declaring a destructor suppresses implicit moves. Review both copy and both move operations too.]

#e(7, "Share only when needed", [`std::shared_ptr` shares lifetime. `std::weak_ptr` observes without keeping the object alive.])
```cpp
auto p = std::make_shared<int>(7);
std::weak_ptr<int> w = p;
{
    auto q = p;   // second owner
    p.reset();    // q still owns it
    if (auto s = w.lock())
        std::cout << *s;   // 7
}
// last owner gone; w.lock() is empty
```
#gap
#kick("Break a cycle")
#light(```cpp
struct Node {
    std::shared_ptr<Node> child;
    std::weak_ptr<Node> parent;
};
auto root = std::make_shared<Node>();
root->child = std::make_shared<Node>();
root->child->parent = root;
```)
If both edges owned their targets, releasing `root` would leave a cycle keeping both objects alive.
#gap
#note("Threading.")[Sharing lifetime doesn’t protect the data. Two threads writing the same `int` still need synchronization.]

#e(8, "Follow virtual dispatch", [A virtual call through a base pointer or reference can run code from a derived class.])
```cpp
struct Shape {
    virtual double area() const = 0;
    virtual ~Shape() = default;
};

struct Square final : Shape {
    double side{3};
    double area() const override {
        return side * side;
    }
};
```
#gap
#light(```cpp
Square sq;
const Shape& s = sq;
double a = s.area();  // Square → 9
```)
#gap
#keys(
  ([`= 0`], [Pure virtual. `Shape` is abstract.]),
  ([`override`], [Check for a matching base virtual.]),
  ([`final`], [No further derivation here.]),
  ([`virtual ~`], [Destroy through a base pointer.]),
)
#gap
#note("Slicing.")[Copying into a concrete base value loses the derived part. Pass a reference or pointer for dynamic behavior.]

#e(9, "Trace an owning call", [Where is the object created? Who deletes it? Which `run` gets called?])
#run("jobs.cpp")
```cpp
#include <iostream>
#include <memory>
#include <utility>

struct Job {
    virtual void run() = 0;
    virtual ~Job() = default;
};
struct Ping : Job {
    void run() override {
        std::cout << "ping\n";
    }
};
void execute(std::unique_ptr<Job> job) {
    if (job) job->run();
}
int main() {
    auto p = std::make_unique<Ping>();
    execute(std::move(p));
}
```
#gap
#note("Trace.")[Ownership moves from `p` to `job`. Virtual dispatch prints `ping`. On return the virtual destructor cleans up the whole `Ping`. Remove `std::move` and the call fails: `p` can’t be copied.]

// 06 / Errors & I/O
#let f = lesson.with(6)
#f(1, "A value might be absent", [Use `<optional>` when absence is ordinary and callers don’t need a reason.])
```cpp
std::optional<int> first_even(
    std::span<const int> xs) {
    for (int n : xs)
        if (n % 2 == 0) return n;
    return std::nullopt;
}

int a[]{3, 0, 4};
auto n = first_even(a);
if (n) std::cout << *n;  // prints 0
```
#gap
`if (n)` tests for an engaged optional. It does *not* test the truth of the stored integer.
#gap
#light(```cpp
std::optional<std::string> name;
auto s = name.value_or("guest");
// s == "guest"; name still empty
name = "Ada";
auto len = name->size();  // 3
name.reset();
```)
#gap
#keys(
  ([`*n`, `n->`], [Require a value in C++23. Check first.]),
  ([`n.value()`], [Throws `bad_optional_access` if empty.]),
  ([`n.value_or(x)`], [Returns a value or the fallback. `x` is evaluated even on success.]),
)

#f(2, "Return a reason", [C++23’s `std::expected<T, E>` holds either a successful `T` or an error `E`. Include `<expected>`.])
```cpp
enum class Error { empty, too_long };
using Name = std::expected<
    std::string, Error>;

[[nodiscard]]
Name check(std::string_view s) {
    if (s.empty())
        return std::unexpected(
            Error::empty);
    if (s.size() > 12)
        return std::unexpected(
            Error::too_long);
    return std::string{s};
}
```
#gap
#light(```cpp
if (auto n = check(""); n)
    std::cout << *n;
else if (n.error() == Error::empty)
    std::cerr << "missing name\n";
```)
`enum class` scopes the names. `[[nodiscard]]` asks for a warning on discarded results.
#gap
#note("Contract.")[Use `*n` on success, `n.error()` on failure. No success value? Use `std::expected<void, Error>`.]

#f(3, "Parse the whole number", [`std::from_chars` in `<charconv>` reports both an error code and where it stopped. Check both.])
```cpp
using Number = std::expected<int,
                             std::errc>;
Number parse(std::string_view s) {
    using enum std::errc;
    if (s.empty())
        return std::unexpected(
            invalid_argument);
    int n{};
    auto end = s.data() + s.size();
    auto [p, ec] = std::from_chars(
        s.data(), end, n);
    if (ec != std::errc{})
        return std::unexpected(ec);
    if (p != end)
        return std::unexpected(
            invalid_argument);
    return n;
}
```
#gap
#strip([`"42"` \ 42], [`"42x"` \ leftover], [`" 42"` \ invalid])
An overflow produces `result_out_of_range`. Integer parsing skips no whitespace. A valid prefix alone would accept `"42x"` as 42.
#gap
#note("Syntax.")[`using enum` brings the named enumerators into scope. `std::errc{}` is the zero value: no error.]

#f(4, "Chain fallible steps", [In C++23, `optional` and `expected` can run another operation only if a value is present.])
```cpp
using Result = std::expected<int, int>;
Result half(int n) {
    if (n % 2 != 0)
        return std::unexpected(n);
    return n / 2;
}
auto inc = [](int n) { return n + 1; };
auto x = half(12).and_then(half)
                 .transform(inc);
// 12 → 6 → 3 → 4
```
#gap
#light(```cpp
auto y = half(10).and_then(half)
                 .transform(inc);
// 10 → 5 → error(5); transform skipped
```)
#gap
#keys(
  ([`transform`], [Wrap a plain return value.]),
  ([`and_then`], [Return another result, preserving the error type.]),
  ([`or_else`], [On failure, return a result with the same value type.]),
  ([`transform_error`], [Map an `expected` error.]),
)
#gap
#note("Version check.")[A library may supply `expected` before it supplies these methods. See #jump(68, "feature tests").]

#f(5, "Follow an exception", [`throw` transfers control to a matching handler, unwinding scopes on the way.])
```cpp
int checked(int n) {
    if (n < 0)
        throw std::invalid_argument(
            "negative count");
    return n;
}

try {
    std::vector<int> v{1, 2};
    v.at(checked(-1)) = 7;
} catch (const std::exception& e) {
    std::cerr << e.what() << '\n';
}
```
#gap
#strip([`checked` \ throws], [`v` \ destroyed], [`catch` \ prints error])
Catch by const reference to avoid slicing. Put specific handlers before general ones.
#gap
#light(```cpp
catch (...) {      // catch anything
    throw;         // rethrow unchanged
}
```)
#gap
#note("Boundary.")[Don’t let an exception escape a `noexcept` function or a destructor during unwinding. The program terminates.]

#f(6, "One of several types", [`std::variant` tracks which alternative is active.])
```cpp
using Cell = std::variant<
    int, std::string>;
Cell c = 42;

if (auto p = std::get_if<int>(&c))
    std::cout << *p;      // 42

c = std::string{"OK"};
// get_if<int>(&c) now returns nullptr
```
#gap
#kick("Visit whichever value is active")
#light(```cpp
std::visit([](const auto& value) {
    std::cout << value << '\n';
}, c);
// OK
```)
This generic lambda must work for every alternative. Both types support `<<`.
#gap
#keys(
  ([`get_if<T>`], [Pointer if active, null otherwise.]),
  ([`get<T>`], [Throws `bad_variant_access` on a mismatch.]),
  ([`holds_alternative<T>`], [Boolean test for `T`.]),
)
#gap
#note("Modeling.")[Use an enum for labels, a variant for different payloads.]

#f(7, "Open and read a file", [Use `<filesystem>` for paths and `<fstream>` for streams. Check opening and reading separately.])
```cpp
namespace fs = std::filesystem;
fs::path dir{"data"};
auto file = dir / "items.txt";

std::ifstream in{file};
if (!in) {
    std::cerr << "open failed\n";
    return 1;
}
std::string line;
while (std::getline(in, line))
    std::cout << line << '\n';
if (in.bad() || !in.eof()) return 2;
```
#gap
`/` joins paths. A final line without a newline still counts. A failed stream tests false.
#gap
#light(```cpp
std::error_code ec;
auto bytes = fs::file_size(file, ec);
if (ec) std::cerr << ec.message();
else std::cout << bytes;
```)
#gap
#note("Two styles.")[Omit `ec` and `file_size(file)` throws `filesystem_error` on failure instead.]

#f(8, "Format the output", [C++20’s `<format>` builds a string. C++23’s `<print>` writes formatted output directly.])
```cpp
auto s = std::format(
    "{}: {:04} @ {:.2f}", "tea", 7, 2.5);
// "tea: 0007 @ 2.50"

std::println("{}", s);   // adds newline
std::print("{:x}", 255); // ff
```
#gap
#keys(
  ([`{}`], [Next argument, default format.]),
  ([`{:04}`], [Pad with zeros to width four.]),
  ([`{:.2f}`], [Fixed point, two decimal places.]),
  ([`{:>8}`], [Right-align in width eight.]),
  ([`{{` and `}}`], [Literal braces.]),
)
#gap
#kick("Older code · streams and manipulators")
#light(```cpp
// <iostream> and <iomanip>
std::cout << std::fixed
          << std::setprecision(2)
          << 2.5 << '\n';  // 2.50
```)
#gap
#note("Why did the next line change?")[Stream flags like `fixed` persist. `std::setw` normally affects only the next formatted field.]

#f(9, "Validate a port", [Accept a decimal port from 1 through 65535.])
#run("port.cpp")
```cpp
#include <charconv>
#include <expected>
#include <iostream>
#include <string_view>

using Text = std::string_view;
std::expected<unsigned, Text>
port(Text s) {
    if (s.empty())
        return std::unexpected("empty");
    unsigned n{};
    auto end = s.data() + s.size();
    auto [p, e] = std::from_chars(
        s.data(), end, n);
    if (e != std::errc{} || p != end)
        return std::unexpected("syntax");
    if (n == 0 || n > 65535)
        return std::unexpected("range");
    return n;
}
int main() {
    auto r = port("443");
    if (r) std::cout << *r;
    else std::cerr << r.error();
}
```
#gap
#note("Trace.")[`"443"` prints 443. `"0"` gives `range`; `"8x"`, `"-1"` and unsigned overflow give `syntax`.]

// 07 / Generic code
#let g = lesson.with(7)
#g(1, "Substitute a type", [To read a template, pick one call site and replace each type parameter with a concrete type.])
```cpp
template<class T>
T twice(T x) { return x + x; }

int a = twice(3);             // 6
auto b = twice(1.5);          // 3.0
auto c = twice<double>(3);    // 6.0
auto d = twice(std::string{"ha"});
// d == "haha"
```
#gap
`class T` and `typename T` both introduce a type parameter. The compiler deduces `T` from the argument unless you specify it.
#gap
#kick("One T or two independent types?")
#light(```cpp
template<class T>
T add(T a, T b) { return a + b; }

auto plus(auto a, auto b) {
    return a + b;
}
// add(1, 2.5);     // conflicting T
// plus(1, 2.5);    // double: 3.5
```)
#gap
#note("Why not")[`twice("ha")`? The literal decays to a pointer here. You can’t add two pointers.]

#g(2, "Types inside types", [A template can take types, values or both. Each specialization is a distinct type.])
```cpp
template<class T, std::size_t N>
struct Row {
    std::array<T, N> cells{};
    using value_type = T;
};

using Triple = Row<int, 3>;
Triple t;
Triple::value_type n = t.cells[0]; // 0
```
#gap
#light(```cpp
template<class C>
void append_zero(C& c) {
    typename C::value_type x{};
    c.push_back(x);
}
```)
`typename` tells the parser that a qualified name depending on `C` denotes a type. `using` creates an alias, not a new type.
#gap
#kick("Class template argument deduction · CTAD")
#light(```cpp
std::pair p{7, 2.0};  // pair<int,double>
std::array a{3, 4};   // array<int,2>
```)
#note("Headers.")[Callers generally need to see template definitions to instantiate them.]

#g(3, "Read a constraint", [A concept names a requirement. Constraints filter which overloads participate.])
```cpp
template<std::integral T>
bool even(T x) { return x % 2 == 0; }

// even(4);     // OK
// even(4.5);   // constraint fails
```
#gap
#kick("Same constraint, two other spellings")
#light(```cpp
template<class T>
    requires std::integral<T>
bool even(T x) { return x % 2 == 0; }

bool even(std::integral auto x) {
    return x % 2 == 0;
}
```)
#gap
#kick("Define what a caller needs")
#light(```cpp
template<class T>
concept Sized = requires(const T& x) {
    { x.size() } ->
        std::convertible_to<std::size_t>;
};
```)
#gap
#note("Read it.")[`x.size()` must compile and convert to `size_t`. It isn’t run. Include `<concepts>`.]

#g(4, "Unpack type traits", [Older templates can hide a constraint in the return type. Find the boolean test.])
```cpp
template<class T>
std::enable_if_t<std::is_integral_v<T>,T>
twice(T x) {
    return x + x;
}
```
For integral `T` the return type is `T`. Otherwise the overload drops out. *SFINAE* means “substitution failure is not an error.”
#gap
#kick("Modern equivalent")
#light(```cpp
template<std::integral T>
T twice(T x) { return x + x; }
```)
#gap
#kick("Decode the suffixes · type_traits")
#light(```cpp
using X = const int&;
using Y = std::remove_cvref_t<X>;
static_assert(std::is_same_v<Y, int>);

// Before shorthand aliases:
using Z = std::remove_reference<X>::type;
// Z is const int
```)
#gap
#note("Convention.")[`_t` usually gives a nested `::type`. `_v` gives a `::value`. The `cv` in `remove_cvref` means const and volatile.]

#g(5, "When does it run?", [`constexpr` functions can run at compile time. `consteval` functions require constant evaluation for ordinary calls.])
```cpp
constexpr int square(int n) {
    return n * n;
}
static_assert(square(6) == 36);

int n{5};
auto x = square(n);   // runtime
```
#gap
#light(```cpp
consteval int bit(int b) { return 1<<b; }
constexpr int flag = bit(3);  // 8
// bit(n);  // n isn't constant
```)
#gap
#light(```cpp
template<class T>
auto as_text(const T& x) {
    if constexpr (std::integral<T>)
        return std::to_string(x);
    else
        return x.str();
}
```)
#gap
#note("Try as_text(42).")[For `int`, the `else` branch is discarded. A normal `if` would check both branches and reject `x.str()`.]

#g(6, "What decltype keeps", [`decltype` inspects a type without evaluating the expression.])
```cpp
int n{5};
int& r = n;

auto a = r;          // int
decltype(r) b = r;   // int&
decltype(n) c = n;   // int
decltype((n)) d = n; // int&
```
For a plain name you get the declared type. Otherwise: lvalue `(n)` gives `int&`, xvalue `std::move(n)` gives `int&&`, prvalue `5` gives `int`.
#gap
#kick("Return what indexing returns")
#light(```cpp
decltype(auto) first(std::vector<int>& v)
{
    return v.at(0);
}
std::vector<int> v{2};
first(v) = 8;         // v[0] becomes 8
```)
Plain `auto` would copy the integer. `decltype(auto)` preserves the reference.
#gap
#note("Danger.")[With `decltype(auto)`, `return (local);` can dangle where `return local;` would return a value.]

#g(7, "Forward an argument", [In a deduced `T&&` parameter, `T` can itself be a reference. That makes this a *forwarding reference*.])
```cpp
void use(const std::string&); // borrow
void use(std::string&&);      // rvalue

template<class T>
void relay(T&& x) {
    use(std::forward<T>(x));
}
std::string s{"tea"};
// relay(s);                  // borrow
// relay(std::string{"tea"}); // rvalue
```
#gap
#keys(
  ([`relay(s)`], [`T` is `std::string&`. The reference collapses to an lvalue reference.]),
  ([`relay(…)` \ with a temporary], [`T` is `std::string`. The parameter is an rvalue reference.]),
)
#gap
#light(```cpp
// Inside relay, for comparison:
use(x);                  // named: lvalue
use(std::move(x));       // always rvalue
use(std::forward<T>(x)); // as received
```)
#gap
#note("Spot the difference.")[`std::string&&` has a fixed type; it’s not forwarding. `const T&&` isn’t a forwarding reference either.]

#g(8, "Read the dots", [A parameter pack represents zero or more arguments. `...` can declare the pack, expand it or fold it.])
```cpp
template<class... Ts>
auto sum(Ts... xs) {
    return (0 + ... + xs);
}
auto n = sum(2, 3, 4);  // 9
auto z = sum();         // 0
```
#gap
#kick("Expand the fold by hand")
#strip([`0 + 2` \ 2], [`2 + 3` \ 5], [`5 + 4` \ 9])
The seed `0` handles the empty pack. `sizeof...(xs)` gives the number of arguments at compile time.
#gap
#kick("Forward all arguments to a constructor")
#light(```cpp
template<class T, class... Args>
T make(Args&&... xs) {
    return T(std::forward<Args>(xs)...);
}
auto s = make<std::string>(3, 'x');
// s == "xxx"
```)
#gap
#note("Reading trick.")[Find the pattern just before the dots. Here each argument in `xs` is forwarded with its corresponding type in `Args`.]

#g(9, "Read a generic sum", [Which types pass the constraint? Can this function be evaluated at compile time?])
#run("total.cpp")
```cpp
#include <array>
#include <concepts>
#include <cstddef>
#include <iostream>

template<std::integral T, std::size_t N>
constexpr T total(
    const std::array<T, N>& xs) {
    T result{};
    for (T x : xs) result += x;
    return result;
}

int main() {
    constexpr std::array a{3, 5, 8};
    static_assert(total(a) == 16);
    std::cout << total(a) << '\n';
}
```
#gap
#strip([`T` \ int], [`N` \ 3], [Result \ 16])
`static_assert` requires a constant expression.
#gap
#note("Try it.")[Use `3.0, 5.0, 8.0` instead. The constraint `std::integral<double>` fails.]

// 08 / Real projects
#let proj = lesson.with(8)
#proj(1, "From header to binary", [Each preprocessed `.cpp` forms a translation unit. Units compile separately, then link.])
#kick("scale.hpp · declaration")
```cpp
#ifndef SCALE_HPP
#define SCALE_HPP
namespace math {
    int scale(int n);
}
#endif
```
#kick("scale.cpp · definition")
#light(```cpp
#include "scale.hpp"
int math::scale(int n) {
    return n * 2;
}
```)
#gap
#strip([`main.cpp` \ main.o], [`scale.cpp` \ scale.o], [Link \ demo])
The guard (or `#pragma once`) prevents repeated inclusion in a unit. Quoted includes usually search beside the including file first.
#gap
#note("One definition.")[Define ordinary functions in one `.cpp`. Identical `inline` definitions can live in a shared header. `inline` doesn’t force optimization.]

#proj(2, "Read a CMake target", [Start at the executable. Follow its sources and linked targets until you find the code that implements a call.])
```cmake
cmake_minimum_required(VERSION 3.20)
project(scale_demo LANGUAGES CXX)

add_library(mathlib scale.cpp)
target_compile_features(mathlib
    PUBLIC cxx_std_23)
add_executable(demo main.cpp)
target_link_libraries(demo
    PRIVATE mathlib)
```
#gap
#keys(
  ([`PUBLIC`], [The target and its consumers get this requirement.]),
  ([`PRIVATE`], [Applies to the target’s own build.]),
  ([`INTERFACE`], [Applies to consumers only.]),
)
#gap
#kick("Configure, build, run")
#light(```sh
cmake -S . -B build \
    -DCMAKE_BUILD_TYPE=Debug \
    -DCMAKE_EXPORT_COMPILE_COMMANDS=ON
cmake --build build
./build/demo
```)
#gap
#note("Find the flags.")[With Makefiles or Ninja, `build/compile_commands.json` records per-file commands. Check include paths, defines and the actual language standard.]

#proj(3, "Read before compilation", [The preprocessor expands macros and chooses which text the compiler sees. A discarded branch needn’t be valid C++.])
```cpp
#include <version>
#if defined(__cpp_lib_print)
#include <print>
#else
#include <iostream>
#endif

void ready() {
#if defined(__cpp_lib_print)
    std::println("ready");
#else
    std::cout << "ready\n";
#endif
}
```
#gap
`-std=c++23` selects a language mode. Installed library features can lag. For `expected` chaining check `__cpp_lib_expected >= 202211L`.
#gap
#light(```cpp
#define SQUARE(x) ((x) * (x))
// SQUARE(++i) expands to:
// ((++i) * (++i))  // undefined!
```)
#gap
#note("Debug builds.")[`assert(expr)` from `<cassert>` can disappear under `NDEBUG`. Don’t put required work inside: call `save()` first, then assert its result.]

#proj(4, "Decode a C boundary", [A C interface often expresses a sequence as a pointer plus a count. Recover the contract before wrapping it.])
```cpp
extern "C" void consume(
    const int* data, std::size_t count);

void send(std::span<const int> xs) {
    consume(xs.data(), xs.size());
}
```
`extern "C"` gives C language linkage. Check if the callee keeps the pointer or accepts null with zero length.
#gap
#light(```cpp
int* p = new int{7};
delete p;
int* a = new int[10]{};
delete[] a;

// In new C++ code:
auto one = std::make_unique<int>(7);
std::vector<int> ten(10);
```)
#gap
#keys(
  ([`malloc`], [Release with `free`, never `delete`.]),
  ([`NULL`, `0`], [Often null pointers in older calls. Prefer `nullptr`.]),
  ([`typedef int Id;`], [Same alias as `using Id = int;`.]),
)

#proj(5, "Decode a callback", [`int (*f)(int)` points to a function taking and returning an `int`.])
```cpp
int inc(int x) { return x + 1; }
using Fn = int (*)(int);
Fn f = &inc;
int n = f(4);       // 5

Fn twice = [](int x) { return 2 * x; };
// noncapturing lambda converts to Fn
```
#gap
#kick("When the callback has state")
#light(```cpp
int by = 3;
std::function<int(int)> add =
    [by](int x) { return x + by; };
int y = add(4);  // 7
```)
`std::function` holds different copyable callables with one signature. An empty call throws `std::bad_function_call`.
#gap
#light(```cpp
int apply(auto fn, int x) {
    return std::invoke(fn, x);
}
// apply(add, 5) == 8
```)
#gap
#note("C++23.")[`std::move_only_function` accepts move-only targets. Check before calling.]

#proj(6, "Decode a bit mask", [Independent flags occupy different bits. Use unsigned values and parenthesize tests explicitly.])
```cpp
constexpr unsigned read  = 1u << 0;
constexpr unsigned write = 1u << 1;
constexpr unsigned exec  = 1u << 2;

unsigned flags = read | write; // 011
bool can = (flags & read) != 0;
flags &= ~write;   // 001
flags ^= exec;     // 101
```
#gap
#strip([Bit 2 \ execute], [Bit 1 \ —], [Bit 0 \ read])
#keys(
  ([`a | b`], [Set bits present in either value.]),
  ([`a & b`], [Keep only bits present in both.]),
  ([`a ^ b`], [Toggle the bits selected by `b`.]),
  ([`~a`], [Flip bits in the promoted type.]),
  ([`a << n`], [Shift left by `n` bit positions.]),
)
#gap
#light(```cpp
enum class Mode : unsigned { run = 4 };
auto raw = std::to_underlying(Mode::run);
// C++23 <utility>: unsigned, value 4
```)
#gap
#note("Read the literals.")[`0b101`, `0x5` and `5` are the same value. `1u` makes the left operand unsigned; keep the shift count below its bit width.]

#proj(7, "What a cast promises", [Named casts make intent searchable. Identify the conversion and the fact the caller must establish.])
```cpp
double d = 3.75;
int n = static_cast<int>(d); // 3

struct Base { virtual ~Base() {} };
struct Extra : Base { int id{7}; };
void inspect(Base* p) {
    if (auto e = dynamic_cast<Extra*>(p))
        std::cout << e->id;
}
```
#gap
#keys(
  ([`static_cast`], [An explicit conversion. A base-to-derived downcast here would not check the dynamic type.]),
  ([`dynamic_cast`], [Checked downcast for polymorphic types. Failure: null pointer or `bad_cast` for a reference.]),
  ([`const_cast`], [Changes cv-qualification. Writing an originally const object is still undefined.]),
  ([`reinterpret_cast`], [Low-level reinterpretation. Doesn’t create an object or grant permission to read it.]),
)
#gap
#note("Legacy clue.")[`(int)x` is a C-style cast. For bit representations of same-size trivially copyable types, look for `std::bit_cast` in `<bit>`.]

#proj(8, "Read a diagnostic", [Find the first actionable error, then follow the instantiation notes back to the first line in your own code.])
```cpp
std::vector<int> ids;
ids.push_back("7");
```
#light(```text
error: no matching function for call to
  vector<int>::push_back(const char [2])
```)
The useful facts are `vector<int>` and `const char[2]`: a string literal isn’t an integer. If the value is known, write `ids.push_back(7)`.
#gap
#keys(
  ([*Compile*], [Unknown name? Check spelling, namespace, headers and language mode.]),
  ([*Link*], [Undefined reference? Find the matching definition and the target that links it.]),
  ([*Runtime*], [Rebuild with symbols and sanitizers. Find the first user-code frame.]),
)
#gap
#kick("GCC or Clang · compile and link")
#light(```sh
g++ -std=c++23 -g -O1 -Wall -Wextra \
    -fsanitize=address,undefined \
    -fno-omit-frame-pointer main.cpp
./a.out
```)

#proj(9, "Link a tiny project", [Put the two files from #jump(66, "headers") beside this `main.cpp`. Compile both `.cpp` files.])
#run("scale/main.cpp")
```cpp
#include "scale.hpp"
#include <iostream>

int main() {
    std::cout << math::scale(7) << '\n';
}
```
#gap
#kick("One command or three")
#light(```sh
g++ -std=c++23 main.cpp scale.cpp \
    -o demo
./demo     # 14

# Equivalent stages:
g++ -std=c++23 -c main.cpp
g++ -std=c++23 -c scale.cpp
g++ main.o scale.o -o demo
```)
`-c` stops after emitting an object file. The final link resolves the call in `main.o` against the definition in `scale.o`.
#gap
#note("Break it deliberately.")[Link only `main.o`. The compiler saw a declaration, but the linker can’t find `math::scale(int)`. Restore `scale.o` or use the #jump(67, "CMake target").]

// 09 / Time & concurrency
#let sync = lesson.with(9)
#sync(1, "Make time explicit", [A duration is a length of time. A time point is a position on a particular clock’s timeline.])
```cpp
using namespace std::chrono_literals;
auto delay = 1s + 250ms;
auto n = delay.count();  // 1250

using Clock = std::chrono::steady_clock;
auto start = Clock::now();
auto deadline = start + delay;
bool late = Clock::now() >= deadline;
```
#gap
#kick("Convert at the boundary")
#light(```cpp
namespace ch = std::chrono;
auto whole = ch::duration_cast<
    ch::seconds>(delay);
// whole.count() == 1 (truncates)

ch::duration<double> secs = delay;
// secs.count() == 1.25
```)
#gap
#keys(
  ([`steady_clock`], [Monotonic. Measure elapsed time and timeouts.]),
  ([`system_clock`], [Wall clock. Use for timestamps; it may be adjusted.]),
)
#gap
#note("Unit check.")[`count()` drops the unit. A function taking `milliseconds` is much clearer than one taking a bare `int timeout`.]

#sync(2, "Who joins the thread?", [`std::jthread` from `<thread>` starts work and owns the responsibility for joining it.])
```cpp
int result{};
{
    std::jthread worker{[&result] {
        result = 6 * 7;
    }};
    // Do independent work here.
}   // requests stop and joins
std::cout << result;  // 42
```
#gap
#strip([Start \ thread], [Worker \ writes], [Join \ returns], [Caller \ reads])
The worker’s completion synchronizes with a successful join. Reading the ordinary `int` before the join, without other synchronization, could race with the write.
#gap
#kick("Older spelling · explicit responsibility")
#light(```cpp
std::thread t{[] { do_work(); }};
t.join();
```)
A joinable `std::thread` at destruction calls `std::terminate`, even if its work has finished.
#gap
#note("Capture check.")[Declare borrowed locals before the joining thread. They’ll outlive the worker.]

#sync(3, "Protect an invariant", [Data races are undefined behavior. Guard conflicting accesses with the same mutex.])
```cpp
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
```
`mutable` lets `get()` lock the mutex. It returns a copy, safe to read after unlocking.
#gap
#light(```cpp
{
    std::scoped_lock both{a.m, b.m};
    --a.count; ++b.count;
}
```)
`scoped_lock` avoids deadlock while acquiring two distinct mutexes together.
#gap
#note("Tiny bug.")[`std::lock_guard{m};` unlocks at the semicolon. Give the guard a name.]

#sync(4, "Atomic is per operation", [For a single shared counter, an atomic read–modify–write can be enough. Two atomic operations do not become one.])
```cpp
std::atomic<int> hits{0};

// One atomic increment:
hits.fetch_add(1);
++hits;

// Two operations: can lose updates!
hits.store(hits.load() + 1);
```
#gap
#kick("Two threads using the last line")
#strip([A reads \ 7], [B reads \ 7], [A writes \ 8], [B writes \ 8])
Both writes succeed, but the final count is 8 instead of 9. This is a logic race, not a data race on the atomic.
#gap
#light(```cpp
// Independent statistics only:
hits.fetch_add(1,
    std::memory_order_relaxed);
int n = hits.load();
```)
#gap
#note("Scope.")[Relaxed ordering still gives an atomic increment. It doesn’t publish other data. For a rule spanning several fields, start with a mutex. `volatile` is not thread synchronization.]

#sync(5, "Wait for a condition", [A condition variable wakes waiters. State under a mutex tells them whether to proceed.])
```cpp
std::mutex m;
std::condition_variable cv;
bool ready{};
int value{};
void publish() {
    {
        std::lock_guard lock{m};
        value = 42;
        ready = true;
    }
    cv.notify_one();
}
```
#gap
#light(```cpp
int receive() {
    std::unique_lock lock{m};
    cv.wait(lock, [] { return ready; });
    return value;
}
```)
If the predicate is false, `wait` atomically unlocks and waits. It relocks and rechecks after each wakeup, including spurious ones.
#gap
#note("Already published?")[The predicate is true. The consumer doesn’t sleep.]

#sync(6, "Follow a future", [A `std::future<T>` represents a result you can retrieve later. Look for the point that waits.])
```cpp
auto result = std::async(
    std::launch::async,
    [](int n) { return n * n; },
    12);

// ... unrelated work ...
int answer = result.get();  // 144
```
#gap
#keys(
  ([`async`], [Run on a separate thread.]),
  ([`deferred`], [Run on the waiting thread at the first non-timed wait or `get()`.]),
  ([No policy], [Implementation can choose between those two.]),
  ([`get()`], [Wait, then return the value or rethrow the stored exception. Consumes this future.]),
)
#gap
#light(```cpp
auto f = std::async(
    std::launch::deferred,
    [] { return 21; });
// no work yet
int y = 2 * f.get();  // 42
```)
#gap
#note("Hidden wait.")[Destroying the last future for an unfinished `std::async` thread can block. Keep the handle if you want overlap.]

#sync(7, "Stop is cooperative", [A `jthread` can pass a `std::stop_token` to a worker. The worker chooses how to respond.])
```cpp
std::jthread worker{
    [](std::stop_token stop) {
        while (!stop.stop_requested()) {
            process_one_item();
        }
    }
};

worker.request_stop();
worker.join();
```
#gap
#strip([Request \ stop], [Finish \ item], [Observe \ token], [Return \ join])
A request does not interrupt a blocking operation. If `process_one_item()` never returns, this join can wait forever.
#gap
#light(```cpp
// cv_any: std::condition_variable_any
std::unique_lock lock{m};
bool has_work = cv_any.wait(lock, stop,
    [&] { return !q.empty(); });
if (!has_work) return;
```)
#gap
#note("Return value.")[False means the predicate is still false. The worker can exit without touching an empty queue.]

#sync(8, "Recognize suspension", [A coroutine can suspend and resume later. Seeing `co_await` doesn’t imply a new thread.])
```cpp
// C++23 <generator>, where available
std::generator<int> countdown(int n) {
    while (n > 0) {
        co_yield n;
        --n;
    }
}
for (int x : countdown(3))
    std::cout << x;   // 321
```
#gap
#keys(
  ([`co_yield`], [Provide the next value and suspend this generator.]),
  ([`co_await`], [Ask an awaitable for a result; may suspend.]),
  ([`co_return`], [Finish a coroutine, possibly with a result.]),
)
#gap
#light(```cpp
// Framework-specific Task and socket
Task<std::size_t> read_size(Socket& s) {
    auto data = co_await s.read();
    co_return data.size();
}
```)
#gap
#note("Trace lifetime.")[Locals needed across suspension live in the coroutine’s state. A reference parameter still borrows. Who keeps `s` alive while the read is pending?]

#sync(9, "Check the final count", [Two workers each add 1,000. Which line makes it safe to expect exactly 2,000?])
#run("counter.cpp")
```cpp
#include <atomic>
#include <iostream>
#include <thread>

int main() {
    std::atomic<int> hits{};
    auto work = [&] {
        for (int i = 0; i < 1000; ++i)
            ++hits;
    };
    {
        std::jthread a{work};
        std::jthread b{work};
    }
    std::cout << hits.load() << '\n';
}
```
#gap
#kick("Build with thread support")
#light(```sh
g++ -std=c++23 -pthread counter.cpp
./a.out
# 2000
```)
#gap
#note("Two ingredients.")[Atomic `++` avoids lost updates. The closing brace joins both workers. Print inside the scope and the count could be incomplete.]

// 10 / Code walk. The listings on pp. 85–91 form one project.
#let walk = lesson.with(10)
#walk(1, "Trace a real data path", [*Tally* reads orders, sums units per item and ranks the totals. Follow one line through it.])
#kick("Input · one key, a space, positive units")
```text
tea 4
pear 3
tea 2
rice 6
pear 3x
```
#gap
#kick("Output · largest total first, then by key")
#light(```text
rice 6
tea 6
pear 3
```)
Standard error gets `5: units`. Exit status 1 signals a rejected line. Valid orders still count.
#gap
#strip([#page-link(86)[Parse \ 86]], [#page-link(87)[Add \ 87]], [#page-link(88)[Rank \ 88]], [#page-link(89)[Report \ 89]])
#gap
#keys(
  ([*First pass*], [Read the #jump(85, "header") and #jump(90, "entry point").]),
  ([*Second pass*], [Follow `tea 2`. When does the count become 6?]),
  ([*Third pass*], [Follow `pear 3x`. Which function prevents the bad update?]),
)
#gap
#note("Shortcut.")[The #jump(91, "test") specifies input, output and exit status in one place.]

#walk(2, "Read the public surface", [Open `src/tally.hpp`. Extract the data types, then read the verbs and their return types.])
```cpp
#pragma once
#include <expected>
#include <iosfwd>
#include <map>
#include <string>
#include <string_view>
#include <vector>

struct Entry {
    std::string key;
    unsigned units;
};
using Text = std::string_view;
using Totals =
    std::map<std::string, unsigned>;

std::expected<Entry, Text> parse(Text);
bool add(Totals&, const Entry&);
std::vector<Entry> rank(const Totals&);
int report(std::istream&, std::ostream&,
           std::ostream&);
```
#gap
#keys(
  ([`parse`], [Borrows text. Returns an owned entry or a view of an error literal.]),
  ([`add`], [Mutates the totals; reads the entry.]),
  ([`rank`], [Reads totals; returns a new vector.]),
  ([`report`], [Works with any compatible streams, including in-memory test streams.]),
)

#walk(3, "Parse without guessing", [`src/parse.cpp` expects a nonempty key, one space and a positive decimal integer.])
```cpp
#include "tally.hpp"
#include <charconv>
#include <system_error>

std::expected<Entry, Text> parse(Text s)
{
    auto i = s.find(' ');
    if (i == 0 || i == Text::npos)
        return std::unexpected("shape");

    auto key = s.substr(0, i);
    s.remove_prefix(i + 1);
    unsigned n{};
    auto end = s.data() + s.size();
    auto [p, ec] = std::from_chars(
        s.data(), end, n);
    if (ec != std::errc{} || p != end
        || n == 0)
        return std::unexpected("units");
    return Entry{std::string{key}, n};
}
```
#gap
#strip([`tea 2` \ split], [`tea` \ view], [`2` \ parsed], [`Entry` \ owns key])
#gap
#note("Line 5.")[`from_chars` stops at the `x` in `3x`. Now `p != end`, so parsing fails.]

#walk(4, "Update one total", [`src/add.cpp` must reject overflow without losing the previous total. Check before adding.])
```cpp
#include "tally.hpp"
#include <limits>

bool add(Totals& t, const Entry& e) {
    auto& n = t[e.key];
    constexpr auto max =
        std::numeric_limits<unsigned>
            ::max();
    if (e.units > max - n) return false;
    n += e.units;
    return true;
}
```
#gap
#strip([Look up \ tea], [`n` aliases \ 4], [Add \ 2], [Stored \ 6])
The first order for a key creates a zero count. On the third line `n` aliases an existing count. Removing `&` would update a local copy instead.
#gap
#light(```cpp
// If max were 255 and n were 250:
// add 5: 5 > 5 is false → store 255
// add 6: 6 > 5 is true  → reject
```)
#gap
#note("Why subtract?")[Testing `n + e.units > max` would be too late: the sum could already have wrapped.]

#walk(5, "Find the tie-breaker", [`src/rank.cpp` compares only the unit counts. So why does rice come before tea?])
```cpp
#include "tally.hpp"
#include <algorithm>
#include <functional>

std::vector<Entry> rank(const Totals& t)
{
    std::vector<Entry> rows;
    rows.reserve(t.size());
    for (const auto& [key, n] : t)
        rows.push_back({key, n});

    std::ranges::stable_sort(
        rows, std::greater{},
        &Entry::units);
    return rows;
}
```
#gap
#strip([Map], [pear 3], [rice 6], [tea 6])
#strip([Sorted], [rice 6], [tea 6], [pear 3])
The map supplies key order. Stable sorting keeps that order among equal totals.
#gap
#note("Return by value.")[`return rows;` permits construction directly in the caller. Explicit `std::move(rows)` prevents this named return value optimization.]

#walk(6, "Follow the error path", [In `src/report.cpp`, `!e` short-circuits `||` after a parse error. `add` never sees an invalid entry.])
```cpp
#include "tally.hpp"
#include <istream>
#include <ostream>

int report(std::istream& in,
           std::ostream& out,
           std::ostream& err) {
    Totals t;
    std::string line;
    int status{};
    std::size_t row{};
    while (std::getline(in, line)) {
        ++row;
        auto e = parse(line);
        if (!e || !add(t, *e)) {
            Text why = e ? "overflow"
                         : e.error();
            err << row << ": " << why
                << '\n';
            status = 1;
        }
    }
    if (in.bad() || !in.eof()) return 2;
    for (const auto& r : rank(t))
        out << r.key << ' ' << r.units
            << '\n';
    return out.flush() ? status : 2;
}
```

#walk(7, "Wire up the streams", [`main.cpp` supplies the streams. The same `report` works with a terminal, pipe or string.])
#run("tally/main.cpp")
```cpp
#include "src/tally.hpp"
#include <iostream>

int main() {
    return report(std::cin, std::cout,
                  std::cerr);
}
```
#gap
#kick("From the tally directory · Linux shell")
#light(```sh
g++ -std=c++23 -Wall -Wextra \
    main.cpp src/*.cpp -o tally
./tally < orders.txt > totals.txt
echo $?            # 1
cat totals.txt
```)
The shell redirects standard input and output. Diagnostics still go to the terminal. `echo $?` reads the previous command’s status.
#gap
#keys(
  ([`0`], [All lines accepted, or no lines.]),
  ([`1`], [Rejected a line; printed valid totals.]),
  ([`2`], [Input failure or a failed results stream.]),
)
#gap
#note("Trace back.")[To locate the code producing `5: units`, find the literal `"units"` in `parse`, then its caller in `report`.]

#walk(8, "Test the whole path", [`test.cpp` supplies strings instead of files. Read the assertions as a miniature specification.])
```cpp
#include "src/tally.hpp"
#include <cassert>
#include <sstream>

int main() {
    std::istringstream in{
        "tea 4\npear 3\ntea 2\n"
        "rice 6\npear 3x\n"};
    std::ostringstream out, err;
    auto rc = report(in, out, err);

    assert(rc == 1);
    assert(out.str() ==
        "rice 6\ntea 6\npear 3\n");
    assert(err.str() == "5: units\n");
}
```
#gap
#light(```sh
g++ -std=c++23 -Wall -Wextra \
    test.cpp src/*.cpp -o check
./check     # silent success
```)
Adjacent literals concatenate at compile time. Link the test’s `main` in place of the program’s.
#gap
#note("Mutation test.")[Change `auto& n` to `auto n` inside `add`. Rebuild. The output assertion fails because the stored counts stay zero.]

#walk(9, "Make one small change", [New requirement: print at most two items. Before reading the patch, pick the function that should change.])
#kick("In report.cpp · add the header")
```cpp
#include <ranges>
```
#kick("Replace only the output loop")
#light(```cpp
for (const auto& r :
     rank(t) | std::views::take(2)) {
    out << r.key << ' ' << r.units
        << '\n';
}
```)
In C++23 this pipeline owns the returned vector. Applying `take` after sorting picks the two largest totals. Taking two from the map first would pick the first two *keys*.
#gap
#kick("Update the test")
#light(```cpp
assert(out.str() == "rice 6\ntea 6\n");
// The error stream and status still
// describe every rejected input line.
```)
#gap
#note("Use this on your next repository.")[Find an executable and a test. Follow one value from input to output, mark who owns it, then trace a failure. Predict which assertion a small edit will break.]

// Back matter: each row links to the page top, not into the middle of a listing.
#let tabs(names, start, active) = {
  grid(columns: (1fr,) * names.len(), column-gutter: 4pt,
    ..names.enumerate().map(((i, name)) => page-link(start + i,
      block(width: 100%, radius: 4pt, fill: if i == active {teal} else {pale},
        inset: (y: 6.5pt), align(center,
          text(size: 10.8pt, fill: if i == active {white} else {ink}, weight: 680, name))))))
}
#let index-group(c, subjects) = {
  block(width: 100%, inset: (bottom: 7pt), above: 0pt, below: 0pt, [
    #text(font: mono, size: 13pt, weight: 660, fill: teal, pad(c))#h(9pt)
    #text(weight: 765, size: 15pt, chapters.at(c - 1))
  ])
  for s in subjects.filter(s => s.value.chapter == c) {
    let val = s.value
    let p = first(c) + val.number - 1
    page-link(p, block(width: 100%, above: 0pt, below: 0pt,
      inset: (y: 5.35pt, left: 25pt), stroke: (top: .52pt + rule), [
        #text(size: 12.35pt, weight: 485, val.name)#h(1fr)
        #text(size: 11.7pt, font: mono, weight: 630, fill: teal, pad(p))
      ]))
  }
}
#context {
  let subjects = query(metadata)
  assert(subjects.len() == 90, message: "Check topic count.")
  for s in subjects {
    let v = s.value
    assert(s.location().page() == first(v.chapter) + v.number - 1,
      message: "Check pagination before: " + v.name)
  }
  for i in range(5) {
    pagebreak()
    capline(small("Find a topic"), small("Index   /   " + str(i + 1) + " of 5", color: muted))
    let ch = 2 * i + 1
    heading(level: 1, title("Chapters " + pad(ch) + "–" + pad(ch + 1), size: 23pt))
    gap
    index-group(ch, subjects)
    gap
    index-group(ch + 1, subjects)
    gap
    tabs(("01–02", "03–04", "05–06", "07–08", "09–10"), 93, i)
  }
}
#let ref-tabs(i) = tabs(("Symbols I", "Symbols II", "Headers"), 98, i)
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
#pagebreak()
#capline(small("Quick reference"), small("Symbols   /   I", color: muted))
#heading(level: 1, title("Read the punctuation"))
#v(10pt)
The same symbol can have several jobs. Read the surrounding expression, then tap the row.
#gap
#lookup(
  ([`int& r`], [Reference to an integer], 12),
  ([`&x`], [Take an address], 13),
  ([`[&x]`], [Capture by reference], 30),
  ([`a & b`], [Bitwise AND], 71),
  ([`a && b`], [Short-circuit logical AND], 7),
  ([`Widget&&`], [Rvalue reference], 18),
  ([`T&& x`], [Forwarding if `T` is deduced here], 63),
  ([`get() &`], [Lvalue ref-qualifier], 41),
  ([`int* p`], [Pointer to an integer], 13),
  ([`*p`], [Dereference a pointer], 13),
  ([`*it`], [Element at an iterator], 22),
  ([`*result`], [Access a successful value], 49),
  ([`obj.x`], [Member of an object], 39),
  ([`ptr->x`], [Member via pointer], 14),
  ([`auto f()->T`], [Trailing return type], 9),
  ([`&Row::rank`], [Pointer to a member], 32),
  ([`int (*f)(int)`], [Function pointer], 70),
)
#gap
#ref-tabs(0)

#pagebreak()
#capline(small("Quick reference"), small("Symbols   /   II", color: muted))
#heading(level: 1, title("Recognize the pattern"))
#gap
#lookup(
  ([`app::id`], [Qualified name], 10),
  ([`v[i]`], [Index or key access], 21),
  ([`[a, b] = …`], [Binding after `auto`], 26),
  ([`[=](int x)`], [Lambda, copy by default], 30),
  ([`[[nodiscard]]`], [Attribute on a declaration], 49),
  ([`x ? a : b`], [Conditional expression], 7),
  ([`for(int x:xs)`], [Range loop over `xs`], 8),
  ([`X() : n(0)`], [Member initializer], 40),
  ([`D : public B`], [Public inheritance], 46),
  ([`~X()`], [Destructor], 19),
  ([`= default`], [Compiler-generated body], 44),
  ([`= delete`], [Forbid this overload], 44),
  ([`virtual … = 0`], [Pure virtual member], 46),
  ([`a <=> b`], [Three-way comparison], 42),
  ([`out << x`], [Stream insertion], 55),
  ([`1u << n`], [Left shift], 71),
  ([`xs | filter`], [Range adaptor pipeline], 35),
  ([`Args...`], [Expand a parameter pack], 64),
  ([`#if`], [Preprocessor condition], 68),
)
#gap
#ref-tabs(1)

#pagebreak()
#capline(small("Quick reference"), small("Headers", color: muted))
#heading(level: 1, title("Which header?"))
#v(10pt)
Include what you use. For many types the names match: `std::vector` lives in `<vector>`. Here are some less obvious ones.
#gap
#keys(
  ([`<algorithm>`], [`sort`, `find_if`, `ranges::min`, `ranges::fold_left`]),
  ([`<numeric>`], [`accumulate`, `iota`]),
  ([`<ranges>`], [`views::filter`, `views::iota`, `ranges::to`]),
  ([`<iterator>`], [`back_inserter`, `next`, `ssize`]),
  ([`<utility>`], [`move`, `forward`, `pair`, `exchange`, `to_underlying`]),
  ([`<memory>`], [Smart pointers, `make_unique`, `make_shared`]),
  ([`<functional>`], [`function`, `invoke`, `greater`]),
  ([`<cstddef>`], [`size_t`, `ptrdiff_t`, `byte`]),
  ([`<cstdint>`], [`int64_t`, `uint32_t` if available]),
  ([`<stdexcept>`], [`runtime_error`, `out_of_range`]),
  ([`<charconv>`], [`from_chars`, `to_chars`]),
  ([`<sstream>`], [`istringstream`, `ostringstream`]),
  ([`<type_traits>`], [`is_same_v`, `remove_cvref_t`]),
  ([`<thread>`], [`jthread`, `this_thread`]),
)
#gap
#kick("Keep these references close")
#set text(size: 12.35pt, fill: teal, weight: 655)
#link("https://en.cppreference.com/w/cpp/header.html")[Standard headers ↗]#h(1fr)
#link("https://en.cppreference.com/w/cpp/compiler_support/23.html")[C++23 support ↗]

#link("https://isocpp.github.io/CppCoreGuidelines/CppCoreGuidelines")[C++ Core Guidelines ↗]#h(1fr)
#page-link(2)[Return to map →]
#gap
#ref-tabs(2)
