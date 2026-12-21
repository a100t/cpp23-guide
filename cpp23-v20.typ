// Modern C++23 · Typst 0.15.1 · Ubuntu Sans + Ubuntu Mono
#set document(title:"Modern C++23 · Edition 20",date:none)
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

#let topics = (
  (1, "Construct a sequence", "{} vs ()", "<print>  <vector>", "", "std::vector<int> bins(3, 7);\nstd::println(\"{} {} {}\", bins.size(),\n             bins.front(), bins.back());", "3 7 7",
    (("std::vector<int> bins(3, 7);", [Parentheses select the count-and-value constructor: three elements, each 7. Braces prefer the viable `std::initializer_list` constructor and store just 3 and 7.]),
    ("bins.front(), bins.back()", [Read the first and last elements. Both require a nonempty vector. The last element alone would hide the change of constructor.])),
    [Use braces for element lists and to reject narrowing. Use parentheses when the arguments describe how to construct the object. `T x();` declares a function; `T x{};` creates an object.], 19),
  (2, "Bind a value or an alias", "auto&", "<print>  <vector>", "", "std::vector<int> prices{5, 8};\nauto& first = prices.front();\nfirst += 2;\nstd::println(\"{} {}\", first, prices[0]);", "7 7",
    (("auto& first = prices.front();", [The call returns `int&`. Keep the ampersand to bind a second name to the stored integer. Dropping it makes an independent int here.]),
    ("first += 2;", [The write reaches the first slot. With `auto first` the print would show `7 5`: same arithmetic, different destination.])),
    [Read `const auto&` as a read-only borrow. Plain `auto` drops a reference and top-level const during ordinary deduction. A copied pointer, span or proxy can still reach shared storage.], 20),
  (3, "Return two results", "pair · bindings", "<print>  <string>  <string_view>\n<utility>", "using Names = std::pair<\n    std::string, std::string>;\n\nNames split(std::string_view path) {\n    auto cut = path.rfind('/');\n    if (cut == path.npos)\n        return {\"\", std::string{path}};\n    return {\n        std::string{path.substr(0, cut)},\n        std::string{path.substr(cut + 1)}\n    };\n}", "auto [dir, file] = split(\"src/main.cpp\");\nstd::println(\"{} | {}\", dir, file);", "src | main.cpp",
    (("return {\"\", std::string{path}};", [The declared pair type supplies the meaning of the braces. No output parameters are needed. Both strings own their characters.]),
    ("auto [dir, file] = split(\"src/main.cpp\");", [The structured binding holds the returned pair and names its members in order. A reference binding to an existing pair would instead let writes reach that pair.])),
    [Use a pair when the two positions are obvious locally. For a public result with easily confused fields, name them in a struct. This split shows simple delimiter logic; see the path operations for filenames.], 31),
  (4, "Pass and keep a value", "T · T& · const T&", "<print>  <string>  <utility>", "struct User { std::string name; };\n\nbool named(const User& user) {\n    return !user.name.empty();\n}\nvoid rename(User& user, std::string name)\n{\n    user.name = std::move(name);\n}", "User editor{};\nstd::string draft{\"Ada\"};\nrename(editor, draft);\ndraft[0] = 'I';\nstd::println(\"{} {} {}\", named(editor),\n             editor.name, draft);", "true Ada Ida",
    (("bool named(const User& user)", [Inspect an existing user without copying its string. The const qualification restricts this access path. `User&` in rename permits writing through it.]),
    ("user.name = std::move(name);", [Here `name` is a sink parameter: the function keeps its value. Passing the lvalue `draft` copies it into the parameter. Move assignment then transfers the contents to the member.])),
    [Take small independent values by value. Taking a string by value is useful when you always keep it. For a read-only sequence of characters, a `string_view` usually expresses less than a reference to a specific string type.], 15),
  (5, "Resolve an overload", "conversions", "<print>  <string_view>", "void show(bool enabled) {\n    std::println(\"flag {}\", enabled);\n}\nvoid show(std::string_view text) {\n    std::println(\"text {}\", text);\n}", "show(\"offline\");", "flag true",
    (("show(\"offline\");", [The literal is an array of characters. It can decay to a non-null pointer and convert to bool. Neither conversion inspects the word.]),
    ("void show(std::string_view text)", [This overload needs a converting constructor. The standard conversion sequence to bool ranks ahead of that user-defined conversion.])),
    [Spell `show(std::string_view{"offline"})` to request the text overload. Overload resolution considers the arguments, not the result type the caller hopes to get. An exact match beats a promotion, which beats an ordinary conversion.], 9),
  (6, "Return an object directly", "prvalue · NRVO", "<print>", "struct Ticket {\n    int id;\n    explicit Ticket(int n) : id(n) {}\n    Ticket(const Ticket&) = delete;\n    Ticket(Ticket&&) = delete;\n};\n\nTicket issue() {\n    return Ticket{42};\n}", "auto t = issue();\nstd::println(\"{}\", t.id);", "42",
    (("Ticket(const Ticket&) = delete;", [The type cannot be copied. The next declaration forbids moving too. An explicit integer constructor is still available.]),
    ("return Ticket{42};", [A same-type prvalue initializes the result directly. No copy or move operation is required, even when optimizations are off.])),
    [For `Ticket t{42}; return t;`, named return value optimization is optional. That spelling requires a viable fallback and fails here. For ordinary movable locals, return the name directly. Adding `std::move` prevents NRVO.], 73),
  (7, "Initialize a record", "designators", "<print>  <string_view>", "struct Request {\n    std::string_view host;\n    int port{443};\n    bool secure{true};\n};", "Request r{.host = \"api\", .secure = false};\nstd::println(\"{} {} {}\", r.host,\n             r.port, r.secure);", "api 443 false",
    (("int port{443};", [A default member initializer supplies the field when the aggregate initializer omits it. A member explicitly initialized at the call site takes its supplied value instead.]),
    ("Request r{.host = \"api\", .secure = false};", [Name just the fields being changed. Designators must follow declaration order. Do not mix positional and named entries in one list.])),
    [Use an aggregate for independently meaningful fields. Here switching off security leaves the port at 443. If a combination must be rejected or normalized, put that work in a constructor or a factory.], 9),
  (8, "Name a finite set", "enum class", "<print>  <string_view>  <utility>", "enum class Code : unsigned {\n    ok = 200, missing = 404\n};\nstd::string_view describe(Code s) {\n    using enum Code;\n    switch (s) {\n    case ok:      return \"ok\";\n    case missing: return \"absent\";\n    }\n    return \"unknown\";\n}", "auto s = Code::missing;\nauto code = std::to_underlying(s);\nstd::println(\"{} {}\",\n    code, describe(s));", "404 absent",
    (("enum class Code : unsigned", [The fixed underlying type controls representation. `Code::missing` is a scoped enumerator. The enum does not silently become an integer.]),
    ("using enum Code;", [Bring the enumerators into this scope for concise cases. Each return exits the function, so no break is needed. C++23 `std::to_underlying` converts back to the underlying type.])),
    [An enum describes a choice with no separate data for each alternative. If one case needs a path and another needs a failure reason, attach those fields to distinct types and store them in a variant.], 39),
  (9, "Construct a valid object", "explicit · const", "<print>", "class Wallet {\n    unsigned cents_;\npublic:\n    explicit Wallet(unsigned cents)\n        : cents_(cents) {}\n\n    bool pay(unsigned cost) {\n        if (cost > cents_) return false;\n        cents_ -= cost;\n        return true;\n    }\n    unsigned left() const {\n        return cents_;\n    }\n};", "Wallet lunch{500};\nbool paid = lunch.pay(500);\nstd::println(\"{} {}\", paid,\n             lunch.left());", "true 0",
    (("explicit Wallet(unsigned cents)", [Direct initialization can call this constructor. A bare integer cannot silently serve as a Wallet. The initializer after the colon constructs the field before the body runs.]),
    ("if (cost > cents_) return false;", [Reject before subtracting. Unsigned subtraction would wrap below zero. `left() const` only inspects the balance; the mutating operation is separate.])),
    [Members initialize in declaration order, regardless of the order after the colon. Use default member initializers for shared defaults. A class and a struct differ in default member and base access; both can have methods and constructors.], 97),
  (10, "Decode static and scope", "static · namespace", "<print>", "namespace {\n    int serial() {\n        static int next{};\n        return ++next;\n    }\n}\nstruct Task {\n    inline static int made{};\n    int id{serial()};\n    Task() { ++made; }\n};", "Task a, b;\nstd::println(\"{} {} {}\",\n    a.id, b.id, Task::made);", "1 2 2",
    (("static int next{};", [One local object survives repeated calls. The unnamed namespace gives the enclosing function internal linkage. Putting this definition in a header would give separate counters in different translation units.]),
    ("inline static int made{};", [A single member belongs to the class. `inline` permits an identical definition in multiple translation units. In contrast, each task owns its own id.])),
    [Dynamic initialization of a function-local static is synchronized. Later increments are not. This serial-number generator assumes one thread. Separately, a static member function has no implicit `this`.], 60),
  (11, "Let members own resources", "rule of zero", "<print>  <memory>  <type_traits>", "struct Task {\n    std::unique_ptr<int> id;\n};", "std::println(\"{} {}\",\n    std::is_copy_constructible_v<Task>,\n    std::is_move_constructible_v<Task>);", "false true",
    (("std::unique_ptr<int> id;", [The member controls lifetime. The compiler-generated copy operation for Task would have to copy a unique owner, so copying is unavailable.]),
    ("std::is_move_constructible_v<Task>", [Task can be constructed from an rvalue because its member can move and no declaration here suppresses the implicit move constructor.])),
    [Start with the rule of zero. A user-declared destructor, even `= default`, suppresses implicit moves. When defining special members yourself, decide copying, moving and destruction together. A constructible-from-rvalue trait alone does not prove that a move constructor ran.], 100),
  (12, "Compare value types", "operator<=>", "<print>  <compare>", "struct Version {\n    int major, minor;\n    auto operator<=>(const Version&) const\n        = default;\n};", "Version first{1, 12};\nVersion next{2, 0};\nstd::println(\"{} {}\", first < next,\n             first == next);", "true false",
    (("auto operator<=>(const Version&) const", [A defaulted three-way comparison compares base subobjects and then members in declaration order. It stops at the first unequal pair.]),
    ("first == next", [A defaulted spaceship can implicitly declare a separate equality operator. Here the first pair of majors already differs, so the minors cannot reverse the order.])),
    [Default comparison is appropriate when every stored field belongs to the value’s identity. For one particular display order, use a sorting projection instead. A cache or timestamp can make memberwise comparison wrong.], 98),
  (13, "Scope-bound cleanup", "RAII · unwinding", "<print>  <stdexcept>", "struct File {\n    ~File() { std::println(\"close\"); }\n};\nstruct Reader {\n    File file;\n    Reader() {\n        throw std::runtime_error(\"bad\");\n    }\n    ~Reader() { std::println(\"reader\"); }\n};", "try {\n    Reader r;\n} catch (const std::runtime_error&) {\n    std::println(\"caught\");\n}", "close\ncaught",
    (("File file;", [Members are constructed before the constructor body. By the time Reader throws, its File subobject has finished construction.]),
    ("~Reader()", [The complete Reader was never constructed, so this destructor does not run. The completed File subobject is destroyed before the handler starts.])),
    [Put cleanup in an owning type. A local owner releases its resource on ordinary scope exit, early return and unwinding to a handler. In real code let a file stream, lock guard or smart pointer own that duty. Keep cleanup nonthrowing.], 47),
  (14, "Return a nullable borrow", "T* · nullptr", "<print>  <algorithm>  <span>", "struct Part { int id, stock; };\n\nPart* lookup(std::span<Part> parts,\n             int id) {\n    auto pos = std::ranges::find(\n        parts, id, &Part::id);\n    if (pos == parts.end())\n        return nullptr;\n    return &*pos;\n}", "Part parts[]{{7, 3}, {9, 4}};\nif (auto p = lookup(parts, 7))\n    --p->stock;\nstd::println(\"{} {}\", parts[0].stock,\n             lookup(parts, 8) == nullptr);", "2 true",
    (("if (pos == parts.end())", [The end iterator denotes a miss. Check before dereferencing. `&*pos` takes the address of the actual array element; no Part is copied.]),
    ("if (auto p = lookup(parts, 7))", [A non-null pointer enters the branch. `p->stock` is `(*p).stock`. The array in the caller remains alive, so the decrement reaches the original.])),
    [Use `T*` for a borrow that may be absent. Use `T&` when an object is required. A pointer does not track relocation: never retain this result across reallocation of a backing vector. Return `std::optional<T>` for an independent value.], 37),
  (15, "Find the actual move", "std::move", "<memory>  <print>  <utility>", "using Job = std::unique_ptr<int>;\n\nvoid inspect(Job&& p) {\n    std::println(\"read {}\", *p);\n}\nvoid take(Job p) {\n    std::println(\"took {}\", *p);\n}", "auto job = std::make_unique<int>(8);\ninspect(std::move(job));\ntake(std::move(job));\nstd::println(\"empty {}\", !job);", "read 8\ntook 8\nempty true",
    (("void inspect(Job&& p)", [A fixed-type rvalue reference binds to the caller’s handle. Despite the cast at the call, this body only reads the pointed-to integer.]),
    ("void take(Job p)", [The second call initializes a new owning parameter. Its move constructor transfers the pointer. A moved-from unique pointer is empty, so the final boolean is true.])),
    [The cast makes a move possible. Construction or assignment performs it. An ordinary moved-from string remains valid but its contents are unspecified. Moving a const string normally selects a copy. Do not cast away constness to force a move.], 4),
  (16, "Transfer an exclusive job", "unique_ptr", "<print>  <memory>  <utility>  <vector>", "using Job = std::unique_ptr<int>;", "std::vector<Job> queue;\nauto draft = std::make_unique<int>(7);\nqueue.push_back(std::move(draft));\nstd::println(\"{} {}\", !draft,\n             *queue.front());", "true 7",
    (("std::vector<Job> queue;", [The vector owns a sequence of handles. Each handle owns one separately allocated integer. Use plain values if you don’t need a separate lifetime or stable pointee address.]),
    ("queue.push_back(std::move(draft));", [The destination slot takes the pointer. Moving the handle does not relocate its pointee. Dereference the stored owner, not the now-empty draft.])),
    [`get()` exposes a borrowed pointer. `reset()` replaces the owner’s resource and releases the previous one. `release()` relinquishes ownership without deleting: reserve it for a real ownership transfer across a boundary.], 52),
  (17, "Keep callbacks non-owning", "shared_ptr · weak_ptr", "<memory>  <print>", "struct Panel { int hits{}; };", "auto p = std::make_shared<Panel>();\nauto click = [w = std::weak_ptr{p}] {\n    if (auto live = w.lock())\n        std::println(\"hit {}\",\n            ++live->hits);\n    else\n        std::println(\"closed\");\n};\nclick();\np.reset();\nclick();", "hit 1\nclosed",
    (("auto click = [w = std::weak_ptr{p}]", [Capture a weak observer by value. Capturing p itself would keep the panel alive. A panel owning such a callback could keep itself alive indefinitely.]),
    ("if (auto live = w.lock())", [`weak_ptr::lock` returns a `shared_ptr`. The first call keeps the panel alive through the branch. After reset the panel is gone, so the next lock returns an empty handle.])),
    [Use shared ownership only when several owners independently need to extend the lifetime. Copying a shared pointer shares the object, not a snapshot. The control block’s synchronization does not synchronize reads or writes of the object itself.], 49),
  (18, "Borrow a field or take it", "const & · &&", "<print>  <string>  <utility>", "using Text = std::string;\nstruct Label {\n    Text name;\n    const Text& get() const & {\n        return name;\n    }\n    Text get() && {\n        return std::move(name);\n    }\n};", "Label tag{\"ink\"};\nconst auto& saved = tag.get();\ntag.name = \"pen\";\nstd::println(\"{}\", saved);", "pen",
    (("const Text& get() const &", [Access through the named tag borrows the field. Binding saved by reference lets it observe the later assignment. Plain `auto saved` would copy the string.]),
    ("Text get() &&", [A mutable temporary prefers this overload. It moves the field into a value result that can survive destruction of the Label. The expression `name` is an lvalue inside the function.])),
    [Read the qualifiers after the parentheses as constraints on the receiver. A const temporary can still call the const-reference overload here. Add `const Text& get() const && = delete;` if such a borrow must be rejected.], 99),
  (19, "Grow a vector", "reserve · resize", "<print>  <vector>", "", "std::vector<int> queue;\nqueue.reserve(4);\nstd::println(\"{} {}\", queue.size(),\n             queue.capacity() >= 4);\n\nqueue.push_back(7);\nqueue.resize(3, 9);\nstd::println(\"{} {} {}\", queue.size(),\n             queue.front(), queue.back());", "0 true\n3 7 9",
    (("queue.reserve(4);", [Request room for at least four elements. Capacity can exceed four. Size remains zero, so writing `queue[0]` at this point would violate the subscript precondition.]),
    ("queue.resize(3, 9);", [The existing 7 stays. Two new elements are initialized to 9. Shrinking instead would destroy the removed elements.])),
    [Use `push_back` for an existing value and `emplace_back` for constructor arguments. Both can reallocate and invalidate every iterator, pointer and reference to an element. A push without reallocation still invalidates the old end iterator.], 103),
  (20, "Accept contiguous input", "std::span", "<print>  <span>  <vector>", "void clear(std::span<int> part) {\n    for (int& n : part) n = 0;\n}", "std::vector samples{3, 4, 5, 6};\nstd::span all{samples};\nclear(all.subspan(1, 2));\nfor (int n : samples)\n    std::print(\"{} \", n);", "3 0 0 6",
    (("void clear(std::span<int> part)", [Pass the small view by value. The function accepts a contiguous array or vector and needs no knowledge of its allocator. Use `std::span<const int>` to prohibit element writes.]),
    ("all.subspan(1, 2)", [Select two elements starting at index one. The span carries its length, but C++23 requires the caller to satisfy the bounds. `int&` in the loop writes into the vector.])),
    [Use `std::array<int, 4>` to own four integers and `std::span<int, 4>` to borrow exactly four. Never save a span over a dead or reallocated buffer. A const-element span can bind to a temporary vector and dangle after the statement.], 74),
  (21, "Count by key", "unordered_map", "<print>  <string>  <unordered_map>", "", "std::unordered_map<std::string, int> hits;\nhits.reserve(16);\nstd::string events[]{\"get\", \"put\", \"get\"};\n\nfor (const auto& event : events)\n    ++hits[event];\n\nstd::println(\"{} {}\", hits.at(\"get\"),\n             hits.contains(\"delete\"));", "2 false",
    (("hits.reserve(16);", [Reserve for an anticipated number of keys. Hash lookup is constant time on average and linear in the worst case. Traversal order is unspecified.]),
    ("++hits[event];", [A missing key creates a zero-initialized integer. The subscript returns a reference, so the same increment counts new and repeated keys.])),
    [Use `at` for an existing key when absence should throw, `contains` for membership and `find` when you need the mapped value. A rehash invalidates iterators but preserves pointers and references to surviving elements.], 22),
  (22, "Query without insertion", "map::find", "<print>  <map>  <string>", "", "std::map<std::string, int> stock{\n    {\"tea\", 0}};\nif (auto it = stock.find(\"milk\");\n    it != stock.end())\n    std::println(\"{}\", it->second);\nelse\n    std::println(\"missing\");\nstd::println(\"keys {}\", stock.size());", "missing\nkeys 1",
    (("if (auto it = stock.find(\"milk\");", [The initializer runs once and keeps the iterator in scope through both branches. The map remains unchanged when the key is missing.]),
    ("it != stock.end()", [Check before reading `it->second`. The iterator points at a pair with a const key and a writable mapped value. Zero stock and a missing product are different states.])),
    [For ordered lookup, `std::map` gives logarithmic searches. With `std::less<>` as the comparator, a map of strings can search with a string view directly. This avoids materializing an owning search key.], 92),
  (23, "Insert or replace", "try_emplace", "<map>  <print>  <string>", "", "std::map<std::string, int> limits{\n    {\"test\", 3}};\nauto [entry, added] =\n    limits.try_emplace(\"test\", 7);\nstd::println(\"{} {}\", added,\n             entry->second);", "false 3",
    (("limits.try_emplace(\"test\", 7)", [The key already exists. The map avoids constructing a replacement mapped value. Supplying an expensive function call as an argument would still evaluate that call first.]),
    ("auto [entry, added]", [The boolean reports creation of a new key. Even when false, the iterator still identifies the entry. Inspect its value to see which policy won.])),
    [Use `insert_or_assign` for last-write-wins updates. With the same input it would report false and store 7. Use `try_emplace` when the first setting wins or the construction should happen only on a miss.], 91),
  (24, "Choose a set", "set · unordered_set", "<print>  <set>  <unordered_set>", "", "std::set<int> sorted{8, 3, 3, 12};\nauto p = sorted.lower_bound(5);\nif (p != sorted.end())\n    std::println(\"{}\", *p);\n\nstd::unordered_set<int> seen;\nseen.reserve(64);\nfor (int n : sorted)\n    seen.insert(n);\nstd::println(\"{} {}\", seen.size(),\n             seen.contains(3));", "8\n3 true",
    (("auto p = sorted.lower_bound(5);", [The tree stores distinct keys in order. The first value not below five is eight. An ordered set’s member search can use the tree structure directly.]),
    ("seen.contains(3)", [A hash set answers membership without maintaining order. Both sets contain three keys because repeated threes collapse into one entry.])),
    [Ordered containers use comparator equivalence: neither key comes before the other. Hash containers use equality and require equal keys to hash identically. If a key includes two fields, make both policies agree on which fields identify it.], 78),
  (25, "Remove without skipping", "erase_if", "<print>  <vector>", "", "std::vector v{3, 0, 0, 7, -1};\nfor (auto it = v.begin();\n     it != v.end(); ) {\n    if (*it == 0)\n        it = v.erase(it);\n    else\n        ++it;\n}\nauto count = std::erase_if(v,\n    [](int n) { return n < 0; });\nstd::println(\"{}: {} {}\",\n    count, v[0], v[1]);", "1: 3 7",
    (("it = v.erase(it);", [Erasing from a vector invalidates the current position and everything after it. The returned iterator identifies the next survivor or end. Do not increment it again on this path.]),
    ("auto count = std::erase_if(v,", [When a single predicate describes the deletion, use the container operation. It returns the number erased. Here only the negative value is removed by this second pass.])),
    [Repeated middle erases can be quadratic. For both rules together, `std::erase_if(v, [](int n) { return n <= 0; })` compacts once. Older code pairs `std::remove_if` with a final `erase`; the algorithm alone does not shrink the vector.], 79),
  (26, "Ask one question per search", "find_if · all_of", "<print>  <algorithm>  <vector>", "struct Job {\n    int id;\n    bool ready;\n};", "std::vector<Job> jobs{\n    {7, false}, {8, true}, {9, true}};\nauto task = std::ranges::find_if(\n    jobs, &Job::ready);\nif (task != jobs.end())\n    std::println(\"run {}\", task->id);\n\nbool done = std::ranges::all_of(\n    jobs, &Job::ready);\nstd::println(\"all ready: {}\", done);", "run 8\nall ready: false",
    (("jobs, &Job::ready", [A pointer to a bool member can serve as a predicate. Applied to a job it yields the value of `ready`. A lambda can express a more complicated condition.]),
    ("if (task != jobs.end())", [`find_if` returns the first matching position. Test it before accessing the job. `all_of` instead answers a question about the entire range.])),
    [Use `any_of` for existence, `none_of` for absence and `count_if` for a count. On empty input, all and none are true, any is false. If the caller needs the element, avoid searching once for existence and again for the position.], 28),
  (27, "Order records by a field", "stable_sort", "<algorithm>  <functional>  <print>", "struct Job { char id; int rank; };", "Job v[]{{'a', 2}, {'b', 3},\n        {'c', 2}, {'d', 1}};\nstd::ranges::stable_sort(\n    v, std::greater{}, &Job::rank);\nfor (const auto& job : v)\n    std::print(\"{}\", job.id);", "bacd",
    (("std::greater{}", [The second argument is the comparator: larger keys come first. For ascending order use `{}`. Both objects being compared must obey one consistent strict weak ordering.]),
    ("&Job::rank", [The projection selects a field from each record for comparison. Whole jobs move together. The two rank-2 jobs keep their incoming order because this sort is stable.])),
    [For an ordinary sort use `std::ranges::sort`. Use `stable_sort` when ties carry information. If the order should be independent of arrival, supply a secondary key. A comparator using `>=` is invalid: an element cannot precede itself.], 94),
  (28, "Search a sorted range", "lower_bound", "<algorithm>  <iterator>  <print>", "struct Job { int id; char tag; };", "Job jobs[]{{2, 'a'}, {4, 'b'},\n           {4, 'c'}, {8, 'd'}};\nauto p = std::ranges::lower_bound(\n    jobs, 4, {}, &Job::id);\nif (p != std::end(jobs) && p->id == 4)\n    std::println(\"{}\", p->tag);\n\nauto run = std::ranges::equal_range(\n    jobs, 4, {}, &Job::id);\nstd::println(\"{}\", run.size());", "b\n2",
    (("jobs, 4, {}, &Job::id", [The jobs must already be ordered by id. The empty braces select ascending comparison. The lower bound is the first element with key at least 4.]),
    ("auto run = std::ranges::equal_range(", [This returns the complete matching subrange. Two jobs have id 4. For a missing key it is empty, even when the lower bound points to a larger key.])),
    [Binary search reduces comparisons to logarithmic order. Walking a non-random-access iterator can still take linear steps. On a map or set, use the container’s member search. With a custom ordering, check comparator equivalence instead of record equality.], 95),
  (29, "Choose the accumulator type", "fold_left", "<algorithm>  <functional>  <iterator>\n<numeric>  <print>", "", "double xs[]{0.5, 1.5, 2.0};\nauto a = std::accumulate(\n    std::begin(xs), std::end(xs), 0);\nauto b = std::ranges::fold_left(\n    xs, 0, std::plus{});\nstd::println(\"{} {:.1f}\", a, b);", "3 4.0",
    (("std::begin(xs), std::end(xs), 0", [`accumulate` uses the seed’s type for its running total. Converting each partial result to int gives 0, then 1, then 3. A double destination afterward would be too late.]),
    ("xs, 0, std::plus{}", [C++23 `fold_left` derives an accumulator from the operation’s result. The initial addition here yields double. The halves survive and the final sum is 4.])),
    [For ordinary accumulation over doubles, use `0.0`. For integer sums, choose a seed with enough range, such as `0LL` when appropriate. `reduce` may regroup operations. Do not substitute it when evaluation order changes the answer.], 66),
  (30, "Write through an iterator", "back_inserter", "<print>  <algorithm>  <iterator>  <vector>", "", "std::vector prices{10, 20, 30};\nstd::vector<int> discounted;\ndiscounted.reserve(prices.size());\n\nstd::ranges::transform(\n    prices,\n    std::back_inserter(discounted),\n    [](int price) { return price - 2; });\n\nfor (int n : discounted)\n    std::print(\"{} \", n);", "8 18 28",
    (("discounted.reserve(prices.size());", [Reserve enough space for the expected output. The vector still contains no elements. Writing through `discounted.begin()` now would be invalid.]),
    ("std::back_inserter(discounted)", [The output adaptor translates assignment into push_back. The transform applies the lambda once to each price and appends its result.])),
    [For a destination that already has the right size, write through its begin iterator instead. `std::ranges::copy` takes the same kind of output position. Use a view and `ranges::to` when building a new result from several lazy steps.], 105),
  (31, "Own text or borrow it", "string_view", "<print>  <string>  <string_view>", "", "std::string row{\"pen:7\"};\nstd::string_view line{row};\nauto name = line.substr(0, 3);\nrow[0] = 'P';\nstd::println(\"{}\", name);", "Pen",
    (("std::string_view line{row};", [The string owns its characters. The view borrows a pointer and length. Copying that view does not make a snapshot.]),
    ("auto name = line.substr(0, 3);", [This is a view substring. The later write replaces an existing character, keeping the view valid. Calling `row.substr(0, 3)` would have copied the text instead.])),
    [Use a view by value for a synchronous read. Save a string if the text must outlive the owner or retain its old contents. A slice need not end in a zero byte. Pass both address and length to a counted consumer.], 32),
  (32, "Consume a known prefix", "starts_with", "<print>  <string_view>", "using Text = std::string_view;\nText strip(Text token) {\n    constexpr Text prefix{\"id=\"};\n    if (token.starts_with(prefix))\n        token.remove_prefix(\n            prefix.size());\n    return token;\n}", "std::println(\"{}\", strip(\"grid=7\"));", "grid=7",
    (("if (token.starts_with(prefix))", [A match anywhere is insufficient. The prefix must occupy position zero. This test also establishes that the view contains enough characters to remove.]),
    ("token.remove_prefix(", [Advance the local view and shorten it. The caller’s view is unchanged, and the underlying characters are neither moved nor erased.])),
    [Use `ends_with` for a suffix and C++23 `contains` for an arbitrary substring. `find` returns an offset or `npos`. Never use the offset itself as a success flag: zero is a valid hit and npos is nonzero.], 85),
  (33, "Split a line into views", "views::split", "<print>  <ranges>  <string_view>", "", "std::string_view row{\"red,,blue,\"};\nfor (auto part :\n     row | std::views::split(',')) {\n    std::string_view field{part};\n    std::print(\"[{}]\", field);\n}", "[red][][blue][]",
    (("row | std::views::split(',')", [Iteration produces subranges between delimiters. Adjacent commas create an empty field and the final comma contributes one more empty field.]),
    ("std::string_view field{part};", [The underlying character range makes each part contiguous and sized. C++23’s explicit range constructor builds a view using the exact field length.])),
    [You can store the views only if their backing text stays alive and stable. A read loop that reuses its input string should consume fields immediately or copy the ones it keeps. This delimiter split does not implement quoted CSV.], 88),
  (34, "Collect a pipeline", "ranges::to", "<print>  <ranges>  <vector>", "struct Job { int id; bool ready; };\nnamespace v = std::views;", "std::vector<Job> queue{\n    {2, true}, {4, false}, {6, true}};\n\nauto ids = queue\n    | v::filter(&Job::ready)\n    | v::transform(&Job::id)\n    | std::ranges::to<std::vector>();\n\nqueue.clear();\nfor (int id : ids)\n    std::print(\"{} \", id);", "2 6",
    (("v::filter(&Job::ready)", [Read the pipeline left to right. Filter selects jobs. Transform then exposes their ids. The adaptors describe work; they do not allocate a vector of intermediate jobs.]),
    ("std::ranges::to<std::vector>()", [C++23 collects the selected values. Here the result is an owning vector of integers. Clearing the original jobs cannot change those integers.])),
    [Omit the conversion if one immediate traversal is enough. Repeated traversal can repeat work. Collecting string views would still leave borrowed characters; a vector owns its elements, not necessarily what they refer to.], 30),
  (35, "Pair ranges and attach indices", "zip · enumerate", "<print>  <ranges>  <vector>", "namespace v = std::views;", "int a[]{4, 6, 8};\nint b[]{1, 3};\nfor (auto [x, y] : v::zip(a, b))\n    x += y;\nauto saved = a | v::take(2)\n    | std::ranges::to<std::vector>();\na[0] = 0;\nfor (auto [i, n] :\n     v::enumerate(saved))\n    std::print(\"{}:{} \", i, n);\nstd::print(\"last:{}\", a[2]);", "0:5 1:9 last:8",
    (("for (auto [x, y] : v::zip(a, b))", [C++23 zip stops at the shortest input. Each pair-like object contains references. Binding the pair by value still lets x update the underlying integer.]),
    ("v::enumerate(saved)", [Each iteration supplies a zero-based position and an element. Saved owns the collected prefix. Changing the original after collection has no effect on it.])),
    [The unmatched 8 is never visited. If different lengths mean invalid data, compare sizes before zipping. A silently truncated calculation can look perfectly reasonable on equal-length test inputs.], 6),
  (36, "Select a prefix or suffix", "take · drop", "<print>  <ranges>  <vector>", "namespace v = std::views;", "std::vector events{1, 2, 3, 4, 5};\nauto recent = events | v::reverse\n                     | v::take(2);\nfor (int id : recent)\n    std::print(\"{} \", id);\n\nauto rest = events | v::drop(2);\nfor (int id : rest)\n    std::print(\"{} \", id);", "5 4 3 4 5",
    (("events | v::reverse", [Reverse traversal, not the underlying vector. Taking the first two elements of that view yields the two most recent entries in reverse order.]),
    ("events | v::drop(2)", [Drop skips the first two elements and keeps everything after them. It does not mean take the last two. The two loops share no cursor state here.])),
    [To return the last two in original order on this vector, use `v::reverse | v::take(2) | v::reverse` after the range. A direct `span.last(2)` is shorter when the size is known to be sufficient.], 80),
  (37, "Absence is a separate state", "std::optional", "<optional>  <print>", "void show(std::optional<bool> flag) {\n    if (flag)\n        std::println(\"set: {}\", *flag);\n    else\n        std::println(\"unset\");\n}", "show(false);\nshow(true);\nshow(std::nullopt);", "set: false\nset: true\nunset",
    (("if (flag)", [This condition means `flag.has_value()`. Passing false constructs an engaged optional containing false. Only the call with `std::nullopt` takes the else branch.]),
    ("*flag", [Dereference after checking. `flag.value()` checks for absence itself and throws `std::bad_optional_access` on a miss. In C++23, dereferencing an empty optional violates a precondition.])),
    [Use `std::optional<T>` for a value that may be absent. Return `std::nullopt` to signal absence, `return value;` for a result. If the caller needs to distinguish failure causes, use `std::expected<T, E>`.], 38),
  (38, "Delay an expensive fallback", "value_or · or_else", "<print>  <optional>", "", "int calls{};\nauto load = [&] {\n    ++calls;\n    return 9;\n};\nstd::optional<int> cached{0};\nint value = cached.value_or(load());\nstd::println(\"{} {}\", value, calls);", "0 1",
    (("std::optional<int> cached{0};", [This cache contains a legitimate zero. The test is whether the entry exists, not whether its price or count is positive.]),
    ("int value = cached.value_or(load());", [Function arguments are evaluated before entering value_or. The fallback runs even on a cache hit, so the result is zero and the call count is one.])),
    [Use `cached ? *cached : load()` for a lazy value fallback. C++23 `cached.or_else(f)` calls f only on absence and expects another optional of the same type. `transform(f)` maps a present value; `and_then(f)` chains a function that already returns an optional.], 90),
  (39, "Store one of several types", "std::variant", "<print>  <string>  <variant>", "struct Idle {};\nstruct Loading { int percent; };\nstruct Failed { std::string reason; };\nusing State =\n    std::variant<Idle, Loading, Failed>;", "State state;\nstd::println(\"{}\",\n    std::holds_alternative<Idle>(state));\n\nstate = Loading{40};\nif (auto job =\n    std::get_if<Loading>(&state))\n    job->percent += 5;\nstd::println(\"{}\",\n    std::get<Loading>(state).percent);", "true\n45",
    (("State state;", [The first alternative is default-constructed, so this state starts Idle. A named empty type conveys a real state. `std::monostate` is useful when you just need a default first alternative.]),
    ("std::get_if<Loading>(&state)", [Get a pointer to the contained Loading or null on mismatch. The pointer aliases the payload. Assigning a different alternative destroys that payload and invalidates the pointer.])),
    [`std::holds_alternative<T>` tests the tag. `std::get<T>` returns a reference or throws `std::bad_variant_access`. Type-based access requires T exactly once. Alternatives live in the variant, though their members can allocate. A throwing replacement can exceptionally leave it valueless.], 40),
  (40, "Visit the active value", "std::visit", "<print>  <format>  <string>  <variant>", "using Cell =\n    std::variant<int, std::string>;\n\nstd::string render(const Cell& cell) {\n    return std::visit([](const auto& x) {\n        return std::format(\"[{}]\", x);\n    }, cell);\n}", "Cell value = 42;\nstd::println(\"{}\", render(value));\nvalue = std::string{\"ready\"};\nstd::println(\"{}\", render(value));", "[42]\n[ready]",
    (("return std::visit([](const auto& x) {", [First argument: the callable. Second: the variant. Picture `visitor(42)` or `visitor(text)` depending on the active type. The lambda receives the held object, not a variant wrapper.]),
    ("return std::format(\"[{}]\", x);", [The generic lambda is compiled for int and string. Both calls produce an owning string. A shared expression is enough when every alternative supports it.])),
    [The active index selects one call at runtime. All possible calls must be valid at compile time. Ordinary visit requires identical result types and value categories. `std::visit<R>` can request a common result explicitly. Visiting a valueless variant throws `std::bad_variant_access`.], 41),
  (41, "Dispatch different operations", "visitor object", "<print>  <variant>", "struct Add { int amount; };\nstruct Reset {};\nusing Edit = std::variant<Add, Reset>;\n\nstruct Apply {\n    int total{};\n    void operator()(Add a) {\n        total += a.amount;\n    }\n    void operator()(Reset) { total = 0; }\n};", "Edit log[]{\n    Add{4}, Add{2}, Reset{}, Add{9}};\nApply apply;\nfor (const auto& edit : log) {\n    std::visit(apply, edit);\n    std::print(\"{} \", apply.total);\n}", "4 6 0 9",
    (("int total{};", [Store the running state in one callable object outside the loop. Its two `operator()` members overload the call expression. One consumes an amount; the other needs no payload.]),
    ("std::visit(apply, edit);", [For Add this behaves like `apply(Add{4})`; for Reset it calls the other overload. The named visitor is forwarded as an lvalue. Updating total reaches the same object each time.])),
    [A const variant does not make its visitor const. Passing a fresh `Apply{}` on every iteration would throw the accumulated state away. Passing a mutable variant by reference also lets a visitor modify its active payload through a matching reference parameter.], 42),
  (42, "Combine lambdas into a visitor", "overload set", "<print>  <string>  <variant>", "template<class... F>\nstruct Overload : F... {\n    using F::operator()...;\n};\n\nstruct Read { std::string path; };\nstruct Stop {};\nusing Command = std::variant<Read, Stop>;", "auto describe = Overload{\n    [](const Read& r) {\n        return \"read \" + r.path;\n    },\n    [](Stop) {\n        return std::string{\"stop\"};\n    }\n};\nCommand cmd = Read{\"notes\"};\nstd::println(\"{}\",\n    std::visit(describe, cmd));\ncmd = Stop{};\nstd::println(\"{}\",\n    std::visit(describe, cmd));", "read notes\nstop",
    (("struct Overload : F... {", [Each lambda has a unique class type. The pack expansion inherits from every supplied closure type. Aggregate deduction lets `Overload{...}` infer those types without spelling them.]),
    ("using F::operator()...;", [Bring each inherited call operator into one overload set. Now visit can select a distinct lambda per alternative. Both return string, including the branch that starts from a literal.])),
    [Prefer a closed variant when the alternatives are known and you often add operations. Prefer a virtual interface when new implementations arrive independently. Avoid a permissive catch-all if a new alternative should force you to write a handler.], 82),
  (43, "Return a typed error", "std::expected", "<expected>  <print>  <string_view>", "using Port = std::expected<\n    unsigned, std::string_view>;\n\n[[nodiscard]] Port port(unsigned n) {\n    if (!n || n > 65535)\n        return std::unexpected(\"range\");\n    return n;\n}", "if (auto x = port(70000); !x)\n    std::println(\"{}\", x.error());\nstd::println(\"{}\", port(443).value());", "range\n443",
    (("using Port = std::expected<", [The first slot is the success type, the second the error type. In this example the error view refers to a string literal. A dynamic diagnostic should normally own its text.]),
    ("return std::unexpected(\"range\");", [Select the failure state explicitly. `if (r)` checks for success; `*r` and `r.error()` require opposite states. `value()` throws on failure and is used here only with a known valid input.])),
    [Use `[[nodiscard]]` when ignoring a returned failure is likely a bug. For success without a payload, `std::expected<void, Error>` uses `return {};` for success. A default-constructed optional, in contrast, is absent.], 44),
  (44, "Parse a complete token", "from_chars", "<print>  <charconv>  <expected>\n<string_view>  <system_error>", "using Text = std::string_view;\nstd::expected<int, Text> parse(Text s) {\n    if (s.empty())\n        return std::unexpected(\"empty\");\n    int n{};\n    auto end = s.data() + s.size();\n    auto [p, ec] = std::from_chars(\n        s.data(), end, n);\n    if (ec != std::errc{} || p != end)\n        return std::unexpected(\"invalid\");\n    return n;\n}", "auto result = parse(\"42ms\");\nif (result) std::println(\"{}\", *result);\nelse std::println(\"{}\", result.error());", "invalid",
    (("auto [p, ec] = std::from_chars(", [Supply a half-open range and the destination. The function needs no terminator. Here the result separates the next position from a conversion error such as overflow.]),
    ("if (ec != std::errc{} || p != end)", [The prefix 42 converts successfully. The pointer still points at m. Reject unless the value fits and the parser reached the end of the token.])),
    [The integer overload does not skip whitespace or accept a leading plus. A signed destination can accept a minus. Separate token validity from application limits such as a port range. That makes syntax and policy errors distinguishable.], 45),
  (45, "Chain fallible operations", "and_then · transform", "<print>  <expected>  <string>", "using Result = std::expected<int, int>;\n\nResult half(int n) {\n    if (n % 2) return std::unexpected(n);\n    return n / 2;\n}\n\nauto label(int n) {\n    return half(n).and_then(half)\n        .transform([](int x) {\n            return std::to_string(x);\n        });\n}", "int values[]{12, 10, 3};\nfor (int n : values) {\n    auto result = label(n);\n    if (result)\n        std::println(\"{}\", *result);\n    else std::println(\"odd {}\",\n                      result.error());\n}", "3\nodd 5\nodd 3",
    (("return half(n).and_then(half)", [The callback already returns an expected. Chain only on success, preserving the error type. For 10 the first half produces 5 and the second returns that 5 as an error.]),
    (".transform([](int x) {", [Run an ordinary conversion only on the remaining successes. The resulting success type becomes string. The error still travels as an int.])),
    [For 3 the first call to `half` fails, so both `and_then` and `transform` skip their callbacks. To act on failure, use `transform_error` to translate the error or `or_else` to return another expected with the same success type.], 83),
  (46, "Check a filesystem error", "error_code", "<filesystem>  <print>  <system_error>", "namespace fs = std::filesystem;", "fs::path file{\"data\"};\nfile /= \"items.txt\";\nstd::println(\"{}\",\n    file.extension().string());\n\nstd::error_code ec;\nauto n = fs::file_size(\"\", ec);\nif (ec)\n    std::println(\"no size\");\nelse\n    std::println(\"{} bytes\", n);", ".txt\nno size",
    (("file /= \"items.txt\";", [Join components using the platform’s path rules. `extension()` is a lexical operation. It can return `.txt` even if no file exists.]),
    ("auto n = fs::file_size(\"\", ec);", [This separate query deliberately uses an empty path. The error-code overload reports the filesystem failure in ec. A true `if (ec)` means failure, the opposite of a successful expected.])),
    [Inspect the error before using the returned size. Without ec this operation reports filesystem errors by throwing. A prior existence check cannot guarantee that a later open or size query succeeds.], 84),
  (47, "Catch at a useful boundary", "exceptions", "<print>  <stdexcept>  <string>", "int parse(const std::string& s) {\n    auto n = std::stoi(s);\n    if (n <= 0)\n        throw std::invalid_argument(\n            \"count\");\n    return n;\n}", "try {\n    std::println(\"{}\", parse(\"0\"));\n} catch (const std::invalid_argument& e) {\n    std::println(\"bad {}\", e.what());\n}", "bad count",
    (("auto n = std::stoi(s);", [Conversion can throw invalid_argument or out_of_range. The code also rejects a nonpositive value. This example accepts a numeric prefix; use a position check for strict token parsing.]),
    ("catch (const std::invalid_argument& e)", [Catch by const reference. The local handler recognizes this specific category; a different exception can propagate. Use `throw;` inside a handler to propagate the same exception object.])),
    [Failure skips the pending print and unwinds completed local objects. Catch where recovery or reporting makes sense. An exception escaping a `noexcept` function calls `std::terminate`; it does not turn into a status code.], 13),
  (48, "Assert an invariant", "assert · NDEBUG", "<cassert>  <print>", "class Window {\n    unsigned used_{};\n    static constexpr unsigned cap = 8;\npublic:\n    bool take(unsigned n) {\n        if (n > cap - used_)\n            return false;\n        used_ += n;\n        assert(used_ <= cap);\n        return true;\n    }\n};", "Window w;\nbool ok = w.take(6);\nstd::println(\"{} {}\", ok, w.take(3));", "true false",
    (("if (n > cap - used_)", [Check the request before modifying state. The class maintains `used_ <= cap`, so subtraction is safe. A rejected request leaves the old value untouched.]),
    ("assert(used_ <= cap);", [This documents an internal invariant after the update. Defining `NDEBUG` disables the assertion, including evaluation of its expression.])),
    [Never put required work inside an assertion. A caller can supply a bad request in any build; the ordinary guard handles it. The assertion instead tests a claim about the implementation itself.], 43),
  (49, "Capture a value or a variable", "lambdas", "<print>", "", "int rate = 2;\nint total{};\nauto bill = [rate, &total](int hours) {\n    total += rate * hours;\n};\nbill(3);\nrate = 5;\nbill(2);\nstd::println(\"{}\", total);", "10",
    (("[rate, &total]", [Store a copy of rate in the closure and refer to the original total. The brackets decide where state lives. The parentheses describe the arguments supplied on each later call.]),
    ("rate = 5;", [The first bill added 6. The next adds 4 because the copied rate is still 2. With `[&rate, &total]` it would instead add 10.])),
    [For a callback that escapes, a reference capture needs a lifetime argument. Capturing `this` copies a pointer, not the object. An init-capture like `[name = std::move(name)]` can transfer an owned value into the closure.], 17),
  (50, "Accept a callable directly", "auto parameter", "<print>  <span>", "int count_if(std::span<const int> times,\n             auto accept) {\n    int matches{};\n    for (int ms : times)\n        if (accept(ms)) ++matches;\n    return matches;\n}", "int times[]{80, 100, 150};\nauto slow = [](int ms) {\n    return ms > 100;\n};\nint delayed = count_if(times, slow);\nstd::println(\"{}\", delayed);", "1",
    (("auto accept", [An abbreviated function template. The actual closure type is deduced at the call. No function-pointer conversion or type-erased wrapper is required.]),
    ("if (accept(ms)) ++matches;", [The caller supplies the rule; the function controls traversal. `slow` names the callable. `slow(80)` would supply a bool instead.])),
    [When invoking immediately, take a template parameter or an abbreviated `auto` parameter. This spelling takes the callable by value. Use a reference to mutate the caller’s stateful object. Here the standard `ranges::count_if` already implements this loop.], 51),
  (51, "Store a copyable callback", "std::function", "<print>  <functional>", "using Step = std::function<int(int)>;\n\nStep make_step(int start) {\n    return [n = start](int add) mutable {\n        n += add;\n        return n;\n    };\n}", "auto first = make_step(10);\nauto copy = first;\nint a = first(3);\nint b = copy(1);\nstd::println(\"{} {}\", a, b);", "13 11",
    (("using Step = std::function<int(int)>;", [One fixed signature can hold objects of different callable types. This is useful for a replaceable callback or a collection of handlers. The wrapper may allocate.]),
    ("auto copy = first;", [The copy owns a copy of the lambda, including its integer state. The first call advances its counter to 13. The second advances an independent counter to 11.])),
    [`mutable` permits changing the closure’s own captured copy. To alias an existing function object, `std::ref` stores a non-owning wrapper; the referenced object must survive. Calling an empty function wrapper throws `std::bad_function_call`.], 102),
  (52, "Store a move-only callback", "move_only_function", "<functional>  <memory>  <print>", "using Task =\n    std::move_only_function<int()>;\n\nTask make_task(int n) {\n    return [p = std::make_unique<int>(n)]\n    {\n        return *p;\n    };\n}", "auto task = make_task(42);\nif (task) std::println(\"{}\", task());", "42",
    (("std::move_only_function<int()>", [C++23’s owning callable wrapper accepts a target that cannot be copied. This signature takes no arguments and returns an integer.]),
    ("[p = std::make_unique<int>(n)]", [The closure owns its resource. Returning the wrapper moves the target into storage without requiring a copy of the pointer. Calling it does not itself transfer that resource.])),
    [Check a possibly empty move-only wrapper before invoking it. Unlike `std::function`, invoking it empty violates a precondition. For a noncapturing callback passed to a plain function-pointer API, use a compatible lambda without a wrapper.], 16),
  (53, "Dispatch through a base", "virtual · override", "<print>", "struct Base {\n    virtual int rate() const { return 1; }\n    virtual ~Base() = default;\n};\nstruct Rush : Base {\n    int rate() const override {\n        return 3;\n    }\n};\nint price(const Base& plan) {\n    return 4 * plan.rate();\n}", "std::println(\"{}\", price(Rush{}));", "12",
    (("int price(const Base& plan)", [Reference binding preserves the derived object. Member lookup finds Base’s declaration. Virtual dispatch then calls Rush’s final overrider.]),
    ("return 4 * plan.rate();", [The dynamic rate is 3. Passing Base by value instead would slice the argument and compute 4. Mark overrides with `override` so a signature mismatch becomes a diagnostic.])),
    [A virtual destructor supports deletion through a base pointer. Explicit qualification such as `plan.Base::rate()` suppresses virtual dispatch for that call. Default arguments still come from the statically selected declaration.], 101),
  (54, "Fix arguments in a callback", "bind_front · bind_back", "<algorithm>  <functional>  <print>", "int clamp(int x, int lo, int hi) {\n    return std::clamp(x, lo, hi);\n}", "auto percent =\n    std::bind_back(clamp, 0, 100);\nauto upper = std::bind_front(\n    clamp, 42, 0);\nstd::println(\"{} {}\",\n    percent(120), upper(30));", "100 30",
    (("std::bind_back(clamp, 0, 100)", [C++23 binds the suffix. Expand `percent(120)` into `clamp(120, 0, 100)`. The upper limit clips the value to 100.]),
    ("clamp, 42, 0", [`bind_front` fixes the prefix. The incoming argument goes last. `upper(30)` therefore calls `clamp(42, 0, 30)` and returns 30.])),
    [Ordinary bound arguments are stored by value. Prefer a lambda when the arguments need rearranging or a lifetime choice should be visible. For a member pointer, `std::invoke(&Type::method, object, args...)` supplies the receiver explicitly.], 81),
  (55, "Deduce one element type", "template<class T>", "<print>  <string>  <vector>", "template<class T>\nvoid append_twice(std::vector<T>& out,\n                  T value) {\n    out.push_back(value);\n    out.push_back(value);\n}", "std::vector<int> ids{7};\nappend_twice(ids, ids.front());\n\nstd::vector<std::string> names;\nstd::string guest{\"Mo\"};\nappend_twice(names, guest);\nstd::println(\"{} {}\", ids.size(),\n             names.size());", "3 2",
    (("void append_twice(std::vector<T>& out,", [Match the vector’s element type to T. Both pushes update the supplied vector. Putting `typename` instead of `class` in the parameter list means the same thing here.]),
    ("append_twice(ids, ids.front());", [The second parameter takes a value before either push. A borrowed element reference could dangle after the first append reallocates. A copy here is a correctness choice.])),
    [Two deduced occurrences of T must agree; deduction generally does not search for a common type. A string literal is not a string. Construct the desired argument explicitly or select the specialization first when an implicit conversion is appropriate.], 19),
  (56, "Deduce the array length", "array<T, N>", "<print>  <array>  <cstddef>", "template<class T, std::size_t N>\nauto last(const std::array<T, N>& a) {\n    static_assert(N > 0);\n    return a[N - 1];\n}", "std::array codes{4, 7, 9};\nstd::println(\"{}\", last(codes));", "9",
    (("template<class T, std::size_t N>", [T is a type; N is a compile-time value. Each array length produces a different type. The reference keeps that type available for deduction.]),
    ("std::array codes{4, 7, 9};", [Class template argument deduction (CTAD) selects `std::array<int, 3>`. Calling last deduces T and N from the array. `static_assert` rejects zero length at instantiation.])),
    [Use a fixed array for an owned, fixed-size sequence. If a function only needs a contiguous read-only interval, accept `std::span<const T>` instead. It also works with vectors, and its dynamic size need not be a template argument.], 74),
  (57, "Detect an available operation", "requires · if constexpr", "<print>  <array>  <concepts>", "template<class T>\nconcept HasSize = requires(const T& x) {\n    { x.size() } -> std::integral;\n};\ntemplate<class T>\nauto count(const T& x) {\n    if constexpr (HasSize<T>)\n        return x.size();\n    else return 1;\n}", "std::array values{3, 4, 5};\nstd::println(\"{} {}\", count(values),\n             count(42));", "3 1",
    (("{ x.size() } -> std::integral;", [This compound requirement tests the expression on a const object and constrains its result type. No call is performed by the requirement. A bare `x.size();` would only test validity.]),
    ("if constexpr (HasSize<T>)", [The integer specialization discards the size branch. An ordinary runtime if would still require both branches to compile. Each specialization deduces the result type of its surviving return.])),
    [Use a constraint on a signature to control whether a function participates. Use `if constexpr` inside a viable function to select its implementation. A `requires` expression checks syntax; it cannot prove a semantic property such as sortedness.], 58),
  (58, "Select a constrained overload", "concepts", "<print>  <concepts>", "template<class T>\nint rank(T) { return 0; }\n\ntemplate<std::integral T>\nint rank(T) { return 1; }\n\ntemplate<std::signed_integral T>\nint rank(T) { return 2; }", "std::println(\"{} {} {}\", rank(7),\n             rank(7u), rank(7.0));", "2 1 0",
    (("template<std::integral T>", [A constrained type parameter. The same requirement can appear as `requires std::integral<T>` after the template parameter list or as `std::integral auto` on a function parameter.]),
    ("template<std::signed_integral T>", [This standard concept refines integral. For the signed int both constraints hold and the more constrained overload wins. Unsigned satisfies just the integral one. Double uses the fallback.])),
    [Concept subsumption depends on shared underlying constraints, not arbitrary mathematical implication. Build a refinement from the named base concept. Remember that `bool` satisfies `std::integral` too.], 57),
  (59, "Preserve the caller’s argument", "forward<T>", "<print>  <utility>", "void send(int&) { std::println(\"L\"); }\nvoid send(int&&) { std::println(\"R\"); }\n\ntemplate<class T>\nvoid relay(T&& arg) {\n    send(std::forward<T>(arg));\n}", "int value = 7;\nrelay(value);\nrelay(7);", "L\nR",
    (("void relay(T&& arg)", [T is deduced here. An int lvalue deduces T as `int&`, collapsing the parameter to `int&`. The literal deduces T as int, giving `int&&`.]),
    ("send(std::forward<T>(arg));", [The expression naming arg is an lvalue in both calls. Forward casts it according to the original deduction, so the selected overload changes from L to R.])),
    [Use this in a generic wrapper that passes an argument onward. `std::move` would offer even the caller’s named int as an rvalue. A parameter such as `const T&&` is not a forwarding reference.], 15),
  (60, "Require constant evaluation", "constexpr · consteval", "<print>", "consteval int square(int n) {\n    return n * n;\n}\nconstexpr int mode(int n) {\n    if consteval {\n        return square(n);\n    } else {\n        return n;\n    }\n}\nconstinit int hits = square(2);", "constexpr int a = mode(3);\nint b = mode(3);\nstd::println(\"{} {} {}\",\n    a, b, ++hits);", "9 3 5",
    (("consteval int square(int n)", [Ordinary calls to this immediate function must yield constant expressions. A constexpr function, by contrast, can run either during constant evaluation or at runtime.]),
    ("if consteval", [C++23 selects this branch during constant evaluation. Initializing a requires it. The ordinary automatic variable b takes the other branch, even if optimized into a constant.])),
    [`constinit` requires static initialization of a variable with static or thread storage duration. It does not make the object read-only; incrementing hits is legal. Use `static_assert` to enforce a constant condition at compilation.], 10),
  (61, "Switch from tokens to lines", "getline · streams", "<iostream>  <sstream>  <string>", "", "std::istringstream in{\n    \"2\\n  red fox\\nblue\\n\"};\nint count{};\nif (!(in >> count)) return 1;\nstd::string s;\nstd::getline(in, s);\nstd::cout << '[' << s << \"]\\n\";\nwhile (std::getline(in, s))\n    std::cout << '[' << s << \"]\\n\";", "[]\n[  red fox]\n[blue]",
    (("if (!(in >> count)) return 1;", [Formatted extraction skips leading whitespace, reads the integer, then leaves the following newline. Testing the stream checks whether the read succeeded.]),
    ("std::getline(in, s);", [The immediately pending newline yields an empty string. The next call keeps the spaces before red. The final line can be read successfully even without a trailing newline.])),
    [To discard the rest of a known header line, use `ignore` through the next newline. `getline(in >> std::ws, s)` skips all leading whitespace, including blank lines and indentation. Choose according to the grammar of the input.], 111),
  (62, "Read records from a file", "std::ifstream", "<print>  <fstream>  <string>", "", "std::ifstream input{\"scores.txt\"};\nif (!input) return 1;\n\nstd::string name;\nint score{};\nint best{};\nstd::string winner;\nwhile (input >> name >> score) {\n    if (winner.empty() || score > best) {\n        winner = name;\n        best = score;\n    }\n}\nif (!winner.empty())\n    std::println(\"{} {}\", winner, best);", "Ada 9",
    (("std::ifstream input{\"scores.txt\"};", [Open the file as a local resource owner. Check the stream immediately. Leaving the scope closes it automatically, even when the function returns early.]),
    ("while (input >> name >> score)", [The loop body runs only after both fields were read. The first record establishes a winner even for negative scores. Strict greater-than keeps the first winner in a tie.])),
    [This loop assumes well-formed whitespace-separated records. For diagnostics on malformed input, read one physical line at a time and parse it separately. A function accepting `std::istream&` can also consume an in-memory `std::istringstream` in a test.], 89),
  (63, "Format an owned string or print", "format · println", "<format>  <print>", "", "auto key = std::format(\n    \"{0}/{1:04}/{0}\", \"A\", 7);\nstd::println(\"{}\", key);\nstd::println(\"{{{:#x}}}\", 42);\nstd::println(\"[{:>7.{}f}]\", 3.5, 2);", "A/0007/A\n{0x2a}\n[   3.50]",
    (("\"{0}/{1:04}/{0}\"", [Explicit positions start at zero. The second field uses minimum width four and zero padding. `std::format` returns a string. For direct output, C++23 `std::println` adds a newline.]),
    ("\"[{:>7.{}f}]\"", [The value is right-aligned in width seven. The next argument supplies precision two. The visible brackets make the three spaces observable.])),
    [`{{` and `}}` emit literal braces. `#x` requests hexadecimal with a prefix. Don’t mix numbered and automatic argument positions. For an existing output string, `std::format_to(std::back_inserter(out), "{}", x)` appends without first returning a separate string.], 109),
  (64, "Write to a limited buffer", "format_to_n", "<print>  <format>  <cstddef>", "std::size_t needed(unsigned id) {\n    char buf[4];\n    auto r = std::format_to_n(\n        buf, 4, \"{}\", id);\n    return r.size;\n}", "std::println(\"{}\", needed(12345));", "5",
    (("auto r = std::format_to_n(", [Give a writable destination, maximum count and format string. Four characters can be written to the local array. No terminating zero is appended.]),
    ("return r.size;", [The result reports how many characters the full formatting operation needed. The iterator `r.out` instead points just past the characters actually written. Here the two measurements are 5 and 4.])),
    [Use `r.out - buf` for the length of the stored prefix. If a C-style consumer requires termination, reserve a separate slot and write a zero there. Check truncation before accepting the prefix as a complete field.], 112),
  (65, "Make time units explicit", "std::chrono", "<chrono>  <print>", "using namespace std::chrono_literals;\nnamespace ch = std::chrono;", "auto t = 1s + 500ms;\nusing S = ch::seconds;\nusing F = ch::duration<double>;\nauto a = ch::duration_cast<S>(t);\nF b = t;\nstd::println(\"{} {}\",\n    t.count(), a.count());\nstd::println(\"{:.1f}\", b.count());\nstd::println(\"{}\",\n    ch::floor<S>(-t).count());", "1500 1\n1.5\n-2",
    (("auto t = 1s + 500ms;", [Duration addition chooses a common unit. Here it is milliseconds, so the raw count is 1500. Keep the duration typed until the boundary that needs a number.]),
    ("ch::duration_cast<S>(t)", [The integral seconds conversion truncates toward zero. A floating representation preserves 1.5. Flooring the negative duration gives −2 rather than −1.])),
    [Choose `ceil` for a minimum delay and `floor` for a maximum budget. A time point is a location on a particular clock. Subtract two time points of the same clock to get a duration. Use `steady_clock` for elapsed time.], 113),
  (66, "Validate an integer conversion", "in_range · cmp_less", "<print>  <utility>  <vector>", "", "std::vector v{8, 9};\nint i = -1;\nusing Size = decltype(v.size());\nstd::println(\"{}\",\n    std::cmp_less(i, v.size()));\nstd::println(\"{}\",\n    std::in_range<Size>(i));\nif (std::in_range<Size>(i)) {\n    auto k = static_cast<Size>(i);\n    if (k < v.size())\n        std::println(\"{}\", v[k]);\n}", "true\nfalse",
    (("std::cmp_less(i, v.size())", [In mathematical order −1 is less than three. The helper compares different signedness without converting the negative number to a large unsigned value. That still does not make −1 a valid index.]),
    ("std::in_range<Size>(i)", [Test representability in the vector’s size type. Only then cast. The second check compares the representable position with the current element count.])),
    [Conversion safety and bounds safety are distinct. Similarly, an arithmetic result can overflow before assignment to a wider variable. Widen an operand first and check the remaining range when the inputs are not bounded.], 19),
  (67, "Wait before using a result", "std::jthread", "<print>  <thread>", "", "int result{};\n{\n    std::jthread worker{[&result] {\n        result = 6 * 7;\n    }};\n}\nstd::println(\"{}\", result);", "42",
    (("std::jthread worker{[&result] {", [Start a worker whose callable borrows the integer. The integer is declared before the inner scope, so it stays alive until after the worker has finished.]),
    ("result = 6 * 7;", [There is one writer. Main reads only after the nested scope ends. A joinable jthread requests stop and joins on destruction. The completed join orders this write before the print.])),
    [Moving the print inside the worker’s scope without another synchronization point would allow a data race. A stop request alone does not force arbitrary work to stop. Choose a future when the worker needs to return a value or propagate an exception.], 68),
  (68, "Serialize an update", "lock_guard", "<print>  <thread>  <mutex>", "int collect(int a, int b) {\n    int total{};\n    std::mutex gate;\n    auto add = [&](int n) {\n        std::lock_guard lock{gate};\n        total += n;\n    };\n    {\n        std::jthread left{add, a};\n        std::jthread right{add, b};\n    }\n    return total;\n}", "std::println(\"{}\", collect(3, 7));", "10",
    (("std::lock_guard lock{gate};", [Lock the shared mutex on construction. Keep the guard named: an unnamed temporary would be destroyed at the semicolon. Leaving the scope unlocks even during unwinding.]),
    ("total += n;", [Both workers protect the entire read–modify–write with the same mutex. Their order does not matter to this sum. The worker scope ends before main uses the result.])),
    [A join waits for completion. It does not by itself prevent two workers from racing with each other. For several distinct mutexes, `std::scoped_lock lock{a, b};` acquires them together using a deadlock-avoidance algorithm.], 69),
  (69, "Wait for a condition", "condition_variable", "<condition_variable>  <mutex>  <print>\n<thread>", "", "std::mutex m;\nstd::condition_variable cv;\nint value{};\nstd::jthread send{[&] {\n    {\n        std::lock_guard guard{m};\n        value = 7;\n    }\n    cv.notify_one();\n}};\nstd::unique_lock lock{m};\ncv.wait(lock, [&] { return value; });\nint copy = value;\nlock.unlock();\nstd::println(\"{}\", copy);", "7",
    (("value = 7;", [The producer changes shared state while holding m, releases the lock and then notifies. Even if the notification comes early, the stored state remains observable.]),
    ("cv.wait(lock, [&] { return value; });", [The predicate is checked under the lock. When false, wait atomically releases the lock and blocks. It reacquires the lock before checking again, including after spurious wakeups.])),
    [Use `unique_lock` when waiting requires unlock and relock. Copy the result under the mutex and do unrelated work after releasing it. This protocol reserves zero for “not ready”. Use a separate flag or an optional to transmit every integer.], 72),
  (70, "Get a result or an exception", "async · future", "<future>  <print>  <stdexcept>", "using Bad = std::invalid_argument;\nint load(int id) {\n    if (id < 0) throw Bad(\"id\");\n    return id;\n}", "auto result = std::async(\n    std::launch::async, load, -1);\ntry {\n    int n = result.get();\n    std::println(\"{}\", n);\n} catch (const Bad& e) {\n    std::println(\"rejected {}\",\n        e.what());\n}", "rejected id",
    (("std::launch::async, load, -1", [Explicit asynchronous launch requests a separate thread of execution. Store the returned future. The default policy can also permit deferred evaluation.]),
    ("int n = result.get();", [Wait if needed, consume the shared result and rethrow a stored exception here. The negative id causes the handler to run. An ordinary future cannot be read a second time with get.])),
    [An exception escaping a raw thread function instead calls `std::terminate`. Discarding a future returned by async can block at the end of the statement. Retain the handles if independent work should overlap.], 47),
  (71, "Count events atomically", "fetch_add", "<atomic>  <print>  <thread>", "", "std::atomic<int> hits{};\nauto record = [&] {\n    using std::memory_order_relaxed;\n    for (int i = 0; i < 100; ++i)\n        hits.fetch_add(\n            1, memory_order_relaxed);\n};\n{\n    std::jthread a{record};\n    std::jthread b{record};\n}\nstd::println(\"{}\", hits.load());", "200",
    (("hits.fetch_add(", [A single atomic read–modify–write. An expression like `hits = hits + 1` would instead be a load and a separate store. Two such updates can lose a count.]),
    ("1, memory_order_relaxed", [Relaxed ordering is enough because only this integer is shared here. The completed joins order both workers before the final read. Atomicity does not guarantee a lock-free implementation.])),
    [Do not use a relaxed counter alone to announce that unrelated data is ready. For one-way publication a release store can synchronize with an acquire load that reads it. For a compound invariant start with a mutex.], 68),
  (72, "Cancel a blocked worker", "stop_token", "<condition_variable>  <mutex>  <print>\n<stop_token>  <thread>", "", "std::mutex m;\nstd::condition_variable_any cv;\nbool ready{};\nauto work = [&](std::stop_token st) {\n    std::unique_lock lock{m};\n    bool ok = cv.wait(lock, st, [&] {\n        return ready;\n    });\n    lock.unlock();\n    if (!ok) std::println(\"stopped\");\n};\nstd::jthread worker{work};\nworker.request_stop();", "stopped",
    (("auto work = [&](std::stop_token st) {", [The jthread supplies its token because the callable accepts one. The condition variable and mutex are declared before the worker and remain alive through its join.]),
    ("bool ok = cv.wait(lock, st, [&] {", [This interruptible overload belongs to condition_variable_any. It returns whether the predicate became true. Here ready stays false, so the stop request leads to the stopped message.])),
    [The stop state persists even if the request happens before the worker enters wait. For a queue, separately decide whether stopping abandons pending work or drains it first. A stop request is cooperative cancellation, not thread termination.], 69),
  (73, "Pack or borrow fields", "tuple · tie · apply", "<print>  <tuple>", "int encode(int major, int minor) {\n    return 100 * major + minor;\n}", "int major{2}, minor{7};\nauto saved = std::tuple{major, minor};\nauto fields = std::tie(major, minor);\n++major;\n\nstd::println(\"{} {}\",\n    std::apply(encode, saved),\n    std::apply(encode, fields));\nstd::tie(major, std::ignore) = saved;\nstd::println(\"{}\", major);", "207 307\n2",
    (("auto fields = std::tie(major, minor);", [Deduction with `std::tuple{...}` stores values here. `tie` builds a tuple of references. Copying that tuple still gives references to the same integers.]),
    ("std::apply(encode, fields)", [Expand the two elements into two function arguments. The current major is 3, so the call computes 307. The independent snapshot still encodes 207.])),
    [Tuple assignment updates corresponding elements. Assigning into `tie` therefore writes through the references. `std::ignore` discards its position. For unrelated fields used throughout a program, a struct gives the positions stable names.], 3),
  (74, "Keep a fixed lookup table", "array · at", "<print>  <array>  <string_view>\n<optional>  <cstddef>", "using Text = std::string_view;\nconstexpr std::array<Text, 3> names{\n    \"idle\", \"busy\", \"done\"};\n\nstd::optional<Text> name(std::size_t id) {\n    if (id >= names.size())\n        return std::nullopt;\n    return names[id];\n}", "std::println(\"{} {}\",\n    name(1).value_or(\"?\"),\n    name(3).value_or(\"?\"));", "busy ?",
    (("constexpr std::array<Text, 3> names{", [An array owns its three elements. Those elements are views of literals with static storage duration. Spelling the element type prevents deduction of an array of character pointers.]),
    ("if (id >= names.size())", [Check the index once. Position three is one past the final slot, so the function returns absence before subscripting.])),
    [Use `at` when an out-of-range index is an exception, or `[]` after establishing the bound. This lookup returns a view by value; it does not expose a reference to an array slot. For a span over this table, the elements would be const views.], 56),
  (75, "Retrieve a type at runtime", "any · any_cast", "<print>  <any>  <string>", "", "std::any field = 7;\nif (auto count =\n        std::any_cast<int>(&field))\n    ++*count;\nstd::println(\"{}\",\n    std::any_cast<int>(field));\nfield = std::string{\"seven\"};\nauto p = std::any_cast<int>(&field);\nstd::println(\"{}\", p == nullptr);", "8\ntrue",
    (("std::any field = 7;", [The object owns an int. A pointer cast asks for that exact stored type, not a conversion. Incrementing through a successful probe updates the stored integer.]),
    ("field = std::string{\"seven\"};", [The old integer is gone. A fresh pointer probe for int now yields null. A value cast to a mismatched type would throw `std::bad_any_cast`.])),
    [Use `std::any` for an open-ended set of copyable types when the consumer knows what to request. Prefer a variant when the alternatives are known: it lets the compiler check every visitor call. An empty any is distinct from any holding an empty string.], 53),
  (76, "Take the next job safely", "queue · deque", "<print>  <queue>  <string>  <utility>", "", "std::queue<std::string> pending;\npending.push(\"compile\");\npending.emplace(\"test\");\n\nwhile (!pending.empty()) {\n    auto job = std::move(pending.front());\n    pending.pop();\n    std::println(\"{} {}\", job,\n                 pending.size());\n}", "compile 1\ntest 0",
    (("pending.emplace(\"test\");", [Construct a string at the back. The queue presents a first-in, first-out interface. Its default storage is `std::deque`, with efficient operations at both ends.]),
    ("auto job = std::move(pending.front());", [Take the value while the element is alive. Plain auto creates a separate string. Then pop destroys the stored element. A reference to front could not be used after pop.])),
    [`front` and `pop` both require a nonempty queue. Pop returns void. If you also need iteration or random access, use the deque itself. Its storage is not contiguous, so it cannot back a span over the whole sequence.], 107),
  (77, "Break a priority tie", "priority_queue", "<print>  <queue>  <tuple>  <vector>", "struct Job { int due, id; };\nstruct Later {\n    bool operator()(Job a, Job b) const {\n        return std::tie(a.due, a.id)\n             > std::tie(b.due, b.id);\n    }\n};", "std::priority_queue<Job,\n    std::vector<Job>, Later> jobs;\njobs.push({8, 2});\njobs.push({4, 9});\njobs.push({4, 3});\nwhile (!jobs.empty()) {\n    auto job = jobs.top();\n    jobs.pop();\n    std::print(\"{}:{} \", job.due, job.id);\n}", "4:3 4:9 8:2",
    (("> std::tie(b.due, b.id);", [The tuple compares due time first and id second. Here true means the left job has lower priority. The earliest time and then the smallest id reach the top.]),
    ("auto job = jobs.top();", [The queue exposes the winner by const reference. Copy the small record before pop rearranges the heap. The next call to top sees a different winner.])),
    [Choose a heap for a changing set when you repeatedly need only the best element. Access to top is constant time. Restoring the heap on insertion or removal takes logarithmically many comparisons. The backing vector can also grow.], 96),
  (78, "Hash a compound key", "unordered_map", "<print>  <cstddef>  <functional>\n<unordered_map>", "struct Cell {\n    int x, y;\n    bool operator==(const Cell&) const\n        = default;\n};\nstruct Hash {\n    std::size_t operator()(Cell c) const {\n        auto hash = std::hash<int>{};\n        return hash(c.x)\n             ^ (hash(c.y) << 1);\n    }\n};", "std::unordered_map<Cell, int, Hash> heat;\n++heat[{1, 2}];\n++heat[{2, 1}];\n++heat[{1, 2}];\nstd::println(\"{} {}\", heat.size(),\n             heat.at({1, 2}));", "2 2",
    (("bool operator==(const Cell&) const", [The default equality compares both coordinates. The two visits to (1, 2) identify the same key. Swapping the coordinates produces a different key.]),
    ("std::unordered_map<Cell, int, Hash> heat;", [Supply a callable type in the third template slot. The hash narrows the search to a bucket. Equality distinguishes colliding keys. Equal keys must produce the same hash.])),
    [The simple combiner illustrates the required interface; it can cluster badly on grids. Select a well-distributed combiner for real data. When equality ignores a field, hashing must ignore it too. Keep the hash and equality stable while the key is stored.], 21),
  (79, "Sort, compact, then erase", "ranges::unique", "<print>  <algorithm>  <vector>", "", "std::vector ids{7, 2, 7, 2, 9};\nstd::ranges::sort(ids);\nauto tail = std::ranges::unique(ids);\nstd::println(\"{} {}\", ids.size(),\n             tail.size());\nids.erase(tail.begin(), tail.end());\nfor (int id : ids)\n    std::print(\"{} \", id);", "5 2\n2 7 9",
    (("auto tail = std::ranges::unique(ids);", [The algorithm collapses adjacent equal elements. Sorting first makes all copies of a key adjacent. The returned subrange starts just after the logical result.]),
    ("ids.erase(tail.begin(), tail.end());", [Unique has not changed the size. The vector still has five objects; the last two are not meaningful result values. Erase the tail to leave three.])),
    [This approach returns sorted values. To preserve first occurrence order, use a separate set of seen keys and append to a vector only when insertion succeeds. For already grouped input, a separate sort may be unnecessary.], 25),
  (80, "Batch without copying", "iota · chunk", "<print>  <ranges>", "namespace v = std::views;", "auto ids = v::iota(1, 8);\nfor (auto batch : ids | v::chunk(3)) {\n    int sum{};\n    for (int id : batch) sum += id;\n    std::print(\"[{}]\", sum);\n}", "[6][15][7]",
    (("auto ids = v::iota(1, 8);", [The upper endpoint is excluded. The view generates seven integers starting at 1. There is no vector of seven elements to allocate or populate.]),
    ("ids | v::chunk(3)", [Each outer element is itself a range. The groups are 1–3, 4–6 and 7. The last one is not padded. The requested chunk size must be positive.])),
    [Use C++23 `slide(3)` instead for overlapping, complete windows. With an input-only range, consume a chunk before advancing the outer traversal. Saving an inner range is not a guarantee that its elements remain available.], 36),
  (81, "Invoke a member uniformly", "std::invoke", "<print>  <functional>", "struct Row {\n    int price;\n    int cost(int units) const {\n        return units * price;\n    }\n};", "Row pen{3};\nauto field = &Row::price;\nauto method = &Row::cost;\nstd::invoke(field, pen) = 4;\nstd::println(\"{} {}\", pen.*field,\n    std::invoke(method, &pen, 5));", "4 20",
    (("std::invoke(field, pen) = 4;", [The selector identifies a member, not an address inside a particular row. Supplying pen completes the selection. For this mutable object the expression returns an int reference.]),
    ("std::invoke(method, &pen, 5)", [Supply the object or its pointer first, followed by the ordinary arguments. This behaves like calling cost with 5 on the updated pen.])),
    [Generic algorithms use these invocation rules for projections. That is why `&Row::price` and a lambda extracting price can play the same role. `std::invoke_r<R>` in C++23 also requests a particular return type, including void to discard a result.], 50),
  (82, "Visit two variants", "std::visit<R>", "<print>  <variant>", "struct Flat { int fee; };\nstruct Metered { int rate; };\nusing Plan = std::variant<Flat, Metered>;\nusing Usage = std::variant<int, double>;\n\nstruct Price {\n    int operator()(Flat p, double) const {\n        return p.fee;\n    }\n    double operator()(Metered p,\n                      double n) const {\n        return p.rate * n;\n    }\n};", "Plan plan = Flat{9};\nUsage units = 2.5;\nauto cost = [&] {\n    return std::visit<double>(\n        Price{}, plan, units);\n};\nstd::println(\"{:.1f}\", cost());\nplan = Metered{3};\nstd::println(\"{:.1f}\", cost());", "9.0\n7.5",
    (("Price{}, plan, units", [Visit supplies one active value from each variant, in argument order. Two plans and two usage types give four possible calls. The integer usage converts to double for either plan.]),
    ("return std::visit<double>(", [The flat overload returns int and the metered overload returns double. The explicit result type converts both to double. Ordinary visit would reject the different result types.])),
    [All four combinations must be valid even though this run uses only the two with fractional usage. If a new alternative makes one pairing nonsensical, represent that outcome in a handler or remove the impossible combination from the model.], 75),
  (83, "Translate and recover errors", "transform_error", "<print>  <expected>  <string_view>", "using Text = std::string_view;\nusing Port = std::expected<int, Text>;\n\nPort choose(std::expected<int, int> src) {\n    return src.transform_error([](int e) {\n        return e == 2 ? Text{\"absent\"}\n                      : Text{\"invalid\"};\n    }).or_else([](Text e) -> Port {\n        if (e == \"absent\") return 443;\n        return std::unexpected(e);\n    });\n}", "auto a = choose(80);\nauto b = choose(std::unexpected(2));\nauto c = choose(std::unexpected(7));\nstd::println(\"{} {} {}\", a.value(),\n             b.value(), c.error());", "80 443 invalid",
    (("return src.transform_error([](int e) {", [Replace an integer error with a text view. The success type stays int. A successful input bypasses the translation entirely.]),
    ("}).or_else([](Text e) -> Port {", [This callback can change failure into success. It supplies 443 only for absence. For other errors it returns a new failure with the original diagnostic.])),
    [Use `value_or` when all errors have the same cheap fallback. Use `or_else` to discriminate between causes. The three known inputs justify the final accesses; branch on engagement for unknown results.], 45),
  (84, "Replace a path suffix", "filesystem::path", "<print>  <filesystem>", "namespace fs = std::filesystem;", "fs::path archive = \"out\";\narchive /= \"logs.tar.gz\";\nauto index = archive;\nindex.replace_extension(\"idx\");\nstd::println(\"{}\",\n    archive.stem().string());\nstd::println(\"{}\",\n    index.generic_string());", "logs.tar\nout/logs.tar.idx",
    (("archive /= \"logs.tar.gz\";", [Append a relative path component using the platform’s path syntax. The stem of this filename excludes only its final extension. No file is opened.]),
    ("index.replace_extension(\"idx\");", [The operation mutates its receiver. Copy the original path first to keep both names. A leading period is supplied when the replacement needs one.])),
    [`generic_string` uses generic slash separators. A lexical transformation does not prove that a location exists or that two paths resolve to the same file. Handle errors from the actual filesystem operation separately.], 110),
  (85, "Split at the first equals sign", "find · npos", "<print>  <initializer_list>  <optional>\n<string_view>", "using Text = std::string_view;\n\nstd::optional<Text> value(Text field) {\n    auto pos = field.find('=');\n    if (pos == Text::npos)\n        return std::nullopt;\n    return field.substr(pos + 1);\n}", "for (Text s : {\"id=a=b\", \"id=\", \"id\"})\n    std::println(\"[{}]\",\n        value(s).value_or(\"?\"));", "[a=b]\n[]\n[?]",
    (("if (pos == Text::npos)", [A miss returns the unsigned sentinel `npos`. Check before adding one: `npos + 1` wraps to zero, which would select the entire field.]),
    ("return field.substr(pos + 1);", [With no count, the view runs to the end. Starting exactly at the end is valid: `id=` has a present, empty value. The second equals sign in `id=a=b` belongs to the value.])),
    [Use `contains` for a yes or no answer. Use `find` for the offset and `rfind` when the last separator matters. The optional here owns a view, so the caller must keep the original characters alive.], 86),
  (86, "Trim a borrowed field", "find_first_not_of", "<print>  <string_view>", "using Text = std::string_view;\n\nText trim(Text s) {\n    constexpr Text blanks{\" \\t\"};\n    auto a = s.find_first_not_of(blanks);\n    if (a == Text::npos) return {};\n    auto b = s.find_last_not_of(blanks);\n    return s.substr(a, b - a + 1);\n}", "std::println(\"[{}] [{}]\",\n    trim(\"\\t Ada  \"), trim(\"  \"));", "[Ada] []",
    (("auto a = s.find_first_not_of(blanks);", [Treat the argument as a set of characters. Skip spaces and tabs in any order. An empty or all-blank input has no first nonblank character.]),
    ("return s.substr(a, b - a + 1);", [Both endpoints are included. The second argument is a count, so a one-character field with equal endpoints still needs a count of one.])),
    [The two searches inspect the edges. Slicing a string view copies no characters. To keep the result after the input buffer is reused, construct `std::string{trim(line)}`. Add carriage return and newline to the set only if the input grammar calls for it.], 31),
  (87, "Edit an owned string", "erase · replace · append", "<print>  <string>  <string_view>", "", "std::string line{\"build=dev#local\"};\nif (auto i = line.find('#');\n    i != line.npos)\n    line.erase(i);\n\nconstexpr std::string_view old{\"dev\"};\nif (auto i = line.find(old);\n    i != line.npos)\n    line.replace(i, old.size(), \"v2\");\nline.append(\";ok\");\nstd::println(\"{}\", line);", "build=v2;ok",
    (("line.erase(i);", [A position without a count removes the suffix starting there. The marker goes too. Supplying a count of one would erase just the marker.]),
    ("line.replace(i, old.size(), \"v2\");", [Replace three characters at the match with two. The count describes the old text. A string can grow or shrink; the caller never shifts the tail by hand.])),
    [Use `append` or `+=` to add text and `push_back` for one character. A middle edit can move the entire suffix. After mutating the string, obtain fresh views and iterators before reading it again. Here `old` points into a literal, not into `line`.], 84),
  (88, "Join fields with a separator", "views::join_with", "<print>  <array>  <ranges>  <string>\n<string_view>", "using Text = std::string_view;", "std::array<Text, 3> fields{\n    \"lib\", \"\", \"io\"};\nauto chars = fields\n    | std::views::join_with('/');\nauto path =\n    std::ranges::to<std::string>(chars);\nfields[0] = \"src\";\nstd::println(\"{}\", path);", "lib//io",
    (("| std::views::join_with('/');", [C++23 inserts a slash between adjacent ranges. The empty middle field contributes no characters but has a neighbor on each side. Three fields give two separators.]),
    ("std::ranges::to<std::string>(chars);", [Materialize the characters once. Reassigning the first view later cannot change the string. Traversing the lazy view for the first time after that edit would see `src`.])),
    [Use `views::join` to flatten without a separator. To skip empty fields, filter them before joining. For a separator with several characters, pass a string view: a raw character array also contains its terminating zero.], 33),
  (89, "Reject a partial record", "istringstream", "<print>  <optional>  <sstream>  <string>\n<utility>", "struct Row {\n    std::string name;\n    int score;\n};\n\nstd::optional<Row> parse(std::string s) {\n    std::istringstream in{std::move(s)};\n    Row row{};\n    if (!(in >> row.name >> row.score))\n        return std::nullopt;\n    char extra;\n    if (in >> extra) return std::nullopt;\n    return row;\n}", "std::println(\"{} {} {}\",\n    parse(\"Ada 9  \").has_value(),\n    parse(\"Bo 4x\").has_value(),\n    parse(\"Cal\").has_value());", "true false false",
    (("if (!(in >> row.name >> row.score))", [Both formatted extractions must succeed. A missing integer fails. A numeric prefix like 4 in `4x` succeeds and leaves x unread.]),
    ("if (in >> extra) return std::nullopt;", [Formatted character extraction skips whitespace by default. If it still finds a character, reject the line. Reaching the end here is the desired outcome.])),
    [Use `getline` on the file and parse each line independently so a missing score cannot consume the next record. This grammar permits trailing whitespace. For a locale-independent integer token, `from_chars` gives you the first unconsumed position directly.], 44),
  (90, "Chain optional values", "optional::and_then", "<print>  <optional>  <string_view>", "using Text = std::string_view;\n\nstd::optional<bool> parse(Text s) {\n    if (s == \"yes\") return true;\n    if (s == \"no\") return false;\n    return std::nullopt;\n}\n\nText label(std::optional<Text> raw) {\n    return raw.and_then(parse)\n        .transform([](bool yes) -> Text {\n            return yes ? \"on\" : \"off\";\n        }).value_or(\"?\");\n}", "std::println(\"{} {} {} {}\",\n    label(\"yes\"), label(\"no\"),\n    label(\"bad\"), label(std::nullopt));", "on off ? ?",
    (("return raw.and_then(parse)", [`parse` already returns an optional. C++23 `and_then` keeps the result one level deep. With no input, it skips the call and returns an empty optional of bool.]),
    (".transform([](bool yes) -> Text {", [This callback returns plain text. `transform` wraps it in an optional. An engaged false still reaches the callback and selects `off`.])),
    [Use `value_or` for a cheap final value. For a lazy fallback returning another optional, use `or_else`. Here bad and missing settings both become a question mark. If those causes matter, preserve them with `expected` instead.], 45),
  (91, "Update map entries in place", "auto& [key, value]", "<print>  <map>  <string>", "", "std::map<std::string, int> stock{\n    {\"tea\", 3}, {\"milk\", 0}, {\"oil\", 2}};\nfor (auto& [name, count] : stock) {\n    if (name != \"milk\") ++count;\n}\nstd::println(\"{} {} {}\", stock.at(\"tea\"),\n    stock.at(\"milk\"), stock.at(\"oil\"));", "4 0 3",
    (("for (auto& [name, count] : stock) {", [Each element is a pair with a const key and a writable mapped value. The reference binds to that stored pair. Assigning to the key would violate the map’s ordering and is ill-formed.]),
    ("if (name != \"milk\") ++count;", [Increment every entry except milk. The later read uses the map itself, so the output distinguishes a real update from a change to a local copy.])),
    [For a single known key use `find` or `at` instead of a full traversal. The loop is useful when a rule can affect many entries. Use `const auto& [key, value]` for read-only traversal. `at` throws `std::out_of_range` on a miss.], 92),
  (92, "Search with a borrowed key", "less<> · map::find", "<print>  <functional>  <map>  <string>\n<string_view>", "using Stock = std::map<\n    std::string, int, std::less<>>;", "Stock stock{{\"tea\", 4}, {\"teapot\", 1}};\nstd::string_view order{\"tea:2\"};\nauto name = order.substr(0, 3);\nif (auto it = stock.find(name);\n    it != stock.end())\n    std::println(\"{} {}\",\n        it->first, it->second);\nelse\n    std::println(\"missing\");", "tea 4",
    (("std::string, int, std::less<>>;", [The map owns string keys. The transparent comparator allows compatible lookup types. The first closing angle ends `less<>`; the next ends `map`.]),
    ("if (auto it = stock.find(name);", [The view stops before the colon. No owning search string is needed and there is no requirement for a zero byte at the slice boundary. The map retains no reference to this probe.])),
    [An ordered map uses logarithmically many comparisons. For a hash table, heterogeneous lookup requires both a transparent hasher and a transparent equality predicate. Equivalent strings and views must hash identically.], 22),
  (93, "Find both extremes", "minmax_element", "<print>  <algorithm>  <functional>  <span>", "namespace r = std::ranges;\n\nvoid report(std::span<const int> xs) {\n    auto [lo, hi] =\n        r::minmax_element(xs);\n    if (lo == xs.end()) {\n        std::println(\"empty\");\n        return;\n    }\n    std::println(\"{}@{} {}@{}\",\n        *lo, lo - xs.begin(),\n        *hi, hi - xs.begin());\n}", "int scores[]{7, 2, 2, 7};\nreport(scores);\nreport({});", "2@1 7@3\nempty",
    (("r::minmax_element(xs);", [The result holds two positions, not two copied scores. Ties select the first minimum and the last maximum. In contrast, `max_element` alone returns the first maximum.]),
    ("if (lo == xs.end()) {", [Empty input returns two end iterators. Test before dereferencing either one. Subtracting the span’s begin iterator gives a zero-based position.])),
    [One linear scan finds both extremes without rearranging the input. The range overload of `ranges::minmax` returns values and requires nonempty input. For records, pass a projection to compare just one field.], 95),
  (94, "Group work without sorting", "stable_partition", "<print>  <algorithm>  <functional>\n<vector>", "struct Job { int id; bool ready; };", "std::vector<Job> jobs{\n    {1, false}, {2, true},\n    {3, true}, {4, false}};\nauto tail =\n    std::ranges::stable_partition(\n        jobs, &Job::ready);\nfor (auto job : jobs)\n    std::print(\"{} \", job.id);\nstd::print(\"| \");\nfor (auto job : tail)\n    std::print(\"{} \", job.id);", "2 3 1 4 | 1 4",
    (("std::ranges::stable_partition(", [Move matching jobs before the rest. Stability preserves arrival order within both groups: 2 still precedes 3 and 1 still precedes 4.]),
    ("for (auto job : tail)", [The ranges overload returns the trailing subrange from the first nonmatch to the end. It refers to the rearranged vector. No second vector was produced.])),
    [Use `partition` if order inside the groups does not matter. The stable algorithm can use temporary storage and may do more moves when memory is tight. If all you need is a read-only traversal of the matches, use `views::filter`.], 27),
  (95, "Select the middle rank", "nth_element", "<print>  <algorithm>  <optional>  <vector>", "std::optional<int> middle(\n        std::vector<int> v) {\n    if (v.empty()) return std::nullopt;\n    auto rank = v.size() / 2;\n    auto mid = v.begin() + rank;\n    std::ranges::nth_element(v, mid);\n    return *mid;\n}", "std::println(\"{} {}\",\n    middle({9, 2, 4, 1}).value_or(-1),\n    middle({}).has_value());", "4 false",
    (("auto rank = v.size() / 2;", [For four values the zero-based rank is two. In sorted order, 1, 2, 4, 9, that selects 4. This policy picks the upper middle, not the arithmetic mean.]),
    ("std::ranges::nth_element(v, mid);", [Place at mid the value that a full sort would put there. The two sides are partitioned around that rank. Neither side has to be sorted.])),
    [Selection takes linear work on average. Taking the vector by value protects the order of a caller’s lvalue at the cost of a copy. Accept a writable span instead when the caller lets you rearrange its storage.], 96),
  (96, "Keep the highest scores", "partial_sort", "<print>  <algorithm>  <cstddef>\n<functional>  <vector>", "using Scores = std::vector<int>;\n\nScores top(Scores v, std::size_t k) {\n    auto count = std::min(k, v.size());\n    auto stop = v.begin() + count;\n    std::ranges::partial_sort(\n        v, stop, std::greater{});\n    v.resize(count);\n    return v;\n}", "for (int n : top({8, 1, 9, 4}, 2))\n    std::print(\"{} \", n);\nstd::print(\"| \");\nfor (int n : top({3, 7}, 5))\n    std::print(\"{} \", n);", "9 8 | 7 3",
    (("auto count = std::min(k, v.size());", [Bound the count before forming the iterator. The second call requests five scores but supplies only two. For zero, stop equals begin and the final vector is empty.]),
    ("v, stop, std::greater{});", [Put the largest scores in descending order in the half-open prefix ending at stop. The remaining order is unspecified. Resize discards that tail without promising to release capacity.])),
    [For a small sorted prefix, partial sorting takes about N times log K comparisons for K greater than one. Use `nth_element` for a single rank or `sort` for the entire order. A heap suits a stream of scores that does not fit in memory.], 93),
  (97, "Validate before construction", "static · private", "<print>  <initializer_list>  <optional>", "class Port {\npublic:\n    static std::optional<Port> make(int);\n    int value() const { return n_; }\nprivate:\n    explicit Port(int n) : n_(n) {}\n    int n_;\n};\n\nstd::optional<Port> Port::make(int n) {\n    if (n < 1 || n > 65535)\n        return std::nullopt;\n    return Port{n};\n}", "for (int n : {0, 443, 65535}) {\n    if (auto port = Port::make(n))\n        std::println(\"{}\", port->value());\n    else std::println(\"invalid\");\n}", "invalid\n443\n65535",
    (("static std::optional<Port> make(int);", [A static member needs no existing Port. In a declaration the parameter name is optional. The private constructor prevents callers from bypassing the check.]),
    ("std::optional<Port> Port::make(int n) {", [The qualifier identifies the class whose member you are defining. Omit `static` here. The definition has access to private members even outside the class body.])),
    [The example models destination ports, so it excludes zero. The declaration can live in a header and this non-inline definition in one source file. Use `expected` instead of optional when callers need a reason for failure.], 9),
  (98, "Add values without aliasing", "operator+= · friend", "<print>  <cstdint>", "class Bytes {\n    std::uint64_t n_;\npublic:\n    explicit Bytes(std::uint64_t n = 0)\n        : n_(n) {}\n    auto count() const { return n_; }\n\n    Bytes& operator+=(Bytes b) {\n        n_ += b.n_;\n        return *this;\n    }\n    friend Bytes operator+(Bytes a,\n                           Bytes b) {\n        return a += b;\n    }\n};", "Bytes used{12};\nauto total = used + Bytes{8};\nstd::println(\"{} {}\",\n    used.count(), total.count());", "12 20",
    (("return *this;", [`this` points to the receiver. Dereferencing it gives the object itself. Returning `Bytes&` lets a compound assignment act on the same receiver again.]),
    ("friend Bytes operator+(Bytes a,", [This defines a nonmember function in the class. Argument-dependent lookup finds it for two Bytes operands. It adds into a local copy and returns a value, so neither operand is changed.])),
    [Use `+=` for mutation and `+` for a new value. A member can read private data from another instance of the same class. This example assumes the sum fits. Unsigned addition would wrap on overflow.], 12),
  (99, "Preserve a reference on return", "decltype(auto)", "<print>  <type_traits>", "struct Item { int count; };\n\ndecltype(auto) units(Item& item) {\n    return (item.count);\n}", "Item box{7};\ndecltype(auto) n = units(box);\n++n;\nstd::println(\"{} {} {}\", n, box.count,\n    std::is_reference_v<decltype(n)>);", "8 8 true",
    (("return (item.count);", [With `decltype(auto)`, the parentheses matter. This lvalue expression yields `int&`. For the unparenthesized member access, the special `decltype` rule gives the declared type, int.]),
    ("decltype(auto) n = units(box);", [The caller preserves the return type too. Plain `auto n` would copy even if the function returned a reference. The box stays alive until after the last use of n.])),
    [For this simple accessor, an explicit `int&` is clearer. `decltype(auto)` is useful when forwarding a result whose exact type depends on a template argument. Never return a reference to a local object that will be destroyed.], 18),
  (100, "Move a cleanup obligation", "exchange · noexcept", "<print>  <utility>", "class Lease {\n    int* active_;\npublic:\n    explicit Lease(int& n) : active_(&n) {\n        ++n;\n    }\n    Lease(const Lease&) = delete;\n    Lease(Lease&& src) noexcept\n        : active_(std::exchange(\n              src.active_, nullptr)) {}\n    ~Lease() {\n        if (active_) --*active_;\n    }\n};", "int active{};\n{\n    Lease first{active};\n    Lease next{std::move(first)};\n    std::println(\"{}\", active);\n}\nstd::println(\"{}\", active);", "1\n0",
    (("Lease(Lease&& src) noexcept", [This move constructor promises not to throw. It transfers an existing registration without incrementing the counter. It does not make the class move-assignable.]),
    ("src.active_, nullptr)) {}", [`std::exchange` returns the old pointer and writes null into the source. Only the destination now owes a decrement. A defaulted move would just copy the raw pointer.])),
    [The counter must outlive both objects. Copying and both assignments are unavailable here. A resource owner that supports move assignment must release its old resource too. Prefer members that already implement ownership so the containing class can default its operations.], 11),
  (101, "Own different implementations", "virtual · final", "<print>  <memory>  <vector>", "struct Rate {\n    virtual int cost(int) const = 0;\n    virtual ~Rate() = default;\n};\nstruct Flat final : Rate {\n    int cost(int) const override {\n        return 5;\n    }\n};\nstruct Metered final : Rate {\n    int cost(int n) const override {\n        return 2 * n;\n    }\n};", "std::vector<std::unique_ptr<Rate>> rates;\nrates.push_back(std::make_unique<Flat>());\nrates.push_back(\n    std::make_unique<Metered>());\nfor (const auto& rate : rates)\n    std::println(\"{}\", rate->cost(3));", "5\n6",
    (("virtual int cost(int) const = 0;", [The pure virtual function makes Rate abstract. A concrete class must supply an override. The trailing `const` is part of the signature. `final` on the class prevents further derivation.]),
    ("std::vector<std::unique_ptr<Rate>> rates;", [The vector owns handles. Each handle owns a separate derived object. Virtual calls select its implementation. A virtual destructor makes deletion through the base pointer safe.])),
    [Use a `const Rate&` for a call that only borrows an implementation. A `const unique_ptr<Rate>&` restricts the handle, not the pointee. Use `unique_ptr<const Rate>` when access through the owner should be read-only.], 53),
  (102, "Keep a callback’s state", "std::ref", "<print>  <algorithm>  <functional>", "struct Total {\n    int sum{};\n    void operator()(int n) { sum += n; }\n};", "int costs[]{2, 5, 8};\nTotal total;\nstd::ranges::for_each(costs,\n    std::ref(total));\nstd::println(\"{}\", total.sum);", "15",
    (("std::ref(total));", [The algorithm accepts its callable by value. A copied `reference_wrapper` still calls the original object. The sum therefore accumulates in the caller’s Total.]),
    ("void operator()(int n) { sum += n; }", [The callable mutates its own state. Passing a plain object by value would instead let the algorithm update its local copy. The ranges result exposes that final callable as `.fun`.])),
    [Use `std::cref` for a read-only borrow. Wrappers do not extend lifetimes. This synchronous call finishes before total dies. For a simple sum prefer `accumulate`; the wrapper matters when the caller must reuse the same stateful operation.], 51),
  (103, "Construct an element in place", "emplace_back", "<print>  <string>  <vector>", "struct User {\n    std::string name;\n    int score;\n    User(const char* s, int n = 0)\n        : name(s), score(n) {}\n};", "std::vector<User> team;\nauto& ada = team.emplace_back(\"Ada\");\nada.score += 4;\nteam.emplace_back(\"Bea\", 2);\nfor (const auto& user : team)\n    std::println(\"{} {}\",\n        user.name, user.score);", "Ada 4\nBea 2",
    (("auto& ada = team.emplace_back(\"Ada\");", [Forward the arguments to the User constructor in the vector’s storage. Its default argument supplies zero. The returned reference names the new element.]),
    ("team.emplace_back(\"Bea\", 2);", [The vector may have to relocate its elements. The earlier reference might now dangle. The loop obtains fresh references after all insertions.])),
    [Use `push_back` for an existing object. Use `emplace_back` to construct from arguments, including arguments to an explicit constructor. Neither prevents reallocation. Reserving a known final size up front can avoid repeated growth.], 19),
  (104, "Insert at a position", "vector::insert", "<print>  <vector>", "", "std::vector ids{4, 9};\nids.reserve(6);\nauto pos = ids.begin() + 1;\nauto first = ids.insert(pos, {5, 7});\nstd::println(\"{} {}\",\n    *first, first - ids.begin());\nfor (int id : ids) std::print(\"{} \", id);", "5 1\n4 5 7 9",
    (("auto pos = ids.begin() + 1;", [The insertion position is the element that should follow the new block. Use end to append. Form the iterator after reserving storage.]),
    ("auto first = ids.insert(pos, {5, 7});", [Insert two elements before 9. The return value is a fresh iterator to 5. Even with spare capacity the old position and all later iterators are invalidated.])),
    [Braces supply the actual elements. Two separate integer arguments instead specify a count and a value. A middle insertion shifts the suffix, so prefer a single range insertion over inserting one element at a time.], 25),
  (105, "Copy just the matching rows", "copy_if", "<print>  <algorithm>  <functional>\n<iterator>  <vector>", "struct Job { int id; bool ready; };", "std::vector<Job> jobs{\n    {2, true}, {5, false}, {7, true}};\nstd::vector<Job> batch;\nstd::ranges::copy_if(jobs,\n    std::back_inserter(batch),\n    &Job::ready);\njobs.front().id = 8;\nfor (auto job : batch)\n    std::print(\"{} \", job.id);", "2 7",
    (("std::ranges::copy_if(jobs,", [Visit the input in order and copy each matching Job. The output contains full records. Editing the first source record afterward leaves the copied id at 2.]),
    ("std::back_inserter(batch),", [Assignments to this output iterator append elements. An empty vector’s begin iterator is not a writable slot. Reserving capacity alone does not change that.])),
    [Use `ranges::copy` when every element should be copied. A filtered view can avoid copies for an immediate read. Never append to the input vector during this traversal: even an append without reallocation invalidates the saved end iterator.], 30),
  (106, "Erase every matching value", "std::erase", "<print>  <vector>", "", "std::vector seats{3, 0, 5, 0, 0, 8};\nauto removed = std::erase(seats, 0);\nstd::println(\"{} removed\", removed);\nfor (int seat : seats)\n    std::print(\"{} \", seat);", "3 removed\n3 5 8",
    (("auto removed = std::erase(seats, 0);", [The free function takes a value and removes all equal elements. It returns a count. The vector member `erase` instead takes an iterator or iterator pair.]),
    ("for (int seat : seats)", [One pass compacts the survivors in their original order. The size is now three. The allocation may still have room for all six elements.])),
    [Use `std::erase_if` for a predicate. In older code the same value removal is often written `v.erase(std::remove(v.begin(), v.end(), x), v.end())`. The algorithm alone only identifies the new logical end.], 79),
  (107, "Transfer a list node", "list::splice", "<print>  <list>  <string>", "", "std::list<std::string> todo{\"a\", \"b\"};\nstd::list<std::string> done{\"x\"};\nauto job = todo.begin();\ndone.splice(done.end(), todo, job);\nstd::println(\"{} {} {}\",\n    *job, todo.size(), done.front());", "a 1 x",
    (("done.splice(done.end(), todo, job);", [Relink the selected node before the destination position. The stored string is neither copied nor moved. Both lists here use the same default allocator.]),
    ("*job, todo.size(), done.front());", [The iterator still names the same string, now in done. Use it with the destination list from here on. The source contains only b.])),
    [Moving one known node is constant time and requires equal allocators. Finding the node can be linear. A list has no random access. Use it when stable handles and relinking matter, rather than just because insertions are frequent.], 76),
  (108, "Reuse two vector buffers", "swap · clear", "<print>  <vector>", "", "std::vector pending{3, 7};\nstd::vector<int> batch;\nauto* first = pending.data();\npending.swap(batch);\npending.push_back(9);\nstd::println(\"{} {} {}\", *first,\n    batch.size(), pending.size());\nbatch.clear();\nstd::println(\"{}\", batch.empty());", "3 2 1\ntrue",
    (("pending.swap(batch);", [With these default allocators the vectors exchange their buffers in constant time. The pointer still refers to the same element, which now belongs to batch.]),
    ("batch.clear();", [Destroy the processed elements but keep capacity for reuse. The saved pointer no longer refers to a live element. Growing pending before this call only touched the other buffer.])),
    [This is a single-threaded handoff. With a shared producer queue, synchronize both the swap and producer writes. A swap does not make an unsynchronized read safe. Check allocator compatibility for stateful allocators.], 103),
  (109, "Print a custom value", "operator<<", "<print>  <ostream>  <sstream>  <string>", "struct Point { int x, y; };\n\nstd::ostream& operator<<(\n        std::ostream& out, Point p) {\n    return out << p.x << ',' << p.y;\n}", "std::ostringstream line;\nline << Point{1, 2} << \" -> \"\n     << Point{3, 4};\nstd::println(\"{}\", line.str());", "1,2 -> 3,4",
    (("std::ostream& operator<<(", [The stream is the left operand. Define this free function in the same namespace as Point so argument-dependent lookup can find it. A reference accepts file, console and string output streams.]),
    ("return out << p.x << ',' << p.y;", [Each insertion returns the same stream by reference. Returning it again lets the caller chain the arrow and a second point onto the line.])),
    [Use `ostringstream` to collect ordinary stream output in memory. `str()` here yields an owned string. Defining insertion does not also define formatting for `std::print`; that interface uses `std::formatter`.], 63),
  (110, "Check a file write", "ofstream · close", "<print>  <fstream>", "bool save(const char* path) {\n    std::ofstream out{path,\n        std::ios::noreplace};\n    if (!out) return false;\n    out << \"Ada 7\\n\";\n    out.close();\n    return static_cast<bool>(out);\n}", "auto path = \"scores-demo.txt\";\nbool first = save(path);\nbool again = save(path);\nstd::println(\"{} {}\", first, again);", "true false",
    (("std::ios::noreplace};", [C++23 exclusive creation. Run in a writable directory without `scores-demo.txt`. The first call creates it. The second open fails rather than truncating it. A later run there prints false twice.]),
    ("out.close();", [Output can be buffered. An insertion may appear to succeed before a write fails during close. The final stream test observes both write and close failures. The destructor alone gives no result to inspect.])),
    [Ordinary `ofstream` output can replace existing contents. Use `std::ios::app` to append on each write. Successful close does not promise durable storage. A failed write can leave a partial file.], 62),
  (111, "Read an exact byte count", "read · gcount", "<print>  <array>  <istream>  <sstream>\n<string>", "void read_id(std::istream& in) {\n    std::array<char, 3> id{};\n    if (!in.read(id.data(), id.size())) {\n        std::println(\"short {}\",\n            in.gcount());\n        return;\n    }\n    std::string s(id.data(), id.size());\n    std::println(\"[{}]\", s);\n}", "std::istringstream a{\"A B!\"};\nstd::istringstream b{\"XY\"};\nread_id(a);\nread_id(b);", "[A B]\nshort 2",
    (("if (!in.read(id.data(), id.size())) {", [Request exactly three characters. This unformatted operation includes spaces. A short read at end of input sets failure and end-of-file state.]),
    ("in.gcount());", [Inspect the count from the last unformatted read before another operation can change it. The partial id has only two valid input characters and is rejected.])),
    [Use `std::ios::binary` for byte-oriented files. A full buffer needs no terminator: the string constructor takes a pointer and a count. Distinguish `bad()` from ordinary exhaustion when reporting I/O faults.], 89),
  (112, "Write digits into a buffer", "to_chars", "<print>  <charconv>  <string_view>\n<system_error>", "", "char buf[8];\nauto [end, ec] = std::to_chars(\n    buf, buf + sizeof buf, 255, 16);\nif (ec == std::errc{}) {\n    std::string_view digits{buf, end};\n    std::println(\"{} {}\",\n        digits, digits.size());\n} else std::println(\"no room\");", "ff 2",
    (("buf, buf + sizeof buf, 255, 16);", [Give a half-open output interval, an integer and the base. Base 16 produces lowercase digits with no prefix. `to_chars` neither allocates a string nor writes a terminating zero.]),
    ("std::string_view digits{buf, end};", [On success end points just past the last digit. This iterator-pair constructor borrows exactly the written prefix. Consume it while the buffer is alive and unchanged.])),
    [Insufficient space gives `std::errc::value_too_large`. Discard the unspecified buffer contents on failure. Choose `format` instead when presentation rules such as padding or a base prefix matter.], 44),
  (113, "Set a monotonic deadline", "steady_clock", "<print>  <chrono>", "using Clock = std::chrono::steady_clock;\nusing Time = Clock::time_point;\nusing namespace std::chrono_literals;\n\nbool expired(Time now, Time limit) {\n    return now >= limit;\n}", "auto start = Clock::now();\nauto limit = start + 50ms;\nstd::println(\"{} {}\",\n    expired(start + 49ms, limit),\n    expired(start + 50ms, limit));", "false true",
    (("auto limit = start + 50ms;", [Adding a duration gives another time point. Subtract two points on the same clock to measure elapsed time. Keep one deadline across retries to avoid resetting the budget.]),
    ("return now >= limit;", [Equality is the boundary case: the full budget has been used. Passing the observation time as a value lets the example test the exact boundary without sleeping.])),
    [Use `steady_clock` for timeouts. Its epoch is not a calendar date. Use `system_clock` for wall-clock timestamps. After a wait, check the actual time again; the scheduler need not wake a thread at the exact deadline.], 65),
  (114, "Validate a calendar date", "year_month_day", "<print>  <chrono>", "namespace ch = std::chrono;\nusing namespace std::chrono_literals;", "ch::year_month_day date =\n    2024y / ch::February / 29d;\nif (!date.ok()) {\n    std::println(\"invalid\");\n    return 0;\n}\nch::year_month_day next{\n    ch::sys_days{date} + ch::days{1}};\nstd::println(\"{}-{}-{}\",\n    int(next.year()),\n    unsigned(next.month()),\n    unsigned(next.day()));", "2024-3-1",
    (("2024y / ch::February / 29d;", [The year and day suffixes form calendar fields. Overloaded slash combines the fields into a date. Construction can represent an invalid combination, so test `ok()` first.]),
    ("ch::sys_days{date} + ch::days{1}};", [Convert the valid date to a day count, add one day, then decompose the result into calendar fields again. The month rolls over automatically.])),
    [Adding a calendar month preserves the day number and can create an invalid date such as February 31. Decide whether to reject or adjust it. A local civil day and a fixed interval of 24 hours can also differ around clock changes.], 113),
)
#let groups = (("Values & calls", "Initialization, deduction, arguments, returns"), ("Classes as values", "Constructors, enums, special members, ordering"), ("Lifetime & ownership", "RAII, borrows, moves, strong and weak owners"), ("Containers", "Sequences, spans, maps, sets, hash tables"), ("Algorithms", "Erase, search, sort, transform, reduce"), ("Text & ranges", "Strings, views, splitting, pipes, zip, enumerate"), ("Alternative states", "Optional values, tagged alternatives and visitors"), ("Results & errors", "expected, parsing, chaining, exceptions"), ("Callables & dispatch", "Captures, function objects, type erasure"), ("Generic code", "Templates, concepts, forwarding, constants"), ("I/O, time & numbers", "Streams, files, format, clocks, conversions"), ("Concurrency", "jthread, locks, waits, futures, atomics"), ("Records & queues", "Tuples, arrays, type erasure, queues, hashing"), ("Compose operations", "Unique keys, batches, invocation, recovery, paths"), ("Text processing", "Split, trim, edit, join, parse and handle missing fields"), ("Working with collections", "Update maps, find extremes, group jobs and rank scores"), ("Class interfaces", "Factories, operators, lifetimes, interfaces and callbacks"), ("Editing sequences", "Construct, insert, copy, erase, relink and swap"), ("Streams and time", "Output, byte counts, clocks and calendar fields"))
#let boards = (
  ("Pass or return a value", "Arguments & results", ((4, "Small independent value", "int cost(int units)", "No alias to the caller’s number."), (4, "Inspect an existing object", "bool active(const User& u)", "Bind directly. Do not retain a borrow past the object’s lifetime."), (4, "Mutate a required object", "void edit(User& u)", "A write through u reaches the caller."), (14, "Optional borrow", "User* find(Id id)", "Null means absent. A non-null result still needs a live owner."), (31, "Read some text", "void scan(std::string_view text)", "No copy of the characters. The view need not end in a zero byte."), (20, "Read contiguous values", "int sum(std::span<const int> xs)", "For writable elements use span<int>."), (4, "Keep an owned string", "void set(std::string name)", "Move from the local parameter into storage."), (16, "Take unique ownership", "void submit(std::unique_ptr<Job> job)", "A named owner needs an explicit move at the call."), (6, "Return a new object", "return Widget{args...};", "A same-type prvalue needs no copy. For a named local, write return result;."), (59, "Forward through a wrapper", "std::forward<T>(arg)", "Requires the matching deduced T. Do not forward a consumed argument a second time."))),
  ("What does the type mean?", "Values & alternatives", ((3, "Both values always exist", "std::pair<Id, Item>", "Use a struct when field names convey meaning. Unpack with auto [id, item]."), (73, "Several positional fields", "std::tuple<Id, Price, Count>", "std::get<1>(row) selects Price. std::apply(f, row) expands the fields into arguments."), (37, "Zero or one value", "std::optional<Item>", "No failure reason. value_or supplies an eager fallback."), (43, "Success or a reason", "std::expected<Item, Error>", "Return an Item or std::unexpected(error). The success type can be void."), (39, "One of a fixed set", "std::variant<Idle, Busy, Failed>", "The alternatives are part of the type. Include monostate for a deliberately empty first alternative."), (39, "Check a known alternative", "std::holds_alternative<Busy>(state)", "Prefer get_if when you also need access to the object."), (82, "Produce a common result", "std::visit<Result>(visitor, state)", "Every possible invocation must support the requested result. With no explicit Result, the return types and value categories must match."), (82, "Several variants at once", "std::visit(visitor, left, right)", "Supply a valid operation for every combination of alternatives, including combinations absent in your sample input."), (75, "A type chosen outside the list", "std::any payload", "Include <any>. Use std::any_cast<T>(&payload) for a pointer probe. Requires a copyable stored type; offers no exhaustive visit."), (101, "Behavior chosen at runtime", "std::unique_ptr<Base>", "Use virtual dispatch when concrete types vary independently. A borrowed Base& also dispatches virtually."))),
  ("Which container?", "Storage & complexity", ((74, "Fixed extent, owns values", "std::array<T, N>", "Contiguous. N is part of the type. Passing by value copies the array."), (19, "Growable, random access", "std::vector<T>", "Contiguous except vector<bool>. Amortized constant append, linear middle insertion."), (76, "Both ends are active", "std::deque<T>", "Constant-time end operations and random access. Storage is not contiguous."), (76, "First in, first out", "std::queue<T>", "Push at the back, read front, then pop. Pop discards; it does not return a value."), (77, "Repeatedly remove the best", "std::priority_queue<T>", "Largest by default. Constant-time top. Heap push and pop take logarithmically many comparisons."), (107, "Relink existing nodes", "std::list<T>", "No random access. Constant single-node splice for compatible allocators. Locating a position can dominate."), (22, "Ordered lookup", "std::map<K, V>", "Logarithmic lookup, sorted traversal. Use multimap when equal keys should remain separate."), (78, "Hashed lookup", "std::unordered_map<K, V>", "Average constant lookup. Worst case linear. Supply compatible hash and equality for custom keys."), (24, "Unique membership", "std::set<T> / std::unordered_set<T>", "Choose ordering for bounds and sorted traversal, hashing for unordered membership."), (20, "Borrow, do not store", "std::span<T>", "View of a contiguous sequence. No storage ownership or reallocation tracking."))),
  ("Which handles survive?", "Lifetime & invalidation", ((19, "Vector storage moves", "v.reserve(larger_capacity)", "A reallocation invalidates every pointer, reference and iterator into the old storage, including end."), (19, "Append without reallocation", "v.push_back(x)", "Existing elements stay put. The old end iterator is invalid, including one saved by range-for."), (104, "Vector middle insertion", "v.insert(pos, x)", "Even without reallocation, positions at and after pos are invalidated."), (25, "Vector erasure", "it = v.erase(it)", "At and after the erased position, use new iterators. Do not increment the returned successor again."), (22, "Ordered map or set", "m.erase(key)", "Inserting preserves existing element handles. Erasing invalidates only handles to removed elements."), (21, "Rehash", "m.rehash(n)", "Iterators are invalidated. Pointers and references to surviving elements remain valid."), (87, "Modify a string", "s.append(suffix)", "Old character pointers and views may be invalidated. Rebuild the view after changing the string."), (39, "Replace a variant alternative", "state.emplace<Busy>(args...)", "The previous object is destroyed. A pointer obtained from get_if is a borrow, not a snapshot."), (16, "Move a unique owner", "auto q = std::move(p);", "A pointer to the pointee survives the transfer. It does not survive deletion by the new owner."), (18, "Temporary receiver", "auto name = make_label().get();", "A value result can survive. Returning a reference through a call does not by itself extend the receiver’s lifetime."))),
  ("Pick the algorithm", "Algorithms & views", ((26, "Need the first match", "std::ranges::find_if(xs, pred)", "Returns a position. Check end. With a temporary owning container the result can instead be std::ranges::dangling."), (26, "Need only a boolean", "std::ranges::any_of(xs, pred)", "Short-circuit. all_of and none_of return true on an empty range."), (26, "Need a count", "std::ranges::count_if(xs, pred)", "Visit the entire input. Use count for equality with one value."), (95, "Select one rank", "std::ranges::nth_element(v, mid)", "Average linear work. Neither side is fully sorted. Use partial_sort for a sorted prefix."), (28, "Find all matching sorted keys", "std::ranges::equal_range(v, k)", "A half-open subrange. Search with the same ordering used to sort."), (79, "Remove consecutive duplicates", "auto tail = std::ranges::unique(v);", "Sort first if equal keys may be separated. Erase [tail.begin(), tail.end()) to shrink the vector."), (80, "Generate a bounded sequence", "std::views::iota(0, n)", "Half-open. Use compatible bound types and ensure the bound is reachable."), (80, "Batches or rolling windows", "views::chunk(n) / views::slide(n)", "Positive n. Chunk has a possible short final batch. Slide has overlapping full windows only."), (88, "Flatten a nested sequence", "std::views::join", "Use C++23 join_with to insert a delimiter between adjacent inner ranges."), (29, "Reduce in order", "std::ranges::fold_left(v, init, op)", "For accumulate choose the seed type deliberately. For reduce verify that regrouping is acceptable."))),
  ("Forms you meet in headers", "Declarations & linkage", ((10, "Type alias", "using Id = unsigned;", "A synonym, not a new type. A using-declaration such as using std::swap; imports a name instead."), (10, "Shared definition in a header", "inline int count{};", "One entity across translation units under the inline definition rules. Inline does not require inlining a call."), (10, "Definition in another file", "extern int count;", "Declaration only. Supply exactly one definition of an ordinary non-inline variable if it is odr-used."), (10, "Restrict a helper to this file", "namespace { int serial(); }", "An unnamed namespace gives the helper internal linkage."), (55, "Dependent nested type", "typename T::value_type", "Explicitly tell the parser a dependent name denotes a type. Some type-only contexts allow omission."), (59, "Dependent member template", "obj.template read<int>()", "The template keyword makes the angle brackets unambiguous in a dependent expression."), (58, "Constraint on a template", "template<std::integral T>", "An abbreviated parameter is std::integral auto x. A trailing requires-clause can relate several parameters."), (60, "Compile-time check", "static_assert(sizeof(int) >= 4);", "Reject unsupported targets during compilation. Use assert for runtime invariants in debug builds."), (53, "Import a hidden overload", "using Base::write;", "A new derived declaration can hide all base declarations of that name. This brings the overload set back."), (54, "Select C language linkage", "extern \"C\" int read_id(int);", "Language linkage does not make arbitrary class layouts binary compatible. The two sides still need a matching ABI."))),
  ("Callable vocabulary", "Functions & lambdas", ((49, "Save a snapshot", "[n](int x) { return x + n; }", "Captured when the lambda is built. Copying a view still only copies a borrow."), (49, "Write through an alias", "[&n] { ++n; }", "n must outlive every invocation. Reference capture alone does not need mutable."), (51, "Keep mutable local state", "[n = 0]() mutable { return ++n; }", "Each closure copy has an independent counter."), (17, "Refer to the current object", "[this] { return id; }", "Captures a pointer. Use [*this] for an object copy when copying is meaningful."), (50, "Accept a concrete callable", "void run(auto fn)", "Invoked directly with its deduced type. Use auto& to update the caller’s object."), (51, "Store a copyable target", "std::function<int(int)>", "Erase the concrete type behind one signature. A stateful closure can be stored here."), (52, "Store a noncopyable target", "std::move_only_function<void()>", "C++23. Useful for a task capturing a unique_ptr. Check the wrapper before invoking if it may be empty."), (54, "Pass a plain function pointer", "int (*op)(int)", "A suitable captureless lambda can convert to this type. Capturing lambdas need storage for their state."), (81, "Select a data member", "int Row::*key = &Row::id;", "Read row.*key or ptr->*key. std::invoke(key, row) does the same selection."), (42, "Combine lambda overloads", "using F::operator()...;", "In a class derived from F..., expand a using-declaration for each call operator."))),
  ("Format fields at a glance", "Text & output", ((63, "Choose argument positions", "\"{1} {0}\", \"A\", \"B\"", "B A. Indexing starts at zero. Use all automatic or all manual positions in one format string."), (63, "Align right", "\"[{:>5}]\", 12", "Width five, three spaces before 12. Use < for left and ^ for center."), (63, "Fill and center", "\"{:*^5}\", 7", "**7**. The fill character precedes the alignment marker."), (63, "Pad a number", "\"{:04}\", 7", "0007. Width is a minimum, so 12345 stays 12345."), (63, "Show sign", "\"{:+}\", 4", "+4. A negative value already carries its minus sign."), (63, "Hex with prefix", "\"{:#x}\", 42", "0x2a. Use X for uppercase and b for binary."), (63, "Two fractional digits", "\"{:.2f}\", 3.5", "3.50. With f the precision counts digits after the decimal point."), (63, "Dynamic precision", "\"{:.{}f}\", 3.5, 3", "3.500. The nested field consumes the next argument."), (63, "Literal braces", "\"{{{}}}\", 7", "{7}. Double each literal brace around the replacement field."), (64, "Append to a string", "std::format_to(out, \"{}\", n);", "Use auto out = std::back_inserter(s); with <format> and <iterator>. No zero terminator is appended by format_to."))),
  ("Which header declares it?", "Lookup by spelling", ((27, "<algorithm>", "ranges::sort · ranges::fold_left", "Also find, count_if, transform, lower_bound and max_element. For erase_if include the relevant container header."), (29, "<numeric> · <iterator>", "accumulate · back_inserter", "The former also supplies reduce and iota. The latter supplies begin, end, size and ssize."), (34, "<ranges> · <span>", "views::filter · ranges::to · span", "Include the algorithm header separately for ranges::sort. A view adaptor and a range algorithm are different operations."), (31, "<string> · <string_view>", "string · getline · string_view", "string_view does not imply a terminating zero. Include <charconv> for from_chars and to_chars."), (17, "<memory> · <utility>", "unique_ptr · move · forward", "memory also owns shared_ptr and weak_ptr. utility declares pair, exchange, as_const, in_range and to_underlying."), (42, "<variant> · <optional> · <expected>", "visit · nullopt · unexpected", "Each vocabulary type lives in its matching header. Use <tuple> for tuple, tie and apply and <any> for any_cast."), (51, "<functional> · <concepts>", "invoke · function · integral", "functional also declares ref, bind_front, bind_back and move_only_function. Include <type_traits> for remove_cvref_t."), (63, "<format> · <print>", "format · format_to · println", "Include <iostream> for cin and cout, <fstream> for file streams and <sstream> for string streams."), (46, "<filesystem> · <system_error>", "path · error_code · errc", "Standard exception classes such as invalid_argument and runtime_error are in <stdexcept>."), (67, "<thread> · <mutex> · <future>", "jthread · scoped_lock · async", "Use <atomic>, <condition_variable>, <stop_token> and <chrono> for their respective primitives."))),
  ("Text and collections", "Fields & ranking", ((85, "Distinguish empty from missing", "auto pos = s.find('=');", "Compare with npos before adding one. A final delimiter leaves a valid empty suffix."), (86, "Trim without allocating", "s.substr(first, last - first + 1)", "For string_view, this borrows. Find the first and last nonblank positions and handle all-blank input first."), (87, "Delete a suffix in place", "s.erase(pos);", "On a string, this keeps the prefix. Use a valid position or skip the call on a failed search."), (88, "Join ranges of characters", "fields | std::views::join_with(',')", "Lazy. Use ranges::to<std::string> to own the result. Empty fields still contribute boundaries."), (89, "Check for leftover input", "if (in >> extra) return std::nullopt;", "A char extracted this way skips leading whitespace by default. Use get to include whitespace in the check."), (90, "Chain optional results", "input.and_then(parse).transform(label)", "Parse returns another optional. Label returns a plain value. Both callbacks are skipped on absence."), (91, "Update stored map values", "for (auto& [key, value] : counts)", "The mapped value is writable. The key is const. Plain auto would copy each pair."), (92, "Probe a string map with a view", "std::map<std::string, int, std::less<>>", "Transparent ordering permits a string_view lookup. Pass the view itself to keep the length."), (93, "Locate extreme values", "auto [lo, hi] = r::minmax_element(v);", "Here r names std::ranges. Empty input gives two end iterators. Ties select the first minimum and the last maximum."), (96, "Sort only the best K", "std::ranges::partial_sort(v, stop, cmp);", "Bound K by the size before computing stop. Use nth_element instead when you only need the element at one rank."))),
)
#let first-table=topics.len()+4
#let practice = (
  ("Split at the last slash", 3, "<string_view>  <utility>  <format>  <string>", [Split a slash-delimited name into two borrowed views. With no slash, the first view is empty. Preserve an empty final component.], "using Text = std::string_view;\nstd::pair<Text, Text> split(Text path) {\n    …\n}", "using Text = std::string_view;\nstd::pair<Text, Text> split(Text path) {\n    auto pos = path.rfind('/');\n    if (pos == Text::npos)\n        return {{}, path};\n    return {path.substr(0, pos),\n            path.substr(pos + 1)};\n}", "std::string show(Text path) {\n    auto [dir, file] = split(path);\n    return std::format(\"{}|{}\",\n                       dir, file);\n}", (("show(\"lib/io/log\")", "lib/io|log", "lib|io/log"), ("show(\"main\")", "|main", "|main"), ("show(\"src/\")", "src|", "src|"), ("show(\"/a\")", "|a", "|a")), "path.rfind('/')", "path.find('/')", [The caller owns the characters. Which search direction selects the final separator?], [`rfind` chooses the last separator. A forward search passes every case with at most one slash. The pair holds two descriptors; copying it does not preserve the underlying characters.]),
  ("Define identity precisely", 12, "<string>", [Two accounts are equal when both the tenant and user names match. A change to the login count must not change identity.], "struct Account {\n    std::string tenant, user;\n    int logins{};\n\n    bool operator==(\n        const Account& other) const {\n        …\n    }\n};", "struct Account {\n    std::string tenant, user;\n    int logins{};\n\n    bool operator==(\n        const Account& other) const {\n        return tenant == other.tenant\n            && user == other.user;\n    }\n};", "bool same(const Account& a,\n          const Account& b) {\n    return a == b;\n}", (("same({\"A\",\"u\",1},{\"A\",\"u\",2})", "true", "true"), ("same({\"A\",\"u\"},{\"B\",\"u\"})", "false", "true"), ("same({\"A\",\"u\"},{\"A\",\"v\"})", "false", "false"), ("same({\"B\",\"v\"},{\"B\",\"v\"})", "true", "true")), "tenant == other.tenant", "true", [Separate the identity fields from the mutable counter before writing the comparison.], [The username alone is not globally unique. A defaulted equality would fail for a different reason: it would include the counter. If you later hash accounts, equal accounts must also hash identically.]),
  ("Take a value exactly once", 15, "<optional>  <utility>  <string>", [Return the pending string by value. After the call, pending must be disengaged. An empty string is still a valid delivery.], "using Mail = std::optional<std::string>;\nMail take(Mail& pending) {\n    …\n}", "using Mail = std::optional<std::string>;\nMail take(Mail& pending) {\n    return std::exchange(pending,\n                         std::nullopt);\n}", "int deliveries(Mail pending) {\n    auto first = take(pending);\n    auto next = take(pending);\n    return first.has_value()\n         + next.has_value();\n}\nstd::string take_text(Mail pending) {\n    return take(pending).value_or(\"?\");\n}", (("deliveries(\"open\")", "1", "2"), ("deliveries(\"\")", "1", "2"), ("deliveries(std::nullopt)", "0", "0"), ("take_text(\"read\")", "read", "read")), "return std::exchange(pending,\n                         std::nullopt);", "return std::move(pending);", [Moving an optional’s value leaves the state tag engaged. Which utility replaces an object and returns the old value?], [`exchange` moves out the old optional and explicitly installs absence. The shorter return also supplies the string on the first call, but leaves a second delivery possible. Checking the first payload alone misses the bug.]),
  ("Query a cache without writes", 22, "<map>  <string>  <optional>  <format>", [Return the stored count when present and an empty optional otherwise. Looking up a missing name must not add a key.], "using Cache = std::map<std::string, int>;\nstd::optional<int> lookup(\n    Cache& cache, const std::string& key)\n{\n    …\n}", "using Cache = std::map<std::string, int>;\nstd::optional<int> lookup(\n    Cache& cache, const std::string& key)\n{\n    auto it = cache.find(key);\n    if (it == cache.end())\n        return std::nullopt;\n    return it->second;\n}", "std::string probe(std::string key) {\n    Cache cache{{\"pen\",0},{\"book\",4}};\n    auto n = lookup(cache,key);\n    return std::format(\"{}:{}\",\n        n.value_or(-1), cache.size());\n}", (("probe(\"pen\")", "0:2", "0:2"), ("probe(\"book\")", "4:2", "4:2"), ("probe(\"ink\")", "-1:2", "0:3"), ("probe(\"\")", "-1:2", "0:3")), "return std::nullopt;", "return cache[key];", [The probe prints value and final key count. Use a single search that yields a position.], [The missing-key branch must preserve absence. A subscript there inserts zero and changes the cache size. This signature deliberately permits the bad edit. Taking `const Cache&` would rule it out during compilation.]),
  ("Locate an exact match", 28, "<algorithm>  <vector>", [The vector is sorted. Return the position of the first matching id or −1 on a miss. Assume positions fit in int.], "using Ids = std::vector<int>;\nint position(const Ids& ids, int key) {\n    …\n}", "using Ids = std::vector<int>;\nint position(const Ids& ids, int key) {\n    auto it = std::ranges::lower_bound(\n        ids, key);\n    if (it == ids.end() || *it != key)\n        return -1;\n    return static_cast<int>(\n        it - ids.begin());\n}", "", (("position({2,5,5,9},5)", "1", "1"), ("position({2,5,9},4)", "-1", "1"), ("position({2,5,9},10)", "-1", "-1"), ("position({},3)", "-1", "-1")), "it == ids.end() || *it != key", "it == ids.end()", [An insertion position can point at a strictly larger element. Test for end before reading it.], [`lower_bound` finds the first element that is not smaller. A gap before 5 produces a real iterator for the absent key 4. The equality test distinguishes an actual match from the insertion point.]),
  ("Trim one suffix", 32, "<string_view>  <format>  <string>", [Remove one trailing `.tmp` if present. Return a view of the rest. A marker in the middle must not affect the result.], "using Text = std::string_view;\nText clean(Text name) {\n    …\n}", "using Text = std::string_view;\nText clean(Text name) {\n    constexpr Text suffix{\".tmp\"};\n    if (name.ends_with(suffix))\n        name.remove_suffix(suffix.size());\n    return name;\n}", "std::string show(Text value) {\n    return std::format(\"[{}]\",\n                       clean(value));\n}", (("show(\"a.tmp\")", "[a]", "[a]"), ("show(\"a.tmp.bak\")", "[a.tmp.bak]", "[a.tmp]"), ("show(\".tmp\")", "[]", "[]"), ("show(\"x.tmp.tmp\")", "[x.tmp]", "[x.tmp]")), "name.ends_with(suffix)", "name.contains(suffix)", [Prove the marker is exactly where the removal will happen. A view can be shortened without modifying the owner.], [`contains` accepts the marker at any offset. The removal always cuts the last four characters, so it wrongly deletes `.bak`. A single suffix check also preserves the first marker in a repeated suffix.]),
  ("Apply a typed command", 41, "<variant>", [Apply Add, Spend or Clear to a small balance. Clear produces zero. Each command needs its own handler and must return an integer.], "struct Add { int n; };\nstruct Spend { int n; };\nstruct Clear {};\nusing Edit =\n    std::variant<Add, Spend, Clear>;\n\nstruct Apply {\n    int balance;\n    …\n};", "struct Add { int n; };\nstruct Spend { int n; };\nstruct Clear {};\nusing Edit =\n    std::variant<Add, Spend, Clear>;\n\nstruct Apply {\n    int balance;\n    int operator()(Add a) const {\n        return balance + a.n;\n    }\n    int operator()(Spend s) const {\n        return balance - s.n;\n    }\n    int operator()(Clear) const {\n        return 0;\n    }\n};", "int after(int n, const Edit& e) {\n    return std::visit(Apply{n},e);\n}", (("after(4,Add{3})", "7", "7"), ("after(4,Spend{3})", "1", "7"), ("after(0,Spend{0})", "0", "0"), ("after(9,Clear{})", "0", "0")), "balance - s.n", "balance + s.n", [Read the visit as a call to an Apply object with exactly one active payload. Dispatch by type even when two payloads have the same fields.], [The two number-carrying commands differ in meaning. A generic handler that adds every payload would pass the Add test and the zero-cost Spend test. A positive Spend exposes it.]),
  ("Translate a timeout", 45, "<expected>  <string_view>  <string>", [Accept a decimal digit as a number of seconds. Convert 0 through 5 to milliseconds. Report `digit` for bad syntax and `limit` for larger digits.], "using Text = std::string_view;\nusing Result = std::expected<int, Text>;\nResult digit(char c) {\n    if (c < '0' || c > '9')\n        return std::unexpected(\"digit\");\n    return c - '0';\n}\nResult timeout(char c) {\n    …\n}", "using Text = std::string_view;\nusing Result = std::expected<int, Text>;\nResult digit(char c) {\n    if (c < '0' || c > '9')\n        return std::unexpected(\"digit\");\n    return c - '0';\n}\nResult timeout(char c) {\n    return digit(c).and_then(\n        [](int n) -> Result {\n            if (n > 5)\n                return std::unexpected(\n                    \"limit\");\n            return n * 1000;\n        });\n}", "std::string show(char c) {\n    auto r = timeout(c);\n    if (r) return std::to_string(*r);\n    return std::string{r.error()};\n}", (("show('x')", "digit", "digit"), ("show('0')", "0", "0"), ("show('5')", "5000", "limit"), ("show('6')", "limit", "limit")), "n > 5", "n >= 5", [Let the conversion stage return another Result. A failed first stage must skip it.], [`and_then` passes through a parse failure. A digit is valid syntax even when it violates the application limit. An exact-boundary test distinguishes the inclusive policy from the strict one.]),
  ("Freeze a shipping rate", 49, "<functional>", [Create a callback that remembers the rate in effect at creation. Later price changes must not alter an existing quote. All values are small integers.], "using Quote = std::function<int(int)>;\nQuote quote(int& rate) {\n    …\n}", "using Quote = std::function<int(int)>;\nQuote quote(int& rate) {\n    return [rate](int units) {\n        return rate * units;\n    };\n}", "int bill(int old, int now, int units) {\n    auto price = quote(old);\n    old = now;\n    return price(units);\n}", (("bill(2,2,4)", "8", "8"), ("bill(2,5,4)", "8", "20"), ("bill(5,1,3)", "15", "3"), ("bill(7,8,0)", "0", "0")), "[rate]", "[&rate]", [Identify the value needed when the closure is created and the separate argument supplied at the call.], [The reference capture still points to a live integer during this test, but reads its later value. Storing that closure beyond the integer’s lifetime would also create a dangling reference. Taking a small snapshot by value avoids both problems.]),
  ("Preserve a generic return", 59, "<utility>  <type_traits>", [Forward the argument to select the right overload. Preserve the return type of `access`, including a writable reference for a named Box.], "struct Box { int n; };\nint& access(Box& b) { return b.n; }\nint access(Box&& b) { return b.n; }\n\ntemplate<class T>\n…", "struct Box { int n; };\nint& access(Box& b) { return b.n; }\nint access(Box&& b) { return b.n; }\n\ntemplate<class T>\ndecltype(auto) relay(T&& box) {\n    return access(std::forward<T>(box));\n}", "bool named_ref() {\n    Box box{4};\n    return std::is_same_v<\n        decltype(relay(box)), int&>;\n}\nbool temp_ref() {\n    return std::is_reference_v<\n        decltype(relay(Box{5}))>;\n}\nint read(int n) {\n    Box box{n};\n    return relay(box);\n}", (("named_ref()", "true", "false"), ("temp_ref()", "false", "false"), ("read(4)", "4", "4"), ("relay(Box{7})", "7", "7")), "decltype(auto) relay", "auto relay", [The argument and return value cross two separate deduction boundaries. Solve each one independently.], [`std::forward` preserves the category at the call into access. Plain auto on the wrapper still drops the returned reference. A test that compares only integers passes even when the type-level contract is broken.]),
  ("Bill whole minutes", 65, "<chrono>", [Charge one unit per started minute. Return the smallest whole minute count that covers a nonnegative duration in seconds.], "using Seconds = std::chrono::seconds;\nusing Minutes = std::chrono::minutes;\n\nauto units(Seconds elapsed) {\n    …\n}", "using Seconds = std::chrono::seconds;\nusing Minutes = std::chrono::minutes;\n\nauto units(Seconds elapsed) {\n    return std::chrono::ceil<Minutes>(\n        elapsed).count();\n}", "", (("units(Seconds{0})", "0", "0"), ("units(Seconds{60})", "1", "1"), ("units(Seconds{61})", "2", "1"), ("units(Seconds{119})", "2", "2")), "std::chrono::ceil", "std::chrono::round", [Convert the duration before extracting its count. The direction of rounding is part of the contract.], [Nearest rounding passes at 119 seconds and fails at 61. The extra second has already started the second minute. Rounding up preserves exact multiples and the zero case.]),
  ("Claim a limited resource", 71, "<atomic>", [Atomically claim one slot if the nonnegative count is positive. Never let it go below zero. Return the caller’s success flag.], "using Slots = std::atomic<int>;\n\nbool claim(Slots& left) {\n    …\n}", "using Slots = std::atomic<int>;\n\nbool claim(Slots& left) {\n    int seen = left.load();\n    while (seen > 0) {\n        if (left.compare_exchange_weak(\n                seen, seen - 1))\n            return true;\n    }\n    return false;\n}", "int winners(int count, int attempts) {\n    Slots left{count};\n    int won{};\n    for (int i=0; i<attempts; ++i)\n        if (claim(left)) ++won;\n    return won;\n}\nint balance(int count) {\n    Slots left{count};\n    claim(left);\n    return left.load();\n}", (("winners(2,1)", "1", "1"), ("winners(1,2)", "1", "0"), ("winners(0,3)", "0", "0"), ("balance(1)", "0", "1")), "seen > 0", "seen > 1", [Use a conditional atomic update. A failed comparison refreshes the expected value. Retry while that value is positive.], [The wrong guard strands the last slot. These sequential checks cover the boundary, not all interleavings. The concurrent argument is that only a successful compare-and-exchange commits a decrement, and that operation requires the observed positive value to still match.]),
  ("Serve the oldest request", 76, "<queue>  <string>  <optional>  <utility>", [Remove and return the oldest pending name. Return an empty optional for an empty queue. Do not remove any other entry.], "using Queue = std::queue<std::string>;\nstd::optional<std::string> pop(Queue& q) {\n    …\n}", "using Queue = std::queue<std::string>;\nstd::optional<std::string> pop(Queue& q) {\n    if (q.empty()) return std::nullopt;\n    auto name = std::move(q.front());\n    q.pop();\n    return name;\n}", "std::string serve(int count) {\n    Queue q;\n    if (count > 0) q.push(\"A\");\n    if (count > 1) q.push(\"B\");\n    auto first = pop(q).value_or(\"-\");\n    return first + pop(q).value_or(\"-\");\n}", (("serve(0)", "--", "--"), ("serve(1)", "A-", "A-"), ("serve(2)", "AB", "BB"), ("serve(-1)", "--", "--")), "auto name = std::move(q.front());", "auto name = q.back();", [Take the selected value while its element is alive. The removal operation always targets the front.], [The edit copies the last element and removes the first. With one item they coincide. Two distinct names expose both the lost A and repeated B. The correct version returns an owned string rather than a reference to an erased element.]),
  ("Count full and partial batches", 80, "<ranges>  <vector>", [Return the number of groups of at most three consecutive items. Keep a final incomplete group. Return zero for empty input.], "using Items = std::vector<int>;\nint groups(const Items& items) {\n    …\n}", "using Items = std::vector<int>;\nint groups(const Items& items) {\n    auto batches = items |\n        std::views::chunk(3);\n    return static_cast<int>(\n        std::ranges::distance(batches));\n}", "", (("groups({})", "0", "0"), ("groups({1,2})", "1", "0"), ("groups({1,2,3})", "1", "1"), ("groups({1,2,3,4,5})", "2", "3")), "std::views::chunk", "std::views::slide", [The outer range contains groups. Count those groups rather than summing their lengths. Assume their number fits in int.], [Slide produces overlapping complete windows. Chunk partitions the input, preserving its tail. Both report one group on an exact input of three; a shorter or longer sequence distinguishes them.]),
  ("Strip a trailing comment", 86, "<format>  <string>  <string_view>", [Keep the part before the first `#`. Remove trailing spaces and tabs from that part. Preserve internal and leading spaces. Return a view of the input.], "using Text = std::string_view;\nText tag(Text s) {\n    …\n}", "using Text = std::string_view;\nText tag(Text s) {\n    s = s.substr(0, s.find('#'));\n    auto end = s.find_last_not_of(\" \\t\");\n    if (end == Text::npos) return {};\n    return s.substr(0, end + 1);\n}", "std::string show(Text s) {\n    return std::format(\"[{}]\", tag(s));\n}", (("show(\"red  #x\")", "[red]", "[red]"), ("show(\"a b \")", "[a b]", "[a b]"), ("show(\" #x\")", "[]", "[]"), ("show(\"a#b#c\")", "[a]", "[a#b]")), "s.find('#')", "s.rfind('#')", [As the count in `substr(0, count)`, `npos` means take the whole view. Trim only after cutting off the comment.], [A backward search keeps the start of a comment when there is a second marker. With no marker or a single marker the two searches agree.]),
  ("Raise the stock floor", 91, "<algorithm>  <format>  <map>  <string>", [Raise every stored count below the floor to that floor. Keep larger counts. Update the original map without inserting or removing keys.], "using Stock = std::map<char, int>;\nvoid raise(Stock& stock, int floor) {\n    …\n}", "using Stock = std::map<char, int>;\nvoid raise(Stock& stock, int floor) {\n    for (auto& [key, count] : stock)\n        count = std::max(count, floor);\n}", "std::string test(int a, int b) {\n    Stock s{{'a', a}, {'b', b}};\n    raise(s, 3);\n    return std::format(\"{}:{}\",\n        s.at('a'), s.at('b'));\n}", (("test(2, 7)", "3:7", "2:7"), ("test(3, 3)", "3:3", "3:3"), ("test(4, 6)", "4:6", "4:6"), ("test(0, 1)", "3:3", "0:1")), "auto& [key, count]", "auto [key, count]", [Bind to the stored pair. The key is const, but the count can be assigned the larger of the two integers.], [Passing the map by reference is only half the job. With a value binding the assignment updates a copy. The tests read through the original map after the call.]),
  ("Construct a bounded level", 97, "<optional>", [Complete the factory. Values from 0 through 10 are valid. Return absence for every other input. Keep the constructor private.], "class Level {\n    int n_;\n    explicit Level(int n) : n_(n) {}\npublic:\n    int get() const { return n_; }\n    static std::optional<Level> make(int);\n};\nstd::optional<Level> Level::make(int n) {\n    …\n}", "class Level {\n    int n_;\n    explicit Level(int n) : n_(n) {}\npublic:\n    int get() const { return n_; }\n    static std::optional<Level> make(int);\n};\nstd::optional<Level> Level::make(int n) {\n    if (n < 0 || n > 10)\n        return std::nullopt;\n    return Level{n};\n}", "int level(int n) {\n    auto v = Level::make(n);\n    return v ? v->get() : -1;\n}", (("level(-1)", "-1", "-1"), ("level(0)", "0", "-1"), ("level(10)", "10", "10"), ("level(11)", "-1", "-1")), "n < 0", "n <= 0", [Reject values outside the closed interval before invoking the private constructor.], [Zero is a valid level. The extra equality excludes it. The test helper uses a negative sentinel only to display an absent result.]),
  ("Copy the positive readings", 105, "<algorithm>  <iterator>  <vector>  <format>  <string>", [Return all strictly positive readings in input order. Keep duplicates. Leave the input untouched.], "using Data = std::vector<int>;\nData positive(const Data& values) {\n    …\n}", "using Data = std::vector<int>;\nData positive(const Data& values) {\n    Data result;\n    std::ranges::copy_if(values,\n        std::back_inserter(result),\n        [](int n) { return n > 0; });\n    return result;\n}", "std::string show(const Data& xs) {\n    std::string s{\"[\"};\n    for (int n : positive(xs))\n        s += std::format(\"{};\", n);\n    return s + \"]\";\n}", (("show({})", "[]", "[]"), ("show({-3,0})", "[]", "[0;]"), ("show({3,1,3})", "[3;1;3;]", "[3;1;3;]"), ("show({0,4})", "[4;]", "[0;4;]")), "n > 0", "n >= 0", [Start with an empty destination and use an appending output iterator. The predicate selects each value independently.], [The incorrect predicate includes zero. Looking only at a mixed set of nonzero readings would hide the mistake.]),
  ("Read a two-byte tag", 111, "<istream>  <optional>  <sstream>  <string>", [Read exactly two characters, including spaces, without consuming a third. Return absence for short input.], "std::optional<std::string> tag(\n        std::istream& in) {\n    …\n}", "std::optional<std::string> tag(\n        std::istream& in) {\n    char b[2];\n    if (!in.read(b, 2))\n        return std::nullopt;\n    return std::string(b, 2);\n}", "std::string test(std::string s) {\n    std::istringstream in{s};\n    auto t = tag(in);\n    if (!t) return \"short\";\n    char next;\n    return *t + (in.get(next) ? next\n                              : '-');\n}", (("test(\"\")", "short", "short"), ("test(\"A\")", "short", "short"), ("test(\"AB\")", "AB-", "AB-"), ("test(\" XY\")", " XY", "XY-")), "in.read(b, 2)", "(in >> std::ws).read(b, 2)", [Read a fixed count into the array and test the stream before constructing a counted string. The helper appends the next character or a dash.], [Skipping leading whitespace changes a fixed-width field. The space belongs to the tag, and the third character should remain in the stream.]),
)
#let practice-page=first-table+boards.len()
#let answers-page=practice-page+1+practice.len()
#let syntax-groups = (
  ("References & addresses", "& · && · *", (
    (2, "auto& first = prices.front();", [`&` makes `first` an alias for the stored element. Assigning to it changes the first price.]),
    (14, "return &*pos;", [Dereference a valid iterator, then take the element’s address. The result is a borrowed pointer.]),
    (14, "--p->stock;", [Select stock through p, then decrement that integer. Equivalent to `--(*p).stock`.]),
    (37, "*flag", [Read the bool inside an engaged optional. Its `operator*` returns a reference to the stored value.]),
    (15, "void inspect(Job&& p)", [Job is a fixed type. This parameter binds an rvalue; the name p is an lvalue expression.]),
    (59, "void relay(T&& arg)", [Here T is deduced. Pass an int lvalue and T becomes `int&`. Reference collapsing makes the parameter `int&` too.]))),
  ("Class declarations", ": · = · ~", (
    (9, ": cents_(cents)", [Initialize the member before the constructor body. The name in parentheses is the parameter.]),
    (53, "struct Rush : Base", [In a struct, omitting the access specifier here means public inheritance.]),
    (8, "enum class Code : unsigned", [Set the underlying integer type. This colon does not introduce a base class.]),
    (13, "~Reader()", [Name the destructor. It has no return type, not even void.]),
    (6, "Ticket(const Ticket&) = delete;", [Keep the overload in resolution, but forbid using it. This is not a delete expression.]),
    (12, "= default;", [Request the compiler-generated implementation. Here `operator<=>` compares major versions first, then minor versions on a tie.]))),
  ("Brackets & bindings", "[] · {} · ()", (
    (1, "std::vector<int> bins(3, 7);", [Parentheses pass a count and a value. With braces the two integers would be separate elements.]),
    (7, ".host = \"api\"", [A designated member initializer inside braces. Follow declaration order.]),
    (3, "auto [dir, file]", [Destructure a returned pair. Both names belong to a single hidden result object.]),
    (23, "auto [entry, added]", [The first name is the iterator. The second says whether insertion happened, not whether the iterator is valid.]),
    (43, "[[nodiscard]]", [A declaration attribute. Compilers are encouraged to warn if a caller discards this result.]),
    (21, "++hits[event];", [Subscript before increment. For a missing key this map inserts a zero count, then increments it to one.]))),
  ("Lambdas & invocation", "[] · .* · ()", (
    (49, "[rate, &total]", [Capture one value now and borrow the other. Parameter declarations come after this list.]),
    (51, "[n = start](int add) mutable", [Initialize a field in the closure. `mutable` permits changing that stored copy.]),
    (67, "[&result]", [Borrow one named local. Its lifetime still has to cover every worker access.]),
    (52, "[p = std::make_unique<int>(n)]", [Initialize an owning capture. The closure can be moved, but it cannot be copied.]),
    (41, "void operator()(Add a)", [This member handles function-call syntax on an object. Here the argument selects the Add overload.]),
    (81, "pen.*field", [Apply a member pointer to an object. For a pointer to the object the operator is `->*`.]))),
  ("Template patterns", "< > · ... · ->", (
    (55, "template<class T>", [T is a type parameter. In this position `typename T` means the same thing.]),
    (56, "std::size_t N", [In the template parameter list N is an integer value. It can be deduced from an array bound.]),
    (57, "{ x.size() } -> std::integral;", [A compound requirement. The call must be valid and `decltype((x.size()))` must satisfy `std::integral`. No call runs here.]),
    (42, "template<class... F>", [Introduce a pack of types. Its length is the number of supplied callable types.]),
    (42, "struct Overload : F...", [Expand the pack into base classes. There is one base per callable type.]),
    (42, "using F::operator()...;", [Expand a using-declaration for each base. The inherited call operators now form one overload set.]))),
  ("Control & expressions", "; · | · ::", (
    (22, "if (auto it = stock.find(\"milk\");", [This semicolon separates an initializer from a condition. The name survives into the else branch.]),
    (35, "for (auto [x, y] : v::zip(a, b))", [The colon separates the binding from the range. Here the pair-like values contain references.]),
    (34, "| v::transform(&Job::id)", [Pipe the preceding range into a view adaptor. The member pointer selects a field.]),
    (60, "if consteval", [Take the first branch during constant evaluation. There is no parenthesized condition. Both branches here require braces.]),
    (57, "if constexpr (HasSize<T>)", [Test a compile-time condition. Only the selected branch is instantiated for this specialization.]),
    (82, "std::visit<double>", [Supply the visitor’s result type explicitly. The active alternatives still determine the arguments.]))),
)
#let word-groups = (
  ("A–C", (("abstract class", 101), ("accumulate", 29), ("address of", 14), ("ADL", 98), ("aggregate", 7), ("all_of", 26), ("and_then", 45), ("any", 75), ("any_cast", 75), ("any_of", 26), ("append", 87), ("apply", 73), ("array", 74), ("array bound", 56), ("array::at", 74), ("assert", 48), ("async", 70), ("atomic", 71), ("auto parameter", 50), ("auto&", 2), ("back_inserter", 30), ("bind_back", 54), ("bind_front", 54), ("braces", 1), ("calendar dates", 114), ("callable", 50), ("capacity", 19), ("capture list", 49), ("catch", 47), ("chrono", 65), ("chunk", 80), ("clear", 108), ("close", 110), ("cmp_less", 66), ("compound keys", 78), ("concept", 58), ("condition_variable", 69), ("const reference", 4), ("consteval", 60), ("constexpr", 60), ("constinit", 60), ("contains", 24), ("conversions", 5), ("copy elision", 6), ("copy_if", 105), ("cref", 102), ("CTAD", 56))),
  ("D–F", (("deadlines", 113), ("decltype", 99), ("decltype(auto)", 99), ("deduction", 55), ("default arguments", 98), ("default comparison", 12), ("deleted function", 6), ("deque", 76), ("designator", 7), ("destructor", 13), ("drop", 36), ("duration_cast", 65), ("eager arguments", 38), ("emplace", 76), ("emplace_back", 103), ("end iterator", 22), ("ends_with", 87), ("enum class", 8), ("enumerate", 35), ("equal_range", 28), ("erase", 106), ("erase_if", 25), ("errc", 44), ("error_code", 46), ("exchange", 100), ("expected", 43), ("expected::transform", 45), ("explicit", 9), ("fetch_add", 71), ("field access", 18), ("file_size", 46), ("filesystem::path", 84), ("filter", 34), ("final", 101), ("find", 85), ("find_first_not_of", 86), ("find_if", 26), ("find_last_not_of", 86), ("fold_left", 29), ("for_each", 102), ("format", 63), ("format_to_n", 64), ("forward", 59), ("forwarding reference", 59), ("friend", 98), ("from_chars", 44), ("function", 51), ("future", 70))),
  ("G–L", (("gcount", 111), ("generic visitor", 40), ("get<T>", 39), ("get_if", 39), ("getline", 61), ("greater", 27), ("has_value", 37), ("hash", 78), ("heterogeneous lookup", 92), ("holds_alternative", 39), ("if constexpr", 57), ("ifstream", 62), ("in_range", 66), ("init-capture", 52), ("initializer_list", 1), ("inline static", 10), ("insert_or_assign", 23), ("integral", 58), ("invoke", 81), ("ios::app", 110), ("ios::binary", 111), ("iota", 80), ("is_reference_v", 99), ("istream", 62), ("istringstream", 89), ("iterator invalidation", 25), ("join", 67), ("jthread", 67), ("lambda", 49), ("less<>", 92), ("linkage", 10), ("list", 107), ("lock_guard", 68), ("lower_bound", 28))),
  ("M–P", (("make_shared", 17), ("make_unique", 16), ("map::at", 91), ("map::find", 22), ("max_element", 93), ("member initializer", 9), ("member pointer", 81), ("min", 96), ("minmax", 93), ("minmax_element", 93), ("monostate", 39), ("move", 15), ("move constructor", 100), ("move_only_function", 52), ("multi-visit", 82), ("mutable binding", 91), ("mutable lambda", 51), ("mutex", 68), ("NDEBUG", 48), ("nodiscard", 43), ("noexcept", 100), ("noreplace", 110), ("not_fn", 105), ("npos", 85), ("NRVO", 6), ("nth_element", 95), ("nullable borrow", 14), ("nullopt", 37), ("nullptr", 14), ("ofstream", 110), ("operator()", 41), ("operator+", 98), ("operator+=", 98), ("operator<<", 109), ("operator<=>", 12), ("operator>>", 89), ("operator[]", 21), ("optional", 37), ("optional::and_then", 90), ("optional::or_else", 90), ("optional::transform", 90), ("or_else", 83), ("ostream", 109), ("ostringstream", 109), ("overload resolution", 5), ("overload set", 42), ("override", 53), ("pack expansion", 42), ("pair", 3), ("partial_sort", 96), ("partition", 94), ("pop_back", 108), ("predicates", 26), ("println", 63), ("priority_queue", 77), ("private", 97), ("projection", 27), ("prvalue", 6), ("public", 97), ("pure virtual", 101), ("push_back", 19))),
  ("Q–S", (("queue", 76), ("RAII", 13), ("range-for", 91), ("ranges::copy", 105), ("ranges::to", 34), ("ranges::unique", 79), ("read", 111), ("ref", 102), ("ref qualifiers", 18), ("reference binding", 2), ("reference_wrapper", 102), ("remove", 106), ("remove_prefix", 32), ("replace_extension", 84), ("request_stop", 72), ("requires", 57), ("reserve", 19), ("resize", 19), ("reverse", 36), ("rfind", 85), ("rule of zero", 11), ("rvalue reference", 15), ("scope resolution", 97), ("selection", 95), ("set", 24), ("shared_ptr", 17), ("sink parameter", 4), ("slicing", 53), ("span", 20), ("special members", 11), ("splice", 107), ("stable_partition", 94), ("stable_sort", 27), ("starts_with", 32), ("stateful visitor", 41), ("static member function", 97), ("static_assert", 60), ("steady_clock", 113), ("stoi", 47), ("stop_token", 72), ("stream extraction", 89), ("string", 31), ("string::erase", 87), ("string::replace", 87), ("string_view", 31), ("structured bindings", 3), ("subrange", 94), ("subspan", 20), ("substr", 31), ("swap", 108), ("sys_days", 114))),
  ("T–Z", (("take", 36), ("template<class T>", 55), ("this", 98), ("throw", 47), ("tie", 73), ("time_point", 113), ("to_chars", 112), ("to_underlying", 8), ("top K", 96), ("transform", 30), ("transform_error", 83), ("transparent comparator", 92), ("trim", 86), ("try_emplace", 23), ("tuple", 73), ("unexpected", 43), ("unique_lock", 69), ("unique_ptr", 16), ("unnamed namespace", 10), ("unordered_map", 21), ("unordered_set", 24), ("unwinding", 13), ("upper median", 95), ("using enum", 8), ("value_or", 38), ("variant", 39), ("vector", 19), ("vector::insert", 104), ("views::join", 88), ("views::join_with", 88), ("views::split", 33), ("virtual", 53), ("virtual destructor", 101), ("visit", 40), ("visit<R>", 82), ("weak_ptr", 17), ("weak_ptr::lock", 17), ("ws", 61), ("year_month_day", 114), ("zip", 35))),
)
#let destinations = ((0, 2), (0, 0), (3, 2), (0, 0), (3, 0), (3, 1), (0, 2), (1, 1), (1, 1), (2, 0), (4, 0), (3, 1), (4, 1), (3, 0), (3, 0), (5, 0), (4, 0), (4, 0), (5, 0), (4, 0), (5, 2), (3, 5), (5, 2), (4, 0), (1, 0), (1, 0), (4, 0), (2, 0), (0, 0), (0, 0), (4, 0), (4, 0), (5, 0), (1, 5), (5, 5), (5, 0), (3, 0), (5, 0), (5, 0), (5, 0), (3, 3), (3, 4), (1, 2), (1, 0), (0, 0), (1, 0), (5, 0), (0, 0), (2, 3), (0, 0), (1, 3), (3, 3), (5, 1), (0, 0), (5, 4), (0, 4), (4, 4), (0, 0), (1, 0), (0, 5), (2, 0), (2, 0), (1, 0), (1, 0), (0, 0), (2, 0), (2, 3), (3, 0), (0, 0), (0, 0), (0, 0), (4, 0), (5, 0), (0, 0), (0, 0), (4, 0), (3, 0), (2, 0), (4, 0), (2, 0), (2, 3), (3, 5), (5, 0), (1, 0), (1, 0), (1, 0), (4, 0), (5, 0), (2, 0), (3, 0), (4, 0), (2, 0), (3, 0), (4, 0), (3, 0), (3, 0), (4, 0), (3, 0), (1, 0), (1, 0), (3, 0), (4, 0), (1, 0), (5, 0), (0, 0), (1, 0), (2, 0), (4, 0), (3, 0), (3, 0), (4, 0), (5, 0), (4, 0), (5, 0))
#let signs-page=answers-page+practice.len()
#let words-page=signs-page+syntax-groups.len()
#let total=words-page+word-groups.len() - 1
#let split=calc.ceil(groups.len()/2)
#let group(n)=calc.floor((n - 1)/6)
#let color(n)=calc.rem(group(n),4)
#let footer(p)={
  rule()
  let button(n,t)=go(n,block(width:100%,above:0pt,below:0pt,inset:(y:10pt),text(size:11.6pt,weight:675,fill:teal,t)))
  grid(columns:(40pt,47pt,61pt,42pt,1fr,auto),align:horizon,
    button(1,"Map"),button(if p>=4+6*split and p < first-table {3} else {2},"Index"),button(first-table,"Choose"),
    button(if p==1 {total} else {p - 1},"Prev"),button(if p==total {1} else {p+1},"Next →"),
    digits(pad(p)+" / "+str(total),size:11.5pt))
}
#let start(p,section,tag,name,col:teal)={
  pagebreak(weak:true)
  context assert(here().page()==p,message:"Pagination: "+name)
  grid(columns:(1fr,auto),align:horizon,go(1,[#flag(col)#h(5pt)#caps(section,col:col)]),digits(tag,size:11.9pt,col:muted))
  v(12pt)
  context {
    let scale=calc.min(1,(cw - 2pt)/measure(title(name)).width)
    assert(scale>.765,message:"Shorten title: "+name)
    heading(level:1,title(name,size:scale*26.5pt))
  }
  v(10pt)
}
#let chip(p,t,i:0)=go(p,block(width:100%,above:0pt,below:0pt,fill:soft.at(i),radius:5pt,inset:8pt,
  grid(columns:(1fr,24pt),column-gutter:4pt,align:horizon,text(size:12.55pt,weight:690,fill:tones.at(i),t),align(end,digits(pad(p),col:tones.at(i))))))
#let codebox(code,light:false,i:0)={
  let n=calc.max(..code.split("\n").map(s=>s.len()))
  assert(n<=42,message:"Line width: "+code)
  let fs=calc.min(if light {13.6pt} else {13.3pt},(cw - 22pt)/(.56*n))
  block(width:100%,above:0pt,below:0pt,breakable:false,radius:6pt,fill:if light {soft.at(i)} else {nightbg},inset:(x:10pt,y:9pt),{
    set raw(theme:if light {day} else {night})
    show raw.where(block:true): set text(font:mono,size:fs,weight:if light {550} else {470},ligatures:false,fill:if light {ink} else {ivory})
    set par(leading:5.45pt)
    raw(code,block:true,lang:"cpp")
  })
}
#let result(s,tag:"Output")=block(width:100%,above:0pt,below:0pt,fill:rgb("#203751"),radius:5pt,inset:9pt,
  grid(columns:(61pt,1fr),align:horizon,caps(tag,col:mint),text(font:mono,fill:white,size:13pt,weight:620,ligatures:false,s)))
#set page(height:auto,footer:context footer(here().page()),footer-descent:23%)
#let edition=20
#let paths=(("Define types and functions", ((1, "Pass arguments and return values"), (2, "Construct and compare values"), (17, "Implement a class interface"), (10, "Write generic functions"))), ("Manage lifetimes and results", ((3, "Borrow or transfer ownership"), (7, "Represent alternative states"), (8, "Report and handle failure"), (14, "Combine library operations"))), ("Store and transform data", ((4, "Store and look up elements"), (13, "Group fields and queue work"), (18, "Build and edit sequences"), (5, "Search, order and reduce"), (16, "Update, group and rank records"))), ("Process text and files", ((6, "Borrow text and build views"), (15, "Parse and edit fields"), (11, "Read, format and convert"), (19, "Write files and measure time"))), ("Run and coordinate work", ((9, "Pass and store callbacks"), (12, "Coordinate concurrent work"))))
#start(1,"C++23   /   Field guide","EDITION "+str(edition),"Modern C++23")
#grid(columns:(1fr,1fr),gutter:6pt,
  chip(words-page,"A–Z lookup"),chip(signs-page,"Read syntax",i:1),
  chip(first-table,"Compare options",i:2),chip(practice-page,"Write a function",i:3),
  chip(2,"Index · 01–"+pad(6*split)),chip(3,"Index · "+pad(6*split+1)+"–"+pad(topics.len()),i:1))
#for (j,path) in paths.enumerate() {
  let (task,chapters)=path
  let col=tones.at(calc.rem(j,4))
  v(18pt)
  caps(task,col:col)
  v(6pt)
  for (ch,name) in chapters {
    let p=4+(ch - 1)*6
    go(p,block(width:100%,inset:(y:8pt),above:0pt,below:0pt,stroke:(top:.55pt+hair),{
      grid(columns:(1fr,auto),align:horizon,text(size:13.8pt,weight:685,name),digits(pad(p)+"–"+pad(p+5),col:col))
    }))
  }
}
#v(18pt)
#caps("Quick decisions",col:teal)
#v(8pt)
#grid(columns:(1fr,1fr),gutter:5pt,..boards.enumerate().map(((i,entry))=>chip(first-table+i,entry.at(1),i:calc.rem(i,4))))
#v(13pt)
#text(size:12pt,fill:muted)[*Call* shows the body of `main`. The headers above the code and the source archive give you the complete program.]

#for half in range(2) {
  start(2+half,"Topic index",str(half+1)+" / 2",if half==0 {"Values to templates"} else {"I/O and applied idioms"})
  for j in range(split*half,calc.min(groups.len(),split*(half+1))) {
    let col=tones.at(calc.rem(j,4))
    v(8pt)
    caps(pad(j+1)+"   "+groups.at(j).first(),col:col)
    v(6pt)
    for row in topics.slice(j*6,j*6+6) {
      let (n,title,term,..rest)=row
      go(n+3,block(width:100%,inset:(y:6pt),above:0pt,below:0pt,stroke:(top:.55pt+hair),{
        grid(columns:(1fr,auto,25pt),align:horizon,column-gutter:5pt,
          context {let k=calc.min(1,(cw - 40pt - measure(digits(term,size:11.8pt)).width)/measure(text(size:13.3pt,weight:650,title)).width)
            if k>.84 {text(size:k*13.3pt,weight:650,title)} else {text(size:12.9pt,weight:650,title)}},
          digits(term,col:muted,size:11.8pt),align(end,digits(pad(n+3),col:col)))
      }))
    }
    v(6pt)
  }
  chip(3 - half,if half==0 {"Next index"} else {"First index"})
}
#let edits = (
  (85, "auto pos = field.find('=');", "auto pos = field.rfind('=');", "[b]\n[]\n[?]", [Searching backward splits at the last equals sign. Only the input with two separators changes.]),
  (86, "return s.substr(a, b - a + 1);", "return s.substr(a, b - a);", "[Ad] []", [Treating the last included position as an exclusive endpoint drops the final a. A single letter would disappear entirely.]),
  (87, "line.erase(i);", "line.erase(i, 1);", "build=v2local;ok", [The count removes only the marker. Its former suffix now runs straight into the version number.]),
  (88, "| std::views::join_with('/');", "| std::views::join;", "libio", [Plain join contributes only characters from the fields. No boundary survives around the empty field.]),
  (89, "if (in >> extra) return std::nullopt;", "if (in.get(extra)) return std::nullopt;", "false false false", [Unformatted `get` reads the first trailing space too. Use this stricter test when the integer must end exactly at the line boundary.]),
  (90, "}).value_or(\"?\");", "}).value_or(\"off\");", "on off off off", [The default now treats both missing and unrecognized text as an explicit negative setting. The parse itself still distinguishes those from false.]),
  (91, "for (auto& [name, count] : stock) {", "for (auto [name, count] : stock) {", "3 0 2", [Removing the ampersand copies each pair, including its string. The increments change local integers that disappear at the end of each iteration.]),
  (92, "if (auto it = stock.find(name);", "if (auto it = stock.find(name.data());", "missing", [The pointer loses the length. Here the backing literal is terminated, so lookup reads `tea:2`. A general view might have no accessible terminator at all.]),
  (93, "r::minmax_element(xs);", "r::minmax_element(xs, std::greater{});", "7@0 2@2\nempty", [Reversing the ordering exchanges the extreme values. The first and last tie rules still apply, so the positions change too.]),
  (94, "jobs, &Job::ready);", "jobs, std::not_fn(&Job::ready));", "1 4 2 3 | 2 3", [Negating the predicate moves waiting jobs to the front. The returned subrange now contains the ready jobs, still in arrival order.]),
  (95, "auto rank = v.size() / 2;", "auto rank = (v.size() - 1) / 2;", "2 false", [Choose the lower middle on even lengths. Odd lengths give the same rank either way. The empty check precedes the unsigned subtraction.]),
  (96, "v, stop, std::greater{});", "v, stop);", "1 4 | 3 7", [The default ordering chooses the smallest values first. Reversing the selected pair afterward would still give the wrong two scores.]),
  (97, "if (n < 1 || n > 65535)", "if (n < 1 || n >= 65535)", "invalid\n443\ninvalid", [The endpoint is legal. The new guard rejects the last valid destination while appearing correct for the usual ports.]),
  (98, "auto total = used + Bytes{8};", "auto total = used += Bytes{8};", "20 20", [Compound assignment updates used and returns a reference to it. Plain auto then takes a separate copy of the updated value.]),
  (99, "return (item.count);", "return item.count;", "8 7 false", [The return type is now int. Incrementing the result leaves the box unchanged. The type trait checks the caller’s declaration directly.]),
  (100, "Lease next{std::move(first)};", "Lease next{active};", "2\n0", [Construct a second registration instead of transferring the first. Both destructors now decrement the counter.]),
  (101, "return 2 * n;", "return 3 * n;", "5\n9", [Only the metered charge changes. The calling loop is independent of which concrete class supplies the operation.]),
  (102, "std::ref(total));", "total);", "0", [The local object in main stays at zero. The updated copy is part of the discarded algorithm result.]),
  (103, "auto& ada = team.emplace_back(\"Ada\");", "auto ada = team.emplace_back(\"Ada\");", "Ada 0\nBea 2", [The vector still gained a User, but the score update now applies to an independent copy of it.]),
  (104, "auto first = ids.insert(pos, {5, 7});", "auto first = ids.insert(pos, 2, 7);", "7 1\n4 7 7 9", [The count-and-value overload inserts two copies of 7. The return position is the same but the first inserted value differs.]),
  (105, "&Job::ready);", "std::not_fn(&Job::ready));", "5", [The negated predicate selects the waiting job. The original vector still keeps all three records.]),
  (106, "auto removed = std::erase(seats, 0);", "auto removed = std::erase(seats, 1);", "0 removed\n3 0 5 0 0 8", [An absent value removes nothing and returns zero. No prior search is needed to distinguish a miss.]),
  (107, "done.splice(done.end(), todo, job);", "done.splice(done.begin(), todo, job);", "a 1 a", [The node now precedes x. The position changes, but the original iterator still identifies a.]),
  (108, "batch.clear();", "batch.pop_back();", "3 2 1\nfalse", [Removing just the last element leaves 3 in the batch. Unlike clear, pop_back requires a nonempty vector.]),
  (109, "return out << p.x << ',' << p.y;", "return out << p.y << ':' << p.x;", "2:1 -> 4:3", [Both points use the same insertion operator. The separator between points belongs to the caller and stays unchanged.]),
  (110, "bool again = save(path);", "bool again = save(\"second-demo.txt\");", "true true", [In a fresh directory the second name is also available. Exclusive creation protects each path individually.]),
  (111, "std::istringstream b{\"XY\"};", "std::istringstream b{\"XYZ\"};", "[A B]\n[XYZ]", [Reading exactly the remaining three characters succeeds. Reaching the end position is different from failing to obtain a requested character.]),
  (112, "char buf[8];", "char buf[1];", "no room", [One slot cannot hold two digits. The error branch avoids reading the failed conversion as a string.]),
  (113, "return now >= limit;", "return now > limit;", "false false", [The second observation equals the deadline. A strict comparison grants extra time at that instant.]),
  (114, "2024y / ch::February / 29d;", "2023y / ch::February / 29d;", "invalid", [February 2023 has only 28 days. Validation rejects the fields before conversion to a day count.]),
)
#for row in topics {
  let (n,title,term,headers,decls,call,answer,notes,decision,related)=row
  let i=color(n)
  let col=tones.at(i)
  start(n+3,groups.at(group(n)).first(),pad(n)+" / "+pad(topics.len()),title,col:col)
  grid(columns:(1fr,auto),align:horizon,digits(term,col:col,size:13.3pt),go(first-table,digits("Choose ↗",size:11.7pt,col:teal)))
  v(6pt)
  text(size:11.7pt,fill:muted,font:mono,headers)
  if n==62 {
    v(8pt)
    result("Bea 4\nAda 9\nCal 9",tag:"scores.txt")
  }
  v(10pt)
  if decls!="" {
    codebox(decls)
    v(9pt)
    caps("Call",col:col)
    v(6pt)
  }
  codebox(call)
  v(4pt)
  result(answer)
  v(15pt)
  grid(columns:(1fr,auto),caps("Read the code",col:col),go(n+3,digits("↑ Code",col:col)))
  for (piece,note) in notes {
    v(10pt)
    codebox(piece,light:true,i:i)
    v(7pt)
    note
  }
  v(14pt)
  block(width:100%,above:0pt,below:0pt,inset:(left:10pt),stroke:(left:2pt+col),{
    set text(size:12.85pt)
    set par(leading:5.6pt)
    decision
  })
  v(14pt)
  for (number,before,after,output,why) in edits.filter(e=>e.first()==n) {
    rule()
    v(10pt)
    grid(columns:(1fr,auto),caps("Change one line",col:col),digits("Replace ↓",col:muted))
    v(7pt)
    codebox(before,light:true,i:i)
    v(6pt)
    caps("With",col:col)
    v(6pt)
    codebox(after)
    v(4pt)
    result(output,tag:"Now")
    v(8pt)
    why
    v(15pt)
  }
  let (word-page,sign-page)=destinations.at(n - 1)
  grid(columns:(1fr,1fr),gutter:6pt,chip(words-page+word-page,"A–Z",i:i),chip(signs-page+sign-page,"Syntax",i:i))
  v(6pt)
  chip(practice-page+1+group(n),"Write · "+practice.at(group(n)).first(),i:i)
  v(6pt)
  chip(related+3,topics.at(related - 1).at(1),i:i)
  v(9pt)
  grid(columns:(1fr,)*6,gutter:4pt,..range(6).map(k=>{
    let dest=group(n)*6+4+k
    go(dest,block(above:0pt,below:0pt,width:100%,radius:4pt,inset:(y:7pt),fill:if dest==n+3 {nightbg} else {soft.at(i)},
      align(center,digits(pad(dest),col:if dest==n+3 {mint} else {col}))))
  }))
}
#for (i,board) in boards.enumerate() {
  let (title,tag,rows)=board
  let col=tones.at(calc.rem(i,4))
  start(first-table+i,"Decision table",pad(i+1)+" / "+pad(boards.len()),title,col:col)
  for (n,name,form,why) in rows {
    go(n+3,block(width:100%,above:0pt,below:0pt,inset:(y:8pt),stroke:(top:.6pt+hair),{
      grid(columns:(1fr,auto),column-gutter:5pt,align:horizon,text(size:13.6pt,weight:710,name),digits(pad(n+3)+" ↗",col:col))
      v(6pt)
      block(width:100%,above:0pt,below:0pt,inset:7pt,radius:5pt,fill:soft.at(calc.rem(i,4)),
        text(font:mono,fill:col,size:12.45pt,weight:610,ligatures:false,form))
      v(5pt)
      text(size:12.8pt,why)
    }))
  }
  v(10pt)
  grid(columns:(1fr,1fr),gutter:4pt,..boards.enumerate().map(((j,b))=>chip(first-table+j,b.at(1),i:calc.rem(j,4))))
}
#let practice-table(tests, answer:false) = {
  let cells(a,b,c) = grid(columns:(1fr,if answer {66pt} else {75pt},if answer {63pt} else {0pt}),column-gutter:3pt,align:horizon,
    a,align(end,b),if answer {align(end,c)})
  cells(caps("Call"),caps("Expected"),caps("Near miss"))
  v(5pt)
  for (expr,want,got) in tests {
    block(width:100%,above:0pt,below:0pt,inset:(y:8pt),stroke:(top:.6pt+hair),{
      cells(digits(expr,size:11.9pt),digits(want,size:11.9pt,col:teal),
        digits(got,size:11.9pt,col:if want==got {muted} else {tones.last()}))
    })
  }
}
#start(practice-page,"Write C++",str(practice.len())+" exercises","Write the missing code")
Each starter contains the test harness. Replace the `#error` line in `work.cpp` with your implementation. A passing run returns zero without printing. The numbered folders in the ZIP match this list.
#v(14pt)
#for (i,task) in practice.enumerate() {
  let tone=tones.at(calc.rem(i,4))
  let lesson=task.at(1)
  go(practice-page+1+i,block(width:100%,inset:(y:7pt),above:0pt,below:0pt,stroke:(top:.6pt+hair),{
    grid(columns:(23pt,1fr,26pt),align:horizon,digits(pad(i+1),col:tone),text(size:13.4pt,weight:720,task.first()),
      align(end,digits(str(practice-page+1+i),col:tone)))
    v(4pt)
    text(size:12.1pt,fill:muted,groups.at(i).first()+"  /  "+topics.at(lesson - 1).at(2))
  }))
}
#v(10pt)
#chip(practice-page+1,"Start writing",i:0)
#v(6pt)
#chip(answers-page,"Solutions & near misses",i:2)
#for (i,task) in practice.enumerate() {
  let (title,lesson,headers,goal,starter,solution,probe,tests,good,bad,hint,why)=task
  let col=tones.at(calc.rem(i,4))
  let p=practice-page+1+i
  start(p,"Write  /  "+pad(i+1),"work.cpp",title,col:col)
  goal
  v(9pt)
  text(font:mono,size:11.7pt,fill:muted,headers)
  v(8pt)
  codebox(starter)
  if probe!="" {
    v(12pt)
    caps("How the tests call it",col:col)
    v(7pt)
    codebox(probe,light:true,i:calc.rem(i,4))
  }
  v(16pt)
  practice-table(tests)
  v(10pt)
  chip(answers-page+i,"Check my answer",i:calc.rem(i,4))
  v(6pt)
  chip(lesson+3,topics.at(lesson - 1).at(1))
  v(10pt)
  grid(columns:(1fr,auto),go(practice-page,digits("All exercises",col:teal)),
    go(if i==practice.len() - 1 {answers-page} else {p+1}, digits(if i==practice.len() - 1 {"Solutions →"} else {"Next task →"},col:teal)))
}
#for (i,task) in practice.enumerate() {
  let (title,lesson,headers,goal,starter,solution,probe,tests,good,bad,hint,why)=task
  let col=tones.at(calc.rem(i,4))
  start(answers-page+i,"Solution  /  "+pad(i+1),"answer.cpp",title,col:col)
  codebox(solution)
  v(10pt)
  hint
  v(14pt)
  caps("Replace",col:teal)
  v(6pt)
  codebox(good,light:true)
  v(8pt)
  caps("With this near miss",col:tones.last())
  v(8pt)
  codebox(bad,light:true,i:3)
  v(14pt)
  practice-table(tests,answer:true)
  v(8pt)
  why
  v(15pt)
  chip(practice-page+1+i,"Return to the exercise",i:calc.rem(i,4))
  v(6pt)
  if i < practice.len() - 1 {
    chip(practice-page+2+i,"Try the next problem")
  } else {
    chip(practice-page,"All exercises")
  }
}

#let find-tabs(titles, offset, active) = grid(columns:(1fr,)*3,gutter:4pt,..titles.enumerate().map(((i,label))=>{
  let dest=offset+i
  go(dest,block(width:100%,above:0pt,below:0pt,radius:5pt,inset:(y:8pt),fill:if dest==active {nightbg} else {soft.at(0)},
    align(center,digits(label,size:11.5pt,col:if dest==active {mint} else {teal}))))
}))
#for (i,section) in syntax-groups.enumerate() {
  let (title,tag,entries)=section
  let col=tones.at(calc.rem(i,4))
  let here-page=signs-page+i
  start(here-page,"Syntax decoder",tag,title,col:col)
  for (n,expression,meaning) in entries {
    go(n+3,block(width:100%,above:0pt,below:14pt,{
      codebox(expression)
      v(7pt)
      meaning
      v(6pt)
      grid(columns:(1fr,auto),column-gutter:5pt,align:horizon,
        text(size:12.3pt,weight:690,fill:col,topics.at(n - 1).at(1)),digits(pad(n+3)+" ↗",col:col))
    }))
  }
  find-tabs(syntax-groups.map(g=>g.at(1)),signs-page,here-page)
  v(6pt)
  chip(words-page,"A–Z lookup")
}
#for (i,section) in word-groups.enumerate() {
  let (name,entries)=section
  let here-page=words-page+i
  start(here-page,"A–Z lookup",pad(i+1)+" / "+pad(word-groups.len()),name)
  text(size:12.6pt,fill:muted)[Read down each column. Tap any name for its example.]
  v(15pt)
  grid(columns:(1fr,1fr),column-gutter:10pt,..entries.chunks(calc.ceil(entries.len()/2)).map(part=>{
    for (term,n) in part {
      let col=tones.at(color(n))
      go(n+3,block(width:100%,inset:(y:9pt),above:0pt,below:0pt,stroke:(top:.55pt+hair),{
        grid(columns:(1fr,20pt),column-gutter:3pt,align:horizon,
          text(size:12.3pt,weight:580,term),align(end,digits(pad(n+3),col:col,size:11.6pt)))
      }))
    }
  }))
  v(15pt)
  find-tabs(word-groups.map(g=>g.first()),words-page,here-page)
  v(6pt)
  chip(signs-page,"Syntax decoder",i:1)
}

#context assert(counter(page).final().first()==total)
