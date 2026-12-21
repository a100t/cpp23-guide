// C++23 · The language in practice • Third edition
// typst compile cpp23-v3.typ  (Typst 0.15.1, Ubuntu Sans, Ubuntu Mono)
// Standalone source. Each entry below is a complete program.
// Entry: page, title, index term, related page, lead, code, result, explanation, note title, note.
// In a result, \\n separates lines and a leading tilde marks a compile-time type check.
#set document(title: "C++23 · The language in practice · Third edition",
  description: "A pocket field guide to the C++ type system, library and object model.",
  keywords: ("C++23", "modern C++", "standard library", "field guide"))
#let strict = true
#let ink = rgb("#142436")
#let nightbg = rgb("#102035")
#let deep = rgb("#0a192c")
#let ivory = rgb("#fcfcf9")
#let muted = rgb("#445b70")
#let hair = rgb("#cdd9df")
#let mint = rgb("#75efd2")
#let honey = rgb("#ffbe72")
#let lavender = rgb("#c6b6ff")
#let sky = rgb("#8ecfff")
#let teal = rgb("#006957")
#let tones = (teal,rgb("#314f99"),rgb("#64439a"),rgb("#93411b"))
#let soft = (rgb("#e1f4ee"),rgb("#e7efff"),rgb("#f0ebfe"),rgb("#ffeddd"))
#let bright = (mint,sky,lavender,honey)
#let sans = ("Ubuntu Sans", "Ubuntu", "Noto Sans")
#let mono = ("Ubuntu Mono", "Liberation Mono")
#let width = 332pt
#let height = 636pt
#let edge = 18pt
#let cw = width - 2 * edge
#let count = 150
#let chapters = (
  "Reading a declaration", "Lifetimes & expressions", "Class mechanics",
  "Ownership & dispatch", "Containers & text", "Callables & composition",
  "Algorithms & ranges", "Errors & invariants", "Templates & constraints",
  "Inside a codebase", "Time & concurrency", "Interfaces & cost",
)
#let start(c) = 3 + 11 * (c - 1)
#let chapter(p) = calc.clamp(1 + calc.floor((p - 3) / 11), 1, 12)
#let topics(c) = 135 + calc.floor((c - 1) / 2)
#let tone(c) = calc.rem(c - 1, 4)
#let pad(n) = if n < 10 {"0" + str(n)} else {str(n)}
#let go(p, body) = link((page: p, x: 0pt, y: 0pt), body)
#let ref(p) = go(p, text(fill: teal, weight: 700, "p. " + str(p)))
#let jump(p, label) = go(p, text(fill: teal, weight: 690, label + " ↗"))
#set page(width: width, height: height, margin: (x: edge, top: 18pt, bottom: 42pt), fill: ivory)
#set text(font: sans, size: 13.35pt, fill: ink, weight: 435, lang: "en")
#set par(leading: 6.6pt, spacing: 9pt, justify: false)
#show strong: set text(weight: 750)
#show heading: set block(above: 0pt, below: 0pt)
#show heading: set text(font: sans, size: 1em, weight: 435)
#show raw.where(block: false): obj => {
  set text(font: mono, size: 1.128em, weight: 525, fill: teal, ligatures: false)
  set smartquote(enabled: false)
  if obj.text.contains(" ") and obj.text.len() <= 12 {box(text(obj.text))} else {text(obj.text)}
}
#let caps(s, col: muted) = text(size: 9.5pt, tracking: .84pt, fill: col, weight: 760, upper(s))
#let digits(s, col: ink, size: 12pt) = text(font: mono, size: size, weight: 635, fill: col, s)
#let title(s, size: 26.5pt) = text(size: size, weight: 805, tracking: -.67pt, s)
#let rule() = line(length: 100%, stroke: .65pt + hair)
#let space = [#v(7pt)#v(1fr)]
#let flag(col) = box(width: 15pt, height: 10pt, baseline: 1pt, {
  for i in range(3) {
    place(left + top, dx: (3 - i * 1.5) * 1pt, dy: i * 4pt,
      polygon(fill: col, (0pt, 2.1pt), (1.2pt, 0pt), (12pt, 0pt), (10.8pt, 2.1pt)))
  }
})
#let footer(p) = {
  let c = chapter(p)
  let toc = if p < 3 or p > 134 {135} else {topics(c)}
  set block(above: 0pt, below: 0pt)
  set text(size: 10.7pt, fill: muted, weight: 670)
  let target(n,s) = go(n,block(width:100%,height:30pt,align(horizon,s)))
  rule()
  grid(columns: (53pt,54pt,57pt,1fr,auto),align: horizon,
    target(2, [#flag(teal)#h(4pt)Map]),
    target(toc,[Index]), target(141,[Syntax]), target(143,[Tables]),
    digits([#pad(p)#text(fill: muted, " / " + str(count))], size: 11.4pt))
}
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

#let code-size(it) = {
  let rows = it.text.split("\n")
  let n = calc.max(..rows.map(row => row.clusters().len()))
  assert(not strict or n <= 42, message: "Line too long: " + it.text)
  calc.min(if rows.len() > 19 {12.1pt} else if rows.len() > 16 {12.38pt} else {12.9pt}, (cw - 24pt) / (.56 * n))
}
#set raw(theme: night)
#let source(it, shade: nightbg, connected: false) = {
  let n = it.text.split("\n").len()
  block(width: 100%, above: 0pt, below: 0pt, radius: if connected {(top: 8pt)} else {8pt},
    fill: shade, inset: (x: 11pt, y: 10.5pt), breakable: false, {
      show raw: set text(font: mono, size: code-size(it), weight: 445, ligatures: false, fill: ivory)
      set par(leading: if n > 19 {5.34pt} else if n > 16 {5.65pt} else {6.2pt})
      it
    })
}
#let output(s, i) = {
  let check = s.starts-with("~")
  let value = if check {s.slice(1)} else {s}
  block(width: 100%, above: 0pt, below: 0pt, fill: rgb("#1b3249"), radius: (bottom: 8pt),
    inset: (x: 11pt, y: 7.6pt), grid(columns: (auto,1fr), column-gutter: 11pt, align: horizon,
      caps(if check {"Types"} else {"Output"}, col: bright.at(i)),
      text(font: mono, size: if check or value.len() > 24 {12.2pt} else {13.2pt}, weight: 605, fill: white, ligatures: false,
        value.split("\\n").map(v => box(text(v))).join(text(fill: bright.at(i), " ↵ ")))))
}
#let flow(..nodes) = block(width: 100%, above: 0pt, below: 8pt, {
  let cells = nodes.pos()
  grid(columns: (1fr,) * cells.len(), column-gutter: 4pt,
    ..cells.enumerate().map(((j, s)) => block(width:100%,radius:4pt,fill:soft.at(calc.rem(j,4)),
      inset:(x:1pt,y:6pt),align(center,text(size:12.2pt,weight:650,s)))))
})
#let detail(tag, body, i, rel) = {
  go(rel, block(width: 100%, fill: soft.at(i), radius: 6pt, above: 0pt, below: 0pt, breakable: false,
    inset: (x: 10pt, y: 8pt), {
      let col = tones.at(i)
      set text(size: 12.9pt)
      set par(leading: 5.35pt)
      text(weight: 760, fill: col, tag + "  ")
      body
      h(1fr)
      box(digits("↗ " + pad(rel), col: col, size: 11.7pt))
    }))
}
#let topline(c, pos) = {
  let col = tones.at(tone(c))
  let progress = box(height: 9pt, baseline: 1pt, {
    for j in range(1,12) {
      if j > 1 {h(1.8pt)}
      box(width: 2.4pt, height: if j == pos {9pt} else {5pt},
        radius: .8pt, fill: if j <= pos {col} else {hair})
    }
  })
  let name = go(topics(c), [#flag(col)#h(5pt)#caps(pad(c)+"   "+chapters.at(c - 1), col: col)])
  grid(columns: (1fr, auto, auto), column-gutter: 7pt, align: horizon,
    if pos == 1 {heading(level: 1, name)} else {name},
    progress, digits(pad(pos)+" / 11", col: muted, size: 10.5pt))
}
#let entry(p, name, term, rel, intro, program, value, body, tag, note) = {
  pagebreak(weak: true)
  let c = chapter(p)
  let i = tone(c)
  topline(c, p - start(c) + 1)
  v(14pt)
  context {
    let scale = calc.min(1, (cw - 2pt) / measure(title(name)).width)
    assert(not strict or scale > .815, message: "Shorten title: " + name)
    heading(level: 2, title(name, size: 26.5pt * scale))
  }
  metadata((page: p, name: name, term: term, rel: rel))
  v(9pt)
  block(above: 0pt, below: 0pt, intro)
  v(11pt)
  block(breakable: false, above: 0pt, below: 0pt, {
    source(program, connected: true)
    output(value, i)
  })
  space
  body
  space
  detail(tag, note, i, rel)
}
// A projected pair of milled, exploded plus signs. All artwork is vector.
#let artwork() = block(width: cw, height: 285pt, {
  let xy(x, y, z) = ((148 + x - y)*1pt, (150 + (x + y) * .475 - z)*1pt)
  let path(a,b,col, thick: .6pt, dash: "solid") = place(top + left,
    line(start: a, end: b, stroke: (paint: col, thickness: thick, dash: dash)))
  let face(col, a) = place(top + left,polygon(fill: col,..a))
  let shape = ((-17,-47),(17,-47),(17,-17),(47,-17),(47,17),(17,17),
    (17,47),(-17,47),(-17,17),(-47,17),(-47,-17),(-17,-17))
  let solid(k,z,t,cs) = {
    let proj(p,d) = xy(p.first()+k,p.last()-k,z - d)
    for j in (1,7,3,5,2,8,4,6) {
      let a=shape.at(j)
      let b=shape.at(j+1)
      if a.last() < b.last() or a.first() > b.first() {
        face(cs.at(if a.last()==b.last(){1}else{2}), (proj(a,0),proj(b,0),proj(b,t),proj(a,t)))
      }
    }
    face(cs.first(),shape.map(p => proj(p,0)))
  }
  for k in range(-6,7) {
    let off = 20*k
    let x = 146 - calc.abs(k)*10
    for s in (-1,1) {
      path(((148-x)*1pt,(142+off - s*.475*x)*1pt),((148+x)*1pt,(142+off+s*.475*x)*1pt),rgb("#1a3449"))
    }
  }
  for k in (-36,36) {
    for x in (-64,64) {
      path(xy(k+x/2,-k - x/2,93),xy(k+x/2,-k - x/2,-97),rgb("#517086"),dash:"dashed")
    }
    for y in (-64,64) {
      path(xy(k+y/2,-k+y/2,99),xy(k+y/2,-k+y/2,-98),rgb("#48637a"),dash:"dashed")
    }
  }
  for k in (-36,36) {
    solid(k,-48,15,(lavender,rgb("#9076dd"),rgb("#6342a3")))
    solid(k,8,12,(honey,rgb("#ec884e"),rgb("#b94930")))
    solid(k,71,20,(mint,rgb("#2fb9a1"),rgb("#087d78")))
    for (u,v) in ((0,-34),(-34,0),(34,0),(0,34)) {
      let pt=xy(k+u,-k+v,71)
      place(left+top,dx:pt.first()-3.5pt,dy:pt.last()-1.8pt,
        ellipse(width:7pt,height:3.6pt,fill:rgb("#0d736d"),stroke:.6pt+rgb("#b7ffea")))
    }
    for j in (0,6,12) {
      path(xy(k+47,-k - 9+j,65),xy(k+47,-k - 9+j,57),deep,thick:1.8pt)
    }
  }
  for (x,y) in ((11,38),(285,205),(251,22),(45,256)) {
    path(((x - 4)*1pt,y*1pt),((x+4)*1pt,y*1pt),mint,thick:1.15pt)
    path((x*1pt,(y - 4)*1pt),(x*1pt,(y+4)*1pt),mint,thick:1.15pt)
  }
})
// Cover and chapter map
#[
  #set page(fill: deep, margin: (x: edge, y: 24pt))
  #set text(fill: ivory)
  #flag(mint)#h(6pt)#caps("Pocket field guide",col: mint)
  #h(1fr)#digits("EDITION  03",col: mint,size: 11.3pt)
  #v(25pt)
  #text(size: 94pt, weight: 825, tracking: -4.9pt)[C++#text(fill: mint)[23]]
  #v(4pt)
  #text(size: 21.5pt, weight: 585, tracking: -.42pt)[The language in practice]
  #v(1fr)
  #artwork()
  #v(1fr)
  #line(length: 100%, stroke: .65pt + rgb("#466179"))
  #v(8pt)
  #set text(size: 14pt, weight: 665)
  #go(3,[Read  #text(fill: mint)[→]])#h(1fr)
  #go(2,[Map  #text(fill: mint)[→]])#h(1fr)
  #go(141,[Decode syntax  #text(fill: mint)[→]])
]
#set page(footer: context footer(here().page()), footer-descent: 23%)
#let banner(s, side, name) = {
  grid(columns: (1fr,auto),align: horizon,[#flag(teal)#h(5pt)#caps(s,col:teal)],caps(side))
  v(14pt)
  heading(level: 1,title(name,size:25pt))
}
#banner("Contents", "132 programs", "The language map")
#v(10pt)
Tap a chapter to begin. Each lesson’s dark panel contains a complete program. Tap the tinted note for a related example.
#space
#for (j,ch) in chapters.enumerate() {
  let c = j + 1
  let n = start(c)
  let shade = tone(c)
  go(n,block(width: 100%, above: 0pt, below: 0pt, inset: (y: 4.15pt),
    stroke: (top: .58pt + hair),
    grid(columns: (25pt,1fr,auto), column-gutter: 9pt,align:horizon,
      block(width: 100%, inset: (y: 3.6pt),radius: 4pt,fill:soft.at(shade),
        align(center,digits(pad(c),col:tones.at(shade)))),
      text(weight: 650, size: 13.5pt,ch),
      digits(pad(n)+"–"+pad(n+10),col: muted,size:11.8pt))))
}
#space
#grid(columns: (1fr,1fr),column-gutter:7pt,row-gutter:6pt,
  ..((135,"Topic index"),(141,"Symbol decoder"),(145,"C++23 features"),(150,"Compile & run")).map(((p,s)) =>
    go(p,block(width: 100%, fill: nightbg, inset: (x:9pt,y:8pt),radius:5pt,
      [#text(size:12.45pt,weight:645,fill: ivory,s)#h(1fr)#digits(pad(p),col:mint,size:11.4pt)]))))
#space
#set text(size: 12.45pt)
`std::` names the standard namespace. `println` from `<print>` formats one argument per `{}`. In outputs, ↵ separates lines. *Types* marks compile-time checks that print nothing.
#set text(size: 13.35pt)

// 01   Reading a declaration

#entry(3, "Which object changed?", "auto& [k, v]", 126,
  [Two loops, one extra character. Only one of these increments reaches the map.],
```cpp
#include <map>
#include <print>
#include <string>

int main() {
    std::map<std::string, int> jobs{
        {"build", 3}
    };
    for (auto [name, n] : jobs)
        ++n;
    std::println("{}", jobs.at("build"));

    for (auto& [name, n] : jobs)
        ++n;
    std::println("{}", jobs.at("build"));
}
```,
  "3\\n4",
  [`std::map` stores key–value pairs. A *structured binding* gives their parts names. `auto` deduces the element type. The first loop names parts of a hidden copy. In the second, `auto&` aliases the stored pair. The key stays const; the count is writable.],
  "For inspection.", [Use `const auto& [name, n]` to read both parts without copying the key. `at` looks up an existing key and throws if it’s missing. `[]` could insert one.])

#entry(4, "Named initializers", "aggregate", 25,
  [Why can a type have a member function and still accept `.field = value` at the call site?],
```cpp
#include <print>
#include <string>

struct Endpoint {
    std::string host{"localhost"};
    int port{443};
    bool tls{true};

    auto scheme() const {
        return tls ? "https" : "http";
    }
};

int main() {
    Endpoint e{.port = 80, .tls = false};
    std::println("{}://{}:{}", e.scheme(),
                 e.host, e.port);
}
```,
  "http://localhost:80",
  [`Endpoint` is an *aggregate*. Its public fields can be initialized directly. The omitted `host` gets its default member initializer. `scheme() const` can be called on a const endpoint.],
  "Where this breaks.", [You can skip fields, but can’t reorder them or mix named and positional entries here. Declaring even a defaulted constructor would stop this being an aggregate in C++23.])

#entry(5, "Braces select overloads", "initializer_list", 47,
  [Count and value? Two elements? The delimiter is part of overload resolution.],
```cpp
#include <initializer_list>
#include <print>
#include <vector>

int main() {
    std::vector<int> a(3, 7);
    std::vector<int> b{3, 7};
    std::vector<int> c(3);
    std::vector<int> d{3};

    std::println("{} {}",
        a.size(), b.size());
    std::println("{} {}", c[0], d[0]);
    auto x{3};
    auto y = {3};
    std::println("{} {}", x, y.size());
}
```,
  "3 2\\n0 3\\n3 1",
  [`a` holds three sevens; `b` holds 3 and 7. For `c`, three integers are value-initialized to zero. `d` holds one 3. With nonempty braces, constructors taking `std::initializer_list` get first consideration. A narrowing conversion can then make the call ill-formed.],
  "Deduction.", [`auto x{3}` is `int`; `auto y = {3}` is `std::initializer_list<int>`. Its elements are const. This is why a list of move-only elements often fails to initialize a vector.])

#entry(6, "What auto discards", "auto / auto&", 13,
  [`auto` deduces a type from an expression. The surrounding declarator decides which qualifiers survive.],
```cpp
#include <concepts>
#include <string>

int main() {
    const std::string file{"a.txt"};
    auto a = file;
    auto& b = file;
    auto p = &file;

    using S = std::string;
    static_assert(std::same_as<
        decltype(a), S>);
    static_assert(std::same_as<
        decltype(b), const S&>);
    static_assert(std::same_as<
        decltype(p), const S*>);
}
```,
  "~S · const S& · const S*",
  [Here `decltype(name)` reads a declared type. `std::same_as<A, B>` checks exact type identity, and `static_assert` rejects a false result at compile time. Plain `auto` copies the string into a mutable object. `auto&` preserves the constness of the referred-to string.],
  "Top level only.", [`p` is a new pointer. The pointed-to string is still const. `const auto p = &file;` would freeze the pointer as well.])

#entry(7, "Const stops at a layer", "const T*", 20,
  [Why can a const member function change a value through one of its members?],
```cpp
#include <print>

struct Handle {
    int* ptr;
    void increment() const {
        ++*ptr;
    }
};

int main() {
    int n{6};
    const Handle h{&n};
    h.increment();
    const int* reader = h.ptr;
    int* const writer = h.ptr;
    *writer += 2;
    std::println("{}", *reader);
}
```,
  "9",
  [Inside `increment`, `this` points to a const `Handle`. You can’t reassign `ptr` through it. The integer is a different object, and `ptr` still points to mutable `int`. `reader` reverses that choice: rebindable pointer, read-only access.],
  "API consequence.", [A `const` handle needn’t give a read-only view of the resource. The same distinction matters for `const unique_ptr<T>` versus `unique_ptr<const T>`.])

#entry(8, "Read a signature", "[[nodiscard]]", 80,
  [This entire interface says: borrow contiguous integers, then return an independent answer or no answer.],
```cpp
#include <optional>
#include <print>
#include <span>

[[nodiscard]] auto first_bad(
    std::span<const int> values)
    -> std::optional<int> {
    for (int n : values)
        if (n < 0) return n;
    return std::nullopt;
}

int main() {
    int samples[]{0, 5, -4, -1};
    if (auto r = first_bad(samples); r)
        std::println("{}", *r);
}
```,
  "-4",
  [`auto` before the name goes with the explicit trailing return type after `->`. `[[nodiscard]]` encourages a diagnostic for a discarded result. The span is a view, passed by value. The optional owns an `int` when engaged.],
  "Scope.", [In `if (init; condition)`, `r` lives through both branches. The condition tests presence. `*r` accesses the stored value and requires it to exist.])

#entry(9, "The wrong overload wins", "conversions", 31,
  [A logger overloads on a boolean and a text view. Why does a literal select the flag overload?],
```cpp
#include <print>
#include <string_view>

using Text = std::string_view;

Text route(bool) { return "flag"; }
Text route(Text) { return "text"; }

int main() {
    std::println("{}", route("ready"));
    std::println("{}",
        route(Text{"ready"}));
    std::println("{}", route(false));
}
```,
  "flag\\ntext\\nflag",
  [The literal is an array of const characters. Decaying to a pointer and converting that pointer to `bool` is a standard conversion sequence. Constructing a `string_view` needs a user-defined conversion. The standard sequence ranks higher. Passing an actual view gives the text overload an exact match.],
  "Repair the API.", [Separate names such as `log_flag` and `log_text` avoid the ambiguity of intent. If the name is fixed, add an overload for `const char*` with a clear null policy.])

#entry(10, "Scoped choices", "using enum", 106,
  [Keep enumerators scoped. Import their names only where you interpret them.],
```cpp
#include <print>
#include <string_view>
#include <utility>

enum class Code : unsigned {
    ok = 200, missing = 404
};
std::string_view describe(Code s) {
    using enum Code;
    switch (s) {
    case ok:      return "ok";
    case missing: return "absent";
    }
    return "unknown";
}
int main() {
    auto s = Code::missing;
    auto code = std::to_underlying(s);
    std::println("{} {}",
        code, describe(s));
}
```,
  "404 absent",
  [`enum class` doesn’t implicitly convert to an integer. The colon fixes the type that C++23 `std::to_underlying` returns. `using enum` imports the enumerator names.],
  "Exhaustiveness.", [With no `default`, compilers can flag new enumerators. The final return handles `static_cast<Code>(500)`.])

#entry(11, "Which name is visible?", ":: / using", 102,
  [A qualified name fixes where lookup starts. An unqualified call may see additional candidates.],
```cpp
#include <print>

namespace api::v2 {
    using Id = unsigned;
    constexpr Id limit = 8;
    Id cap(Id x) {
        return x < limit ? x : limit;
    }
}
namespace current = api::v2;
constexpr int limit = 3;

int main() {
    using current::cap;
    int limit{5};
    std::println("{} {} {}",
        limit, ::limit, cap(12));
}
```,
  "5 3 8",
  [`api::v2` opens a nested namespace. `current` aliases it; `Id` aliases a type, without introducing a distinct one. The local `limit` hides the global name. `::limit` starts at global scope. `cap` looks up `limit` where its body is defined.],
  "Two kinds of using.", [`using current::cap;` introduces one name. A `using namespace` directive makes a namespace participate in unqualified lookup. In a header its effects can reach every including file.])

#entry(12, "The hidden loop state", "range-for", 48,
  [Why is appending inside a range-for unsafe even after reserving enough memory?],
```cpp
#include <print>
#include <vector>

int main() {
    std::vector v{2, 3, 4};
    v.reserve(6);
    auto count = v.size();
    for (decltype(count) i{}; i < count;
         ++i) {
        int n = v[i];
        v.push_back(n * n);
    }
    for (int n : v)
        std::print("{} ", n);
}
```,
  "2 3 4 4 9 16",
  [A range-for binds the range once, roughly as `auto&& range = v`, then caches its begin and end. Even without reallocation, a vector append invalidates its old end iterator. A loop that compares against that saved end is broken.],
  "Why this works.", [`count` snapshots the original size. `decltype(count)` uses its type. Each pass indexes the vector anew and copies the input before appending. This loop works even without `reserve`; reserving avoids growth allocations.])

#entry(13, "One pair of parentheses", "decltype", 17,
  [`decltype` can report either a declaration’s type or an expression’s value category. Which rule applies here?],
```cpp
#include <concepts>
#include <utility>

struct Row { int id; };

int main() {
    const Row r{7};
    using Field = decltype(r.id);
    using Access = decltype((r.id));
    using Moved = decltype(std::move(r));

    static_assert(
        std::same_as<Field, int>);
    static_assert(std::same_as<
        Access, const int&>);
    static_assert(std::same_as<
        Moved, const Row&&>);
}
```,
  "~int · const int& · const Row&&",
  [For an unparenthesized member access, the declared type of `id` wins. Parenthesizing asks about the expression instead. Access through `r` gives a const lvalue. `std::move(r)` is a const xvalue. No code in these `decltype` operands runs.],
  "Decode the result.", [For an ordinary expression of type `T`, an lvalue gives `T&`, an xvalue gives `T&&`, and a prvalue such as `Row{7}` gives `T`.])

// 02   Lifetimes & expressions

#entry(14, "Overload by value category", "T& / T&&", 98,
  [An rvalue reference is a type. Whether an expression is an rvalue is a separate question.],
```cpp
#include <print>
#include <utility>

void pick(int&) { std::print("L"); }
void pick(const int&) { std::print("C"); }
void pick(int&&) { std::print("R"); }

int main() {
    int i{1};
    const int j{2};
    int&& r = 3;
    pick(i);
    pick(j);
    pick(4);
    pick(r);
    pick(std::move(r));
}
```,
  "LCRLR",
  [#flow([`i` → L],[`j` → C],[`4` → R],[`r` → L],[`move` → R]) `r` is an *lvalue*: it identifies an existing object, despite its `int&&` declaration. The literal is a *prvalue*: it supplies a value. The cast is an *xvalue*: it identifies an object treated as expiring. The last two categories are rvalues, so `int&&` wins for both here.],
  "Const survives.", [`pick(std::move(j))` prints C. The cast produces a const xvalue, which can’t bind to a mutable `int&&`.])

#entry(15, "A cast doesn’t consume", "std::move", 24,
  [Which operation actually transfers ownership: binding a parameter or constructing a new object?],
```cpp
#include <memory>
#include <print>
#include <utility>

using Job = std::unique_ptr<int>;

void inspect(Job&& p) {
    std::println("read {}", *p);
}
void take(Job p) {
    std::println("took {}", *p);
}

int main() {
    auto job = std::make_unique<int>(8);
    inspect(std::move(job));
    take(std::move(job));
    std::println("empty {}", !job);
}
```,
  "read 8\\ntook 8\\nempty true",
  [`inspect` binds a reference to the existing handle. Nothing in its body moves from it. `take` constructs its own parameter by moving, leaving `job` null. The two call sites look identical.],
  "API choice.", [To inspect just the integer, take `int`. To request ownership, take the handle by value.])

#entry(16, "A result with no move", "prvalue / NRVO", 29,
  [This type can neither copy nor move. Returning it by value still works.],
```cpp
#include <print>

struct Ticket {
    int id;
    explicit Ticket(int n) : id(n) {}
    Ticket(const Ticket&) = delete;
    Ticket(Ticket&&) = delete;
};

Ticket issue() {
    return Ticket{42};
}

int main() {
    auto t = issue();
    std::println("{}", t.id);
}
```,
  "42",
  [#flow([`Ticket{42}`],[result object],[`t`]) In this chain the three labels describe one object. A same-type prvalue initializes its destination directly. Since C++17 there’s no separate temporary that must have an accessible move constructor.],
  "One edit changes it.", [`Ticket x{42}; return x;` is ill-formed here. Named return value optimization (NRVO) is optional; the fallback must work. For an ordinary movable local, write `return x;` so NRVO stays possible.])

#entry(17, "Return type by expression", "decltype(auto)", 22,
  [The two functions differ only by parentheses. One returns a snapshot; the other exposes the member.],
```cpp
#include <print>

struct Job { int id; };

decltype(auto) copy(Job& j) {
    return j.id;
}
decltype(auto) access(Job& j) {
    return (j.id);
}

int main() {
    Job j{3};
    auto old = copy(j);
    access(j) = 9;
    std::println("{} {}", old, j.id);
}
```,
  "3 9",
  [`decltype(auto)` applies the `decltype` rules to the returned expression. `j.id` yields its declared type `int`. `(j.id)` is an lvalue expression, giving `int&`. With plain `auto`, both functions would return by value.],
  "Local trap.", [In C++23 `return (x);` for a move-eligible local `x` can deduce `T&&` under `decltype(auto)`. That dangles. Return `T` or `auto` for a value.])

#entry(18, "A reference through a call", "lifetime", 23,
  [Binding a reference directly to a temporary can extend its lifetime. Passing it through a function changes the rule.],
```cpp
#include <algorithm>
#include <print>
#include <string>

using S = std::string;

int main() {
    const S& label = S{"debug"};
    auto first = std::min(
        S{"zebra"}, S{"alpha"});

    int a{3}, b{8};
    const auto& low = std::min(a, b);
    a = 10;
    std::println("{} {} {}",
        label, first, low);
}
```,
  "debug alpha 10",
  [`label` extends its temporary’s lifetime to the end of the scope. The two-argument `min` returns `const T&` to one input. `first` copies while both inputs still live. `low` aliases `a`, so it follows the value of `a`, even after it stops being the smaller one.],
  "Dangerous “optimization”.", [Adding `const auto&` to the declaration of `first` would keep a dangling reference. A reference returned from a function doesn’t extend those arguments’ lifetimes again.])

#entry(19, "Two kinds of substring", "string_view", 55,
  [The type to the left of `.substr` decides whether this slice owns characters.],
```cpp
#include <print>
#include <string>
#include <string_view>

int main() {
    std::string file{"plan.txt"};
    std::string_view path = file;
    auto owned = file.substr(0, 4);
    auto view = path.substr(0, 4);
    file[0] = 'P';

    std::println("{} | {}", owned, view);
    std::println("{}", view.data());
}
```,
  "plan | Plan\\nPlan.txt",
  [`file.substr` constructs a string. `path.substr` returns another view. Replacing one character changes what that view sees. Here `data()` still points at the start of the full, terminated string. Formatting it as a pointer reads to the terminator, past the view’s logical end.],
  "Two distinct bugs.", [A `string_view` initialized from `file.substr(0, 4)` borrows a dying temporary. Separately, an arbitrary view’s `data()` needn’t be terminated at all. Pass the view itself to length-aware APIs.])

#entry(20, "Const view, mutable data", "span", 21,
  [`span<T>` borrows contiguous elements. Put `const` on the element type when writes must be forbidden.],
```cpp
#include <array>
#include <print>
#include <span>

void mute(std::span<int, 2> pair) {
    pair[0] = pair[1] = 0;
}

int main() {
    std::array a{4, 7, 8, 3};
    const auto samples = std::span{a};
    mute(samples.subspan<1, 2>());
    std::span<const int> read = a;
    for (int n : read)
        std::print("{} ", n);
}
```,
  "4 0 0 3",
  [#flow([4],[7 → 0],[8 → 0],[3]) `subspan<1, 2>()` encodes offset and length as template arguments. The result has static extent 2. A const span object can still hand out `int&`. `read` instead exposes `const int&` and has a runtime extent.],
  "Preconditions.", [The selected subrange must fit. C++23 `span` indexing doesn’t guarantee a bounds check. Relocating the underlying buffer invalidates the view.])

#entry(21, "Keep the array bound", "T (&)[N]", 92,
  [Where did the compiler find the 4? The parameter’s reference prevents an array-to-pointer conversion.],
```cpp
#include <array>
#include <cstddef>
#include <print>

template<class T, std::size_t N>
constexpr auto extent(T (&)[N]) {
    return N;
}

int main() {
    char tag[] = "v23";
    auto p = tag;
    auto a = std::to_array(tag);
    tag[0] = 'V';
    std::println("{} {} {}", extent(tag),
                 p[0], a[0]);
}
```,
  "4 V v",
  [The bound includes the final zero. Parentheses in `T (&)[N]` make this a reference to an array, not an array of references. Deduction recovers `T = char` and `N = 4`. Plain `auto p` stores a pointer. `std::to_array` copies into a `std::array<char, 4>`.],
  "In a declaration.", [A function parameter written `int a[16]` adjusts to `int*`. For a required 16-element buffer, use `std::span<int, 16>` or a reference to an array.])

#entry(22, "Borrow or take the field", "const & / &&", 101,
  [The object before the dot participates in overload resolution. Which calls return references?],
```cpp
#include <print>
#include <string>
#include <utility>

struct Entry {
    std::string text;
    const std::string& get() const & {
        return text;
    }
    std::string get() && {
        return std::move(text);
    }
};
int main() {
    Entry e{"kept"};
    const auto& a = e.get();
    auto b = Entry{"sent"}.get();
    std::println("{} {}", a, b);
}
```,
  "kept sent",
  [On `e` the first overload returns a reference. The temporary selects `&&`, which returns a new string by value. Inside that method `text` is still an lvalue expression, hence the explicit move.],
  "Const rvalues.", [`const &` can bind to a const temporary too. Add `const std::string& get() const && = delete;` or return a copy for that case.])

#entry(23, "Range-for and temporaries", "for (init; …)", 77,
  [This function returns a view into its argument. Where does the owning string live?],
```cpp
#include <print>
#include <string>
#include <string_view>

std::string line() { return "#abc"; }

std::string_view body(
    const std::string& s) {
    return std::string_view{s}.substr(1);
}

int main() {
    for (auto row = line();
         char c : body(row))
        std::print("{}", c);
}
```,
  "abc",
  [The `for` initializer runs once. `row` owns the characters until the loop ends. On a conforming C++23 implementation, `for (char c : body(line()))` also extends the temporary string here. Older implementations may not implement the new lifetime rule.],
  "The limit.", [Changing `body` to take its string *by value* would make the returned view dangle even with the named `row`. A function parameter object isn’t kept alive by the caller’s loop.])

#entry(24, "Moving an optional", "exchange", 80,
  [The message moved. Why is the queue slot still marked occupied?],
```cpp
#include <optional>
#include <print>
#include <string>
#include <utility>

int main() {
    std::optional<std::string> slot{
        "one"};
    auto a = std::move(slot);
    std::println("{} {}",
        *a, slot.has_value());

    slot = "two";
    auto b = std::exchange(
        slot, std::nullopt);
    std::println("{} {}",
        *b, slot.has_value());
}
```,
  "one true\\ntwo false",
  [Moving an engaged optional moves the contained object. The source stays engaged, holding a valid string with unspecified contents. `exchange` moves out the old value, assigns the replacement, then returns the old value.],
  "Read the type’s contract.", [An ordinary moved-from `unique_ptr` is null. A moved-from string needn’t be empty. `std::move` itself makes neither promise. `std::exchange` doesn’t make an operation atomic.])

// 03   Class mechanics

#entry(25, "Construct a valid value", "explicit", 134,
  [The constructor enforces the representation. The public interface never exposes an invalid level.],
```cpp
#include <algorithm>
#include <print>

class Level {
    unsigned n_;
public:
    Level() : Level(50) {}
    explicit Level(unsigned n)
        : n_(std::min(n, 100u)) {}
    unsigned get() const noexcept {
        return n_;
    }
};
int main() {
    Level a;
    Level b{130};
    std::println("{} {}",
        a.get(), b.get());
}
```,
  "50 100",
  [`Level()` delegates to the one-argument constructor. After the colon, `n_(…)` constructs the member directly. `explicit` allows `Level b{130}` but rejects `Level b = 130` and an implicit conversion at a function call.],
  "Access.", [`class` defaults to private access; `struct` defaults to public. Both can define methods. An exception escaping `noexcept` terminates the program.])

#entry(26, "The real construction order", "member init", 36,
  [When one member depends on another, their order in the class definition is observable.],
```cpp
#include <print>

struct Part {
    char id;
    explicit Part(char c) : id(c) {
        std::print("+{}", id);
    }
    ~Part() { std::print("-{}", id); }
};
struct Unit : Part {
    Part first{'A'};
    Part next{'B'};
    Unit() : Part('X'), next('Y') {}
};

int main() {
    Unit u;
}
```,
  "+X+A+Y-Y-A-X",
  [#flow([base X],[first A],[next Y],[destroy ←]) The base comes first, then members in declaration order, then the constructor body. An explicit initializer for `next` replaces its default. Destruction reverses construction.],
  "Reordering the list won’t help.", [If `first` reads `next.id` during initialization, `next` isn’t ready. Declaration order controls the dependency. Virtual bases, if present, come before direct nonvirtual bases.])

#entry(27, "A logically const query", "mutable", 116,
  [A cache changes without changing the value the object represents. Which part of this is legal through a const reference?],
```cpp
#include <optional>
#include <print>
#include <string>

class Label {
    std::string text_{"ready"};
    mutable std::optional<char> first_;
public:
    char first() const {
        if (!first_)
            first_ = text_.at(0);
        return *first_;
    }
};

int main() {
    const Label label;
    std::println("{}", label.first());
}
```,
  "r",
  [`first() const` receives a pointer to a const object as its implicit `this`. Ordinary members are read-only through that path. `mutable` exempts one member. The optional starts empty and becomes engaged on the first call.],
  "Consequences.", [The cache illustrates the rule. A write to a mutable member is still a write. Concurrent const calls here need synchronization.])

#entry(28, "What copying means", "rule of zero", 37,
  [The implicitly generated copy operation copies each member according to *its* semantics. That needn’t give a deep copy of everything.],
```cpp
#include <memory>
#include <print>
#include <vector>

struct Snapshot {
    std::vector<int> rows;
    std::shared_ptr<int> epoch;
};
int main() {
    Snapshot a{{3},
               std::make_shared<int>(1)};
    Snapshot b = a;
    b.rows[0] = 7;
    *b.epoch = 2;
    std::println("{} {}",
        a.rows[0], *a.epoch);
    a = b;
    std::println("{}", a.rows[0]);
}
```,
  "3 2\\n7",
  [`Snapshot b = a` is initialization: it invokes a copy constructor. `a = b` is assignment to an existing object. The vectors own independent elements. The two smart pointers share one integer.],
  "Rule of zero.", [Choose members whose copy, move and cleanup operations already express the class policy. Replace the shared handle with a `unique_ptr` and the implicit copy operations become deleted.])

#entry(29, "The missing move", "special members", 127,
  [The trait says this class is move-constructible. Why does transferring it print “copy”?],
```cpp
#include <print>
#include <type_traits>
#include <utility>

struct F {
    F() = default;
    F(const F&) { std::println("copy"); }
    F(F&&) { std::println("move"); }
};
struct Row {
    F f;
    ~Row() = default;
};
int main() {
    using std::is_move_constructible_v;
    static_assert(
        is_move_constructible_v<Row>);
    Row a;
    Row b = std::move(a);
}
```,
  "copy",
  [Even a defaulted user-declared destructor suppresses `Row`’s implicit move constructor. The copy constructor accepts `const Row&`, which binds to an rvalue. The trait tests whether construction works, not which constructor wins.],
  "Change one line.", [Remove the destructor declaration and the generated move invokes `F(F&&)`. Relying on the implicit copy with a user-declared destructor is deprecated.])

#entry(30, "Spell the ownership policy", "= delete", 46,
  [When reading a class definition, look for the copy and move assignments as well as the constructors.],
```cpp
#include <memory>
#include <print>
#include <utility>

struct Lease {
    std::unique_ptr<int> id;
    Lease() = default;
    ~Lease() = default;
    Lease(const Lease&) = delete;
    Lease& operator=(const Lease&)
        = delete;
    Lease(Lease&&) noexcept = default;
    Lease& operator=(Lease&&) noexcept
        = default;
};
int main() {
    Lease a, b;
    a.id = std::make_unique<int>(5);
    b = std::move(a);
    std::println("{} {}", !a.id, *b.id);
}
```,
  "true 5",
  [`= delete` forbids use of the selected overload. `= default` requests the generated operation. Moving into `b` uses assignment, releasing its prior resource if necessary.],
  "Rule of five.", [Consider both copies, both moves and destruction together. Here removing all six special member declarations gives the same policy.])

#entry(31, "An explicit truth test", "operator bool", 9,
  [`if (h)` compiles but `bool ok = h;` doesn’t. The distinction is deliberate.],
```cpp
#include <print>
#include <type_traits>

struct Handle {
    int id{-1};
    explicit operator bool() const
        noexcept {
        return id >= 0;
    }
};

int main() {
    Handle h{0};
    if (h) std::println("valid");
    bool ok{h};
    std::println("{}", ok);
    static_assert(!std::is_convertible_v<
        Handle, bool>);
}
```,
  "valid\\ntrue",
  [`operator bool` names the conversion target; there’s no separate return type. Conditions allow an explicit conversion to `bool`. So does direct initialization. Copy-initializing a boolean would require an implicit conversion.],
  "Why it matters.", [A handle can work naturally in `if`, `!` and `&&` without silently becoming an integer in arithmetic. The meaning of “true” comes from the type: validity here, presence for `optional`, success for `expected`.])

#entry(32, "Build + from +=", "operator+", 34,
  [Why take the left operand by value and the right by const reference?],
```cpp
#include <print>

struct Vec {
    int x, y;
    Vec& operator+=(const Vec& b) {
        x += b.x;
        y += b.y;
        return *this;
    }
    friend Vec operator+(Vec a,
                         const Vec& b) {
        a += b;
        return a;
    }
};
int main() {
    Vec a{1, 2}, b{3, 4};
    auto c = a + b;
    std::println("{} {} {}",
        a.x, c.x, c.y);
}
```,
  "1 4 6",
  [`+=` mutates the left operand and returns a reference to it. The nonmember `+` works on its own copy of `a` and reads `b`. A reference result would escape a dying parameter.],
  "Why two statements?", [`return a += b;` copies from an lvalue. `return a;` lets an owning type move instead. A parameter isn’t eligible for NRVO.])

#entry(33, "Order follows the fields", "operator<=>", 70,
  [Can inserting a member change how an object behaves as a map key? With a defaulted comparison, yes.],
```cpp
#include <compare>
#include <map>
#include <print>

struct Version {
    int major, minor;
    auto operator<=>(const Version&)
        const = default;
};
int main() {
    std::map<Version, int> builds;
    builds[{2, 0}] = 8;
    builds[{1, 9}] = 4;
    auto v = builds.begin()->first;
    std::println("{}.{}",
        v.major, v.minor);
    std::println("{}",
        v == Version{1, 9});
}
```,
  "1.9\\ntrue",
  [A defaulted three-way comparison compares bases and members in order. The first unequal integer decides. Here the compiler also declares equality, and `<` can use the result of `<=>`. The map orders keys using `<` through its comparator.],
  "Before defaulting.", [Should a cache affect identity? Defaulting includes it. NaN can also break the strict weak ordering an ordered container needs.])

#entry(34, "Where swap came from", "ADL", 32,
  [How does an unqualified call to `swap` find a friend defined inside `Tab`?],
```cpp
#include <print>
#include <utility>

namespace ui {
    struct Tab {
        int n;
        friend void swap(
            Tab& a, Tab& b) noexcept {
            std::swap(a.n, b.n);
        }
    };
}

int main() {
    ui::Tab a{1}, b{2};
    using std::swap;
    swap(a, b);
    std::println("{} {}", a.n, b.n);
}
```,
  "2 1",
  [The friend defines a nonmember. *Argument-dependent lookup* (ADL) finds it via `ui::Tab`. With equally good conversions, this non-template beats the standard template.],
  "Today.", [`std::ranges::swap(a, b)` also checks for an ADL customization. A direct `std::swap(a, b)` is qualified and skips ADL. Hidden friends explain many operators that seem to have no visible declaration.])

#entry(35, "Nested types and factories", "static member", 134,
  [Read the two uses of `::` in `Pool::Key Pool::root()`. One names a result type, the other a member function.],
```cpp
#include <print>

class Pool {
public:
    struct Key { unsigned slot; };
    static Key root();
    int get(Key k) const {
        return values[k.slot];
    }
private:
    int values[2]{7, 9};
};

Pool::Key Pool::root() { return {0}; }
int main() {
    Pool p;
    auto k = Pool::root();
    std::println("{}", p.get(k));
}
```,
  "7",
  [`Key` lives in class scope. A nested object doesn’t carry a hidden reference to an enclosing `Pool`. The static factory has no `this`; `get` needs an instance.],
  "Limits.", [`Key` prevents passing a plain integer, but can still hold an invalid slot. `get` requires a slot below two. Hide construction or check it for untrusted inputs.])

// 04   Ownership & dispatch

#entry(36, "When construction fails", "RAII", 86,
  [If a constructor throws, which destructors run? Watch for the missing line.],
```cpp
#include <print>
#include <stdexcept>

struct File {
    ~File() { std::println("close"); }
};
struct Reader {
    File file;
    Reader() {
        throw std::runtime_error("bad");
    }
    ~Reader() { std::println("reader"); }
};
int main() {
    try {
        Reader r;
    } catch (const std::runtime_error&) {
        std::println("caught");
    }
}
```,
  "close\\ncaught",
  [`Reader` never finishes construction, so its destructor doesn’t run. The already constructed `file` member is destroyed during unwinding. `File` traces the point where a real owner would close a handle.],
  "RAII.", [Resource acquisition is initialization. As soon as acquisition succeeds, put the resource in an owner such as `std::ifstream` or `std::unique_ptr`. Cleanup in the enclosing destructor alone misses this path.])

#entry(37, "Transfer the handle", "unique_ptr", 15,
  [A vector reallocates. Does the address of a job allocated separately change too?],
```cpp
#include <memory>
#include <print>
#include <vector>

struct Job { int id; };
using Owner = std::unique_ptr<Job>;

int main() {
    std::vector<Owner> jobs;
    jobs.push_back(
        std::make_unique<Job>(42));
    Job* watch = jobs.front().get();
    jobs.reserve(jobs.capacity() + 1);
    std::println("{}",
        watch == jobs[0].get());
    std::println("{}", watch->id);
}
```,
  "true\\n42",
  [#flow([vector slot],[`unique_ptr`],[`Job`]) The vector stores the handles. Relocation moves each handle without relocating its pointee. A pointer to the vector element would be invalidated; `watch` points one level farther.],
  "Lifetime.", [`get()` borrows. Erasing the sole owner destroys the job. `release()` instead gives up ownership without destroying it; don’t use it to satisfy an observing API.])

#entry(38, "A deleter is part of the type", "deleter", 36,
  [A pool lends a slot. The owner must return it to the pool when the lease ends.],
```cpp
#include <memory>
#include <print>

struct Slot { bool busy{}; };
struct Return {
    void operator()(Slot* s) const
        noexcept {
        s->busy = false;
    }
};
using Lease =
    std::unique_ptr<Slot, Return>;

int main() {
    Slot slot{true};
    {
        Lease hold{&slot};
        std::println("{}", hold->busy);
    }
    std::println("{}", slot.busy);
}
```,
  "true\\nfalse",
  [`Lease` owns the obligation to return a slot. Destruction invokes the stored deleter’s `operator()` with `&slot`. The deleter must not throw.],
  "Lifetime.", [The pool must outlive the lease. A plain `unique_ptr<Slot>` would wrongly call `delete` on this slot.])

#entry(39, "Watch without retaining", "weak_ptr", 59,
  [A callback should work while its target exists and become a no-op after the target dies.],
```cpp
#include <memory>
#include <print>

struct Panel { int hits{}; };

int main() {
    auto p = std::make_shared<Panel>();
    auto click = [w = std::weak_ptr{p}] {
        if (auto live = w.lock())
            std::println("hit {}",
                ++live->hits);
        else
            std::println("closed");
    };
    click();
    p.reset();
    click();
}
```,
  "hit 1\\nclosed",
  [The capture constructs a weak observer. `lock()` atomically attempts to acquire a strong owner. If it succeeds, `live` keeps the panel alive through the branch. `reset()` drops the last strong owner after the first call.],
  "Why it matters.", [A callback stored by a panel that captures its own `shared_ptr` creates an ownership cycle. Use a weak capture for a non-owning edge. Lifetime control doesn’t synchronize field access.])

#entry(40, "One owner, two addresses", "aliasing pointer", 39,
  [Two `shared_ptr` objects can share ownership while their `get()` results point to different objects.],
```cpp
#include <memory>
#include <print>

struct Data { int id; int count; };

int main() {
    auto d = std::make_shared<Data>(7, 9);
    std::shared_ptr<int> id{d, &d->id};
    std::shared_ptr<int> n{d, &d->count};
    d.reset();
    std::println("{} {}", *id, *n);
    std::println("{}", id == n);
    std::println("{}", id.use_count());
}
```,
  "7 9\\nfalse\\n2",
  [#flow([`id` → 7],[one control block],[`n` → 9]) An aliasing constructor stores the supplied pointer but shares the owner’s control block. The two remaining handles keep the enclosing `Data` alive. Equality compares stored pointers.],
  "Not a pin.", [Aliasing a vector element can keep the vector alive without preventing it from reallocating its buffer. The stored address can still expire.])

#entry(41, "Virtual dispatch", "override", 42,
  [Which calls use the runtime type, and why does the base need a virtual destructor?],
```cpp
#include <memory>
#include <print>

struct Sink {
    virtual void write(int) = 0;
    virtual ~Sink() = default;
};
struct Log final : Sink {
    void write(int n) override {
        std::println("log {}", n);
    }
    ~Log() override {
        std::println("closed");
    }
};
int main() {
    std::unique_ptr<Sink> s =
        std::make_unique<Log>();
    s->write(7);
}
```,
  "log 7\\nclosed",
  [`= 0` declares a pure virtual function. `Sink` is abstract. `Log` publicly derives from it; `final` forbids further derivation. `override` checks the signature against a base virtual. The call reaches `Log` through `Sink*`.],
  "Deletion.", [The default deleter here deletes through `Sink*`. A public virtual destructor ensures derived cleanup. A base that forbids such deletion can instead have a protected nonvirtual destructor.])

#entry(42, "Where slicing happens", "slicing", 41,
  [Binding to a base reference and initializing a base object can both compile. Only one preserves the dynamic type.],
```cpp
#include <print>

struct Event {
    virtual int code() const {
        return 1;
    }
    virtual ~Event() = default;
};
struct Click : Event {
    int code() const override {
        return 2;
    }
};
int main() {
    Click c;
    Event copy = c;
    const Event& ref = c;
    std::println("{} {}",
        copy.code(), ref.code());
}
```,
  "1 2",
  [`copy` is a new `Event` built from the base subobject of `c`. The derived portion is *sliced off*. The reference instead binds to that subobject inside the original `Click`, preserving virtual dispatch.],
  "Look for hidden copies.", [`void send(Event)` slices too. Use `const Event&` for a synchronous borrow. For a collection of independently owned derived objects, `vector<unique_ptr<Event>>` is one option.])

#entry(43, "Hiding a whole overload set", "using Base::f", 44,
  [A derived declaration hides base declarations of the same name, even with different parameter types.],
```cpp
#include <print>
#include <string_view>

using Text = std::string_view;
struct Base {
    Text put(int) { return "int"; }
};
struct A : Base {
    Text put(double) { return "real"; }
};
struct B : Base {
    using Base::put;
    Text put(double) { return "real"; }
};

int main() {
    std::println("{} {}",
        A{}.put(1), B{}.put(1));
}
```,
  "real int",
  [Lookup precedes overload resolution. For `A`, the base overload isn’t a candidate; the integer converts to `double`. For `B`, `using` restores it and the exact match wins. No virtual calls are involved.],
  "Overriding.", [`override` checks a virtual signature. It won’t restore overloads. Missing `const` can prevent overriding.])

#entry(44, "Defaults bind statically", "protected", 43,
  [Both calls execute the same override. They supply different argument values.],
```cpp
#include <print>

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
        return n * 3;
    }
};
int main() {
    Task t;
    std::println("{} {}",
        t.run(), t.step());
}
```,
  "6 12",
  [`run` calls through `Base` with its default 2. Virtual dispatch selects `Task::step`. Calling `t.step()` directly sees the derived default 4. `protected` lets a derived class use the base hook; the override here is public.],
  "Stable interface.", [Put the default on one public, nonvirtual wrapper. Pass an explicit value from the wrapper to a virtual hook without defaults.])

#entry(45, "Checked downcasts", "dynamic_cast", 65,
  [Does this particular `Source` also support seeking? Ask the runtime type.],
```cpp
#include <print>

struct Source {
    virtual ~Source() = default;
};
struct Seekable : Source {
    int offset{42};
};

int position(const Source& src) {
    using S = const Seekable;
    if (auto p = dynamic_cast<S*>(&src))
        return p->offset;
    return -1;
}
int main() {
    std::println("{} {}",
        position(Source{}),
        position(Seekable{}));
}
```,
  "-1 42",
  [The virtual destructor makes `Source` polymorphic. The pointer form checks the runtime relationship and returns null on failure. `dynamic_cast<const Seekable&>(src)` would throw `std::bad_cast` instead.],
  "Static downcast.", [`static_cast` skips that check. You must know the object really is of the derived type. For a fixed set, consider `std::variant`.])

#entry(46, "Decode Pimpl", "incomplete type", 30,
  [A public header declares `Impl` but never defines it. How can the enclosing class hold it?],
```cpp
#include <memory>
#include <print>

class Meter {
    struct Impl;
    std::unique_ptr<Impl> p_;
public:
    Meter();
    ~Meter();
    int read() const;
};
struct Meter::Impl { int n{7}; };
Meter::Meter()
    : p_(std::make_unique<Impl>()) {}
Meter::~Meter() = default;
int Meter::read() const { return p_->n; }
int main() {
    Meter m;
    std::println("{}", m.read());
}
```,
  "7",
  [`struct Impl;` is a forward declaration. Pimpl stores a pointer to the implementation. `Meter` has a known layout even while `Impl` is incomplete. The out-of-class definitions typically live in the implementation file.],
  "Why the destructor is here.", [The default deleter needs a complete `Impl` when invoked. Define `~Meter` after `Impl`. That user-declared destructor also suppresses implicit moves; declare them if needed.])

// 05   Containers & text

#entry(47, "Capacity isn’t size", "reserve / resize", 12,
  [Why can `data()` be non-null while `v[0]` is still undefined?],
```cpp
#include <print>
#include <vector>

int main() {
    std::vector<int> v;
    v.reserve(8);
    std::println("{} {}", v.size(),
                 v.capacity() >= 8);
    v.resize(3, 4);
    v.push_back(7);
    v.resize(2);
    std::println("{} {}",
        v.size(), v.back());
}
```,
  "0 true\\n2 4",
  [#flow([`reserve` \ 0 live],[`resize` \ 4 4 4],[append \ 4 4 4 7],[shrink \ 4 4]) `capacity()` is the element count the vector can reach before it needs more storage. Only `size()` elements exist. Growing with `resize` constructs elements. Shrinking destroys a suffix without reducing capacity.],
  "Filling a buffer.", [If a function writes through `data()`, give it live writable elements first. Resize to the maximum count, call it, validate the reported count, then resize to the amount written.])

#entry(48, "Erase while traversing", "erase / erase_if", 73,
  [The iterator you just passed to `erase` is invalid. The return value tells you where traversal can resume.],
```cpp
#include <print>
#include <vector>

int main() {
    std::vector v{3, 0, 0, 7, -1};
    for (auto it = v.begin();
         it != v.end(); ) {
        if (*it == 0)
            it = v.erase(it);
        else
            ++it;
    }
    auto count = std::erase_if(v,
        [](int n) { return n < 0; });
    std::println("{}: {} {}",
        count, v[0], v[1]);
}
```,
  "1: 3 7",
  [Vector erasure invalidates positions at and after the removed element, including the old `end()`. `erase` returns the next survivor’s position or the new end. Advancing again would skip the second zero.],
  "Prefer the direct operation.", [For this entire filter, `std::erase_if(v, [](int n) { return n <= 0; });` avoids repeatedly shifting the same suffix. It returns the number removed.])

#entry(49, "A lookup that writes", "map::find", 52,
  [`m[key]` looks like a read. A missing key makes it a mutation.],
```cpp
#include <map>
#include <print>
#include <string>

int main() {
    std::map<std::string, int> m{
        {"red", 4}
    };
    if (auto it = m.find("red");
        it != m.end())
        ++it->second;
    std::println("{}",
        m.contains("blue"));
    int n = m["blue"];
    std::println("{} {} {}",
        m.at("red"), n, m.size());
}
```,
  "false\\n5 0 2",
  [`find` returns an iterator to a pair or `end()`. `first` is the const key and `second` is the mapped value. `contains` reports membership. On a miss, `[]` inserts; here its integer is value-initialized to zero.],
  "Pick the failure contract.", [`at` throws `std::out_of_range` on a miss. A const map has `at` and `find`, but no subscripting operator. If you need the value, one `find` avoids searching twice.])

#entry(50, "What try_emplace saves", "try_emplace", 84,
  [On a duplicate key, is the value constructed? Is its argument evaluated? Those are different questions.],
```cpp
#include <map>
#include <print>

int load() {
    std::print("load ");
    return 9;
}
struct Item {
    int n;
    explicit Item(int x) : n(x) {
        std::print("build ");
    }
};
int main() {
    std::map<int, Item> m;
    m.try_emplace(3, 7);
    auto [it, added] =
        m.try_emplace(3, load());
    std::println("{} {}",
        added, it->second.n);
}
```,
  "build load false 7",
  [The first call constructs `Item` directly from 7. The second call still evaluates `load()` before entering `try_emplace`. The key exists, so there is no second construction and `added` is false.],
  "Ownership.", [`try_emplace(k, std::move(p))` won’t move from `p` on a hit. `emplace` may construct and discard a candidate. To overwrite on a hit, use `insert_or_assign`.])

#entry(51, "Hash or order?", "unordered_set", 53,
  [Both containers keep unique keys. Only one maintains the order needed to answer a boundary query directly.],
```cpp
#include <print>
#include <set>
#include <unordered_set>

int main() {
    std::set<int> sorted{8, 3, 3, 12};
    auto p = sorted.lower_bound(5);
    if (p != sorted.end())
        std::println("{}", *p);

    std::unordered_set<int> seen;
    seen.reserve(64);
    for (int n : sorted)
        seen.insert(n);
    std::println("{} {}", seen.size(),
                 seen.contains(3));
}
```,
  "8\\n3 true",
  [`set` and `map` identify equivalent keys by the comparator: neither precedes the other. The unordered families use equality and a hash. Equal keys must hash equally; colliding keys needn’t be equal.],
  "Iterator stability.", [A rehash invalidates iterators, but keeps pointers and references to elements valid. Reserve before capturing iterators. Iteration order in a hash table is unspecified.])

#entry(52, "Rename a map key", "extract", 49,
  [A map’s stored key is const. A detached node’s key can be changed. What happens on collision?],
```cpp
#include <map>
#include <print>
#include <utility>

int main() {
    std::map<int, int> m{{1, 9}, {2, 4}};
    auto node = m.extract(1);
    if (node.empty()) return 1;
    node.key() = 2;
    auto r = m.insert(std::move(node));
    if (!r.inserted) {
        std::println("busy {}",
            r.position->second);
        r.node.key() = 3;
        m.insert(std::move(r.node));
    }
    std::println("saved {}", m.at(3));
}
```,
  "busy 4\\nsaved 9",
  [#flow([`1` → 9],[`2` busy],[`3` → 9]) Extraction transfers the node out of the container. On failed insertion into this unique-key map, `r.position` points to the conflict and `r.node` still owns the detached element.],
  "Failure path.", [Discarding the returned object on collision would destroy that extracted element. When transferring between containers, their allocators must compare equal for a nonempty node.])

#entry(53, "Search by a different type", "lower_bound", 70,
  [Find the first job with a given ID. The range holds records; the search argument is just an integer.],
```cpp
#include <algorithm>
#include <iterator>
#include <print>

struct Job { int id; char tag; };

int main() {
    Job jobs[]{{2, 'a'}, {4, 'b'},
               {4, 'c'}, {8, 'd'}};
    auto p = std::ranges::lower_bound(
        jobs, 4, {}, &Job::id);
    if (p != std::end(jobs) && p->id == 4)
        std::println("{}", p->tag);

    auto run = std::ranges::equal_range(
        jobs, 4, {}, &Job::id);
    std::println("{}", run.size());
}
```,
  "b\\n2",
  [`{}` selects the default comparator. `&Job::id` projects each record to its key. `lower_bound` returns the first position not less than 4. It can point at a larger value or the end. `equal_range` gives the half-open run of equivalent keys.],
  "Precondition.", [Sorting by the same projection and comparator suffices. For `std::map`, prefer its member `lower_bound`; the generic algorithm may advance tree iterators linearly.])

#entry(54, "The object inside auto", "vector<bool>", 75,
  [`auto` copies the result of subscripting. That result can itself be a handle into the container.],
```cpp
#include <print>
#include <vector>

int main() {
    std::vector<bool> flags{true, false};
    auto bit = flags[0];
    bool value = flags[0];
    bit = false;
    std::println("{} {}",
        bool(flags[0]), value);
    for (auto&& b : flags)
        b = true;
    std::println("{}", bool(flags[1]));
}
```,
  "false true\\ntrue",
  [#flow([`bit` \ proxy],[`flags[0]` \ changes],[`value` \ snapshot]) `vector<bool>` can pack several bits into a word. Mutable indexing produces a proxy whose assignment writes a bit. `auto&&` in the loop accommodates both ordinary references and temporary proxies.],
  "Lifetimes.", [A saved proxy can dangle after reallocation. Convert to `bool` before storing a snapshot. In generic code, an iterator’s reference type needn’t be `value_type&`.])

#entry(55, "Parse by moving a view", "string_view::find", 82,
  [Return both fields without allocating. A missing delimiter and an empty second field have different meanings.],
```cpp
#include <optional>
#include <print>
#include <string_view>
#include <utility>

using S = std::string_view;
using Fields = std::pair<S, S>;

std::optional<Fields> split(S s) {
    if (s.starts_with("--"))
        s.remove_prefix(2);
    auto i = s.find('=');
    if (i == S::npos) return {};
    return Fields{s.substr(0, i),
                  s.substr(i + 1)};
}
int main() {
    if (auto r = split("--user="); r)
        std::println("{} [{}]",
            r->first, r->second);
}
```,
  "user []",
  [`remove_prefix` changes a local view. `substr(pos, count)` takes a length, not an end index. A position equal to the size yields an empty suffix. Testing `npos` first avoids computing `npos + 1`.],
  "Borrowed result.", [A literal lives for the program’s duration. Views of a temporary string would dangle after the call statement. Return owning strings if necessary.])

#entry(56, "Read a format string", "format / println", 129,
  [Read each field as `{argument:specification}`. Positions can be reused, and precision can itself be an argument.],
```cpp
#include <format>
#include <print>

int main() {
    auto key = std::format(
        "{0}/{1:04}/{0}", "A", 7);
    std::println("{}", key);
    std::println("{{{:#x}}}", 42);
    std::println("[{:>7.{}f}]", 3.5, 2);
}
```,
  "A/0007/A\\n{0x2a}\\n[   3.50]",
  [`0` selects the first argument. `1:04` selects the second and zero-pads it to width four. Doubled braces emit literal braces; `#x` requests a hexadecimal prefix. The last field aligns right in seven columns, with precision 2 taken from the next argument.],
  "Dynamic patterns.", [Literals are checked at compile time. In C++23, use `std::vformat(pattern, std::make_format_args(x))` for runtime text with a live lvalue `x`. Bad syntax can throw `std::format_error`.])

#entry(57, "The stream kept a newline", "getline / ws", 78,
  [Why does a successful integer extraction leave an apparently empty first line?],
```cpp
#include <iostream>
#include <sstream>
#include <string>

int main() {
    std::istringstream in{
        "2\n  red fox\nblue\n"};
    int count{};
    if (!(in >> count)) return 1;
    std::string s;
    std::getline(in, s);
    std::cout << '[' << s << "]\n";
    while (std::getline(in, s))
        std::cout << '[' << s << "]\n";
}
```,
  "[]\\n[  red fox]\\n[blue]",
  [`>>` parses the number but leaves the newline. The first `getline` consumes that delimiter. Later calls preserve leading spaces. Testing extraction handles a final line without a newline. Each `<<` writes to `cout` and returns the stream for the next insertion.],
  "Choose deliberately.", [`std::getline(in >> std::ws, s)` also consumes indentation and blank lines. If only the rest of the header line is disposable, use `ignore` through the next newline instead.])

// 06   Callables & composition

#entry(58, "A lambda owns state", "captures", 63,
  [Which copy of `limit` is involved in each call? Read the capture list before the body.],
```cpp
#include <print>

int main() {
    int limit{5};
    auto frozen = [limit](int x) {
        return x > limit;
    };
    auto live = [&limit](int x) {
        return x > limit;
    };
    auto next = [n = limit]() mutable {
        return ++n;
    };
    limit = 9;
    std::println("{} {}",
        frozen(7), live(7));
    std::println("{} {}", next(), limit);
}
```,
  "true false\\n6 9",
  [A lambda creates a callable object, a *closure*. `[limit]` stores a copy; `[&limit]` borrows. `[n = limit]` initializes a new member once. `mutable` lets the call operator change the copy.],
  "Defaults.", [`[]` captures nothing. `[=]` and `[&]` give defaults for captured locals. Capturing a view by value copies the view, not its backing storage.])

#entry(59, "A callback outlives its maker", "this / *this", 39,
  [This closure runs after the original object has been destroyed. Which capture makes the call safe?],
```cpp
#include <print>
#include <string>

struct Notice {
    std::string text;
    int priority;

    auto later() const {
        return [message = text] {
            std::println("{}", message);
        };
    }
};

int main() {
    auto f = Notice{"saved", 3}.later();
    f();
}
```,
  "saved",
  [The temporary `Notice` dies at the first semicolon in `main`. The capture creates an independent string. Replacing it with `[this]` and reading `text` in the body would follow a dangling pointer. Using `[=]` for implicit `this` capture is deprecated.],
  "Snapshot or live state?", [`[*this]` copies the whole enclosing object. Members that borrow still borrow after the copy. To observe current state asynchronously, a weak capture can express expiration.])

#entry(60, "Recursive generic lambdas", "this auto", 101,
  [How can a local lambda recurse before the compiler has finished deducing the variable’s type?],
```cpp
#include <print>
#include <string_view>

int main() {
    auto trim = [](this auto const& self,
                   std::string_view s)
        -> std::string_view {
        if (!s.starts_with('/')) return s;
        return self(s.substr(1));
    };
    std::println("{}", trim("///logs"));
}
```,
  "logs",
  [C++23’s explicit object parameter names the closure object. `self` is deduced as a reference to the closure; callers supply only the string argument. The trailing return type avoids a dependency on recursive return-type deduction.],
  "Older spelling.", [`[](auto&& self, int n) { … }` called as `f(f, n)` passes the closure explicitly. Neither idiom needs `std::function`. For unbounded input, a loop avoids deep recursion.])

#entry(61, "A function pointer table", "int (*)(int)", 64,
  [The target type can resolve an overloaded function name even when there’s no function call.],
```cpp
#include <print>

int scale(int n) { return 2 * n; }
double scale(double n) { return n / 2; }

using Op = int (*)(int);

int main() {
    Op ops[]{
        scale,
        [](int n) { return n + 1; }
    };
    int value{4};
    for (auto f : ops)
        value = f(value);
    std::println("{}", value);
}
```,
  "9",
  [#flow([4],[`scale` → 8],[lambda → 9]) Read `int (*f)(int)` outward from `f`: pointer to a function taking and returning `int`. `Op` selects the integer `scale`. A captureless lambda here converts to the same pointer type. Capturing state would prevent that conversion.],
  "Other spellings.", [`typedef int (*Op)(int);` is the older alias. `int* f(int)` instead declares a function returning a pointer. `auto f = scale;` alone can’t pick an overload here.])

#entry(62, "A selector needs an object", "invoke / .*", 70,
  [`&Row::rank` doesn’t point to any row’s integer yet. It identifies a member to select once an object is supplied.],
```cpp
#include <functional>
#include <print>

struct Row {
    int rank;
    int plus(int n) const {
        return rank + n;
    }
};
int main() {
    Row r{4};
    Row* p = &r;
    int Row::*key = &Row::rank;
    auto fn = &Row::plus;
    r.*key = 7;
    std::println("{} {}",
        p->*key, (r.*fn)(2));
    std::println("{}",
        std::invoke(fn, r, 2));
}
```,
  "7 9\\n9",
  [`.*` takes an object and `->*` takes a pointer. Parentheses bind the member function to its object before the call. The full type of `fn` is `int (Row::*)(int) const`.],
  "Generic invocation.", [`std::invoke(key, r)` selects the field and preserves the reference. `std::invoke(fn, r, 2)` calls the method. Ranges projections use the same invocation rules.])

#entry(63, "Copy the callable or alias it?", "std::ref", 58,
  [A by-value parameter copies a closure. Does that copy share its sequence number?],
```cpp
#include <functional>
#include <print>

int once(auto f) { return f(); }

int main() {
    auto next = [n = 0]() mutable {
        return ++n;
    };
    int a = once(next);
    int b = once(next);
    int c = once(std::ref(next));
    int d = next();
    std::println("{} {} {} {}",
        a, b, c, d);
}
```,
  "1 1 1 2",
  [#flow([copy A \ 1],[copy B \ 1],[original \ 1],[original \ 2]) The first two calls each start from a copy of the unchanged closure. `std::ref` creates a copyable `reference_wrapper`. Invoking that wrapper forwards to the original callable.],
  "Why four statements?", [Writing all four calls as arguments to `println` would leave their relative evaluation order unspecified. Separate statements make the changes to the original closure observable in this order.])

#entry(64, "Store a move-only target", "move_only_function", 15,
  [A task owns its payload, so the closure can move but cannot copy. Which wrapper can store it?],
```cpp
#include <functional>
#include <memory>
#include <print>

using Task =
    std::move_only_function<int()>;

Task make_task(int n) {
    return [p = std::make_unique<int>(n)]
    {
        return *p;
    };
}

int main() {
    auto task = make_task(42);
    if (task) std::println("{}", task());
}
```,
  "42",
  [`int()` is the erased signature: no arguments, integer result. The initializer capture constructs a unique owner. `std::function<int()>` requires a copyable target. C++23 `move_only_function` accepts this lambda and hides its concrete type.],
  "Empty calls differ.", [An empty `std::function` throws `std::bad_function_call`. Calling an empty `move_only_function` is undefined. If you only call an argument immediately, a template parameter can avoid the wrapper.])

#entry(65, "Inspect a tagged value", "variant / get_if", 66,
  [A configuration entry can be a count or text. Inspect without copying or throwing on a type mismatch.],
```cpp
#include <print>
#include <string>
#include <variant>

using Cell =
    std::variant<int, std::string>;

int main() {
    Cell v{7};
    if (auto p = std::get_if<int>(&v))
        ++*p;
    std::println("{}", std::get<int>(v));

    v.emplace<std::string>(3, 'x');
    if (!std::get_if<int>(&v))
        std::println("{}",
            std::get<1>(v));
}
```,
  "8\\nxxx",
  [`get_if` returns a pointer or null. `emplace` replaces the integer with a string, invalidating old pointers. `get<1>` selects by zero-based index; `get<int>` needs exactly one `int` alternative.],
  "Failure.", [A mismatched `get` throws `std::bad_variant_access`. A throwing type change can leave no value. Test with `valueless_by_exception()`.])

#entry(66, "Unpack an overload visitor", "visit", 99,
  [Combine lambdas into one overload set. Read the two pack expansions separately.],
```cpp
#include <print>
#include <string_view>
#include <variant>

template<class... F>
struct Cases : F... {
    using F::operator()...;
};
using S = std::string_view;
using std::println;

int main() {
    auto show = Cases{
        [](int n) { println("#{}", n); },
        [](S s) { println("[{}]", s); }
    };
    std::variant<int, S> v{7};
    std::visit(show, v);
    v = S{"idle"};
    std::visit(show, v);
}
```,
  "#7\\n[idle]",
  [`F...` expands the deduced closure types into public bases. `using` imports every call operator into `Cases`. `visit` calls the overload for the active value.],
  "Coverage.", [This `visit` needs the same result type and value category for all cases. Here both return `void`.])

#entry(67, "Expand a tuple into a call", "apply / tie", 99,
  [An argument list can live in a single object. `apply` turns it back into a call.],
```cpp
#include <print>
#include <tuple>

int pack(int major, int minor) {
    return major * 100 + minor;
}

int main() {
    int x{2}, y{7};
    auto copy = std::tuple{x, y};
    auto refs = std::tie(x, y);
    x = 3;
    std::println("{}",
        std::apply(pack, copy));
    std::println("{}",
        std::apply(pack, refs));
    std::tie(x, std::ignore) = copy;
    std::println("{}", x);
}
```,
  "207\\n307\\n2",
  [`tuple{x, y}` stores values here. `tie` creates a tuple of lvalue references. `apply(pack, refs)` effectively invokes `pack(x, y)`. Assignment through `tie` updates existing variables; `ignore` discards a position.],
  "Borrowing trap.", [`forward_as_tuple` preserves reference categories, including rvalue references. It doesn’t extend the lifetime of a temporary argument. Use it for immediate forwarding.])

#entry(68, "Bind an argument once", "bind_back", 58,
  [Adapt a three-argument function to two distinct unary operations. Which end of the argument list stays open?],
```cpp
#include <algorithm>
#include <functional>
#include <print>

int clamp(int x, int lo, int hi) {
    return std::clamp(x, lo, hi);
}

int main() {
    auto percent =
        std::bind_back(clamp, 0, 100);
    auto upper = std::bind_front(
        clamp, 42, 0);
    std::println("{} {}",
        percent(120), upper(30));
}
```,
  "100 30",
  [`bind_back` is new in C++23. `percent(x)` calls `clamp(x, 0, 100)`. The front-bound callable keeps the first two arguments, so `upper(h)` calls `clamp(42, 0, h)`. Here `h` must be nonnegative. Both adaptors store decayed values by default.],
  "Reading std::bind.", [A placeholder such as `std::placeholders::_1` marks where the first call argument goes. For reordering, a lambda with named parameters is often clearer. Use `std::ref` to bind a live reference.])

// 07   Algorithms & ranges

#entry(69, "When end is a sentinel", "counted_iterator", 78,
  [A counted iterator can stop at a sentinel that stores no position. What determines the end here?],
```cpp
#include <algorithm>
#include <iterator>
#include <print>
#include <ranges>

int main() {
    int data[]{9, 5, 6, 2};
    auto begin = std::counted_iterator{
        data, 3};
    auto end = std::default_sentinel;
    auto part =
        std::ranges::subrange(begin, end);
    auto it = std::ranges::find(part, 2);
    std::println("{}", it == end);
    std::println("{}",
        *std::ranges::find(part, 5));
}
```,
  "true\\n5",
  [#flow([9 \ 3 left],[5 \ 2 left],[6 \ 1 left],[stop \ 0 left]) `counted_iterator` tracks the remaining count. Comparing it with `default_sentinel` tests for zero. The subrange exposes only the first three elements, so 2 is absent. The second dereference is safe because 5 is known to occur.],
  "Reading old calls.", [`std::find(first, last, x)` requires matching iterator types. `std::ranges::find` accepts an iterator and a compatible sentinel or an entire range.])

#entry(70, "Project before comparing", "stable_sort", 53,
  [Order records by one member, keeping input order among equal priorities.],
```cpp
#include <algorithm>
#include <functional>
#include <print>

struct Job { char id; int rank; };

int main() {
    Job v[]{{'a', 2}, {'b', 3},
            {'c', 2}, {'d', 1}};
    std::ranges::stable_sort(
        v, std::greater{}, &Job::rank);
    for (const auto& job : v)
        std::print("{}", job.id);
}
```,
  "bacd",
  [#flow([b \ 3],[a \ 2],[c \ 2],[d \ 1]) The projection selects `rank`; `greater` compares the resulting integers in descending order. Stability preserves `a` before `c`. `sort` has no such guarantee. Use `{}` for the default ascending comparator.],
  "Strict weak order.", [Never use `>=` as the comparator. Nothing may precede itself. The ordering and the equivalence it induces must both be transitive. Equivalent means neither argument precedes the other.])

#entry(71, "Output is an iterator", "back_inserter", 47,
  [The algorithm writes through an output iterator. The iterator determines whether that replaces existing values or appends new ones.],
```cpp
#include <algorithm>
#include <iterator>
#include <print>
#include <vector>

int main() {
    std::vector src{4, 7, 9};
    std::vector<int> dst;
    dst.reserve(src.size());
    auto [in, out] =
        std::ranges::transform(
            src, std::back_inserter(dst),
            [](int n) { return 2 * n; });
    *out = 0;
    std::println("{} {} {}",
        in == src.end(), dst[2],
        dst.back());
}
```,
  "true 18 0",
  [`transform` returns final input and output positions. Assigning through this output iterator calls `push_back`. Even the last assignment appends. An ordinary iterator into a pre-sized destination would overwrite elements instead.],
  "Substitution that breaks it.", [`dst.begin()` right after `reserve` is the end of an empty vector. For an overwriting transform, resize first. Don’t dereference a returned ordinary iterator if it is already at the end.])

#entry(72, "The seed chooses a type", "fold_left", 90,
  [Identical input, operation and integer seed. Why do these reductions disagree?],
```cpp
#include <algorithm>
#include <functional>
#include <iterator>
#include <numeric>
#include <print>

int main() {
    double xs[]{0.5, 1.5, 2.0};
    auto a = std::accumulate(
        std::begin(xs), std::end(xs), 0);
    auto b = std::ranges::fold_left(
        xs, 0, std::plus{});
    std::println("{} {:.1f}", a, b);
}
```,
  "3 4.0",
  [#flow([`a` \ 0 → 1 → 3],[`b` \ 0.5 → 2 → 4]) `accumulate` stores each partial result in the seed’s type. Fractional parts disappear at each assignment to `int`. C++23 `fold_left` uses an accumulator type derived from the operation’s result, here `double`. `std::plus{}` applies `+`.],
  "Keep the order.", [`0.0` fixes this `accumulate` call. Both algorithms fold from the left. `std::reduce` may regroup and reorder terms even with no parallel policy, changing floating-point results.])

#entry(73, "What remove leaves behind", "erase–remove", 48,
  [`remove` and `unique` rearrange a range. Neither operation changes a vector’s size.],
```cpp
#include <algorithm>
#include <print>
#include <vector>

int main() {
    std::vector v{4, 0, 1, 4, 2, 2};
    auto last = std::remove(
        v.begin(), v.end(), 0);
    std::println("{}", v.size());
    v.erase(last, v.end());

    std::ranges::sort(v);
    auto tail = std::ranges::unique(v);
    v.erase(tail.begin(), tail.end());
    for (int n : v) std::print("{} ", n);
}
```,
  "6\\n1 2 4",
  [#flow([compact \ 4 1 4 2 2],[sort \ 1 2 2 4 4],[unique \ 1 2 4]) Classic `remove` returns the new logical end. The ranges version of `unique` returns the unused tail as a subrange. Don’t interpret the leftover values before erasing them.],
  "Modern spelling.", [Replace the first remove–erase pair with `std::erase(v, 0)`. `unique` collapses only adjacent duplicates. Sorting first groups equal elements but loses the original order.])

#entry(74, "What a view computes", "filter / transform", 79,
  [The pipeline describes work. Which operations actually force it?],
```cpp
#include <print>
#include <ranges>

namespace v = std::views;

int main() {
    auto even = [](int n) {
        return n % 2 == 0;
    };
    auto square = [](int n) {
        return n * n;
    };
    auto values = v::iota(1, 10)
        | v::filter(even)
        | v::transform(square)
        | v::take(2);
    for (int x : values)
        std::print("{} ", x);
}
```,
  "4 16",
  [`iota(1, 10)` generates 1 through 9. Finding the first accepted position tests 1 and 2. Dereferencing applies `square`. Advancing searches for the next accepted position. `take` limits the number of results exposed.],
  "Cost detail.", [`take(2)` doesn’t guarantee searching stops at 4. The final increment can seek another match. There are no intermediate vectors here.])

#entry(75, "Tuples that write through", "zip / enumerate", 54,
  [Why does this loop update `a` without an `&` in the structured binding?],
```cpp
#include <print>
#include <ranges>
#include <vector>

namespace v = std::views;

int main() {
    int a[]{4, 6, 8};
    int b[]{1, 3};
    for (auto [x, y] : v::zip(a, b))
        x += y;
    auto saved = a | v::take(2)
        | std::ranges::to<std::vector>();
    a[0] = 0;
    for (auto [i, n] :
         v::enumerate(saved))
        std::print("{}:{} ", i, n);
    std::print("last:{}", a[2]);
}
```,
  "0:5 1:9 last:8",
  [`zip` stops at the shorter range. Its iterator here yields a tuple of references. Copying the tuple preserves those references, so `x += y` updates `a`. C++23 `enumerate` pairs an index starting at zero with each element.],
  "Ownership.", [`ranges::to<std::vector>()` materializes independent integers. A vector of views would still borrow backing storage.])

#entry(76, "Join at the boundaries", "join_with", 129,
  [A separator belongs between elements, even if an element is empty.],
```cpp
#include <print>
#include <ranges>
#include <string>
#include <string_view>

int main() {
    std::string_view fields[]{
        "", "tea", "", "rice", ""
    };
    auto chars = fields
        | std::views::join_with(',');
    auto line = chars
        | std::ranges::to<std::string>();
    std::println("{}", line);
}
```,
  ",tea,,rice,",
  [#flow([5 fields],[4 boundaries],[4 commas]) C++23 `join_with` flattens the nested ranges and inserts the delimiter between adjacent ones. The view borrows `fields`. The final conversion builds an independent string. `views::join` would omit separators.],
  "Subtle replacement.", [A manual loop that appends a comma only if the output string isn’t empty loses the leading separator. Joining also doesn’t quote or escape delimiters that occur inside a field.])

#entry(77, "Why find says dangling", "borrowed_range", 23,
  [Two temporary ranges. One returns an iterator; the other returns a marker that can’t be dereferenced.],
```cpp
#include <algorithm>
#include <concepts>
#include <print>
#include <ranges>
#include <span>
#include <vector>

namespace r = std::ranges;

int main() {
    int a[]{4, 7};
    auto p = r::find(std::span{a}, 7);
    using Bad = decltype(
        r::find(std::vector{4, 7}, 7));
    static_assert(
        std::same_as<Bad, r::dangling>);
    std::println("{}", *p);
}
```,
  "7",
  [An iterator into this span doesn’t need the span object to survive. The array still owns the integers. An iterator into the temporary vector would depend on the vector’s lifetime. The algorithm therefore uses `ranges::dangling` as its result type.],
  "Ownership.", [`std::vector{1, 2} | std::views::take(1)` owns the moved vector. The same pipeline over a named vector normally borrows it.])

#entry(78, "Which passes are legal?", "input_range", 69,
  [A stream view models an input range but not a forward range. Reading it changes what the next traversal can see.],
```cpp
#include <print>
#include <ranges>
#include <sstream>
#include <vector>

namespace r = std::ranges;

int main() {
    std::istringstream in{"3 5 7"};
    auto xs = r::istream_view<int>{in};
    using X = decltype(xs);
    static_assert(r::input_range<X>);
    static_assert(!r::forward_range<X>);
    auto v = r::to<std::vector>(xs);
    std::println("{} {}", v[2], in.eof());
}
```,
  "7 true",
  [`istream_view` repeatedly extracts integers. Materializing consumes the input. A forward range supports multiple passes. A bidirectional iterator adds backward steps; random access adds constant-time jumps. `ranges::sort` needs random access and sortable elements.],
  "Contiguous is stronger.", [A deque has random access but isn’t contiguous. A `vector<int>` can also back a `span<int>`. Don’t call `ranges::distance` on one-pass input and then expect to read the same values again.])

#entry(79, "A view can repeat work", "lazy evaluation", 74,
  [The expensive step can hide before a filter. How do you guarantee at most one conversion per input?],
```cpp
#include <print>
#include <string>
#include <string_view>
#include <vector>

int main() {
    std::string_view names[]{
        "lib", "", "app"
    };
    std::vector<std::string> labels;
    for (auto s : names) {
        if (s.empty()) continue;
        labels.emplace_back(s);
    }
    std::println("{} {}",
        labels[0], labels[1]);
}
```,
  "lib app",
  [In `transform(f) | filter(pred)`, the filter dereferences the transform iterator to test a value. Dereferencing the accepted position can run `f` again. Here emptiness can be decided on the borrowed input, before constructing an owning string.],
  "When the test needs the result.", [Compute `auto y = f(x);` once per iteration. Test `pred(y)` and move accepted results into the destination. A view describes iteration; it needn’t cache results.])

// 08   Errors & invariants

#entry(80, "An engaged false", "optional", 24,
  [Three possible answers: enabled, disabled and unspecified. Which one does `if (flag)` test for?],
```cpp
#include <optional>
#include <print>

void show(std::optional<bool> flag) {
    if (flag)
        std::println("set: {}", *flag);
    else
        std::println("unset");
}

int main() {
    show(false);
    show(true);
    show(std::nullopt);
}
```,
  "set: false\\nset: true\\nunset",
  [`optional<T>` owns a `T` or is disengaged. Its explicit boolean conversion means `has_value()`. To test for a present false, use `flag == false`. An empty optional compares unequal to both boolean values. Dereference requires engagement.],
  "Choose the operation.", [`value()` throws `std::bad_optional_access` when empty. `value_or(false)` deliberately merges unset and disabled. `reset()` destroys the contained object. Use `expected` if absence needs an explanation.])

#entry(81, "Return the failure type", "expected", 83,
  [A valid port and a rejection reason are mutually exclusive. Express that in the return type.],
```cpp
#include <expected>
#include <print>
#include <string_view>

using Port = std::expected<
    unsigned, std::string_view>;

[[nodiscard]] Port port(unsigned n) {
    if (!n || n > 65535)
        return std::unexpected("range");
    return n;
}

int main() {
    if (auto x = port(70000); !x)
        std::println("{}", x.error());
    std::println("{}", port(443).value());
}
```,
  "range\\n443",
  [C++23 `expected<T,E>` holds either `T` or `E`. `unexpected` selects the error. Use `*x` only on success and `x.error()` only on failure. Here `value()` throws `bad_expected_access<E>` on failure. The error views refer to literals.],
  "No payload?", [For `expected<void, E>`, `return {};` means success. `[[nodiscard]]` discourages ignoring the result.])

#entry(82, "Parse the whole token", "from_chars", 90,
  [Conversion success and consumption of the entire input are independent.],
```cpp
#include <charconv>
#include <expected>
#include <print>
#include <string_view>
#include <system_error>

using S = std::string_view;
std::expected<int, S> parse(S s) {
    if (s.empty())
        return std::unexpected("empty");
    int n{};
    auto end = s.data() + s.size();
    auto [p, ec] = std::from_chars(
        s.data(), end, n);
    if (ec != std::errc{})
        return std::unexpected("number");
    if (p != end)
        return std::unexpected("tail");
    return n;
}
int main() {
    auto x = parse("42ms");
    if (!x) std::println("{}", x.error());
}
```,
  "tail",
  [`from_chars` parses the half-open range. Here `ec` signals success but `p` points at `m`. The integer overload skips no whitespace and accepts no leading plus sign.],
  "Distinguish errors.", [`invalid_argument` means no matching prefix. `result_out_of_range` means it wouldn’t fit. Neither assigns `n`.])

#entry(83, "Chain success paths", "and_then", 84,
  [A stage can return a new failure or just calculate a value. The chain tells you which.],
```cpp
#include <expected>
#include <print>
#include <string>

using R = std::expected<int, int>;
R half(int n) {
    if (n % 2) return std::unexpected(n);
    return n / 2;
}
auto label(int n) {
    return half(n).and_then(half)
        .transform([](int x) {
            return std::to_string(x);
        });
}
int main() {
    auto a = label(12);
    auto b = label(10);
    std::println("{} / error {}",
        *a, b.error());
}
```,
  "3 / error 5",
  [`and_then` calls a function returning another `expected` with the same error type. `transform` wraps a plain string. The first chain reaches 3; the second fails at 5 and skips the conversion.],
  "Parallel vocabulary.", [C++23 `optional` also has `and_then` and `transform`. The failure path there carries no diagnostic.])

#entry(84, "Lazy recovery", "or_else", 50,
  [A fallback expression passed as an argument has already run by the time `value_or` checks the optional.],
```cpp
#include <optional>
#include <print>

int main() {
    int calls{};
    auto load = [&] {
        ++calls;
        return 7;
    };
    std::optional<int> cache{0};
    int a = cache.value_or(load());
    auto b = cache.or_else([&] {
        return std::optional{load()};
    });
    std::println("{} {} {}",
        a, *b, calls);
}
```,
  "0 0 1",
  [`load()` runs once, in the first call, even though 0 is present. C++23 `or_else` receives a callable, invoked only on absence. It returns an optional of the same type. For a plain value, `cache ? *cache : load()` is also lazy.],
  "With expected.", [`or_else` receives the error and returns an `expected` with the same value type. `transform_error` maps the error itself, for example from a parser diagnostic to an API diagnostic.])

#entry(85, "Rethrow the same exception", "throw;", 36,
  [An inner handler sees a base reference. Which type reaches the outer handler?],
```cpp
#include <exception>
#include <print>
#include <stdexcept>

using Invalid = std::invalid_argument;
void read() {
    try {
        throw Invalid("bad id");
    } catch (const std::exception& e) {
        std::println("{}", e.what());
        throw;
    }
}
int main() {
    try {
        read();
    } catch (const Invalid&) {
        std::println("invalid");
    }
}
```,
  "bad id\\ninvalid",
  [Catch by const reference to inspect the dynamic object. `throw;` rethrows the active exception. In contrast, `throw e;` here creates a new exception from the static base type, slicing away the `invalid_argument` part.],
  "At the boundary.", [Put specific handlers before general ones. An exception escaping a `noexcept` function calls `std::terminate`. A destructor that throws out during stack unwinding also terminates the program.])

#entry(86, "Commit after validation", "strong guarantee", 87,
  [Where does the destination first change? This replacement keeps the old data on an exception.],
```cpp
#include <print>
#include <stdexcept>
#include <vector>

using Rows = std::vector<int>;
using Error = std::invalid_argument;
void replace(Rows& dst, Rows next) {
    for (int n : next)
        if (n < 0)
            throw Error("negative");
    dst.swap(next);
}
int main() {
    Rows v{7};
    try {
        replace(v, {1, -1});
    } catch (const Error&) {
        std::println("kept {}", v[0]);
    }
    replace(v, {2});
    std::println("now {}", v[0]);
}
```,
  "kept 7\\nnow 2",
  [The replacement is built and checked separately. With these allocators `swap` exchanges storage without throwing. That’s the commit point. The parameter then destroys the old contents.],
  "Guarantees.", [The strong guarantee preserves the original state on failure. The basic guarantee preserves validity and prevents leaks, but allows changed contents.])

#entry(87, "What assert is for", "<cassert>", 81,
  [Reject an invalid request in every build. Use an assertion to check an internal invariant after a successful update.],
```cpp
#include <cassert>
#include <print>

class Window {
    unsigned used_{};
    static constexpr unsigned cap = 8;
public:
    bool take(unsigned n) {
        if (n > cap - used_)
            return false;
        used_ += n;
        assert(used_ <= cap);
        return true;
    }
};
int main() {
    Window w;
    bool ok = w.take(6);
    std::println("{} {}", ok, w.take(3));
}
```,
  "true false",
  [`<cassert>` is standard C++23. Use `assert` for internal assumptions. An enabled assertion that fails reports the condition and aborts; it doesn’t throw.],
  "Build mode.", [Defining `NDEBUG` before including the header disables evaluation. Never hide work in `assert(w.take(6))`. `static_assert` checks at compile time.])

#entry(88, "A filesystem error", "error_code", 57,
  [Two overload families express two error policies. Which value can you inspect after the call?],
```cpp
#include <filesystem>
#include <print>
#include <system_error>

namespace fs = std::filesystem;

int main() {
    fs::path file{"data"};
    file /= "items.txt";
    std::println("{}",
        file.extension().string());

    std::error_code ec;
    auto n = fs::file_size("", ec);
    if (ec)
        std::println("no size");
    else
        std::println("{} bytes", n);
}
```,
  ".txt\\nno size",
  [`/=` joins path components. Extracting an extension doesn’t query the filesystem. The size query uses an empty path so it fails here on Linux. `if (ec)` means failure, the opposite of `if (result)` for `expected`.],
  "Overload choice.", [Without `ec`, a filesystem error here throws `filesystem_error`. With it, check `ec` before using the size. A prior `exists` check can’t guarantee success.])

#entry(89, "Mixed integer domains", "cmp_less", 90,
  [An index sentinel is signed; container sizes usually aren’t. Preserve the mathematical comparison before converting.],
```cpp
#include <print>
#include <utility>
#include <vector>

int main() {
    std::vector v{8, 9};
    int i = -1;
    using Size = decltype(v.size());
    std::println("{}",
        std::cmp_less(i, v.size()));
    std::println("{}",
        std::in_range<Size>(i));
    if (std::in_range<Size>(i)) {
        auto k = static_cast<Size>(i);
        if (k < v.size())
            std::println("{}", v[k]);
    }
}
```,
  "true\\nfalse",
  [`cmp_less` compares the integer values without letting a negative signed operand become a large unsigned value. `in_range` instead tests representability in the destination type. Neither alone proves an index valid.],
  "Signed count.", [Use `std::ssize(v)` from `<iterator>` when it fits. For elements in reverse, use `v | std::views::reverse`.])

#entry(90, "Choose the arithmetic type", "numeric_limits", 89,
  [The destination type doesn’t control the type of a multiplication. Check the operation in the type actually used.],
```cpp
#include <cstdint>
#include <limits>
#include <optional>
#include <print>

using U = std::uint32_t;
std::optional<U> bytes(U n, U width) {
    constexpr auto max =
        std::numeric_limits<U>::max();
    if (width && n > max / width)
        return std::nullopt;
    return n * width;
}
int main() {
    auto n = bytes(1'000'000, 8);
    auto x = bytes(1'000'000, 8'000);
    std::println("{} {}",
        *n, x.has_value());
}
```,
  "8000000 false",
  [`max / width` bounds `n` before multiplication. Zero width skips division. Apostrophes separate digits. `uint32_t`, where available, is exactly 32 unsigned bits.],
  "Promotion.", [`long long z = i * j;` multiplies two `int`s as `int`. Widen an operand first. Signed integer overflow is undefined. Unsigned arithmetic wraps.])

// 09   Templates & constraints

#entry(91, "Where T comes from", "deduction", 92,
  [Two arguments point to different answers for `T`. Does the compiler pick a common type?],
```cpp
#include <print>
#include <type_traits>

template<class T>
T larger(T a, T b) {
    return a < b ? b : a;
}
template<class T>
T floor_at(T x,
           std::type_identity_t<T> n) {
    return larger(x, n);
}

int main() {
    auto a = larger<double>(3.5, 4);
    auto b = floor_at(3.5, 4);
    std::println("{:.1f} {:.1f}", a, b);
}
```,
  "4.0 4.0",
  [`larger(3.5, 4)` fails deduction: one parameter suggests `double`, the other `int`. Supplying `<double>` fixes `T` first, so 4 can convert. `type_identity_t<T>` is just `T` in a *non-deduced context*. Only `x` determines `T` for `floor_at`.],
  "What about auto?", [`void f(auto a, auto b)` abbreviates a function template with two independent type parameters. To require one deduced type, give both parameters the same named `T`.])

#entry(92, "Deduce a class template", "CTAD", 21,
  [Why do two variables with nearly identical declarations have different types?],
```cpp
#include <array>
#include <concepts>
#include <cstddef>
#include <print>

template<class T, std::size_t N>
auto head(const std::array<T, N>& a) {
    static_assert(N > 0);
    return a.front();
}

int main() {
    std::array a{1, 2};
    std::array b{1, 2, 3};
    static_assert(!std::same_as<
        decltype(a), decltype(b)>);
    std::println("{} {}",
        head(a), head(b));
}
```,
  "1 1",
  [Class template argument deduction (CTAD) uses deduction guides. For `array`, element types must agree. The count determines the bound. `a` is `std::array<int, 2>`. `N` is a value parameter, part of the type.],
  "Instantiations.", [`head<int, 2>` and `head<int, 3>` are different functions. `head` returns a copy. `const auto&` would return a reference into the argument.])

#entry(93, "Choose a specialization", "traits / _v", 109,
  [A trait is ordinary template code. Which definition is selected after substitution?],
```cpp
#include <print>
#include <type_traits>

template<class T>
struct IsPtr : std::false_type {};

template<class U>
struct IsPtr<U*> : std::true_type {};

template<class T>
inline constexpr bool pointer_v =
    IsPtr<T>::value;

int main() {
    std::println("{} {}", pointer_v<int>,
                 pointer_v<const int*>);
    std::println("{}",
        pointer_v<int* const>);
}
```,
  "false true\\nfalse",
  [The primary template inherits a false `value`. The partial specialization matches a pointer pattern. `const int*` fits with `U = const int`. Top-level const on the pointer itself doesn’t fit `U*`, so this deliberately incomplete trait rejects it.],
  "In real code.", [Use `std::is_pointer_v<T>`, which handles both forms. In the library, `_v` typically names a trait value and `_t` a nested type, as in `std::remove_cv_t<T>`. `template<>` starts an explicit specialization.])

#entry(94, "Discard a branch", "if constexpr", 95,
  [How can one function body mention `.size()` and still accept an integer?],
```cpp
#include <print>
#include <string>

template<class T>
auto count(const T& x) {
    if constexpr (requires { x.size(); })
        return x.size();
    else
        return 1;
}

int main() {
    auto a = count(std::string{"abc"});
    auto b = count(27);
    std::println("{} {}", a, b);
}
```,
  "3 1",
  [The `requires` expression tests well-formedness without calling `size`. During instantiation, `if constexpr` discards the other branch. Only surviving returns affect `auto` deduction: `string::size_type` in one specialization, `int` in the other.],
  "Not preprocessing.", [Both branches must parse. A misspelled nondependent name can still fail at definition time. In a non-template function, even a discarded branch is checked. Use a constraint if the whole overload should disappear.])

#entry(95, "Why requires appears twice", "requires", 96,
  [One `requires` introduces a constraint. The next begins a test with a hypothetical object.],
```cpp
#include <concepts>
#include <print>
#include <string>

template<class T>
    requires requires(const T& t) {
        typename T::value_type;
        { t.empty() } noexcept
            -> std::same_as<bool>;
    }
bool blank(const T& x) {
    return x.empty();
}

int main() {
    std::println("{}",
        blank(std::string{}));
}
```,
  "true",
  [`typename` requires a nested type. The compound requirement asks for a valid nonthrowing call whose result is exactly `bool`. The arrow constrains `decltype((t.empty()))`; it doesn’t request conversion to `bool`. No `t` is constructed.],
  "Substitute int.", [The requirements fail, so `blank(3)` has no viable overload. Give a reusable requirement a name with `template<class T> concept Check = requires …;`. The next page shows how that affects overload ordering.])

#entry(96, "Which constraint wins?", "concept", 109,
  [Both templates accept an unsigned integer. One is more constrained in a precise language sense.],
```cpp
#include <concepts>
#include <print>

template<class T>
concept Number = std::integral<T>;

template<class T>
concept Natural = Number<T>
    && std::unsigned_integral<T>;

int kind(Number auto) { return 1; }
int kind(Natural auto) { return 2; }

int main() {
    std::println("{} {} {}",
        kind(-1), kind(1u), kind(true));
}
```,
  "1 2 2",
  [Each constrained `auto` introduces a template parameter. `Natural` refines `Number` by reusing it and adding a requirement. The stronger constraint *subsumes* the weaker one. For equally good matches here, that selects the second overload.],
  "Two surprises.", [Repeating a trait expression at two source locations instead of reusing a concept can cause ambiguity. `bool` satisfies `std::unsigned_integral`.])

#entry(97, "Tell the parser what T hides", "typename", 108,
  [What do `typename` and `template` mean in the middle of a function body?],
```cpp
#include <print>

struct Box {
    using value_type = int;
    template<class U>
    U read() const { return U{7}; }
};

template<class B>
auto get(const B& b) {
    typename B::value_type x =
        b.template read<int>();
    return x;
}

int main() {
    std::println("{}", get(Box{}));
}
```,
  "7",
  [`B::value_type` depends on a template parameter. In this declaration `typename` tells the parser it names a type. After `b.`, `template` tells it to parse `<int>` as template arguments rather than a less-than expression. Substitution later checks the claims.],
  "Other spellings.", [Watch for `p->template f<U>()` and `T::template rebind<U>`. `typename` can be omitted in contexts already requiring a type, including the right side of a type alias declaration.])

#entry(98, "Forward the call site", "forward<T>", 14,
  [A wrapper’s named parameter is an lvalue. How does it preserve whether the caller passed a temporary?],
```cpp
#include <print>
#include <utility>

char route(int&) { return 'L'; }
char route(int&&) { return 'R'; }

template<class T>
void relay(T&& x) {
    std::println("{} {}", route(x),
        route(std::forward<T>(x)));
}

int main() {
    int n{};
    relay(n);
    relay(2);
}
```,
  "L L\\nL R",
  [#flow([`n` → `T = int&`],[`2` → `T = int`]) `T&&` is a forwarding reference here. For the lvalue, `int& &&` collapses to `int&`. For the literal, the parameter is `int&&`. `forward<T>` casts back to the corresponding category.],
  "Spot the exception.", [`const T&&` isn’t a forwarding reference. Neither is `T&&` in a non-template member when `T` was already fixed by the class. `move(x)` would treat both arguments as expiring.])

#entry(99, "Expand and fold", "Args...", 66,
  [A pack can supply separate arguments or be reduced with an operator. Read the position of the dots.],
```cpp
#include <print>
#include <string_view>

template<class... T>
void report(const T&... xs) {
    std::println("count {}",
        sizeof...(T));
    auto emit = [](const auto& x) {
        std::print("[{}]", x);
    };
    (emit(xs), ...);
}

int main() {
    auto word = std::string_view{"ok"};
    report(7, word, true);
}
```,
  "count 3\\n[7][ok][true]",
  [`class... T` declares a type pack. `const T&... xs` creates one parameter per type. `sizeof...(T)` counts types. The comma fold expands to `emit(x1), (emit(x2), emit(x3))`. Built-in comma sequences the calls left to right.],
  "Expansion versus fold.", [`f(xs...)` makes one call with many arguments. `(f(xs), ...)` makes one call per argument. An empty comma fold does nothing. `(0 + ... + xs)` uses 0 as the initial value.])

#entry(100, "A constructor hijacks copy", "remove_cvref_t", 29,
  [An unconstrained forwarding constructor can beat the copy constructor for a mutable lvalue.],
```cpp
#include <concepts>
#include <print>
#include <type_traits>

struct Tag {
    Tag() = default;
    Tag(const Tag&) {
        std::println("copy");
    }
    template<class T>
        requires (!std::same_as<
            std::remove_cvref_t<T>, Tag>)
    explicit Tag(T&&) {
        std::println("other");
    }
};
int main() {
    Tag a;
    Tag b{a};
    Tag c{42};
}
```,
  "copy\\nother",
  [Without the constraint, `T` deduces as `Tag&`. That binds to `a` without adding const, a better match than `const Tag&`. Stripping references and top-level qualifiers lets the constraint reject all forms of `Tag`.],
  "Why explicit fails.", [Direct initialization with braces considers explicit constructors. Restrict the accepted inputs.])

#entry(101, "One accessor, four forms", "forward_like", 22,
  [Propagate the calling object’s constness and value category to a subobject without four overloads.],
```cpp
#include <concepts>
#include <print>
#include <utility>

struct Box {
    int n;
    template<class Self>
    decltype(auto) get(this Self&& self) {
        return std::forward_like<Self>(
            self.n);
    }
};
int main() {
    Box b{3};
    b.get() = 7;
    using R = decltype(Box{}.get());
    static_assert(std::same_as<R, int&&>);
    std::println("{}", b.n);
}
```,
  "7",
  [`Self` is deduced from the object before the dot. C++23 `forward_like<Self>` applies its reference category and adds const when needed. `decltype(auto)` preserves the reference.],
  "Lifetime.", [`auto x = Box{4}.get();` copies in time. Saving `auto&&` instead leaves a dangling reference after the semicolon.])

// 10   Inside a codebase

#entry(102, "Which file defines it?", "extern / inline", 103,
  [These two sections compile together. In a repository the first could be included by many translation units.],
```cpp
#include <print>

// api.hpp
namespace api {
    inline constexpr int limit = 4;
    extern int used;
    int remaining();
}

// api.cpp
int api::used = 1;
int api::remaining() {
    return limit - used;
}

int main() {
    ++api::used;
    std::println("{}", api::remaining());
}
```,
  "2",
  [A source file after preprocessing forms a translation unit. `extern int used;` declares the object. The qualified definition supplies storage. The ordinary function and variable here each need one program-wide definition.],
  "One-definition rule.", [An `inline` variable with external linkage can be defined identically in several translation units under the ODR rules. They refer to one object. `inline` on a function doesn’t force call-site substitution.])

#entry(103, "Three meanings of static", "linkage", 115,
  [Find the shared state. Which variable belongs to a call, an instance, a class or a translation unit?],
```cpp
#include <print>

namespace {
    int serial() {
        static int next{};
        return ++next;
    }
}
struct Task {
    inline static int made{};
    int id{serial()};
    Task() { ++made; }
};

int main() {
    Task a, b;
    std::println("{} {} {}",
        a.id, b.id, Task::made);
}
```,
  "1 2 2",
  [`id` lives in each object. `made` is a single static data member. `next` has block scope but static storage duration. A namespace-scope `static` function has internal linkage, like `serial` in the unnamed namespace here.],
  "Initialization versus use.", [Dynamic initialization of a block static runs once on first passage, with concurrent callers waiting. If it throws, a later call retries. That protection doesn’t extend to later increments.])

#entry(104, "Expand the macro first", "# / __VA_OPT__", 87,
  [Which occurrence of `++n` is evaluated? Which becomes text? Follow the replacement list.],
```cpp
#include <print>
#include <version>

#define SHOW(x) \
    std::println("{}: {}", #x, (x))
#define LOG(fmt, ...) \
    std::println(fmt __VA_OPT__(,) \
                 __VA_ARGS__)

int main() {
    int n{6};
    SHOW(++n);
    LOG("done");
    LOG("count {}", n);
}
```,
  "++n: 7\\ndone\\ncount 7",
  [`#x` stringizes the argument’s tokens. Only `(x)` executes. The backslash continues a directive. `__VA_OPT__(,)` inserts a comma only for nonempty variadic input. `##` in other macros pastes two tokens into one.],
  "Feature checks.", [Include `<version>` and test `#if __cpp_lib_print >= 202207L` for the original print facility. `#if` can hide syntax before the compiler parses it.])

#entry(105, "When must it be constant?", "if consteval", 103,
  [These calls use the same function and argument. Only one must be evaluated as a constant expression.],
```cpp
#include <print>

consteval int square(int n) {
    return n * n;
}
constexpr int mode(int n) {
    if consteval {
        return square(n);
    } else {
        return n;
    }
}
constinit int hits = square(2);

int main() {
    constexpr int a = mode(3);
    int b = mode(3);
    std::println("{} {} {}",
        a, b, ++hits);
}
```,
  "9 3 5",
  [`constexpr` permits a constant call. Declaring `a` requires one. C++23 `if consteval` selects the first branch in that context. For `b`, it selects the other branch, even if optimized.],
  "Other contracts.", [`consteval` requires constant evaluation of ordinary calls. `constinit` requires static initialization; `hits` is still mutable.])

#entry(106, "Flags with a scoped enum", "bit mask", 10,
  [The mask is an integer. The named choices don’t implicitly participate in integer arithmetic.],
```cpp
#include <bit>
#include <print>
#include <utility>

enum class Access : unsigned {
    read  = 1u << 0,
    write = 1u << 1,
    exec  = 1u << 2
};
constexpr auto bit(Access a) {
    return std::to_underlying(a);
}
int main() {
    using enum Access;
    auto m = bit(read) | bit(write);
    m &= ~bit(write);
    bool ok = (m & bit(read)) != 0;
    std::println("{} {:03b} {}", ok, m,
                 std::popcount(m));
}
```,
  "true 001 1",
  [`1u` makes the shift unsigned. OR combines flags. AND with a complemented mask clears selected bits. `popcount` counts set bits. The format field requests at least three binary digits with zero padding.],
  "Precedence.", [`m & mask != 0` means `m & (mask != 0)`. Store `auto bits = m & mask;`. Then `bits != 0` tests for any selected bit, `bits == mask` for all.])

#entry(107, "Bytes aren’t an integer", "bit_cast / byteswap", 110,
  [Decode two big-endian octets without treating an arbitrary address as a pointer to an integer.],
```cpp
#include <array>
#include <bit>
#include <cstdint>
#include <print>

using U = std::uint16_t;
using Bytes = std::array<std::uint8_t, 2>;

int main() {
    Bytes raw{0x12, 0x34};
    auto n = std::bit_cast<U>(raw);
    using E = std::endian;
    static_assert(E::native == E::little
               || E::native == E::big);
    if constexpr (E::native == E::little)
        n = std::byteswap(n);
    std::println("{:#06x}", n);
}
```,
  "0x1234",
  [`bit_cast` creates a value with the corresponding representation. It requires equally sized, trivially copyable types. Here every source pattern is a valid `U`. C++23 `byteswap` reverses byte order on the little-endian path.],
  "Why the checks?", [We assume exact-width types and equally sized objects. The assertion excludes mixed endianness. Structs can have padding and invalid representations; copying their bytes isn’t a portable encoding.])

#entry(108, "A derived type as an input", "CRTP", 101,
  [Why does `Counter` appear in its own base list? The base calls a derived operation without virtual dispatch.],
```cpp
#include <print>

template<class D>
struct Twice {
    void twice() {
        D& self = static_cast<D&>(*this);
        self.step();
        self.step();
    }
};
struct Counter : Twice<Counter> {
    int n{};
    void step() { ++n; }
};
int main() {
    Counter c;
    c.twice();
    std::println("{}", c.n);
}
```,
  "2",
  [The curiously recurring template pattern (CRTP) supplies `Counter` as `D`. Inside `Twice<Counter>`, the cast recovers the enclosing `Counter` from its base subobject. Lookup then finds `Counter::step`.],
  "Hidden precondition.", [Calling `twice()` on a standalone `Twice<Counter>` would break that downcast. Restrict base construction when necessary. C++23 `void twice(this auto& self)` can express this operation without the cast.])

#entry(109, "Find the missing overload", "enable_if / SFINAE", 95,
  [An older template hides a condition in its return type. A failed condition needn’t be a hard error.],
```cpp
#include <concepts>
#include <print>
#include <type_traits>

template<class T>
std::enable_if_t<std::is_integral_v<T>,
                 int>
rank(T) { return 1; }

int rank(...) { return 0; }

int score(std::integral auto) {
    return 1;
}
int score(...) { return 0; }
int main() {
    std::println("{} {}",
        rank(3.5), score(3.5));
    std::println("{} {}",
        rank(3), score(3));
}
```,
  "0 0\\n1 1",
  [For `double`, `enable_if_t<false, int>` names no type. Substitution failure is not an error (SFINAE) in this immediate context. The candidate drops out and the ellipsis fallback wins. `score` expresses the same restriction with a concept.],
  "Limit.", [A failure inside an instantiated function body is usually a hard error. The bare `...` here is a variadic fallback, not a template parameter pack.])

#entry(110, "What the cast promises", "const_cast", 45,
  [A read-only access path and a genuinely const object have different rules. Which can be made writable?],
```cpp
#include <print>
#include <span>

int main() {
    int n{3};
    const int& view = n;
    int& ref = const_cast<int&>(view);
    ref = 7;
    auto bytes = std::as_bytes(
        std::span{&n, 1});
    bool full = bytes.size() == sizeof(n);
    std::println("{} {}", n, full);
}
```,
  "7 true",
  [The object `n` was created mutable, so the write is permitted. If `n` had been defined `const`, writing through the cast would be undefined. `as_bytes` exposes a read-only `span` of bytes covering the object representation.],
  "Read the other casts.", [`static_cast` requests a conversion known to the type system. `dynamic_cast` can check a downcast. `reinterpret_cast` can change how a pointer is typed, but it doesn’t establish alignment, start an object’s lifetime or grant permission to access it as an unrelated type.])

#entry(111, "Adapt an output pointer", "out_ptr", 38,
  [A function allocates a result and writes its address through an `int**`. Who adopts the result?],
```cpp
#include <memory>
#include <print>

void create(int** dst) {
    *dst = new int{42};
}

int main() {
    std::unique_ptr<int> p;
    create(std::out_ptr(p));
    std::println("{}", *p);
    p.reset();
    std::println("{}", !p);
}
```,
  "42\\ntrue",
  [#flow([`create`],[adapter],[`p` owns 42]) C++23 `std::out_ptr` provides an adapter convertible to `int**`. At the end of the statement the adapter hands the written pointer to the smart pointer. Its default deleter matches this allocation.],
  "Boundary only.", [Use a matching custom deleter if needed. For a new API return a value directly, or use `std::make_unique<int>(42)` for separate ownership.])

#entry(112, "Suspend at a yield", "generator", 78,
  [Calling this function doesn’t run the first print. Which operation starts the body, and which one stops it?],
```cpp
#include <generator>
#include <print>

std::generator<int> ids(int n) {
    std::print("start ");
    for (int i = 0; i < n; ++i)
        co_yield i;
    std::print("end");
}

int main() {
    auto seq = ids(3);
    std::print("made ");
    for (int n : seq) {
        std::print("{} ", n);
        if (n == 1) break;
    }
}
```,
  "made start 0 1",
  [`std::generator` is a C++23 single-pass coroutine range. `begin()` starts the body. Each `co_yield` exposes a result and suspends; increment resumes. After `break`, destruction frees the frame without executing the final print.],
  "Other coroutines.", [`co_await` can suspend; `co_return` completes the body. Neither creates a thread by itself. Borrowed objects must still be alive on resumption.])

// 11   Time & concurrency

#entry(113, "What does 1500 mean?", "duration_cast", 114,
  [Units participate in overload resolution. What information would converting milliseconds to whole seconds discard?],
```cpp
#include <chrono>
#include <print>

using namespace std::chrono_literals;
namespace ch = std::chrono;

int main() {
    auto t = 1s + 500ms;
    using S = ch::seconds;
    using F = ch::duration<double>;
    auto a = ch::duration_cast<S>(t);
    F b = t;
    std::println("{} {}",
        t.count(), a.count());
    std::println("{:.1f}", b.count());
    std::println("{}",
        ch::floor<S>(-t).count());
}
```,
  "1500 1\\n1.5\\n-2",
  [`duration<Rep, Period>` counts ticks. The suffixes `s` and `ms` give seconds and milliseconds. Addition picks a common unit, here milliseconds. `count()` drops the unit. `duration<double>` defaults to seconds.],
  "Negative values.", [`duration_cast` to whole seconds truncates toward zero: `-1500ms` becomes −1 second. `floor` gives −2. Even `2000ms` needs an explicit conversion to integral seconds.])

#entry(114, "Keep one deadline", "steady_clock", 118,
  [Does each retry get a fresh timeout? Carry a single end time instead.],
```cpp
#include <chrono>
#include <print>

using namespace std::chrono_literals;
using Clock = std::chrono::steady_clock;
template<class Time>
auto left(Time end, Time now) {
    using D = typename Time::duration;
    if (now >= end) return D::zero();
    return end - now;
}
int main() {
    auto t = Clock::now();
    auto end = t + 200ms;
    std::println("{}",
        left(end, t + 80ms) == 120ms);
    std::println("{}",
        left(end, t + 210ms) == 0ms);
}
```,
  "true\\ntrue",
  [Subtract two time points to get a duration. Add a duration to a time point to get a time point. Both observations use the same `t`, so scheduling delays don’t change the result.],
  "Clock choice.", [`steady_clock` is monotonic. Wall time from `system_clock` can jump. Reuse the deadline with `wait_until`.])

#entry(115, "Who waits for the worker?", "jthread", 119,
  [An ordinary integer is written on one thread and read on another. Which operation makes that safe?],
```cpp
#include <print>
#include <thread>

int main() {
    int result{};
    {
        std::jthread worker{[&result] {
            result = 6 * 7;
        }};
    }
    std::println("{}", result);
}
```,
  "42",
  [#flow([start],[write 42],[join ends],[read 42]) At the inner `}`, the joinable `jthread` requests stop and joins. The worker ignores the request. Thread completion synchronizes with a successful join, so the write happens before the read. Reading inside that scope without ordering could cause a data race, which is undefined behavior.],
  "Destruction order.", [Objects captured by reference must survive the last use. If a class owns state and a worker, declaring the worker last makes it join first during member destruction. Destroying a joinable `std::thread` instead calls `terminate`.])

#entry(116, "Return a locked snapshot", "lock_guard", 117,
  [The lock expires at the end of the function. When does the string get copied?],
```cpp
#include <mutex>
#include <print>
#include <string>

class Status {
    mutable std::mutex m_;
    std::string text_{"idle"};
public:
    void finish() {
        std::lock_guard guard{m_};
        text_ = "done";
    }
    std::string read() const {
        std::lock_guard guard{m_};
        return text_;
    }
};
int main() {
    Status s;
    s.finish();
    std::println("{}", s.read());
}
```,
  "done",
  [Both methods lock the same mutex. The returned string is initialized while the guard is still alive. Guard destruction then unlocks. A return type of `const std::string&` could let the caller race with the next update.],
  "Guard lifetime.", [Name the guard. An unnamed temporary unlocks at the semicolon. `mutable` permits locking in a const method.])

#entry(117, "Lock two objects together", "scoped_lock", 116,
  [Two callers might pass the same pair in opposite orders. Protect the transfer as one operation.],
```cpp
#include <mutex>
#include <print>

struct Bin {
    std::mutex m;
    int count{};
};
bool take(Bin& from, Bin& to) {
    if (&from == &to) return false;
    std::scoped_lock lock{from.m, to.m};
    if (!from.count) return false;
    --from.count;
    ++to.count;
    return true;
}
int main() {
    Bin a, b;
    a.count = 1;
    take(a, b);
    std::println("{} {}",
        a.count, b.count);
}
```,
  "0 1",
  [For multiple mutexes `scoped_lock` uses a deadlock-avoidance algorithm. It releases both locks on every return path. The identity check avoids passing the same nonrecursive mutex twice. Counts here are small and nonnegative.],
  "Reader side.", [There are no concurrent writers in `main`. A concurrent reader of both counts must lock both too.])

#entry(118, "A wake-up isn’t a value", "condition_variable", 119,
  [What if the notification arrives before the consumer starts waiting?],
```cpp
#include <condition_variable>
#include <mutex>
#include <print>
#include <thread>

int main() {
    std::mutex m;
    std::condition_variable cv;
    int value{};
    std::jthread send{[&] {
        {
            std::lock_guard guard{m};
            value = 7;
        }
        cv.notify_one();
    }};
    std::unique_lock lock{m};
    cv.wait(lock, [&] { return value; });
    int copy = value;
    lock.unlock();
    std::println("{}", copy);
}
```,
  "7",
  [The predicate tests for nonzero under the mutex. If true there’s no wait. Otherwise `wait` atomically unlocks and blocks. It relocks before testing again, even after a spurious wake-up.],
  "Why unique_lock?", [`lock_guard` doesn’t allow explicit unlocking and relocking. A notification by itself doesn’t store a message.])

#entry(119, "Cancel a blocked wait", "stop_token", 115,
  [A stop request can wake a stop-aware wait. It cannot forcibly interrupt arbitrary code.],
```cpp
#include <condition_variable>
#include <mutex>
#include <print>
#include <stop_token>
#include <thread>

int main() {
    std::mutex m;
    std::condition_variable_any cv;
    bool ready{};
    auto work = [&](std::stop_token st) {
        std::unique_lock lock{m};
        bool ok = cv.wait(lock, st, [&] {
            return ready;
        });
        lock.unlock();
        if (!ok) std::println("stopped");
    };
    std::jthread worker{work};
    worker.request_stop();
}
```,
  "stopped",
  [`jthread` supplies a token if the callable accepts it. Here `ready` stays false. The wait notices a stop request even if issued before waiting. It returns the final predicate value.],
  "Cooperative stop.", [A true predicate can win even on a stop request. `join()` alone doesn’t request stop.])

#entry(120, "Exceptions cross a future", "async / get", 85,
  [The worker throws. How can a handler on the requesting thread catch that exception?],
```cpp
#include <future>
#include <print>
#include <stdexcept>

using Bad = std::invalid_argument;
int load(int id) {
    if (id < 0) throw Bad("id");
    return id;
}
int main() {
    auto result = std::async(
        std::launch::async, load, -1);
    try {
        int n = result.get();
        std::println("{}", n);
    } catch (const Bad& e) {
        std::println("rejected {}",
            e.what());
    }
}
```,
  "rejected id",
  [`launch::async` requests asynchronous execution. The shared state holds a value or exception. `future::get()` waits if necessary, consumes the state and returns or rethrows. `wait()` alone doesn’t rethrow.],
  "Surprise waits.", [With no policy, `async` may defer work to a waiting thread. Destroying the last future for an unfinished `launch::async` task can block.])

#entry(121, "One atomic operation", "fetch_add", 122,
  [An atomic load followed by an atomic store can still lose an increment.],
```cpp
#include <atomic>
#include <print>
#include <thread>

int main() {
    std::atomic<int> hits{};
    auto record = [&] {
        using std::memory_order_relaxed;
        for (int i = 0; i < 100; ++i)
            hits.fetch_add(
                1, memory_order_relaxed);
    };
    {
        std::jthread a{record};
        std::jthread b{record};
    }
    std::println("{}", hits.load());
}
```,
  "200",
  [`fetch_add` is a single read–modify–write operation. It returns the old value. With `hits = hits + 1`, two workers could read the same old value, then store the same new value. Each access would be atomic; the update wouldn’t be.],
  "Why relaxed?", [Only the counter needs atomicity. Both joins precede the final read. Relaxed operations alone don’t publish unrelated writes. `volatile` provides no thread synchronization.])

#entry(122, "Publish a completed value", "release / acquire", 121,
  [Only the flag is atomic. Which operation lets the reader safely inspect the payload?],
```cpp
#include <atomic>
#include <print>
#include <thread>

int main() {
    int payload{};
    std::atomic<bool> ready{false};
    std::jthread producer{[&] {
        payload = 42;
        ready.store(true,
            std::memory_order_release);
        ready.notify_one();
    }};
    ready.wait(false,
        std::memory_order_acquire);
    std::println("{}", payload);
}
```,
  "42",
  [#flow([write],[release],[acquire],[read]) `wait(false, …)` returns once a load sees a different value. Here that load reads the release store of `true`. The acquire synchronizes with it, so the earlier write to `payload` happens before the read.],
  "One shot.", [Notification wakes a waiter; the memory ordering publishes the data. Replacing both orders with relaxed would permit a data race. A brief change back to `false` could go unnoticed in a reusable protocol.])

#entry(123, "Which argument changes?", "CAS", 121,
  [On failure the atomic stays unchanged, but one of your arguments changes. Which one?],
```cpp
#include <atomic>
#include <print>

int main() {
    std::atomic<int> top{7};
    int seen{4};
    auto ok = top.compare_exchange_strong(
        seen, 9);
    std::println("{} {}", ok, seen);

    while (seen < 9 &&
           !top.compare_exchange_weak(
               seen, 9)) {
        // Retry with the observed value.
    }
    std::println("{}", top.load());
}
```,
  "false 7\\n9",
  [The strong attempt expects 4 but reads 7. It writes 7 into `seen` and returns false. The loop retries only while the observed value is smaller than 9. On success the atomic changes to 9 in the same operation that checked the old value.],
  "Reading retry loops.", [The weak form may fail spuriously, so it fits a loop. Recompute any desired value that depends on `seen` after failure. These calls use the default sequentially consistent order.])

// 12   Interfaces & cost

#entry(124, "Take a string to keep", "value parameter", 15,
  [Count the string copies when a constructor takes ownership of text. Which call lets it reuse existing storage?],
```cpp
#include <print>
#include <string>
#include <utility>

struct User {
    std::string name;
    explicit User(std::string s)
        : name(std::move(s)) {}
};

int main() {
    std::string n{"Ada"};
    User a{n};
    User b{std::move(n)};
    std::println("{} {}", a.name, b.name);
}
```,
  "Ada Ada",
  [#flow([`a` \ copy → move],[`b` \ move → move]) The parameter owns a string. Naming it makes `s` an lvalue, so the member initializer moves explicitly. A same-type prvalue argument would construct the parameter directly.],
  "Trade-off.", [For inspection, accept `string_view` by value. In a setter, assigning from a const reference may reuse capacity. A move can still copy short strings.])

#entry(125, "Return an ID, not a borrow", "max_element", 77,
  [Can the caller destroy the input immediately after finding the winning record?],
```cpp
#include <algorithm>
#include <optional>
#include <print>
#include <span>

struct Job { int id; int rank; };

std::optional<int> best_id(
    std::span<const Job> jobs) {
    auto p = std::ranges::max_element(
        jobs, {}, &Job::rank);
    if (p == jobs.end()) return {};
    return p->id;
}
int main() {
    Job xs[]{{7, 4}, {8, 4}, {3, 1}};
    std::println("{}",
        best_id(xs).value());
    std::println("{}",
        best_id({}).has_value());
}
```,
  "7\\nfalse",
  [`max_element` keeps the first maximum on ties. It compares projected ranks without sorting or copying whole records. `p->id` initializes a new integer inside the optional. Nothing in the result depends on the span.],
  "Alternative.", [A pointer to the winner, with `nullptr` on empty input, would borrow. The span could refer to a temporary container that dies at the semicolon.])

#entry(126, "A reference to a copy", "pair<const K,V>", 3,
  [Both declarations say `const` and `&`. A slight mismatch in the written type creates a temporary pair.],
```cpp
#include <map>
#include <memory>
#include <print>
#include <utility>

using Pair = std::pair<int, int>;

int main() {
    std::map<int, int> m{{3, 7}};
    auto it = m.begin();
    const Pair& a = *it;
    const auto& b = *it;
    it->second = 8;
    std::println("{} {}",
        a.second, b.second);
    std::println("{}", std::addressof(b)
                 == std::addressof(*it));
}
```,
  "7 8\\ntrue",
  [The actual element is `std::pair<const int, int>`. `a` binds to a converted `Pair` whose lifetime is extended. `b` binds to the map element itself. `addressof` obtains the actual address even for types overloading unary `&`.],
  "In a hot loop.", [`for (const Pair& e : m)` performs this conversion per element. With string keys it can copy text. Use `const auto&` or `const auto& [key, value]` to match the stored type.])

#entry(127, "When moving could throw", "move_if_noexcept", 86,
  [Why would a container copy an object even though a move constructor exists?],
```cpp
#include <print>
#include <utility>

struct Entry {
    Entry() = default;
    Entry(const Entry&) {
        std::println("copy");
    }
    Entry(Entry&&) noexcept(false) {
        std::println("move");
    }
};

int main() {
    Entry a;
    Entry b{std::move_if_noexcept(a)};
    Entry c{std::move(a)};
}
```,
  "copy\\nmove",
  [`move_if_noexcept` returns `const Entry&` here because the move might throw and copying is available. Otherwise it returns `Entry&&`. Ordinary `move` always produces an xvalue. Neither utility constructs an object itself.],
  "During vector growth.", [Copying can leave the old elements intact until relocation succeeds. For a move-only type with a throwing move, some strong guarantees are waived. Use `noexcept` only if an exception really must never escape.])

#entry(128, "Look up a borrowed key", "less<>", 49,
  [Keep owning keys in the map. Search with a slice ending in the middle of a string.],
```cpp
#include <functional>
#include <map>
#include <print>
#include <string>
#include <string_view>

using Table = std::map<
    std::string, int, std::less<>>;

int main() {
    Table counts{{"lib", 7}};
    std::string_view path = "lib/io";
    auto key = path.substr(0, 3);
    if (auto it = counts.find(key);
        it != counts.end())
        std::println("{}", it->second);
}
```,
  "7",
  [`std::less<>` selects a transparent comparator. It can compare different types. That enables heterogeneous `find`: here the map compares the characters without constructing a temporary `std::string` key.],
  "In a hash table.", [Heterogeneous lookup in `unordered_map` requires both a transparent hash and a transparent equality predicate. Equivalent strings and views must give the same hash. C++23 `operator[]` still takes the key type.])

#entry(129, "Write into the result", "resize_and_overwrite", 56,
  [The producer knows an upper bound, but not the final length. Let it fill the string’s storage directly.],
```cpp
#include <charconv>
#include <print>
#include <string>
#include <system_error>

int main() {
    std::string s;
    s.resize_and_overwrite(16,
        [](char* p, auto n) noexcept {
            auto [q, ec] = std::to_chars(
                p, p + n, 255, 16);
            return ec == std::errc{}
                ? q - p : 0;
        });
    std::println("{} {}", s, s.size());
}
```,
  "ff 2",
  [`to_chars` writes hexadecimal digits into `[p, p + n)` without a terminator. On success `q` points one past the digits. C++23 `resize_and_overwrite` uses the returned count as the new size. The string supplies its own terminator.],
  "Callback contract.", [Don’t throw or keep `p`. Return a count from zero through `n` and ensure every retained character is initialized. Here zero signals failure because a formatted integer is never empty.])

#entry(130, "Give a batch an arena", "pmr", 47,
  [Which allocations use the resource? The vector’s buffer and the character buffers are separate decisions.],
```cpp
#include <cstddef>
#include <memory_resource>
#include <print>
#include <string>
#include <vector>

namespace pm = std::pmr;

int main() {
    std::byte buffer[1024];
    pm::monotonic_buffer_resource arena{
        buffer, sizeof buffer};
    pm::vector<pm::string> names{&arena};
    names.reserve(2);
    names.emplace_back(40, 'a');
    names.emplace_back(50, 'b');
    auto alloc = names[0].get_allocator();
    std::println("{}",
        alloc.resource() == &arena);
}
```,
  "true",
  [The `pmr` allocator passes this resource to each `pmr::string`. With plain `std::string`, only the outer vector would use the arena. Exhaustion here can allocate upstream.],
  "Bulk lifetime.", [Individual deallocations don’t reclaim space. Destroy containers before the resource, as here. Reserving avoids abandoning old buffers in the arena.])

#entry(131, "Select one rank", "nth_element", 70,
  [You need the middle value, with no requirement to display the remaining data in order.],
```cpp
#include <algorithm>
#include <print>
#include <vector>

int main() {
    std::vector v{9, 4, 7, 1, 3, 8};
    if (v.empty()) return 0;
    auto mid = v.begin() + v.size() / 2;
    std::ranges::nth_element(v, mid);
    std::println("upper {}", *mid);
    if (v.size() % 2 == 0) {
        auto low = std::max_element(
            v.begin(), mid);
        std::println("lower {}", *low);
    }
}
```,
  "upper 7\\nlower 4",
  [#flow([1, 3, 4 \ any order],[7 \ fixed],[8, 9 \ any order]) The element at `mid` is where sorting would place it. No element after it precedes an element in the left partition. For this even count, the largest member of the left partition is the lower middle.],
  "Different contracts.", [`nth_element` mutates the range and takes linear comparisons on average. The partitions needn’t be sorted. Use `partial_sort` for a sorted prefix or `min_element` for just the minimum.])

#entry(132, "Relink without moving", "list::splice", 52,
  [A work item moves between queues without a copy, a move construction or a new node.],
```cpp
#include <list>
#include <memory>
#include <print>

struct Job {
    int id;
    explicit Job(int n) : id(n) {}
    Job(const Job&) = delete;
};
int main() {
    std::list<Job> todo, done;
    todo.emplace_back(7);
    auto it = todo.begin();
    auto p = std::addressof(*it);
    done.splice(done.end(), todo, it);
    std::println("{} {}",
        todo.empty(), it->id);
    std::println("{}",
        p == &done.front());
}
```,
  "true 7\\ntrue",
  [`Job` can’t be copied; its declared copy constructor also suppresses implicit move construction. Single-node `splice` relinks the existing node. The iterator and pointer still designate the same object, but `it` now belongs to `done`.],
  "Cost and contract.", [The two lists must have equal allocators. Relinking a known node is cheap. Finding it still requires a traversal unless you already have its iterator. A contiguous vector often wins for repeated scans.])

#entry(133, "Sort by two fields", "tuple ordering", 33,
  [“Earlier deadline, then smaller ID.” Why can’t you simply OR the two less-than comparisons?],
```cpp
#include <algorithm>
#include <print>
#include <tuple>

struct Job { int due, id; };

int main() {
    Job jobs[]{{3, 1}, {2, 8}, {2, 5}};
    auto key = [](const Job& j) {
        return std::tie(j.due, j.id);
    };
    std::ranges::sort(jobs, {}, key);
    for (auto [due, id] : jobs)
        std::print("{}:{} ", due, id);
}
```,
  "2:5 2:8 3:1",
  [Tuple ordering is lexicographic: compare `due`, then `id` only on a tie. The tuples here borrow the fields of the live arguments. Returning `std::tie` from a projection taking `Job` by value would instead give dangling references.],
  "Counterexample.", [Compare `(3,1)` with `(2,8)`. The first has a smaller ID, the second an earlier deadline. An OR comparator puts *each* before the other, violating the sorting precondition. A value tuple is also cheap here.])

#entry(134, "Validate at construction", "factory", 81,
  [Which calls can produce a `Port`?],
```cpp
#include <expected>
#include <print>
#include <string_view>

class Port {
    unsigned n_;
    explicit Port(unsigned n) : n_(n) {}
public:
    using Error = std::string_view;
    static std::expected<Port, Error>
    make(unsigned n) {
        if (n == 0 || n > 65535)
            return std::unexpected("bad");
        return Port{n};
    }
    unsigned get() const { return n_; }
};
int main() {
    auto p = Port::make(443);
    if (p) std::println("{}", p->get());
    auto q = Port::make(0);
    if (!q) std::println("{}", q.error());
}
```,
  "443\\nbad",
  [The constructor is private. The factory checks before constructing. `p->get()` accesses the contained `Port` on success. The error borrows a string literal, independent of the input.],
  "The payoff.", [A function taking `Port` no longer needs a range check. The caller can’t pass an arbitrary unsigned integer or default-construct an invalid port.])

// Linked index. Rows are built from the lesson titles and search terms.
#let tabs(labels, base, active, cols: 5) = {
  grid(columns: (1fr,) * cols, gutter: 3.5pt, ..labels.enumerate().map(((i,s)) => {
    let here = i + base == active
    go(i + base, block(width: 100%, radius: 4pt, fill: if here {nightbg} else {soft.first()},
      inset: (y: 6pt), align(center, text(size: 10.6pt, weight: 685, fill: if here {mint} else {teal}, s))))
  }))
}
#let idx-row(p, label, term) = context {
  let right = digits(term, size: 11.55pt, col: muted)
  let left = text(size: 12.5pt, weight: 530, label)
  let available = cw - 33pt - measure(right).width
  let size = calc.min(1, available / measure(left).width)
  assert(not strict or size > .88, message: "Index label too long: " + label)
  go(p, block(width: 100%, inset: (y: 4.65pt, x: 1.5pt), stroke: (top: .55pt + hair),
    above: 0pt, below: 0pt, grid(columns: (1fr, auto, 25pt), align: horizon,
      text(size: 12.5pt * size, weight: 530, label), right, align(end, digits(pad(p), col: teal)))))
}
#let idx-group(c, list) = {
  let i = tone(c)
  go(start(c), block(width:100%, above:0pt, below:3pt, inset:(x:7pt,y:6pt),radius:4pt,fill:soft.at(i), [
    #digits(pad(c), col: tones.at(i), size: 13pt)#h(8pt)
    #text(size: 14pt, weight: 735, fill: tones.at(i), chapters.at(c - 1))
  ]))
  for m in list.filter(m => chapter(m.value.page) == c) {
    let row = m.value
    idx-row(row.page, row.name, row.term)
  }
}
#context {
  let list = query(metadata)
  assert(list.len() == 132)
  if strict {
    for m in list {
      assert(m.value.page == m.location().page(), message: "Check pagination before " + m.value.name)
    }
  }
  for i in range(6) {
    let c = i * 2 + 1
    pagebreak()
    banner("Topic index", "Chapters  " + pad(c) + " – " + pad(c+1), (
      "Declarations & lifetimes", "Classes & ownership", "Data & callables",
      "Ranges & errors", "Templates & codebases", "Concurrency & cost"
    ).at(i))
    space
    idx-group(c, list)
    space
    idx-group(c+1, list)
    space
    tabs(("01–02","03–04","05–06","07–08","09–10","11–12"),135,135+i,cols:6)
  }
}

// Quick references. Every numbered row links back to its complete example.
#let start-ref(p, section, label) = {
  pagebreak()
  if strict {context assert(here().page() == p, message: "Check reference page " + str(p))}
  banner("Quick reference", section, label)
  v(11pt)
}
#let end-ref(p) = {
  space
  tabs(("Signs I","Signs II","Inputs","Validity","C++23","Headers","Legacy","Calls","Errors","Build"),141,p)
}
#let rows(..items, split: 102pt, size: 12.55pt, gap: 5.1pt) = {
  set par(leading: 5pt)
  for item in items.pos() {
    let (key, value, ..num) = item
    let dest = num.at(0, default: none)
    let cell = block(width:100%, breakable:false, above:0pt, below:0pt,
      stroke:(top:.55pt+hair),inset:(y:gap), {
        set text(size: size)
        grid(columns:(split,1fr,if dest==none {0pt} else {21pt}),column-gutter:5pt,align:top,
          key,value,if dest!=none {align(end,digits(pad(dest), col: teal, size:11.65pt))})
      })
    if dest == none {cell} else {go(dest,cell)}
  }
}
#let explain(name, body, i:0) = block(width:100%, fill:soft.at(i), radius:5pt,
  above:0pt,below:0pt, inset:(x:10pt,y:8pt), {
    set text(size:12.7pt)
    set par(leading:5.6pt)
    text(fill:tones.at(i),weight:755,name + "  ")
    body
  })
#let sub(s) = block(above:0pt,below:6pt,caps(s,col:teal))
#let web(url,s) = link(url,text(fill:teal,weight:700,s+" ↗"))
#start-ref(141,"Symbols  /  1 of 2","Pointers & references")
Same symbol, different job. Tap a row for the complete program.
#space
#rows(split: 103pt, gap: 5.9pt,
  ([`auto& r = x`], [Bind a reference to `x`], 6),
  ([`const T&`], [Read through an alias], 18),
  ([`&x`], [Take an address], 7),
  ([`[&x]`], [Capture by reference], 58),
  ([`a & b`], [Bitwise AND], 106),
  ([`a && b`], [Built-in AND short-circuits], 53),
  ([`Box&&`], [Rvalue reference], 14),
  ([`T&& x`], [May forward a deduced `T`], 98),
  ([`get() &&`], [Rvalue-qualified member], 22),
  ([`T* const p`], [Fixed pointer to mutable `T`], 7),
  ([`const T* p`], [Pointer to read-only `T`], 7),
  ([`T** out`], [Can write a pointer], 111),
  ([`*it`], [Dereference an iterator], 48),
  ([`*result`], [Access the success value], 81),
  ([`*this`], [The calling object], 32),
  ([`&Row::rank`], [Pointer to a member], 62),
  ([`r.*k` / `p->*k`], [Select that member], 62),
  ([`int (*f)(int)`], [Pointer to a function], 61),
  ([`auto f() -> T`], [Trailing return type], 8),
  ([`{ x } -> C`], [Constrain an expression], 95),
)
#end-ref(141)

#start-ref(142,"Symbols  /  2 of 2","Brackets, dots & colons")
#space
#rows(split:106pt, gap:5.45pt,
  ([`::name`], [Start at global scope], 11),
  ([`T::key`], [Name in class scope], 35),
  ([`T (&a)[N]`], [Reference to an array], 21),
  ([`auto [a,b]`], [Bind the parts of a value], 3),
  ([`[n = x]`], [Initialize a capture], 58),
  ([`[*this]`], [Copy the enclosing object], 59),
  ([`[[nodiscard]]`], [Warn on a discarded result], 8),
  ([`for (T x : xs)`], [Range-for over `xs`], 12),
  ([`if (init; ok)`], [Local for both branches], 8),
  ([`D : public B`], [Public inheritance], 41),
  ([`X() : n(0)`], [Member initialization], 25),
  ([`X{.id = 7}`], [Designated initializer], 4),
  ([`~X()`], [Destructor], 36),
  ([`= default`], [Request a generated body], 30),
  ([`= delete`], [Forbid a selected overload], 30),
  ([`virtual … = 0`], [Pure virtual function], 41),
  ([`a <=> b`], [Three-way comparison], 33),
  ([`v | filter(p)`], [Compose a range pipeline], 74),
  ([`Args...`], [Expand a parameter pack], 99),
  ([`f(...)`], [Catch-all parameter list], 109),
  ([`this Self&&`], [Explicit object parameter], 101),
  ([`#x` / `##`], [Stringize or paste tokens], 104),
)
#end-ref(142)

#start-ref(143,"Inputs","What can bind here?")
Let `T` be a copyable, mutable object type. A reference aliases its target. Assignment through it doesn’t reseat it.
#space
#sub("Direct matches  ·  one function per row")
#rows(split:76pt,gap:5.2pt,
  ([`f(T)`], [Own a parameter. Copy an lvalue; move if possible from an xvalue.], 124),
  ([`f(T&)`], [Bind a mutable lvalue of type `T`. No temporary or const object.], 14),
  ([`f(const T&)`], [Read through an alias. Accepts const objects and temporaries too.], 18),
  ([`f(T&&)`], [Bind a mutable rvalue. The parameter’s *name* is an lvalue.], 15),
  ([`f(T*)`], [Usually borrows. Can be null. Reassigning it is local.], 37),
  ([`f(T*&)`], [Can replace the caller’s pointer. `T**` can do so via its address.], 111),
)
#space
#explain("Deduced T&&.")[
  In `template<class T> void f(T&& x)`, a mutable `U` lvalue gives `T = U&`. A `U{}` temporary gives `T = U`. Only `&&` with `&&` collapses to `&&`. #ref(98)
]
#space
#explain("A view by value.",i:1)[
  `span<const T>` and `string_view` copy a small descriptor. Neither owns the underlying sequence. #ref(19) · #ref(20)
]
#end-ref(143)

#start-ref(144,"Validity","Which handles survive?")
Handles here are iterators, pointers and references to container elements.
#space
#sub("After a successful mutation")
#rows(split:91pt,gap:5pt,
  ([*Vector* \ reallocation], [All invalid. The old end iterator is invalid too.], 37),
  ([*Vector* \ insert, same capacity], [Positions before insertion survive. At or after it, including the old end, invalid.], 12),
  ([*Vector* \ erase], [At or after the erased position, invalid. Use the returned iterator.], 48),
  ([*Deque* \ push at ends], [All iterators invalid. References and pointers to existing elements survive.], 78),
  ([*List* \ splice], [Handles to moved nodes survive and follow them to the new list.], 132),
  ([*Map or set* \ insert, erase], [Insertion preserves handles. Erasure invalidates only those to erased elements.], 52),
  ([*Unordered* \ rehash], [Iterators invalid. Pointers and references survive. Insertions can cause rehashing.], 51),
  ([*String* \ append], [May invalidate handles and views even if the size stays within the old capacity.], 19),
)
#space
#explain("Views.")[
  A live owner can relocate its buffer. `span` and `string_view` don’t track changes of address or length. #ref(20)
]
#end-ref(144)

#start-ref(145,"Feature tour","What changed in C++23?")
These are C++23 additions used in the guide. Select a spelling to see it in context.
#space
#rows(split:141pt, gap:5.8pt, size:12.4pt,
  ([`print` / `println`], [Formatted output], 56),
  ([`to_underlying`], [Enum to integer], 10),
  ([`if consteval`], [Constant evaluation], 105),
  ([`this auto const&`], [Name a closure], 60),
  ([`forward_like`], [Propagate qualifiers], 101),
  ([`expected` / `unexpected`], [Typed failure], 81),
  ([`and_then` / `transform`], [Chain successes], 83),
  ([`optional::or_else`], [Lazy recovery], 84),
  ([`move_only_function`], [Own a callable], 64),
  ([`bind_back`], [Bind trailing inputs], 68),
  ([`views::zip`], [Iterate in lockstep], 75),
  ([`views::enumerate`], [Attach indices], 75),
  ([`ranges::to`], [Collect results], 75),
  ([`views::join_with`], [Insert a separator], 76),
  ([`ranges::fold_left`], [Reduce in order], 72),
  ([`generator`], [Suspend and resume], 112),
  ([`byteswap`], [Reverse byte order], 107),
  ([`resize_and_overwrite`], [Write into a string], 129),
  ([`out_ptr`], [Adopt a result], 111),
)
#space
#web("https://en.cppreference.com/w/cpp/compiler_support/23.html","Compiler and standard library support")
#end-ref(145)

#start-ref(146,"Headers","Which header owns it?")
Include the declaring header directly. An include guard or `#pragma once` prevents repeated inclusion in one translation unit.
#space
#rows(split:98pt, size:12.3pt,gap:3.45pt,
  ([`<algorithm>`], [`sort`, `find`, `ranges::fold_left`, `max_element`, `clamp`]),
  ([`<numeric>`], [`accumulate`, `reduce`, `iota`]),
  ([`<ranges>`], [`views::iota`, `views::filter`, `ranges::to`]),
  ([`<iterator>`], [`ssize`, `end`, `back_inserter`]),
  ([`<utility>`], [`pair`, `move`, `forward`, `exchange`, `as_const`, `in_range`]),
  ([`<memory>`], [`unique_ptr`, `make_shared`, `weak_ptr`, `addressof`]),
  ([`<functional>`], [`invoke`, `ref`, `less`, `function`, `move_only_function`]),
  ([`<concepts>`], [`same_as`, `integral`, `invocable`]),
  ([`<type_traits>`], [`is_same_v`, `remove_cvref_t`]),
  ([`<charconv>`], [`from_chars`, `to_chars`]),
  ([`<iostream>`], [`cin`, `cout`, `cerr`, `clog`]),
  ([`<fstream>`], [`ifstream`, `ofstream`, `fstream`]),
  ([`<system_error>`], [`error_code`, `errc`]),
  ([`<stdexcept>`], [`invalid_argument`, `out_of_range`]),
  ([`<cstddef>`], [`size_t`, `ptrdiff_t`, `byte`]),
  ([`<thread>`], [`jthread`, `this_thread`, `thread`]),
  ([`<mutex>`], [`lock_guard`, `unique_lock`, `scoped_lock`, `call_once`]),
)
#space
#explain("Modules.")[
  `export module net;` declares a module interface. `import net;` makes exported names available. C++23 `import std;` needs toolchain support. #web("https://en.cppreference.com/w/cpp/header.html","Standard headers")
]
#end-ref(146)

#start-ref(147,"Older code","Recognize older spellings")
Some forms are still valid. Others tell you which language version the author targeted.
#space
#rows(split:91pt,gap:5.2pt,
  ([`typedef T Id;`], [`using Id = T;` Both are aliases, not distinct types.], 61),
  ([`NULL` or `0`], [For a null pointer use `nullptr`. Zero is still an `int` in overload resolution.], 125),
  ([`throw()`], [Nonthrowing specification. Spell it `noexcept`.], 127),
  ([`private:` \ copy members], [Often declared but never defined to block copying. Write `= delete`.], 30),
  ([`auto_ptr<T>`], [Transfer on copy. Removed in C++17. Use `unique_ptr` with explicit moves.], 15),
  ([`new T[n]`], [Pairs with `delete[]`. Prefer a vector or `make_unique<T[]>(n)` for a fixed allocation.], 37),
  ([`std::bind`], [Placeholders select arguments. Often clearer with a lambda.], 68),
  ([`enable_if_t`], [A condition on an overload. Express it with `requires`.], 109),
  ([`out << x`], [Stream insertion. `std::endl` adds a newline and flushes.], 57),
)
#space
#web("https://isocpp.github.io/CppCoreGuidelines/CppCoreGuidelines","C++ Core Guidelines")
#end-ref(147)

#start-ref(148,"Overloads","Why this overload?")
Suppose only `f(int)` and `f(double)` are visible. Return types don’t select between them.
#space
#sub("Argument  →  selected parameter")
#rows(split:74pt, gap:5pt,
  ([`f(7)`], [*int.* Exact match beats conversion.]),
  ([`f(true)`], [*int.* Promotion beats conversion to `double`.]),
  ([`f(1.0f)`], [*double.* Promotion beats conversion to `int`.]),
  ([`f(7L)`], [*Ambiguous.* Both conversions from `long` have the same rank.]),
  ([`f(nullptr)`], [*No match.* Neither accepts `std::nullptr_t` here.]),
)
#space
#sub("Where the candidates went")
#rows(split:70pt,gap:5pt,
  ([*Lookup*], [Hiding can remove base overloads. ADL can add nonmembers.], 43),
  ([*Viability*], [Deduction and constraints can eliminate a template.], 95),
  ([*Ranking*], [A standard conversion beats a user-defined one.], 9),
  ([*Afterward*], [A deleted or inaccessible winner is an error. No retry.], 30),
)
#space
#explain("Several arguments.")[
  If one candidate wins on the first argument and loses on the second, neither is better. There is no sum of scores.
]
#end-ref(148)

#start-ref(149,"Diagnostics","Decode a rejection")
On #ref(91), try `larger(3.5, 4)` without the explicit template argument. GCC’s key line, shortened:
#space
#source(```text
deduced conflicting types for parameter
'T' ('double' and 'int')
```)
#space
Deduction fails before the body matters. `larger(3.5, 4.0)` gives `T = double` twice.
#space
#rows(split:101pt,gap:5pt,
  ([`required from`], [Instantiation chain. Find the call that supplied the types.], 92),
  ([`constraints not` \ `satisfied`], [Which requirement failed? Check const and references.], 95),
  ([`use of deleted` \ `function`], [A member can cause a class’s implicit copy to be deleted.], 28),
  ([`undefined` \ `reference`], [Check the definition’s namespace, qualifiers and linked target.], 102),
)
#space
#sub("Executed paths  /  GCC on Linux")
#source(```sh
g++ -std=c++23 -pthread -O1 -g \
    -fsanitize=address,undefined \
    -fno-omit-frame-pointer main.cpp
./a.out
```)
#space
#text(size:12.6pt)[For race detection use `-fsanitize=thread` in a separate supported build.]
#end-ref(149)

#start-ref(150,"Build","Compile one example")
Save a lesson’s code as `main.cpp`. The checks here used GCC 14.2 with matching libstdc++ on Linux. #ref(3) prints `3` and `4` on separate lines.
#space
#source(```sh
g++ -std=c++23 -Wall -Wextra -pthread \
    main.cpp -o demo
./demo
```)
#space
#block(above:0pt,below:6pt)[#caps("CMake  /  save as", col: teal)#h(6pt)#digits("CMakeLists.txt",size:12pt)]
#source(```cmake
cmake_minimum_required(VERSION 3.20)
project(sample LANGUAGES CXX)
find_package(Threads REQUIRED)
add_executable(demo main.cpp)
target_compile_features(demo
    PRIVATE cxx_std_23)
target_link_libraries(demo
    PRIVATE Threads::Threads)
set_target_properties(demo PROPERTIES
    CXX_EXTENSIONS OFF)
```)
#space
#source(```sh
cmake -S . -B build
cmake --build build
./build/demo
```)
#space
#text(size:12.65pt)[`cxx_std_23` requests at least C++23. `PRIVATE` applies to the target, `PUBLIC` also to consumers, `INTERFACE` only to consumers. Missing `<print>`? Check library support too. #ref(145)]
#space
#web("https://en.cppreference.com/w/cpp/language.html","Language reference")#h(1fr)#jump(2,"Map")
#end-ref(150)
#context if strict {
  assert(counter(page).final().first() == count, message: "Check the size of the appendix.")
}
