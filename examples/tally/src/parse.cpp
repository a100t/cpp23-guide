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
