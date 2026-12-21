#include "tally.hpp"
#include <algorithm>
#include <functional>

std::vector<Entry> rank(const Totals& t)
{
    std::vector<Entry> rows;
    rows.reserve(t.size());
    for (const auto& [key, n] : t)
        rows.push_back({key, n});

    std::ranges::stable_sort(
        rows, std::greater{},
        &Entry::units);
    return rows;
}
