#include <array>
#include <concepts>
#include <cstddef>
#include <iostream>

template<std::integral T, std::size_t N>
constexpr T total(
    const std::array<T, N>& xs) {
    T result{};
    for (T x : xs) result += x;
    return result;
}

int main() {
    constexpr std::array a{3, 5, 8};
    static_assert(total(a) == 16);
    std::cout << total(a) << '\n';
}
