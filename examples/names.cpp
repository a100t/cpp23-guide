#include <iostream>
#include <string>
#include <vector>

using Names = std::vector<std::string>;

void clean(Names& names) {
    for (auto& s : names) {
        if (s.starts_with('#'))
            s.erase(0, 1);
    }
}

std::string first(const Names& v) {
    if (v.empty()) return {};
    return v.front().substr(0, 3);
}

int main() {
    Names names{"#Ada"};
    clean(names);
    std::cout << first(names) << '\n';
}
