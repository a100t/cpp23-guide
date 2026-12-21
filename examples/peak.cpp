#include <iostream>
#include <vector>

int main() {
    std::vector<int> xs{-4, -2, -9};
    if (xs.empty()) return 1;

    int best = xs.front();
    for (int x : xs) {
        if (x > best) best = x;
    }
    std::cout << best << '\n';
}
