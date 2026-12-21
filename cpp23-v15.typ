// C++23 Syntax · standalone Typst 0.15.1 · Ubuntu Sans and Ubuntu Mono
#set document(title:"C++23 · Modern idioms · Edition 15",date:none)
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
#let page-count = 63
#let footer(p) = {
  rule()
  let button(n, s) = go(n,block(width:100%,above:0pt,below:0pt,inset:(y:10pt),text(size:11.9pt,weight:685,fill:teal,s)))
  grid(columns:(43pt,55pt,53pt,48pt,1fr,auto),align:horizon,
    button(1,"Topics"),button(2,"Symbols"),button(39,"Choose"),button(if p==1 {page-count} else {p - 1},"← Prev"),button(if p==page-count {1} else {p+1},"Next →"),
    digits(pad(p)+" / "+str(page-count),col:muted,size:11.5pt))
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
#let runs = (
  ("Change the stored value", "<print>  <vector>", "std::vector<int> prices{5, 8};\nauto& first = prices.front();\nfirst += 2;\nstd::println(\"{} {}\", first, prices[0]);", "7 7", [`front()` returns `int&`. The declaration decides whether the new name keeps that reference. Inspect the original after the write: printing just `first` cannot distinguish the two versions.], "auto& first", "auto first", "7 5", [Plain `auto` creates a separate integer here. A copied view or proxy can still refer to other storage.]),
  ("Advance a read cursor", "<print>", "int samples[]{4, 9};\nconst int* cursor = samples;\nint before = *cursor;\n++cursor;\nstd::println(\"{} {}\", before, *cursor);", "4 9", [Read from the name outward: `cursor` is a pointer to const int. The pointer can advance; a write through it is forbidden. `int* const` would fix the address instead.], "++cursor;", "++before;", "5 4", [Increment the saved integer instead. The cursor stays at the first element. Neither version changes the array.]),
  ("Preserve an accessor’s result", "<print>", "struct Item { int price; };\n\ndecltype(auto) price(Item& item) {\n    return (item.price);\n}\n\nItem pen{4};\ndecltype(auto) current = price(pen);\n++current;\nstd::println(\"{} {}\", current, pen.price);", "5 5", [The parentheses make `decltype` inspect an lvalue expression, giving `int&`. The caller preserves the result too. For an API that always returns a writable alias, spelling `int&` directly is clearer.], "return (item.price);", "return item.price;", "5 4", [The unparenthesized member name uses its declared type, `int`. The call returns a value even though the parameter is a reference.]),
  ("Request a count or a list", "<print>  <vector>", "std::vector<int> bins(3, 7);\nstd::println(\"{} {} {}\", bins.size(),\n             bins.front(), bins.back());", "3 7 7", [With parentheses this selects the count-and-value constructor. With braces a viable initializer-list constructor is considered first. Choose punctuation from the constructor you intend to call.], "bins(3, 7)", "bins{3, 7}", "2 3 7", [Both integers now become elements. The single-argument case differs too: `(3)` creates three zeros; `{3}` creates one three.]),
  ("Find a type-specific swap", "<print>  <utility>", "namespace app {\nstruct Id { int value; };\nvoid swap(Id& a, Id& b) noexcept {\n    std::println(\"app\");\n    std::swap(a.value, b.value);\n}\n}\n\napp::Id a{1}, b{2};\nusing std::swap;\nswap(a, b);\nstd::println(\"{} {}\", a.value, b.value);", "app\n2 1", [In generic code, `using std::swap` provides a fallback. The unqualified call also searches the namespace of `Id` by argument-dependent lookup. Here its non-template overload wins.], "swap(a, b);", "std::swap(a, b);", "2 1", [Qualification suppresses that lookup. The values still exchange, but the custom overload never runs. `std::ranges::swap` is another customization-aware spelling.]),
  ("Update one entry per key", "<print>  <map>  <string>  <initializer_list>", "std::map<std::string, int> counts;\nfor (auto word : {\"red\", \"red\"}) {\n    auto [it, fresh] =\n        counts.try_emplace(word, 1);\n    if (!fresh) ++it->second;\n}\nstd::println(\"{}\", counts.at(\"red\"));", "2", [The boolean reports insertion. The iterator points at the entry in either case. Start a new count at one and increment only an existing count. For this simple integer counter, `++counts[word]` suffices.], "if (!fresh)", "if (fresh)", "2", [The final answer hides the mistake: the first occurrence counts twice and the second contributes nothing. Test a key that occurs only once as well.]),
  ("Read, mutate or retain", "<print>  <string>  <utility>", "struct Profile {\n    std::string name;\n\n    void rename(std::string next) {\n        name = std::move(next);\n    }\n};\n\nProfile user{\"Ada\"};\nstd::string draft{\"Kai\"};\nuser.rename(draft);\ndraft[0] = 'M';\nstd::println(\"{} {}\", user.name, draft);", "Kai Mai", [Take by value when you need an independent string and will move it into storage. An lvalue argument initializes the parameter by copying. A temporary can initialize it directly. For inspection alone, consider `std::string_view`.], "user.rename(draft);", "user.rename(\"Bo\");", "Bo Mai", [The literal constructs the parameter. The draft is never passed. A moved-from string is valid but its contents are unspecified; the program never reads `next` after the move.]),
  ("Store a plain callback", "<print>", "using Transform = int (*)(int);\n\nint apply(int n, Transform op) {\n    return op(n);\n}\n\nTransform twice = [](int x) {\n    return x * 2;\n};\nstd::println(\"{}\", apply(7, twice));", "14", [Read the alias from the inside out: pointer to a function taking int and returning int. A captureless lambda can convert to this pointer. A lambda that stores a runtime factor needs somewhere to keep its state.], "x * 2", "x + 2", "9", [The signature stays fixed. The function address selects behavior; the caller supplies the data.]),
  ("Select a search field", "<print>  <algorithm>  <array>", "struct Job { int id, priority; };\n\nstd::array jobs{Job{4, 9}, Job{9, 2}};\nauto key = &Job::id;\nauto hit =\n    std::ranges::find(jobs, 9, key);\nif (hit != jobs.end())\n    std::println(\"{}\", hit->id);", "9", [A member pointer names a field without selecting an object. The algorithm applies that projection to each job and compares the resulting integer with 9. The returned iterator still points to a complete job.], "&Job::id", "&Job::priority", "4", [The first job now matches. The print still reads its id. The field used to search need not be the field returned.]),
  ("Freeze one input, share another", "<print>", "int rate = 2;\nint total{};\nauto bill = [rate, &total](int hours) {\n    total += rate * hours;\n};\nbill(3);\nrate = 5;\nbill(2);\nstd::println(\"{}\", total);", "10", [Split the lambda into stored state and call arguments. The closure copies 2 when built, borrows the accumulator and receives new hours each time. The sum is 6 plus 4.], "[rate, &total]", "[&rate, &total]", "16", [The second call now reads the new rate and adds 10. Neither borrowed integer may die before the last call.]),
  ("Pass an operation directly", "<print>  <algorithm>  <array>", "std::array values{3, 7, 2};\nauto enough = [limit = 3](auto value) {\n    return value >= limit;\n};\nauto hits = std::ranges::count_if(\n    values, enough);\nstd::println(\"{}\", hits);", "2", [An `auto` parameter makes the call operator generic. Pass the closure itself when the algorithm accepts a callable. `enough(3)` would pass a boolean. No `std::function` wrapper is needed here.], "value >= limit", "value > limit", "1", [Only 7 survives the strict test. A boundary value in the input makes the predicate’s policy visible.]),
  ("Forward the caller’s category", "<print>  <utility>", "void send(int&) { std::println(\"L\"); }\nvoid send(int&&) { std::println(\"R\"); }\n\ntemplate<class T>\nvoid relay(T&& arg) {\n    send(std::forward<T>(arg));\n}\n\nint value = 7;\nrelay(value);\nrelay(7);", "L\nR", [`T` is deduced as `int&` for the variable and `int` for the literal. Inside the function the name `arg` is an lvalue in both calls. Forwarding restores the caller’s distinction.], "std::forward<T>(arg)", "arg", "L\nL", [Both calls now select the lvalue overload. Use `std::move` to offer an object for consumption unconditionally, `std::forward` to preserve how it arrived.]),
  ("Set just the fields you know", "<print>  <string_view>", "struct Request {\n    std::string_view host;\n    int port{443};\n    bool secure{true};\n};\n\nRequest r{.host = \"api\", .secure = false};\nstd::println(\"{} {} {}\", r.host,\n             r.port, r.secure);", "api 443 false", [The omitted port uses its member initializer. Designators follow declaration order in C++ and cannot mix with positional entries. Use them when neighboring fields of the same type would be easy to transpose.], ".secure = false", ".port = 80", "api 80 true", [The secure flag now defaults independently. If two settings must change together, braces alone don’t enforce that rule.]),
  ("Choose a fallback at the member", "<print>", "struct Retry {\n    int attempts{3};\n    Retry() = default;\n    explicit Retry(int n) : attempts(n) {}\n};\n\nRetry regular;\nRetry urgent{1};\nstd::println(\"{} {}\", regular.attempts,\n             urgent.attempts);", "3 1", [A member initializer supplies the default only when the selected constructor doesn’t initialize that member itself. `explicit` permits direct construction but blocks silently passing an int as a Retry.], "attempts{3}", "attempts{5}", "5 1", [Only the default path changes. Initializers run in member declaration order, regardless of their order after the colon.]),
  ("Let members decide copying", "<print>  <memory>  <type_traits>", "struct Task {\n    std::unique_ptr<int> id;\n};\n\nstd::println(\"{} {}\",\n    std::is_copy_constructible_v<Task>,\n    std::is_move_constructible_v<Task>);", "false true", [The rule of zero: when members express ownership, start with no custom copy, move or destruction code. The unique pointer prevents copying. The compiler can still generate a move constructor.], "std::unique_ptr<int> id;", "std::unique_ptr<int> id; ~Task() {}", "false false", [A user-declared destructor suppresses implicit move generation. No copy can accept the rvalue either. Even a destructor declared `= default` would suppress the implicit move.]),
  ("Borrow from a name, own a temporary", "<print>  <string>  <utility>", "using Text = std::string;\nstruct Label {\n    Text name;\n    const Text& get() const & {\n        return name;\n    }\n    Text get() && {\n        return std::move(name);\n    }\n};\n\nLabel tag{\"ink\"};\nconst auto& saved = tag.get();\ntag.name = \"pen\";\nstd::println(\"{}\", saved);", "pen", [The named receiver selects the borrowing overload. A temporary such as `Label{"ink"}.get()` selects the owning overload and returns an independent string. The receiver chooses the function before the destination is initialized.], "const auto& saved", "auto saved", "ink", [The same overload runs. This time the caller copies its result, so the later assignment is invisible to saved.]),
  ("Follow dispatch through a base", "<print>", "struct Base {\n    virtual int rate() const { return 1; }\n    virtual ~Base() = default;\n};\nstruct Rush : Base {\n    int rate() const override {\n        return 3;\n    }\n};\nint price(const Base& plan) {\n    return 4 * plan.rate();\n}\n\nstd::println(\"{}\", price(Rush{}));", "12", [The reference names the base subobject of a live Rush. Virtual dispatch selects the derived rate. `override` verifies the declaration; it does not turn dispatch on at the call site.], "const Base& plan", "Base plan", "4", [Passing by value constructs a separate Base object. Its dynamic type is Base, so the derived part has already been sliced away before the call.]),
  ("Make field order visible", "<print>  <compare>", "struct Version {\n    int major, minor;\n    auto operator<=>(const Version&) const\n        = default;\n};\n\nVersion first{1, 12};\nVersion next{2, 0};\nstd::println(\"{} {}\", first < next,\n             first == next);", "true false", [The defaulted three-way comparison compares members in declaration order. It stops at the first difference. Relational expressions can use that operator; equality is implicitly declared separately for this class.], "next{2, 0}", "next{1, 2}", "false false", [The majors tie, so 12 is compared with 2. A text comparison of the two version strings would put them in the opposite order.]),
  ("Carry a size in the type", "<print>  <array>  <cstddef>", "template<class T, std::size_t N>\nauto last(const std::array<T, N>& a) {\n    static_assert(N > 0);\n    return a[N - 1];\n}\n\nstd::array codes{4, 7, 9};\nstd::println(\"{}\", last(codes));", "9", [The class deduction guide finds `std::array<int, 3>`. Matching that type against the function parameter supplies both T and N. The bound is a constant, so an empty array can be rejected at compilation.], "codes{4, 7, 9}", "codes{4, 7}", "7", [The shorter array selects another specialization. The function returns the value, so it retains no borrow of the array.]),
  ("Recognize a pointer type", "<print>  <type_traits>", "template<class T>\nconstexpr bool pointer = false;\n\ntemplate<class T>\nconstexpr bool pointer<T*> = true;\n\nusing P = int* const;\nstd::println(\"{} {}\", pointer<P>,\n    pointer<std::remove_cv_t<P>>);", "false true", [The partial specialization recognizes a pointer whose own type is unqualified. In P the pointer itself is const. Removing top-level qualifiers changes the match. For production use `std::is_pointer_v` instead of rebuilding the trait.], "int* const", "const int*", "true true", [Now the pointee is const. The pattern matches with `T = const int`. Removing top-level qualifiers has no effect on the pointed-to type.]),
  ("Decode a dependent member call", "<print>", "struct Source {\n    using value_type = int;\n    template<class T>\n    T read() const { return T{1}; }\n};\ntemplate<class S>\nauto load(const S& source) {\n    using V = typename S::value_type;\n    return source.template read<V>();\n}\n\nstd::println(\"{}\", load(Source{}));", "1", [Substitute Source for S. The nested type is int and the call is `source.read<int>()`. While parsing the template, `template` disambiguates the angle brackets. `typename` explicitly marks the type, optional in this alias context.], "value_type = int", "value_type = bool", "true", [The specialization now returns a boolean. The formatter prints a word rather than an integer. No runtime type lookup is involved.]),
  ("Order constrained overloads", "<print>  <concepts>", "template<class T>\nint rank(T) { return 0; }\n\ntemplate<std::integral T>\nint rank(T) { return 1; }\n\ntemplate<std::signed_integral T>\nint rank(T) { return 2; }\n\nstd::println(\"{} {} {}\", rank(7),\n             rank(7u), rank(7.0));", "2 1 0", [The standard signed-integral concept refines the integral concept. For these otherwise equivalent candidates the stricter satisfied constraint wins. The floating argument leaves only the fallback.], "rank(7u)", "rank(true)", "2 1 0", [`bool` satisfies `std::integral` but not `std::signed_integral`. If a numeric operation must exclude flags, say so explicitly in its constraint.]),
  ("Detect an optional operation", "<print>  <array>  <concepts>", "template<class T>\nconcept HasSize = requires(const T& x) {\n    { x.size() } -> std::integral;\n};\ntemplate<class T>\nauto count(const T& x) {\n    if constexpr (HasSize<T>)\n        return x.size();\n    else return 1;\n}\n\nstd::array values{3, 4, 5};\nstd::println(\"{} {}\", count(values),\n             count(42));", "3 1", [The requirement checks an expression without calling it. For int it fails, so `if constexpr` discards the size branch. Each specialization deduces its own return type from the remaining branch.], "count(42)", "count(values)", "3 3", [Now both calls use the same specialization. To accept built-in arrays too, test `std::size(x)` and use that same expression in the body.]),
  ("Fold one check per argument", "<print>", "template<class... Ts>\nbool all_positive(Ts... values) {\n    return ((values > 0) && ...);\n}\n\nstd::println(\"{} {}\",\n    all_positive(4, 2.5, 0),\n    all_positive());", "false true", [Expand the comparison, then join the results with built-in logical AND. The first false stops evaluation of later comparisons. An empty AND fold is true: there is no failing element.], "&& ...", "|| ...", "true false", [Logical OR asks whether any element passes. Its empty identity is false. The arguments themselves were already evaluated before the function began.]),
  ("Mutate a contiguous slice", "<print>  <span>  <vector>", "void clear(std::span<int> part) {\n    for (int& n : part) n = 0;\n}\n\nstd::vector samples{3, 4, 5, 6};\nstd::span all{samples};\nclear(all.subspan(1, 2));\nfor (int n : samples)\n    std::print(\"{} \", n);", "3 0 0 6", [The vector owns four integers. The span copies an address and extent, and the loop writes into the original elements. `subspan` takes an offset and a count. Validate both before slicing external input.], "all.subspan(1, 2)", "all.last(2)", "3 4 0 0", [The suffix starts at position two. A const span can still expose mutable integers; request `std::span<const int>` to forbid element writes.]),
  ("Distinguish a miss from zero", "<print>  <map>  <string>", "std::map<std::string, int> stock{\n    {\"tea\", 0}};\nif (auto it = stock.find(\"milk\");\n    it != stock.end())\n    std::println(\"{}\", it->second);\nelse\n    std::println(\"missing\");\nstd::println(\"keys {}\", stock.size());", "missing\nkeys 1", [`find` returns a position without inserting a key. Compare it with end before dereferencing. The iterator from the initializer stays in scope through both branches, so the successful path needs no second lookup.], "\"milk\"", "\"tea\"", "0\nkeys 1", [The key exists and its count is zero. A subscript on a missing key would insert a default value, erasing the distinction this query needs.]),
  ("Remove a category of values", "<print>  <vector>", "std::vector readings{-1, -2, 0, 4};\nauto bad = [](int n) { return n < 0; };\nauto removed =\n    std::erase_if(readings, bad);\nstd::println(\"removed {}\", removed);\nfor (int n : readings)\n    std::print(\"{} \", n);", "removed 2\n0 4", [Write a predicate for one element. `std::erase_if` removes all matches and returns how many disappeared. On a vector the survivors retain their relative order. Reacquire positions at or after the first removal.], "n < 0", "n <= 0", "removed 3\n4", [Zero now qualifies. In older code, `remove_if` alone only compacts the range. The final container `erase` is what reduces the size.]),
  ("Materialize a lazy pipeline", "<print>  <ranges>  <vector>", "namespace v = std::views;\n\nstd::vector costs{3, 0, 4};\nauto positive = [](int n) { return n>0; };\nauto paid = costs | v::filter(positive);\nauto saved = paid |\n    std::ranges::to<std::vector>();\ncosts[0] = 8;\nfor (int n : saved)\n    std::print(\"{} \", n);", "3 4", [Read the pipe left to right. Filtering describes which elements to visit. C++23 `ranges::to` traverses them and constructs a separate vector. The assignment happens after that copy.], "int n : saved", "int n : paid", "8 4", [The view reads the changed element. It still satisfies the predicate and no storage moved. A view over an lvalue is not a snapshot.]),
  ("Take a name before a colon", "<print>  <string>  <string_view>", "std::string row{\"pen:7\"};\nstd::string_view line{row};\nauto name = line.substr(0, 3);\nrow[0] = 'P';\nstd::println(\"{}\", name);", "Pen", [Identify the receiver of `substr` before deciding what `auto` owns. A string view returns another view. Replacing one existing character keeps this slice valid and changes what it observes.], "line.substr", "row.substr", "pen", [Calling the owning string’s overload constructs a new string. Returning a view of that temporary would dangle, even though the original row might still be alive.]),
  ("Transfer one owner", "<print>  <memory>  <utility>  <vector>", "using Job = std::unique_ptr<int>;\n\nstd::vector<Job> queue;\nauto draft = std::make_unique<int>(7);\nqueue.push_back(std::move(draft));\nstd::println(\"{} {}\", !draft,\n             *queue.front());", "true 7", [The vector stores the owning handle. Moving a unique pointer transfers its stored pointer and leaves the source null. The integer itself never moves. When the vector dies, its elements clean up their resources.], "std::move(draft)", "std::make_unique<int>(*draft)", "false 7", [The second version allocates another integer initialized from the first. Both owners stay live. Equal values say nothing about shared identity.]),
  ("Delay the fallback", "<print>  <optional>", "int calls{};\nauto load = [&] {\n    ++calls;\n    return 9;\n};\nstd::optional<int> cached{0};\nint value = cached.value_or(load());\nstd::println(\"{} {}\", value, calls);", "0 1", [A stored zero is still a value. The fallback result is discarded, yet the function ran: ordinary call arguments are evaluated before control enters `value_or`. Use it for a cheap, side-effect-free default.], "cached.value_or(load())", "cached ? *cached : load()", "0 0", [The conditional evaluates just the selected branch. For a fallback that returns another optional, C++23 `or_else` is the lazy alternative.]),
  ("Parse a whole token", "<print>  <charconv>  <expected>  <string_view>  <system_error>", "using Text = std::string_view;\nstd::expected<int, Text> parse(Text s) {\n    if (s.empty())\n        return std::unexpected(\"empty\");\n    int n{};\n    auto end = s.data() + s.size();\n    auto [p, ec] = std::from_chars(\n        s.data(), end, n);\n    if (ec != std::errc{} || p != end)\n        return std::unexpected(\"invalid\");\n    return n;\n}\n\nauto result = parse(\"42ms\");\nif (result) std::println(\"{}\", *result);\nelse std::println(\"{}\", result.error());", "invalid", [Two facts decide success. The error code confirms that a representable number was converted. The pointer confirms that no characters remain. A suffix can fail the second check even when the first succeeds.], "\"42ms\"", "\"0\"", "0", [Zero selects the success branch. The boolean test checks the result’s state, not the numeric payload. The error views borrow literals with static storage duration.]),
  ("Dispatch a typed event", "<print>  <variant>", "struct Add { int amount; };\nstruct Reset {};\nusing Event = std::variant<Add, Reset>;\nstruct Apply {\n    int& total;\n    void operator()(Add a) const {\n        total += a.amount;\n    }\n    void operator()(Reset) const {\n        total = 0;\n    }\n};\n\nint total{4};\nEvent event = Add{3};\nstd::visit(Apply{total}, event);\nstd::println(\"{}\", total);", "7", [The variant chooses an alternative at runtime. Overload resolution selects its matching call operator. The temporary visitor stores a reference, so the write reaches the caller’s integer even though the operator is const.], "event = Add{3}", "event = Reset{}", "0", [The other overload needs no payload. Adding an unrelated third alternative would require a viable call for that type too, even if this execution never selected it.]),
  ("Demand a constant result", "<print>", "constexpr int mode(int value) {\n    if consteval { return value * 2; }\n    else { return value; }\n}\nstatic_assert(mode(5) == 10);\n\nconstexpr int width = mode(5);\nint height = mode(5);\nstd::println(\"{} {}\", width, height);", "10 5", [The assertion and the constexpr initializer require constant evaluation. The ordinary local initializer does not. Even if an optimizer folds both calls, it must preserve this difference in behavior.], "int height", "constexpr int height", "10 10", [Now both initializers require constant expressions. Use `if consteval` to separate implementations when necessary; normally the two paths should agree on the result.]),
  ("Compare signed and unsigned", "<print>  <utility>", "int balance = -2;\nunsigned limit = 5;\nbool ok = std::cmp_less(balance, limit);\nstd::println(\"{}\", ok);", "true", [An int and an unsigned int do not share the same negative range. `cmp_less` compares their mathematical values. It is useful when signed input meets an unsigned count or container size.], "std::cmp_less(balance, limit)", "unsigned(balance) < limit", "false", [The explicit conversion produces a large unsigned value. A cast can silence a warning while changing the answer. Check representability with `std::in_range` before narrowing.]),
  ("Format a value for later", "<print>  <format>  <string>", "auto label = std::format(\n    \"id={:04} cost={:.2f}\", 7, 3.5);\nstd::println(\"[{}]\", label);", "[id=0007 cost=3.50]", [Use `format` for a string result and `println` for direct output. Width four is a minimum, not a limit. The floating-point precision counts digits after the decimal point in fixed notation.], "{:04}", "{:#x}", "[id=0x7 cost=3.50]", [The type stays int. The presentation changes to lowercase hexadecimal with a prefix. Replacement fields are checked against the argument types for this literal format string.]),
)
#let choices = (("Pass a parameter", "Pick the contract before the type.", ((3, "Work on a local value", "T value", "A copy from an ordinary lvalue. An rvalue may move. A copied pointer or view can still alias its target."), (9, "Inspect a larger object", "const T& value", "No copy for an existing T. The reference alone does not keep the caller’s storage alive."), (3, "Modify the caller’s object", "T& value", "A required writable alias. No reseating the reference inside the function."), (4, "Optional borrow", "const T* value", "Accept nullptr. Use T* instead if the pointee may be changed."), (31, "Read a character sequence", "std::string_view text", "Pass the view by value. Use its size; a slice need not end at a zero byte."), (27, "Edit consecutive elements", "std::span<T> items", "Borrow the range. Use span<const T> for a read-only element path."), (9, "Keep an owned string", "std::string name", "Move it into the destination. A const parameter would normally force copying instead."), (14, "Relay an argument", "T&& x  →  std::forward<T>(x)", "Requires a deduced forwarding reference. A fixed Widget&& accepts rvalues only."))), ("Return an answer", "Decide what must survive the call.", ((9, "Construct a fresh result", "return T{args...};", "Same-type prvalue: construct the result directly. No copy or move required since C++17."), (17, "Return a named local", "return result;", "NRVO is permitted, not guaranteed. An eligible local may move if elision does not happen. Avoid forcing a move with a cast."), (18, "Borrow a live field", "const T& get() const &;", "The receiver must outlive the borrow. Provide or delete the const-rvalue overload to handle temporaries deliberately."), (5, "Preserve the expression’s type", "decltype(auto)", "Parentheses around a member access can change a value return into a reference. Never return a reference to a local."), (33, "One value or none", "std::optional<T>", "Test engagement before dereferencing. A stored false or zero is still a success."), (34, "Explain a failure", "std::expected<T, E>", "Return the value or std::unexpected(error). Use expected<void, E> if success carries no data."), (35, "Several named outcomes", "std::variant<A, B>", "Each alternative can carry different fields. Use get_if for a probe, visit for dispatch."), (8, "Return two results together", "auto [it, added] = insert();", "Destructure a pair or aggregate. With auto the hidden object is a value; with auto& it aliases an existing object."))), ("Choose storage", "Start with the lifetime and the operations.", ((27, "Variable-length sequence", "std::vector<T>", "Contiguous except for the bool specialization. Amortized constant-time append. Growth can invalidate every borrow."), (21, "Fixed-length sequence", "std::array<T, N>", "The bound travels in the type. Copying the array copies all its elements."), (28, "Sorted unique keys", "std::map<K, V>", "Logarithmic lookup. Iteration follows key order. Insertion keeps existing element handles valid."), (28, "Hash lookup", "std::unordered_map<K, V>", "Average constant-time lookup, worst-case linear. Rehash invalidates iterators but preserves references to stored elements."), (31, "Owned text", "std::string", "Own the characters you must retain. Do not rely on an old string_view after a buffer-changing operation."), (32, "Exclusive dynamic ownership", "std::unique_ptr<T>", "Prefer a direct object when possible. Otherwise make_unique constructs one owner; move transfers it."), (32, "Shared lifetime", "std::shared_ptr<T>", "Copies share lifetime, not synchronized access to T. Pass a borrow if the callee does not share ownership."), (32, "Observe shared lifetime", "std::weak_ptr<T>", "Lock once and keep the resulting strong handle for the complete use. Weak edges can break ownership cycles."))), ("Query or change a map", "A failed read should not normally add a key.", ((28, "Test membership", "table.contains(key)", "Boolean only. If the value is needed, use find once instead."), (28, "Inspect a value if present", "auto it = table.find(key);", "Compare with table.end() before reading it->second. No insertion."), (28, "Require a present key", "table.at(key)", "Returns a reference. A missing key throws std::out_of_range."), (8, "Start a counter at zero", "++table[key];", "A missing integer is value-initialized and then incremented. The subscript can mutate the table."), (8, "Keep the first value", "table.try_emplace(key, args...);", "Construct the stored value only on a miss. Expressions producing the arguments still run on a hit."), (28, "Keep the last value", "table.insert_or_assign(key, value);", "Assign on a hit. A false insertion flag can accompany a successful replacement."), (28, "Remove and advance", "it = table.erase(it);", "Use the returned successor. The erased iterator must not be incremented again."), (8, "Visit without copying keys", "for (const auto& [k, v] : table)", "The stored pair has a const key. Use auto& to update mapped values in place."))), ("Choose a range operation", "Compare by what the expression returns.", ((11, "First matching position", "std::ranges::find(rows, id, &Row::id)", "An iterator for a borrowed input. Check against end. A temporary owning range can yield the dangling marker."), (13, "Count every match", "std::ranges::count_if(rows, pred)", "Visits the whole range. Use any_of if the question ends at the first match."), (29, "Erase matching elements", "std::erase_if(rows, pred)", "Changes the container. In contrast, a filter view leaves it intact."), (30, "Select without copying", "rows | std::views::filter(pred)", "Lazy traversal. A view over a named vector needs that vector to survive."), (30, "Keep or skip a prefix", "views::take(n) / views::drop(n)", "Take keeps up to n elements. Drop skips the first n; it does not select the last n."), (30, "Collect a snapshot", "range | std::ranges::to<std::vector>()", "C++23. Materialize elements now. A vector of views still borrows their backing data."), (29, "Preserve equal-key order", "std::ranges::stable_sort(rows, cmp)", "Ordinary sort need not preserve it. Use a strict comparator, never <=."), (27, "Represent a subrange", "data.subspan(offset, count)", "For a span, both bounds are preconditions. Offset plus count must fit the original extent."))), ("Spot the lifetime boundary", "These similar expressions have different guarantees.", ((6, "Count versus elements", "std::vector<int> v(3);", "Three zero integers. With braces, v{3} contains the single integer 3."), (27, "Capacity versus size", "v.reserve(n);", "Capacity is at least n after success. No new elements exist. Use resize to change the size."), (31, "Owning versus borrowed substring", "std::string_view{s}.substr(0, n)", "Borrows s. In contrast, s.substr(0, n) returns a new string when s is a string."), (12, "Deferred captures", "[x] versus [&x]", "A reference capture needs the original object. A copy of a raw pointer keeps only the address, not the pointee."), (14, "A named rvalue reference", "void consume(Widget&& x);", "The name x is an lvalue expression. A cast enables a move; it does not itself transfer anything."), (32, "After moving an owner", "auto q = std::move(p);", "A moved-from unique_ptr is empty. A moved-from string is valid but need not be empty."), (27, "Temporary source", "std::span<const int> view", "A const-element span can accept a temporary vector and then dangle. A mutable span<int> rejects that direct construction."), (34, "Error versus trailing text", "ec == std::errc{} && p == end", "The first condition checks conversion. The second checks complete consumption. Neither implies the other."))))
#let output(s) = block(width:100%,above:0pt,below:0pt,inset:(x:10pt,y:8pt),radius:5pt,
  fill:rgb("#203751"),grid(columns:(56pt,1fr),align:horizon,
    caps("Output",col:mint),text(font:mono,size:13pt,weight:610,fill:ivory,ligatures:false,s)))
#let tasks = (
  (3, "Change the stored value", "Update the last price through the alias. Keep printing the first price separately.", "auto& first = prices.___();", 58, "10 5", "auto& first = prices.back();", "The alias now denotes the 8. Adding two leaves the first slot at 5."),
  (4, "Advance a read cursor", "Read the next sample by indexing the current pointer before advancing it.", "int before = ___;", 58, "9 9", "int before = cursor[1];", "Pointer indexing is relative to the current address. Reading the next element does not advance the cursor."),
  (5, "Preserve an accessor’s result", "Make the writable reference return explicit in the function signature.", "___ price(Item& item) {\n    return (item.price);\n}", 58, "5 5", "int& price(Item& item) {\n    return (item.price);\n}", "An explicit reference return no longer depends on the special decltype rule for member access. The caller still needs a live Item."),
  (6, "Request a count or a list", "Create four zero integers with the vector’s count constructor.", "std::vector<int> bins___;", 59, "4 0 0", "std::vector<int> bins(4);", "Parentheses select the count overload. Four in braces would be a single element with value four."),
  (7, "Find a type-specific swap", "Use the standard swap customization point and still call the type-specific overload.", "___(a, b);", 61, "app\n2 1", "std::ranges::swap(a, b);", "The ranges customization point checks for an appropriate unqualified swap. A qualified call to std::swap would bypass this overload."),
  (8, "Update one entry per key", "Count both occurrences with a single prefix increment and a map subscript.", "for (auto word : {\"red\", \"red\"}) {\n    ___;\n}", 58, "2", "for (auto word : {\"red\", \"red\"}) {\n    ++counts[word];\n}", "Subscript access inserts a zero integer for a new key. The same expression increments both new and existing entries."),
  (9, "Read, mutate or retain", "Keep the part of the draft after its first character. Pass a string directly to rename.", "user.rename(___);", 58, "ai Mai", "user.rename(draft.substr(1));", "A string substring is an owning value. Its characters are independent of the later write to draft."),
  (10, "Store a plain callback", "Deduce the closure type and let the conversion to a function pointer happen at the call.", "___ twice = [](int x) {\n    return x * 2;\n};", 61, "14", "auto twice = [](int x) {\n    return x * 2;\n};", "The lambda has no captures, so the pointer parameter of apply can accept the closure. A captured factor would change that."),
  (11, "Select a search field", "Find the job with the largest projected key, without sorting.", "auto hit =\n    std::ranges::___(\n        jobs, {}, key);", 60, "9", "auto hit =\n    std::ranges::max_element(\n        jobs, {}, key);", "The maximum and the exact match happen to coincide. If the key 9 vanished, this version would still find a job in any nonempty range."),
  (12, "Freeze one input, share another", "Borrow used locals by default, except for an explicit copy of rate.", "auto bill = ___(int hours) {\n    total += rate * hours;\n};", 61, "10", "auto bill = [&, rate](int hours) {\n    total += rate * hours;\n};", "The explicit capture overrides the default. Rate remains 2 in the closure; total is the original accumulator."),
  (13, "Pass an operation directly", "Ask whether at least one reading qualifies. Stop at the first success.", "auto hits = std::ranges::___(\n    values, enough);", 60, "true", "auto hits = std::ranges::any_of(\n    values, enough);", "The first value meets the threshold. The answer is a boolean, not the number of matches."),
  (14, "Forward the caller’s category", "Offer the named variable as an rvalue at the first call too.", "relay(___);", 61, "R\nR", "relay(std::move(value));", "Forwarding preserves the rvalue category at both calls. The selected overload only prints; no resource is consumed."),
  (15, "Set just the fields you know", "Supply the host and port 8080 by name. Let secure take its default.", "Request r{.host = \"api\", ___};", 63, "api 8080 true", "Request r{.host = \"api\", .port = 8080};", "The designators follow declaration order. Omitting secure preserves its true initializer."),
  (16, "Choose a fallback at the member", "Call the explicit Retry constructor with 2 attempts, then deduce the variable’s type.", "auto urgent = ___;", 59, "3 2", "auto urgent = Retry{2};", "The explicit constructor is selected by direct list initialization. The same-type prvalue initializes urgent directly."),
  (17, "Let members decide copying", "Make copies of Task share the pointed-to integer by changing only the member type.", "___ id;", 59, "true true", "std::shared_ptr<int> id;", "The generated copy constructor can now copy the handle. This changes the meaning of a copy: two tasks could modify the same integer."),
  (18, "Borrow from a name, own a temporary", "Call get on a temporary Label containing “box” rather than on tag.", "const auto& saved = ___;", 58, "box", "const auto& saved = Label{\"box\"}.get();", "The rvalue overload returns a string by value. The local const reference extends the lifetime of that result, not of the Label."),
  (19, "Follow dispatch through a base", "Invoke the base implementation directly without making a sliced copy.", "return 4 * ___;", 61, "4", "return 4 * plan.Base::rate();", "Explicit qualification suppresses virtual dispatch at this call site. The underlying object is still a Rush."),
  (20, "Make field order visible", "Copy the first version into next at its declaration so the two versions compare equal.", "Version next ___;", 63, "false true", "Version next = first;", "Copy initialization copies both fields. Neither version precedes the other and the generated equality comparison succeeds."),
  (21, "Carry a size in the type", "Use the array member for the final element. Keep the nonempty bound check.", "return ___;", 62, "9", "return a.back();", "The member selects the final element without spelling the index. It still requires a nonempty array."),
  (22, "Recognize a pointer type", "Strip both the reference and the top-level const from a reference to a const pointer.", "using P = int* const&;\nstd::println(\"{} {}\", pointer<P>,\n    pointer<std::___<P>>);", 62, "false true", "using P = int* const&;\nstd::println(\"{} {}\", pointer<P>,\n    pointer<std::remove_cvref_t<P>>);", "First remove the reference, then the pointer’s top-level const. Neither operation strips const from a pointee."),
  (23, "Decode a dependent member call", "Use the C++23 alias context in which the dependent type needs no explicit typename.", "using V = ___;", 62, "1", "using V = S::value_type;", "In this type-only context the dependent qualified name is assumed to name a type. The separate template disambiguator on read still matters."),
  (24, "Order constrained overloads", "Explicitly select int for the final call so the signed overload accepts the floating argument.", "std::println(\"{} {} {}\", rank(7),\n             rank(7u), rank___(7.0));", 62, "2 1 2", "std::println(\"{} {} {}\", rank(7),\n             rank(7u), rank<int>(7.0));", "The template argument is fixed before conversion. All three templates can accept int, and the signed constraint wins."),
  (25, "Detect an optional operation", "Require size() to return exactly int rather than just any integral type.", "{ x.size() } -> std::___;", 62, "1 1", "{ x.size() } -> std::same_as<int>;", "The array’s size type is unsigned. Its size operation exists but fails this stricter return-type requirement."),
  (26, "Fold one check per argument", "Allow zero in the fold while retaining the all-elements condition.", "return ((values ___ 0) && ...);", 62, "true true", "return ((values >= 0) && ...);", "Every comparison now succeeds. The identity of an empty logical AND fold remains true."),
  (27, "Mutate a contiguous slice", "Silence the first three samples using a span member with a runtime count.", "clear(___);", 59, "0 0 0 6", "clear(all.first(3));", "The starting position is fixed at zero. The count is three, so the fourth element is untouched."),
  (28, "Distinguish a miss from zero", "Insert a default milk entry before the existing lookup by using the map subscript.", "___;", 60, "0\nkeys 2", "stock[\"milk\"];", "The lookup now succeeds because the prior expression changed the map. The mapped integer was value-initialized to zero."),
  (29, "Remove a category of values", "Replace the predicate and erase call with removal of the specific value −1.", "auto removed = ___;", 60, "removed 1\n-2 0 4", "auto removed = std::erase(readings, -1);", "Equality with one sentinel differs from a predicate over all negative readings. The −2 survives."),
  (30, "Materialize a lazy pipeline", "Keep a lazy view of just the first qualifying cost. Do not collect a vector.", "auto saved = paid | ___;", 60, "8", "auto saved = paid | v::take(1);", "The adaptor still borrows the source. The first selected element is 8 by the time it is read."),
  (31, "Take a name before a colon", "Borrow the suffix beginning at index four. Omit the count.", "auto name = ___;", 59, "7", "auto name = line.substr(4);", "The first four characters are outside the slice. Replacing the first character has no effect on this view."),
  (32, "Transfer one owner", "Construct the destination handle in place by moving the existing one.", "queue.___(std::move(draft));", 59, "true 7", "queue.emplace_back(std::move(draft));", "In both versions the argument is already a complete unique pointer. Emplacement does not eliminate the move from draft."),
  (33, "Delay the fallback", "Run load only on a miss. Return another optional from the fallback.", "int value = *cached.___([&] {\n    return std::optional{load()};\n});", 60, "0 0", "int value = *cached.or_else([&] {\n    return std::optional{load()};\n});", "Both paths produce an engaged optional here, so dereferencing the result is safe. The lambda body runs only on absence."),
  (34, "Parse a whole token", "Parse 42 and increment only the success value with an ordinary integer-returning lambda.", "auto result = parse(\"42\").___(\n    [](int n) { return n + 1; });", 63, "43", "auto result = parse(\"42\").transform(\n    [](int n) { return n + 1; });", "Transform wraps the returned integer as a success. A failed parse would pass its original error through unchanged."),
  (35, "Dispatch a typed event", "Handle only Add by probing the variant with a pointer. Leave Reset untouched.", "if (auto p = std::___(&event))\n    total += p->amount;", 61, "7", "if (auto p = std::get_if<Add>(&event))\n    total += p->amount;", "This produces the same sum for Add, but the probe silently skips other alternatives. It does not enforce exhaustive handling."),
  (36, "Demand a constant result", "Make both local initializations ordinary evaluations by removing the constant requirement on width.", "___ width = mode(5);", 63, "5 5", "int width = mode(5);", "The assertion is still evaluated at compile time. Neither local variable now requires the constant-evaluation branch."),
  (37, "Compare signed and unsigned", "Guard the comparison by first testing whether balance is representable as unsigned.", "bool ok = std::___(balance)\n    && unsigned(balance) < limit;", 63, "false", "bool ok = std::in_range<unsigned>(balance)\n    && unsigned(balance) < limit;", "The negative value is outside the destination domain. Short-circuit evaluation skips the conversion. This policy differs from comparing mathematical values."),
  (38, "Format a value for later", "Format the id in lowercase hexadecimal, with prefix and zeros to a total width of six.", "auto label = std::format(\n    \"id=___ cost={:.2f}\", 7, 3.5);", 63, "[id=0x0007 cost=3.50]", "auto label = std::format(\n    \"id={:#06x} cost={:.2f}\", 7, 3.5);", "The prefix consumes two positions. The remaining four hold three leading zeros and the digit 7. Width is a minimum."),
)
#let paths = (("Read or modify data", (1, 2, 3, 6, 7, 16)), ("Own and transfer values", (4, 14, 15, 25, 29, 30)), ("Query a collection", (9, 11, 26, 27, 28, 31)), ("Call and dispatch", (5, 8, 10, 12, 17, 33)), ("Constrain generic code", (19, 20, 21, 22, 23, 24)), ("Represent a result", (13, 18, 32, 34, 35, 36)))
#let transfer(n) = {
  let (p,topic,goal,prompt,key,target,answer,note)=tasks.at(n)
  v(16pt)
  block(width:294pt,above:0pt,below:0pt,fill:soft.at(1),radius:6pt,inset:9pt,{
    grid(columns:(1fr,auto),align:horizon,caps("Write it · "+pad(n+1),col:tones.at(1)),go(key,digits("Answer · "+str(key)+" ↗",col:tones.at(1))))
    v(7pt)
    text(size:12.8pt,goal)
    v(7pt)
    set par(leading:4.5pt)
    text(size:12.1pt,font:mono,fill:ink,weight:600,ligatures:false,prompt)
    v(7pt)
    grid(columns:(50pt,1fr),align:horizon,caps("Target",col:muted),digits(target,col:teal))
  })
}
#let index-routes() = {
  v(12pt)
  caps("Find by intent  /  six paths",col:teal)
  v(6pt)
  grid(columns:(1fr,1fr),gutter:5pt,..paths.enumerate().map(((j,pair))=>go(58+j,
    block(width:100%,above:0pt,below:0pt,inset:7pt,radius:5pt,fill:nightbg,
      grid(columns:(1fr,16pt),column-gutter:5pt,align:horizon,text(fill:ivory,size:12.2pt,weight:680,pair.first()),digits(str(j+58),col:mint))))))
}

#let practice(n) = {
  let (name,includes,source,result,rule,old,new,other,why)=runs.at(n)
  v(12pt)
  text(size:15.4pt,weight:720,fill:teal,name)
  v(6pt)
  text(size:11.7pt,font:mono,fill:muted,includes)
  v(9pt)
  codebox(source)
  v(3pt)
  output(result)
  v(9pt)
  rule
  v(14pt)
  grid(columns:(1fr,auto),align:horizon,caps("One change",col:teal),go(39,digits("Decisions ↗",col:teal)))
  v(7pt)
  block(width:100%,above:0pt,below:0pt,inset:10pt,radius:6pt,fill:nightbg,{
    let token(s) = text(font:mono,fill:ivory,ligatures:false,size:12.6pt,s)
    grid(columns:(15pt,1fr),row-gutter:6pt,align:horizon,
      digits("−",col:honey),token(old),digits("+",col:mint),token(new))
  })
  v(3pt)
  output(other)
  v(9pt)
  why
  transfer(n)
  v(17pt)
  line(length:100%,stroke:.65pt+hair)
  v(12pt)
  grid(columns:(1fr,auto),align:horizon,caps("Related forms",col:teal),go(n+3,digits("↑ Example",col:teal)))
}

#flag(teal)#h(6pt)#caps("C++23  /  Edition 15",col:teal)#h(1fr)#digits("180 forms",col:muted)
#v(13pt)
#heading(level:1,title("Write modern C++",size:29pt))
#v(9pt)
#grid(columns:(1fr,)*4,gutter:5pt,index-key("&  &&",3),index-key(".*  ->*",11),index-key("Write",45),index-key("Symbols",2))
#v(9pt)
#grid(columns:(1fr,1fr),column-gutter:6pt,row-gutter:4pt,
  ..choices.enumerate().map(((i,t))=>go(39+i,block(width:100%,fill:soft.at(calc.rem(i,4)),radius:4pt,inset:6pt,
    grid(columns:(1fr,auto),align:horizon,text(size:11.6pt,weight:690,t.first()),digits(str(39+i),size:11.6pt,col:teal))))))
#v(6pt)
#go(45,block(width:100%,radius:5pt,fill:nightbg,inset:8pt,[#text(fill:ivory,weight:700)[Write the function]#h(1fr)#digits("12 exercises → 45",col:mint)]))
#index-routes()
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
  practice(p - 3)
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
#for (i,section) in choices.enumerate() {
  let (name,brief,rows)=section
  let col=tones.at(calc.rem(i,4))
  pagebreak()
  context assert(here().page()==39+i)
  go(1,[#flag(col)#h(6pt)#caps("Choose a spelling",col:col)])
  h(1fr)
  digits(pad(i+1)+" / 06",col:col)
  v(13pt)
  context {
    let k=calc.min(1,(cw - 2pt)/measure(title(name)).width)
    heading(level:1,title(name,size:k*26.5pt))
  }
  v(10pt)
  text(size:13.3pt,brief)
  v(11pt)
  for (p,task,form,reason) in rows {
    go(p,block(width:100%,inset:(y:9pt),above:0pt,below:0pt,stroke:(top:.55pt+hair),{
      grid(columns:(1fr,auto),align:horizon,text(weight:710,size:13.65pt,task),digits(pad(p)+" ↗",col:col))
      v(6pt)
      block(width:100%,inset:7pt,radius:5pt,fill:soft.at(calc.rem(i,4)),above:0pt,below:0pt,
        text(font:mono,size:12.8pt,weight:600,fill:col,ligatures:false,form))
      v(6pt)
      text(size:12.9pt,reason)
    }))
  }
  v(9pt)
  grid(columns:(1fr,)*6,gutter:4pt,..range(6).map(j=>index-key(pad(j+1),39+j)))
}

#let labs = (
  ("Strip one prefix", [Return the part after a leading `id=`. Leave any other input alone. Strip at most once. Borrow the caller’s text.], "<print>  <string_view>", "using Text = std::string_view;\nText strip(Text token) {\n    constexpr Text prefix{\"id=\"};\n    if (token.starts_with(prefix))\n        token.remove_prefix(\n            prefix.size());\n    return token;\n}\n\nstd::println(\"{}\", strip(\"grid=7\"));", "grid=7", [Choose the test that establishes the location you are about to remove. Passing the view by value gives the function a private cursor. Removing the prefix moves that cursor, leaving the original characters untouched.], "starts_with", "contains", "d=7", [`contains` finds `id=` inside `grid=7`. The removal still starts at offset zero, so it drops `gri`. A test using only valid prefixes cannot tell the predicates apart.], (("strip(\"grid=7\")", "grid=7", "d=7"), ("strip(\"id=7\")", "7", "7"), ("strip(\"id=id=4\")", "id=4", "id=4"), ("strip(\"x\")", "x", "x")), 31),
  ("Reject a partial number", [Accept a nonempty, unsigned decimal token in the range 0 through 65535. No signs, spaces or suffixes.], "<print>  <charconv>  <cstdint>  <string_view>  <system_error>", "bool valid(std::string_view text) {\n    if (text.empty()) return false;\n    std::uint16_t n{};\n    auto end = text.data() + text.size();\n    auto [p, ec] = std::from_chars(\n        text.data(), end, n);\n    return ec == std::errc{} && p == end;\n}\n\nstd::println(\"{}\", valid(\"65536\"));", "false", [Here the destination type enforces the upper bound. A conversion can recognize every digit without being able to store the number. Check the status even if the pointer reached the end.], "ec == std::errc{} && p == end", "p == end", "true", [The shorter test rejects trailing junk but accepts overflow. Conversely, testing only the status would accept the prefix of `12ms`. Each condition catches a different mistake.], (("valid(\"65536\")", "false", "true"), ("valid(\"65535\")", "true", "true"), ("valid(\"12ms\")", "false", "false"), ("valid(\"-1\")", "false", "false")), 34),
  ("Measure a bounded write", [Write as much of a decimal id as fits in four characters. Return the length needed for the full representation, even if it was truncated.], "<print>  <format>  <cstddef>", "std::size_t needed(unsigned id) {\n    char buf[4];\n    auto r = std::format_to_n(\n        buf, 4, \"{}\", id);\n    return r.size;\n}\n\nstd::println(\"{}\", needed(12345));", "5", [`size` reports the length the unbounded formatting operation would have produced. `out` points just past the characters actually written. Neither result implies a zero terminator.], "return r.size;", "return r.out - buf;", "4", [The difference of the two pointers measures the stored prefix. On an exact fit the two quantities agree. Test one character beyond capacity before using this result to size a retry.], (("needed(12345)", "5", "4"), ("needed(9999)", "4", "4"), ("needed(42)", "2", "2"), ("needed(0)", "1", "1")), 38),
  ("Remove only the final extension", [Return just the filename without its final extension. Preserve earlier dots and a leading dot on a file such as `.env`.], "<print>  <filesystem>  <string>", "namespace fs = std::filesystem;\nstd::string base(const fs::path& path) {\n    return path.stem().string();\n}\n\nstd::println(\"{}\", base(\"logs/a.tar.gz\"));", "a.tar", [Use a path operation for a path rule. The stem considers the last component, so dots in a directory name are irrelevant. This is lexical: the file need not exist.], "path.stem()", "path.filename()", "a.tar.gz", [`filename` also drops the directories but keeps the last extension. For a path that should retain its directory, copy the path and use `replace_extension()` instead.], (("base(\"logs/a.tar.gz\")", "a.tar", "a.tar.gz"), ("base(\".env\")", ".env", ".env"), ("base(\"v1.2/Makefile\")", "Makefile", "Makefile"), ("base(\"src/app.cpp\")", "app", "app.cpp")), 31),
  ("Count duplicate keys", [Given sorted ids, count all occurrences of the key. Avoid scanning the full vector.], "<print>  <algorithm>  <vector>  <cstddef>", "using Ids = std::vector<int>;\nstd::size_t count(const Ids& ids, int k) {\n    auto run =\n        std::ranges::equal_range(ids, k);\n    return run.size();\n}\n\nstd::println(\"{}\",\n    count({2, 5, 5, 9}, 5));", "2", [Equal keys form a contiguous run under the ordering used for sorting. `equal_range` locates both ends in logarithmically many comparisons. For vector iterators, measuring the returned interval is constant time.], "return run.size();", "return ids.end() - run.begin();", "3", [Subtracting the lower bound from the container’s end counts every larger id too. Even a missing key can appear to have matches if its insertion point is inside the table.], (("count({2, 5, 5, 9}, 5)", "2", "3"), ("count({2, 5, 5}, 5)", "2", "2"), ("count({2, 5}, 8)", "0", "0"), ("count({2, 5}, 4)", "0", "1")), 11),
  ("Count distinct values", [Count the different ids in an unsorted batch. Preserve the caller’s vector. The local copy may be reordered.], "<print>  <algorithm>  <cstddef>  <vector>", "std::size_t distinct(std::vector<int> v) {\n    std::ranges::sort(v);\n    auto tail = std::ranges::unique(v);\n    v.erase(tail.begin(), tail.end());\n    return v.size();\n}\n\nstd::println(\"{}\",\n    distinct({7, 2, 7, 9}));", "3", [Sort to bring equivalent elements together. `unique` compacts adjacent runs and returns the unused tail. `erase` changes the vector’s size. Passing by value lets the function rearrange its own copy.], "std::ranges::sort(v);", "", "4", [Without sorting, only consecutive repeats collapse. The second input still passes. If only the count is needed, the logical end also gives the answer without erasing the tail.], (("distinct({7, 2, 7, 9})", "3", "4"), ("distinct({2, 2, 7})", "2", "2"), ("distinct({})", "0", "0"), ("distinct({9, 3, 9, 3})", "2", "4")), 29),
  ("Refuse a short range", [Compute the sum of pairwise products for small integers. Reject different lengths. Two empty ranges produce a successful zero.], "<print>  <span>  <ranges>  <optional>  <array>", "using Part = std::span<const int>;\nusing Pair = std::array<int, 2>;\nstd::optional<int> dot(Part a, Part b) {\n    if (a.size() != b.size()) return {};\n    int sum{};\n    for (auto [x, y] :\n         std::views::zip(a, b))\n        sum += x * y;\n    return sum;\n}\nint score(Part a, Part b) {\n    return dot(a,b).value_or(-1);\n}\n\nstd::println(\"{}\",\n    score(Pair{2,3}, std::array{5}));", "-1", [The two input spans borrow their arrays for the call. Zip stops at the shorter input. Equal lengths are an application requirement, so check them before traversal. The display helper uses −1 only for these nonnegative test results.], "if (a.size() != b.size()) return {};", "", "10", [The shortened program silently computes a prefix. A legitimate zero and an absent result remain distinct in the optional. In general, a dot product may itself equal −1, so keep the optional in an API.], (("score(Pair{2,3}, std::array{5})", "-1", "10"), ("score(std::array{2}, std::array{4})", "8", "8"), ("score({}, {})", "0", "0"), ("score({}, std::array{7})", "-1", "0")), 30),
  ("Preserve fractional sums", [Sum a sequence of fractional amounts. Return zero for empty input. Preserve fractions at every intermediate addition.], "<print>  <numeric>  <initializer_list>", "using Values =\n    std::initializer_list<double>;\ndouble sum(Values amounts) {\n    return std::accumulate(\n        amounts.begin(), amounts.end(),\n        0.0);\n}\n\nstd::println(\"{}\", sum({0.5, 1.5, 2.0}));", "4", [`accumulate` uses the seed’s type for its running total. The double seed retains the halves. The return type of the surrounding function does not participate in deduction for the call.], "0.0);", "0);", "3", [With an integer seed, each addition is converted back to int. The running totals are 0, 1 and 3. The final conversion to double cannot restore discarded fractions.], (("sum({0.5, 1.5, 2.0})", "4", "3"), ("sum({1.0, 2.0})", "3", "3"), ("sum({0.25, 0.75})", "1", "0"), ("sum({})", "0", "0")), 37),
  ("Observe without keeping alive", [Make a deferred operation that returns the current counter or −1 if its owner is gone. Storing the operation must not prolong the counter’s lifetime.], "<print>  <memory>  <functional>", "using Owner = std::shared_ptr<int>;\nstd::function<int()> watch(Owner p) {\n    return [w = std::weak_ptr{p}] {\n        if (auto live = w.lock())\n            return *live;\n        return -1;\n    };\n}\nint fire(int start, bool close) {\n    auto p = std::make_shared<int>(start);\n    auto read = watch(p);\n    ++*p;\n    if (close) p.reset();\n    return read();\n}\n\nstd::println(\"{}\", fire(7, true));", "-1", [Capture a weak handle by value. `lock` tests liveness and acquires ownership in one operation. Its temporary strong handle protects the read during the call. The function never saves the address of the local parameter.], "[w = std::weak_ptr{p}]", "[w = std::weak_ptr{p}, p]", "8", [Adding a strong capture keeps the same ownership group alive even after reset. The weak lock now succeeds. This is how storing a callback on its own target can create an ownership cycle.], (("fire(7, true)", "-1", "8"), ("fire(7, false)", "8", "8"), ("fire(0, true)", "-1", "1"), ("fire(20, false)", "21", "21")), 32),
  ("Release on a failed operation", [Count live reservations. One scope adds one reservation. Restore the incoming count on normal exit and after a caught exception.], "<print>  <stdexcept>", "struct Slot {\n    int& live;\n    explicit Slot(int& n) : live(n) {\n        ++live;\n    }\n    Slot(const Slot&) = delete;\n    ~Slot() { --live; }\n};\nint run(int live, bool fail) {\n    try {\n        Slot held{live};\n        if (fail)\n            throw std::runtime_error(\n                \"io\");\n    } catch (const std::runtime_error&) {\n        return live;\n    }\n    return live;\n}\n\nstd::println(\"{}\", run(0, true));", "0", [The local is fully constructed before the throw. Unwinding destroys it before entering the handler. On the ordinary path it dies at the end of the try block. A single destructor covers both paths.], "~Slot() { --live; }", "~Slot() = default;", "1", [A defaulted destructor destroys members and bases but knows nothing about this external count. Each test should preserve any earlier reservations. Prefer an existing RAII owner when it already models the resource.], (("run(0, true)", "0", "1"), ("run(0, false)", "0", "1"), ("run(3, true)", "3", "4"), ("run(9, false)", "9", "10")), 17),
  ("Keep one synchronization point", [Two workers contribute small amounts to one shared integer. Serialize the updates and return the combined result after both finish.], "<print>  <thread>  <mutex>", "int collect(int a, int b) {\n    int total{};\n    std::mutex gate;\n    auto add = [&](int n) {\n        std::lock_guard lock{gate};\n        total += n;\n    };\n    {\n        std::jthread left{add, a};\n        std::jthread right{add, b};\n    }\n    return total;\n}\n\nstd::println(\"{}\", collect(3, 7));", "10", [The mutex protects each complete read–modify–write. The worker objects leave scope before the return expression reads total. Joining waits for completion but cannot substitute for synchronization between the writers.], "auto add = [&](int n)", "auto add = [=, &gate](int n) mutable", "0", [With mutable value captures, each worker updates its own integer. The lock still works, but the caller’s result stays zero. This is a defined, deterministic error. Removing the lock from the shared version would instead permit a data race.], (("collect(3, 7)", "10", "0"), ("collect(0, 0)", "0", "0"), ("collect(-4, 9)", "5", "0"), ("collect(5, -5)", "0", "0")), 12),
  ("Allocate ticket numbers", [An atomic counter holds the next available ticket. Return the old value on each claim. The caller makes two claims and prints the second.], "<print>  <atomic>", "using Counter = std::atomic<unsigned>;\nunsigned claim(Counter& next) {\n    return next.fetch_add(\n        1, std::memory_order_relaxed);\n}\nunsigned second(unsigned start) {\n    Counter next{start};\n    claim(next);\n    return claim(next);\n}\n\nstd::println(\"{}\", second(7));", "8", [`fetch_add` is one atomic read–modify–write and returns the old value. Relaxed ordering is sufficient for this counter alone. Use a shared counter across callers and account for wraparound in a long-lived allocator.], "1, std::memory_order_relaxed);", "1, std::memory_order_relaxed) + 1;", "9", [Adding one to the returned value switches to the new count. A load followed by a separate store would be worse: concurrent callers could both get the same ticket. This counter does not publish any other data.], (("second(7)", "8", "9"), ("second(0)", "1", "2"), ("second(10)", "11", "12"), ("second(99)", "100", "101")), 37),
)
#let capstone-index() = {
  pagebreak()
  context assert(here().page()==45)
  flag(teal)
  h(6pt)
  caps("12 exercises  /  48 cases",col:teal)
  v(11pt)
  heading(level:1,title("Write the function"))
  v(9pt)
  [Use the signature in `work.cpp`. Replace the `#error` line. The four calls below it check your code. A passing run is silent.]
  for (j,group) in labs.chunks(4).enumerate() {
    v(15pt)
    caps(("Text & paths","Searching & reduction","Lifetime & concurrency").at(j),col:tones.at(j))
    v(6pt)
    for (k,lab) in group.enumerate() {
      let p=46+j*4+k
      go(p,block(width:100%,above:0pt,below:0pt,stroke:(top:.55pt+hair),inset:(y:8pt),[
        #grid(columns:(1fr,24pt),align:horizon,text(size:13.6pt,weight:700,lab.first()),digits(str(p),col:tones.at(j)))
        #v(5pt)
        #text(size:12.7pt,lab.at(1))
        #v(6pt)
        #digits(str(p - 9)+"/work.cpp",col:tones.at(j),size:11.8pt)
      ]))
    }
  }
}

#capstone-index()
#for (j,lab) in labs.enumerate() {
  let (name,goal,headers,sample,answer,logic,old,new,other,why,cases,related) = lab
  pagebreak()
  context assert(here().page()==46+j)
  let col=tones.at(calc.rem(calc.floor(j/4),4))
  grid(columns:(1fr,auto),align:horizon,go(45,[#flag(col)#h(5pt)#caps("Write it  /  "+pad(j+1),col:col)]),
    go(related,digits("Rule · "+pad(related)+" ↗",col:col)))
  v(11pt)
  context {
    let k=calc.min(1,(cw - 2pt)/measure(title(name)).width)
    heading(level:1,title(name,size:k*26.5pt))
  }
  v(9pt)
  goal
  v(10pt)
  text(size:11.8pt,font:mono,fill:muted,headers)
  v(7pt)
  codebox(sample)
  v(3pt)
  output(answer)
  v(9pt)
  logic
  v(15pt)
  caps("One change",col:col)
  v(7pt)
  block(width:100%,above:0pt,below:0pt,inset:10pt,radius:6pt,fill:nightbg,{
    let token(s)=text(font:mono,fill:ivory,ligatures:false,size:12.6pt,s)
    grid(columns:(15pt,1fr),row-gutter:6pt,align:horizon,
      digits("−",col:honey),token(old),digits("+",col:mint),token(if new=="" {"Remove this line."} else {new}))
  })
  v(3pt)
  output(other)
  v(9pt)
  why
  v(16pt)
  let line(a,b,c) = grid(columns:(1fr,47pt,44pt),column-gutter:3pt,align:horizon,a,align(end,b),align(end,c))
  line(caps("Test call"),caps("Target"),caps("Edit"))
  v(6pt)
  for (call,before,after) in cases {
    block(width:100%,above:0pt,below:0pt,inset:(y:7pt),stroke:(top:.55pt+hair),{
      line(digits(call,col:ink,size:11.8pt),digits(before,col:teal,size:11.8pt),digits(after,col:if after==before {muted} else {tones.last()},size:11.8pt))
    })
  }
  v(12pt)
  grid(columns:(1fr,auto),go(45,digits("All exercises ↑",col:teal)),go(if j==11 {45} else {47+j},digits(if j==11 {"Index ↗"} else {"Next exercise →"},col:teal)))
}

#for (i,route) in paths.enumerate() {
  let (heading-text,order)=route
  let col=tones.at(calc.rem(i,4))
  pagebreak()
  context assert(here().page()==58+i)
  grid(columns:(1fr,auto),align:horizon,go(1,caps("Find by intent",col:col)),digits(pad(i+1)+" / 06",col:muted))
  v(12pt)
  context {
    let k=calc.min(1,(cw - 2pt)/measure(title(heading-text)).width)
    heading(level:1,title(heading-text,size:k*26.5pt))
  }
  v(9pt)
  text(size:12.8pt)[Tap any answer to open the program it changes.]
  v(13pt)
  for id in order {
    let (p,topic,goal,prompt,key,target,answer,note)=tasks.at(id - 1)
    go(p,block(width:100%,above:0pt,below:15pt,{
      grid(columns:(1fr,auto),align:horizon,text(size:13.6pt,weight:725,topic),digits(pad(p)+" ↗",col:col))
      v(6pt)
      text(size:12.8pt,goal)
      v(8pt)
      codebox(answer)
      v(3pt)
      output(target)
      v(8pt)
      text(size:12.8pt,note)
    }))
  }
  grid(columns:(1fr,)*6,gutter:4pt,..range(6).map(j=>index-key(pad(j+1),58+j)))
}


#context assert(counter(page).final().first()==page-count)
