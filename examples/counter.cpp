#include <atomic>
#include <iostream>
#include <thread>

int main() {
    std::atomic<int> hits{};
    auto work = [&] {
        for (int i = 0; i < 1000; ++i)
            ++hits;
    };
    {
        std::jthread a{work};
        std::jthread b{work};
    }
    std::cout << hits.load() << '\n';
}
