#include "stock.hpp"
#include <limits>
#include <ostream>

namespace shop {
bool Stock::add(const std::string& name,
                int count) {
    if (count <= 0) return false;
    auto& current = units_[name];
    auto limit =
        std::numeric_limits<int>::max();
    if (count > limit - current)
        return false;
    current += count;
    return true;
}

bool Stock::sell(const std::string& name,
                 int count) {
    auto it = units_.find(name);
    if (it == units_.end() || count <= 0)
        return false;
    if (count > it->second) return false;
    it->second -= count;
    return true;
}

std::optional<int> Stock::find(
    const std::string& name) const {
    auto it = units_.find(name);
    if (it == units_.end())
        return std::nullopt;
    return it->second;
}

void Stock::list(std::ostream& out) const
{
    for (const auto& [name, n] : units_)
        out << name << ' ' << n << '\n';
}
}
