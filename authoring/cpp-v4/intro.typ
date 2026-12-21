#entry(0, "Three names, two strings", "object and reference", 6,
  [When does a declaration give you an independent value? Follow the writes to these three names.],
```cpp
#include <print>
#include <string>

int main() {
    std::string a{"red"};
    std::string b = a;
    std::string& r = a;

    r += "!";
    std::println("{} | {}", a, b);
    r = b;
    b += "?";
    std::println("{} | {} | {}", a, b, r);
}
```,
  "red! | red\\nred | red? | red",
  [An *object* is a particular instance with a lifetime. A *value* is what it holds. `a` and `b` start as distinct objects with equal values. `r` is a *reference*: another name for `a`. `r = b` assigns to `a`. It cannot redirect `r` to `b`.],
  "Reading the notation.", [`std::` selects the standard namespace. `<string>` declares the string type. `std::println` from `<print>` formats one argument per `{}` and adds a newline.])

#entry(1, "Follow a function call", "parameters", 124,
  [Which string can each function change? Read the parameter types to find out.],
```cpp
#include <print>
#include <string>

using Text = std::string;

void edit(Text& s) { s += "!"; }
void show(const Text& s) {
    std::println("{}", s);
}
Text marked(Text s) {
    edit(s);
    return s;
}

int main() {
    Text word{"ok"};
    auto result = marked(word);
    edit(word);  edit(result);
    show(word);  show(result);
}
```,
  "ok!\\nok!!",
  [`using` gives a type another name. `Text s` creates an object. `Text& s` aliases the argument. `const Text& s` gives read-only access. `auto` deduces `result`’s type from the call.],
  "Return by value.", [`marked` returns a string. A `Text&` to its parameter would dangle: the parameter dies before the caller can keep using it.])

#entry(2, "A position and a boundary", "iterators", 69,
  [A vector owns its elements. An iterator names a position in a sequence. How many elements does this loop visit?],
```cpp
#include <print>
#include <vector>

int main() {
    std::vector<int> v{4, 7, 9};
    auto pos = v.begin();
    auto stop = v.end();
    for (; pos != stop; ++pos)
        *pos += 1;

    for (int n : v)
        std::print("{} ", n);
}
```,
  "5 8 10",
  [The angle brackets supply a template argument: `std::vector<int>` is the vector type for integers. `begin()` points at the first element here. `end()` is one position past the last element. The half-open range `[begin, end)` includes the first position and excludes the boundary.],
  "Two interfaces.", [`*pos` gives access to the current integer. The range-for below it does the traversal for you and copies each value into `n`. `print` writes without adding a newline.])
