#include "timebox.hpp"
#include <iostream>
#include <sstream>

bool matches(const char* log, const char* wanted) {
    std::istringstream input{log};
    auto report = timebox::summarize(input);
    if (!report) return false;

    std::ostringstream output;
    timebox::write(output, *report);
    return output.str() == wanted;
}

int main() {
    int failures{};
    auto check = [&](const char* name, bool ok) {
        std::cout << name << (ok ? " pass\n" : " fail\n");
        if (!ok) ++failures;
    };

    check("separator", matches("test=3\ntest:4", "test 7\n"));
    check("comments", matches("# day one\ntest:3", "test 3\n"));
    check("zero", matches("idle:0\ntest:1", "test 1\n"));
    return failures;
}
