#include "tally.hpp"
#include <limits>

bool add(Totals& t, const Entry& e) {
    auto& n = t[e.key];
    constexpr auto max =
        std::numeric_limits<unsigned>
            ::max();
    if (e.units > max - n) return false;
    n += e.units;
    return true;
}
