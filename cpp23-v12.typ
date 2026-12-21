// C++23 Syntax · standalone Typst 0.15.1 · Ubuntu Sans and Ubuntu Mono
#set document(title:"C++23 · Syntax · Edition 12",date:none)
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
#let sans = "Ubuntu Sans"
#let mono = "Ubuntu Mono"
#let width = 332pt
#let height = 636pt
#let edge = 18pt
#let cw = width - 2 * edge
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

#let sheets = (
  (3, "Copies & references", "auto&", "<utility>", "int count = 4;", (("auto copy = count;", "Deduce a separate int by value."), ("auto& alias = count;", "Deduce a writable reference to count."), ("const auto& read = count;", "Deduce a read-only reference to count."), ("auto&& same = count;", "Deduce with two ampersands. The lvalue initializer makes same an int&."), ("int&& moved = std::move(count);", "Bind an rvalue reference to the original int.")), ""),
  (4, "Pointer qualifiers", "T* const", "", "int value = 4;", (("int* ptr = &value;", "Take the address of value."), ("*ptr = 7;", "Write 7 into the pointed-to integer."), ("const int* reader = ptr;", "Reseatable pointer, read-only integer through this path."), ("int* const fixed = ptr;", "Fixed pointer, writable integer."), ("const int* const both = ptr;", "Fixed pointer, read-only integer through this path.")), ""),
  (5, "Deduced types", "decltype((x))", "", "struct Row { int id; };\nconst Row row{7};", (("using Field = decltype(row.id);", "Declared field type: int."), ("using Access = decltype((row.id));", "Parenthesized lvalue access: const int&."), ("auto a = row.id;", "A value copy of the field: int."), ("decltype(auto) b = row.id;", "Apply decltype to the unparenthesized initializer: int."), ("decltype(auto) c = (row.id);", "Preserve the const reference by parenthesizing the field access.")), ""),
  (6, "Braces & parentheses", "T{…}", "<vector>   <initializer_list>", "", (("int retries{};", "Empty braces initialize this integer to zero."), ("auto one{3};", "Direct-list auto with one integer deduces int."), ("auto list = {3};", "Copy-list auto deduces std::initializer_list<int>."), ("std::vector<int> copies(3, 7);", "Count and value: three copies of 7."), ("std::vector<int> values{3, 7};", "Element list: 3 followed by 7.")), ""),
  (7, "Names & aliases", "::", "<vector>", "", (("namespace app::data {\n    struct Row { int id; };\n}", "Open data inside app in one declaration."), ("namespace db = app::data;", "Give the namespace a shorter name."), ("using db::Row;", "Bring only the name Row into this scope."), ("using Rows = std::vector<Row>;", "Give a concrete type an alias."), ("template<class T>\nusing List = std::vector<T>;", "Define an alias template. List<Row> is Rows.")), ""),
  (8, "Bindings in statements", "auto& [k, v]", "<map>   <string>", "std::map<std::string, int> stock;", (("auto [it, added] = stock.emplace(\"a\", 1);", "Unpack the returned iterator and insertion flag by value."), ("if (auto p = stock.find(\"a\");\n    p != stock.end()) ++p->second;", "Declare p for the condition and both branches."), ("for (auto& [key, qty] : stock)\n    ++qty;", "Bind directly to each pair. The key stays const."), ("for (const auto& [k, v] : stock)\n    if (v == 0) break;", "Borrow each entry read-only."), ("for (int n = 0; auto& entry : stock)\n    entry.second = ++n;", "Range-for with one initializer before traversal.")), ""),
  (9, "Function declarations", "-> T", "<string>   <string_view>", "", (("int parse(std::string_view text);", "Declare a function returning int."), ("void trim(std::string& text);", "Declare a writable string parameter."), ("void log(const std::string& text,\n         int level = 1);", "Specify a default for the trailing parameter."), ("auto size(const std::string& s)\n    -> std::string::size_type;", "Trailing return type after the parameter list."), ("[[nodiscard]] bool ready() noexcept;", "Request a diagnostic for a discarded result. The call is nonthrowing.")), ""),
  (10, "Nested declarators", "(*fn)(int)", "", "", (("int transform(int);", "Declare transform taking and returning int. Omit the parameter name."), ("int (*fn)(int) = transform;", "Pointer to that function signature."), ("int (&ref)(int) = transform;", "Reference to a function with that signature."), ("int *make(int);", "Function returning a pointer to int."), ("void scan(int (&data)[8]);", "Parameter: reference to an array of eight ints.")), ""),
  (11, "Member pointers", ".*  ->*", "<functional>", "struct Row {\n    int id;\n    int get() const { return id; }\n};\nRow row{7};\nRow* ptr = &row;", (("int Row::*field = &Row::id;", "Declare a pointer to an int member of Row."), ("int (Row::*method)() const = &Row::get;", "Declare a pointer to a const member function."), ("row.*field = 9;", "Apply a data-member pointer to an object."), ("int a = (ptr->*method)();", "Apply the member-function pointer through a pointer, then call."), ("int b = std::invoke(method, row);", "Equivalent call via the standard invocation helper.")), ""),
  (12, "Lambda captures", "[x, &y]", "<memory>", "int step = 2;\nint total = 0;", (("auto square = [](int x) {\n    return x * x;\n};", "Empty capture list."), ("auto add = [step, &total] {\n    total += step;\n};", "Copy step; alias total."), ("auto next = [n = 0]() mutable {\n    return ++n;\n};", "Permit writes to the lambda’s own captured integer."), ("auto read =\n    [p = std::make_unique<int>(7)] {\n        return *p;\n    };", "Initialize the capture with a unique owner of an int."), ("auto sum = [=] { return step + total; };", "Default to capturing used locals by value.")), ""),
  (13, "Generic lambdas", "[]<class T>", "<functional>", "", (("auto twice = [](auto x) {\n    return x + x;\n};", "Deduce the parameter type per call."), ("auto equal = []<class T>(T a, T b) {\n    return a == b;\n};", "One named template parameter for both arguments."), ("auto half = [](int n) -> double {\n    return n / 2.0;\n};", "Spell out the lambda’s return type."), ("auto fact = [](this auto const& self,\n               int n) -> int {\n    return n < 2 ? 1 : n * self(n - 1);\n};", "C++23: name the closure itself for recursion."), ("std::function<int(int)> run = twice;", "Store a copyable callable with the given signature.")), ""),
  (14, "Move & forward", "T&&", "<utility>   <string>", "using Text = std::string;\nvoid use(Text&);\nvoid use(Text&&);", (("void take(Text&& text);", "Fixed type: rvalue-reference parameter."), ("void relay(Text&& text) {\n    take(std::move(text));\n}", "Cast the named parameter back to an rvalue."), ("template<class T>\nvoid pass(T&& arg);", "Deduced T: forwarding reference."), ("template<class T>\nvoid pass(T&& arg) {\n    use(std::forward<T>(arg));\n}", "Preserve the argument’s original value category."), ("template<class T>\ndecltype(auto) field(T&& x) {\n    return std::forward_like<T>(x.name);\n}", "C++23: project the caller’s constness and value category onto a member.")), ""),
  (15, "Aggregates & enums", ".field", "<utility>", "", (("struct Point {\n    int x{}, y{};\n};", "Give x a default member initializer of zero."), ("Point a{.x = 3, .y = 4};", "Designated initializers follow declaration order."), ("Point b{.y = 9};", "Designate only y. The omitted x uses its default."), ("enum class Mode : unsigned {\n    read = 1, write = 2\n};", "Fix the scoped enum’s underlying type to unsigned."), ("using enum Mode;\nauto bits = std::to_underlying(write);", "Import the enumerators. C++23 to_underlying returns unsigned here.")), ""),
  (16, "Constructors & statics", ": member(x)", "<string>   <utility>", "class Label {", (("    std::string text{};\npublic:", "Empty default member initializer; then switch to public access."), ("    Label() = default;", "Request the default constructor explicitly."), ("    explicit Label(std::string s)\n        : text(std::move(s)) {}", "Require explicit construction from a string."), ("    Label(const char* p)\n        : Label(std::string{p}) {}", "Delegate to another constructor of the same class."), ("    inline static int count{};", "Define one shared static data member inside the class.")), "};"),
  (17, "Special members", "= delete", "", "struct File {\n    File() = default;", (("    File(const File&) = delete;", "Delete the copy constructor."), ("    File& operator=(const File&)\n        = delete;", "Delete copy assignment."), ("    File(File&&) noexcept = default;", "Default the move constructor, marked nonthrowing."), ("    File& operator=(File&&)\n        noexcept = default;", "Default nonthrowing move assignment."), ("    ~File() = default;", "Default the destructor. No return type.")), "};"),
  (18, "Member qualifiers", "const & / &&", "<string>   <utility>", "struct Message {\n    std::string body;", (("    std::string& get() & {\n        return body;\n    }", "Mutable lvalue overload. Return a writable reference."), ("    const std::string& get() const & {\n        return body;\n    }", "Const-qualified reference overload. Return a read-only reference."), ("    std::string get() && {\n        return std::move(body);\n    }", "Mutable rvalue overload. Return a string by value."), ("    std::string get() const && = delete;", "Reject the const rvalue overload."), ("    auto size() const noexcept {\n        return body.size();\n    }", "Write const before the nonthrowing specification.")), "};"),
  (19, "Inheritance spellings", ": public", "", "", (("struct Base {\n    virtual int id() const = 0;\n    void log(int);\n    virtual ~Base() = default;\n};", "Mark id pure virtual."), ("class Child final : public Base {\npublic:", "Derive publicly and prevent further derivation."), ("    using Base::log;\n    void log(const char*);", "Reintroduce the base overload alongside the new one."), ("    int id() const override { return 7; }\n};", "Require a matching virtual base signature."), ("int read(const Base& obj) {\n    return obj.id();\n}", "Accept a read-only base reference.")), ""),
  (20, "Operator spellings", "operator()", "<compare>", "struct Grid {\n    int cells[4]{};", (("    int& operator[](int r, int c) {\n        return cells[2 * r + c];\n    }", "C++23: g[r, c] calls one subscript operator."), ("    int operator()(int i) const {\n        return cells[i];\n    }", "g(i) calls this function-call operator."), ("    explicit operator bool() const {\n        return cells[0] != 0;\n    }", "Conversion function used by if (g). No leading return type."), ("    Grid& operator+=(int n) {\n        for (int& x : cells) x += n;\n        return *this;\n    }", "g += n returns the current object by reference."), ("    auto operator<=>(const Grid&) const\n        = default;", "Default the three-way comparison and implicitly declare equality.")), "};"),
  (21, "Template parameters", "template<>", "<cstddef>   <array>", "", (("template<typename T>\nstruct Box { T value; };", "Declare a type parameter. class T is equivalent here."), ("template<class T, std::size_t N>\nusing Block = std::array<T, N>;", "Declare an integer template parameter for the bound."), ("template<auto N>\nconstexpr auto twice = N + N;", "Deduce the type of a value template argument."), ("template<class T = int>\nstruct Count { T n{}; };", "Default the type argument. Count<> means Count<int>."), ("auto n = twice<4>;", "Supply a constant argument to the variable template. No call parentheses.")), ""),
  (22, "Deduction & specialization", "T*", "", "", (("template<class T>\nstruct Tag { using type = T; };", "Expose a nested alias named type."), ("template<class T>\nstruct Tag<T*> { using type = T; };", "Partial specialization matching pointer types."), ("template<>\nstruct Tag<void> { using type = int; };", "Full specialization for one explicit argument."), ("template<class T>\nstruct Pair { T a, b; };\ntemplate<class T>\nPair(T, T) -> Pair<T>;", "Deduction guide: two matching types determine the specialization."), ("Pair p{2, 3};", "Deduce Pair<int> with a two-element braced initializer.")), ""),
  (23, "Dependent names", "typename", "<vector>", "", (("template<class C>\nusing Element = typename C::value_type;", "Explicitly mark a dependent name as a type."), ("template<class C>\nauto begin_of(C& c)\n    -> decltype(c.begin());", "Use a parameter expression in the trailing type."), ("template<class T>\nint read(T& obj) {\n    return obj.template get<int>();\n}", "Disambiguate a member template after a dependent dot."), ("template<class T>\nstruct Derived : T {\n    void run() { this->start(); }\n};", "Make lookup of a dependent base member explicit."), ("using V = std::vector<int>;\nusing E = Element<V>;", "Apply the alias template to V. E is int.")), ""),
  (24, "Constraints", "requires", "<concepts>", "", (("template<class T>\nconcept Number = std::integral<T>;", "Define a named constraint."), ("template<Number T>\nT twice(T n) { return n + n; }", "Constrain a named template parameter."), ("auto twice_alt(Number auto n) {\n    return n + n;\n}", "Constrain a placeholder function parameter."), ("template<class T>\n    requires Number<T>\nT next(T n) { return n + 1; }", "Place a requires-clause before the declaration."), ("template<class T>\nT prev(T n) requires Number<T> {\n    return n - 1;\n}", "Put the same constraint after the parameter list.")), ""),
  (25, "Requirement forms", "{ expr } -> C", "<concepts>   <vector>", "", (("template<class T>\nconcept Sequence = requires(T& x) {", "Begin a requires-expression with a local parameter."), ("    typename T::value_type;", "Type requirement: the nested type exists."), ("    x.begin();", "Simple requirement: the expression is well-formed."), ("    { x.empty() } noexcept\n        -> std::same_as<bool>;", "Compound requirement: nonthrowing expression with exact bool result."), ("    requires std::integral<\n        typename T::value_type>;\n};", "Nested requirement: the condition itself must be satisfied.")), ""),
  (26, "Packs & folds", "Args...", "<utility>", "", (("template<class... Ts>\nstruct Types {};", "Declare a pack of types."), ("template<class... Ts>\nconstexpr auto count = sizeof...(Ts);", "Number of elements in the pack."), ("template<class... Ts>\nauto sum(Ts... xs) {\n    return (0 + ... + xs);\n}", "Binary left fold with zero as the initial value."), ("template<class F, class... Ts>\nvoid each(F f, Ts... xs) {\n    (f(xs), ...);\n}", "Fold over comma to call f separately on each element."), ("template<class F, class... Ts>\nauto call(F f, Ts&&... xs) {\n    return f(std::forward<Ts>(xs)...);\n}", "Expand the forwarded arguments into one call.")), ""),
  (27, "Sequences & slices", "span<T>", "<vector>   <array>   <span>", "", (("std::array<int, 4> ids{3, 5, 7, 9};", "Fixed-size array. The second template argument is the extent."), ("std::vector<int> out(ids.begin(),\n                     ids.end());", "Construct a vector from the half-open iterator range."), ("out.emplace_back(11);", "Construct an element at the back from its arguments."), ("std::span<const int> view{out};", "Dynamic-length span with read-only elements."), ("auto first = view.first<2>();", "Request a compile-time extent of two. Result: span<const int, 2>.")), ""),
  (28, "Associative containers", "it->second", "<map>   <string>", "std::map<std::string, int> counts;", (("++counts[\"red\"];", "Subscript a mapped integer, inserting zero on a miss, then increment."), ("bool found = counts.contains(\"red\");", "Membership test without insertion."), ("if (auto it = counts.find(\"red\");\n    it != counts.end())\n    ++it->second;", "Access the mapped value through the iterator."), ("auto [pos, added] =\n    counts.try_emplace(\"red\", 4);", "Insert only if absent. Capture position and insertion flag."), ("counts.insert_or_assign(\"red\", 8);", "Insert on a miss, overwrite on a hit.")), ""),
  (29, "Algorithm calls", "&Row::key", "<algorithm>   <functional>   <vector>", "struct Row { int key; };\nstd::vector<Row> rows{{3}, {1}, {2}};", (("std::ranges::sort(\n    rows, {}, &Row::key);", "Sort ascending by a member. Empty braces select the default comparator."), ("std::ranges::stable_sort(\n    rows, std::greater{}, &Row::key);", "Descending, preserving the order of ties."), ("auto pos = std::ranges::find(\n    rows, 2, &Row::key);", "Search by projection. Result: iterator or end."), ("auto count = std::ranges::count_if(\n    rows, [](Row r) {\n        return r.key > 1;\n    });", "Count elements satisfying the predicate."), ("std::erase_if(rows, [](Row r) {\n    return r.key == 1;\n});", "Remove matching elements from the vector. No ranges:: prefix.")), ""),
  (30, "Range pipelines", "| views::", "<ranges>   <vector>", "namespace v = std::views;\nstd::vector<int> nums{1, 2, 3, 4};", (("auto odds = nums | v::filter(\n    [](int n) { return n % 2 != 0; });", "Select 1 and 3 lazily."), ("auto squares = odds | v::transform(\n    [](int n) { return n * n; });", "Map the selected values to 1 and 9."), ("auto prefix = squares | v::take(1);", "Pipe into an adaptor that takes at most one element."), ("auto saved = squares |\n    std::ranges::to<std::vector>();", "C++23: materialize a vector with deduced element type."), ("for (auto [i, n] : v::enumerate(nums))\n    n += static_cast<int>(i);", "C++23: index plus element reference. Here n writes into nums.")), ""),
  (31, "Strings & views", "\"…\"sv", "<string>   <string_view>", "", (("using namespace std::string_view_literals;", "Bring the standard sv suffix into scope."), ("auto line = \"port:80\"sv;", "Construct a string_view literal, excluding the final terminator."), ("auto split = line.find(':');", "Position of the first colon, or string_view::npos."), ("auto key = line.substr(0, split);", "Slice by offset and count. Result here: a view of port."), ("std::string name{key};", "Directly initialize an owning string from the view.")), ""),
  (32, "Smart pointer operations", "make_unique", "<memory>   <utility>", "", (("auto p = std::make_unique<int>(7);", "Construct an int owned by a unique_ptr."), ("int* raw = p.get();", "Obtain the stored pointer without releasing ownership."), ("std::unique_ptr<int> q = std::move(p);", "Transfer ownership. Here p becomes empty."), ("auto owner = std::make_shared<int>(8);\nstd::weak_ptr<int> weak = owner;", "Construct a shared owner, then a weak observer."), ("if (auto live = weak.lock())\n    ++*live;", "Acquire a temporary strong handle and increment the pointee.")), ""),
  (33, "Optional expressions", "value_or", "<optional>   <string>", "", (("std::optional<int> n = std::nullopt;", "Explicitly select the empty state."), ("n.emplace(0);", "Construct the contained integer in place. Zero is an engaged value."), ("if (n) ++*n;", "Test engagement and increment the stored integer."), ("int value = n.value_or(42);", "Return a value, falling back to 42 on absence."), ("auto text = n.transform([](int x) {\n    return std::to_string(x);\n});", "C++23: map the value, producing optional<string>.")), ""),
  (34, "Expected expressions", "expected<T, E>", "<expected>   <string_view>", "", (("using Result =\n    std::expected<int, std::string_view>;", "C++23: integer success, string_view error."), ("Result checked(int n) {\n    if (n < 0)\n        return std::unexpected(\"range\");\n    return n;\n}", "Construct an error explicitly. A plain int selects success."), ("auto a = checked(-1);\nauto why = a.error();", "Read the error payload on the known failure path."), ("auto b = checked(3).and_then(checked);", "Invoke a function that itself returns an expected."), ("auto c = b.transform([](int x) {\n    return x * 2;\n});", "Invoke an ordinary value-returning function and wrap its result.")), ""),
  (35, "Tuple & variant access", "get_if<T>", "<tuple>   <variant>   <string>", "", (("auto pair = std::tuple{7, 2.5};", "Deduce tuple<int, double> from the arguments."), ("double price = std::get<1>(pair);", "Select the element at compile-time index one."), ("std::variant<int, std::string> event{7};", "A tagged value holding the integer alternative."), ("if (auto p = std::get_if<int>(&event))\n    ++*p;", "Request a pointer to the int alternative, or null on mismatch."), ("auto bytes = std::visit(\n    [](const auto& x) {\n        return sizeof x;\n    }, event);", "Invoke a visitor with the active alternative.")), ""),
  (36, "Compile-time syntax", "if constexpr", "<type_traits>", "", (("constexpr int square(int n) {\n    return n * n;\n}", "Permit constant evaluation. Runtime calls remain valid."), ("consteval int twice(int n) {\n    return n * 2;\n}", "Immediate function. Ordinary calls require constant evaluation."), ("constinit int counter = square(3);", "Require static initialization. The integer remains writable."), ("template<class T>\nint width(T) {\n    if constexpr (std::is_integral_v<T>)\n        return 1;\n    else return 2;\n}", "Discard one branch per specialization."), ("constexpr int mode(int n) {\n    if consteval { return twice(n); }\n    else { return n; }\n}", "C++23: branch on constant evaluation. No parentheses after consteval.")), ""),
  (37, "Cast expressions", "static_cast<T>", "<bit>   <cstdint>   <utility>", "enum class Level : unsigned { low, high };\nint n = 7;", (("double d = static_cast<double>(n);", "Explicit numeric conversion to double."), ("unsigned u = std::to_underlying(\n    Level::high);", "C++23: convert a scoped enum to its underlying integer type."), ("const int* p = &n;\nint* q = const_cast<int*>(p);", "Remove pointee constness. The original n is mutable here."), ("auto address =\n    reinterpret_cast<std::uintptr_t>(&n);", "Convert an address to uintptr_t on targets that provide it."), ("auto bits = std::bit_cast<unsigned>(n);", "Copy the representation to an equal-sized trivially copyable type.")), ""),
  (38, "Format expressions", "{:…}", "<format>   <print>", "", (("auto pair = std::format(\"{}:{}\", 2, 7);", "Default fields in argument order: 2:7."), ("auto swap = std::format(\"{1}:{0}\", 2, 7);", "Explicit zero-based positions: 7:2."), ("auto id = std::format(\"{:04}\", 7);", "Zero-pad an integer to width four: 0007."), ("auto rate = std::format(\"{:.2f}\", 1.5);", "Fixed-point with two fractional digits: 1.50."), ("std::println(\"{{{}}}\", 7);", "C++23: print {7} and a newline. Double braces produce literal braces.")), ""),
)
#let groups = ("Bindings & scope", "Functions & lambdas", "Classes & operators", "Templates & constraints", "Containers & ranges", "Expressions & results")
#let index-key(s,p) = go(p,block(width:100%,above:0pt,below:0pt,inset:(x:6pt,y:7pt),fill:nightbg,radius:4pt,
  align(center,digits(s,col:mint,size:12.6pt))))
#let page-count = 38
#let footer(p) = {
  rule()
  let button(n, s) = go(n,block(width:100%,above:0pt,below:0pt,inset:(y:10pt),text(size:11.9pt,weight:685,fill:teal,s)))
  grid(columns:(54pt,68pt,52pt,1fr,auto),align:horizon,
    button(1,"Topics"),button(2,"Symbols"),button(if p==1 {38} else {p - 1},"← Prev"),button(if p==38 {1} else {p+1},"Next →"),
    digits(pad(p)+" / 38",col:muted,size:11.5pt))
}
#set page(height:auto,footer:context footer(here().page()),footer-descent:23%)
#let codebox(s,light:false) = {
  let n=calc.max(..s.split("\n").map(line=>line.len()))
  assert(n<=42,message:"Long line: "+s)
  let fs=calc.min(14pt,(cw - 22pt)/(.56*n))
  block(width:100%,above:0pt,below:0pt,breakable:false,fill:if light {soft.at(1)} else {nightbg},radius:6pt,inset:(x:10pt,y:9pt),{
    set par(leading:5.7pt)
    show raw.where(block:true): set text(font:mono,size:fs,weight:470,ligatures:false,fill:if light {ink} else {ivory})
    set raw(theme:if light {day} else {night})
    raw(s,lang:"cpp",block:true)
  })
}
#flag(teal)#h(6pt)#caps("C++23  /  Edition 12",col:teal)#h(1fr)#digits("180 forms",col:muted)
#v(13pt)
#heading(level:1,title("Syntax index",size:32pt))
#v(9pt)
#grid(columns:(1fr,)*4,gutter:5pt,index-key("&  &&",3),index-key(".*  ->*",11),index-key("T...",26),index-key("Symbols",2))
#for (i,group) in sheets.chunks(6).enumerate() {
  let col=tones.at(calc.rem(i,4))
  v(14pt)
  caps(groups.at(i),col:col)
  v(7pt)
  for (p,title,symbol,..rest) in group {
    go(p,block(width:100%,above:0pt,below:0pt,inset:(y:6pt),stroke:(top:.55pt+hair),
      grid(columns:(1fr,auto,23pt),column-gutter:4pt,align:horizon,text(size:13pt,weight:620,title),
        digits(symbol,col:muted,size:11.8pt),align(end,digits(pad(p),col:col)))))
  }
}
#pagebreak()
#flag(teal)#h(6pt)#caps("C++23  /  Symbols",col:teal)
#v(14pt)
#heading(level:1,title("Same token, different job"))
#v(14pt)
#for (symbol,rows) in (
  ("&  /  &&", (("int& ref = x;", "lvalue reference",3),("int* p = &x;", "address",4),("[&total]", "reference capture",12),("int&& r", "rvalue reference",3),("T&& arg", "can forward",14),("get() &&", "rvalue receiver",18))),
  ("*  /  .*  /  ->*", (("int* p", "pointer",4),("*p = 7;", "dereference",4),("int (*fn)(int)", "function pointer",10),("int Row::*field", "data member pointer",11),("row.*field", "member on object",11),("(ptr->*fn)()", "call via pointer",11))),
  ("::  /  :  /  ->", (("using db::Row;", "qualified name",7),(": text(value)", "member initializer",16),(": public Base", "base class",19),("enum class E : int", "underlying type",15),("auto f() -> T", "return type",9),("{ x } -> C;", "type requirement",25))),
  ("[ ]  /  { }  /  ( )", (("auto& [k, v]", "structured binding",8),("[x = 0]", "init-capture",12),("[[nodiscard]]", "attribute",9),("grid[r, c]", "multi-index call",20),("Row{.id = 7}", "designator",15),("decltype((x))", "expression type",5))),
  ("< >  /  ...  /  |", (("Box<int>", "template argument",21),("[]<class T>", "lambda template",13),("class... Ts", "pack declaration",26),("f(args...)", "pack expansion",26),("(0 + ... + xs)", "left fold",26),("xs | views::take(3)", "range adaptor",30))),
) {
  block(width:100%,above:0pt,below:5pt,inset:7pt,fill:nightbg,radius:4pt,digits(symbol,col:mint))
  for (form,meaning,p) in rows {
    go(p,block(width:100%,above:0pt,below:0pt,inset:(y:6pt),stroke:(bottom:.5pt+hair),
      grid(columns:(136pt,1fr,20pt),align:horizon,digits(form,size:12.55pt,col:teal),text(size:12.45pt,meaning),digits(pad(p),col:muted))))
  }
  v(12pt)
}
#for (p,name,symbol,headers,pre,items,post) in sheets {
  pagebreak()
  context assert(here().page()==p,message:"Check "+name)
  let group=calc.floor((p - 3)/6)
  let col=tones.at(calc.rem(group,4))
  grid(columns:(1fr,auto),align:horizon,
    go(1,[#flag(col)#h(5pt)#caps(groups.at(group),col:col)]),
    go(2,digits(symbol,col:col,size:12pt)))
  v(12pt)
  context {
    let k=calc.min(1,(cw - 2pt)/measure(title(name)).width)
    assert(k>.80,message:"Long title: "+name)
    heading(level:1,title(name,size:k*26.5pt))
  }
  if headers!="" {
    v(6pt)
    digits(headers,size:11.8pt,col:muted)
  }
  if pre!="" {
    v(11pt)
    codebox(pre,light:true)
  }
  for (s,gloss) in items {
    v(12pt)
    codebox(s)
    v(6pt)
    text(size:13pt,gloss)
  }
  if post!="" {
    v(8pt)
    codebox(post,light:true)
  }
  v(16pt)
  grid(columns:(1fr,)*6,gutter:4pt,..sheets.slice(group*6,group*6+6).map(row=>{
    let dest=row.first()
    go(dest,block(width:100%,above:0pt,below:0pt,inset:(y:7pt),fill:if p==dest {nightbg} else {soft.at(calc.rem(group,4))},radius:4pt,
      align(center,digits(pad(dest),col:if p==dest {mint} else {col}))))
  }))
}
#context assert(counter(page).final().first()==page-count)
