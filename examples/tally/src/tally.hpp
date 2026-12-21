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
