#include "timebox.hpp"
#include <sstream>

int main() {
    std::istringstream log{
        "test:3\nbuild:5\nbuild:7"};
    auto totals = timebox::summarize(log);
    if (!totals) return 1;

    std::ostringstream output;
    timebox::write(output, *totals, 12);
    if (output.str() != "build 12\n")
        return 2;

    std::istringstream bad{
        "test:3\n\nbuild:7s"};
    auto result = timebox::summarize(bad);
    if (result) return 3;
    if (result.error() != "3: minutes")
        return 4;
}
