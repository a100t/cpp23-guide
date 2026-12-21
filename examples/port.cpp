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
