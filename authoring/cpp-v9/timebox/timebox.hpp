#pragma once
#include <expected>
#include <iosfwd>
#include <map>
#include <string>
#include <string_view>

namespace timebox {
struct Entry {
    std::string task;
    unsigned minutes;
};

using Report =
    std::map<std::string, unsigned>;
using Error = std::string;

std::expected<Entry, Error>
parse(std::string_view line);

std::expected<Report, Error>
summarize(std::istream& input);

void write(std::ostream& output,
           const Report& report,
           unsigned minimum = 0);
}
