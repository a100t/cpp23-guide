#include "timebox.hpp"
#include <charconv>
#include <system_error>

namespace timebox {
std::expected<Entry, Error>
parse(std::string_view line) {
    auto split = line.find(':');
    if (split == line.npos || split == 0)
        return std::unexpected("task");

    auto name = line.substr(0, split);
    auto digits = line.substr(split + 1);
    auto end = digits.data() +
               digits.size();

    unsigned minutes{};
    auto [next, error] = std::from_chars(
        digits.data(), end, minutes);
    if (error != std::errc{} ||
        next != end)
        return std::unexpected("minutes");

    return Entry{std::string{name},
                 minutes};
}
}
