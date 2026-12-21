#include <algorithm>
#include <functional>
#include <iostream>
#include <ranges>
#include <vector>

int main() {
    std::vector v{6, 4, 9, 9, 6};
    std::ranges::sort(v, std::greater{});
    auto tail = std::ranges::unique(v);
    v.erase(tail.begin(), tail.end());

    for (int x : v | std::views::take(2))
        std::cout << x << '\n';
}
