#pragma once
#include <iosfwd>
#include <map>
#include <optional>
#include <string>

namespace shop {
class Stock {
    std::map<std::string, int> units_;
public:
    bool add(const std::string& name,
             int count);
    bool sell(const std::string& name,
              int count);
    std::optional<int> find(
        const std::string& name) const;
    void list(std::ostream& out) const;
};
}
