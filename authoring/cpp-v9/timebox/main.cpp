#include "timebox.hpp"
#include <iostream>

int main() {
    auto report =
        timebox::summarize(std::cin);

    if (!report) {
        std::cerr << report.error()
                  << '\n';
        return 1;
    }

    timebox::write(std::cout, *report);
    std::cout.flush();
    return std::cout ? 0 : 2;
}
