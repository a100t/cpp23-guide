#include "timebox.hpp"
#include <istream>
#include <limits>

namespace timebox {
std::expected<Report, Error>
summarize(std::istream& input) {
    using Limit =
        std::numeric_limits<unsigned>;
    Report totals;
    std::string line;
    std::size_t number{};

    while (std::getline(input, line)) {
        ++number;
        if (line.ends_with('\r'))
            line.pop_back();
        if (line.empty()) continue;

        auto row = parse(line);
        auto problem = [&](Error what) {
            return std::unexpected(
                std::to_string(number)
                + ": " + what);
        };
        if (!row)
            return problem(row.error());

        auto& total = totals[row->task];
        if (row->minutes >
            Limit::max() - total)
            return problem("overflow");
        total += row->minutes;
    }
    if (input.bad() || !input.eof())
        return std::unexpected("input");
    return totals;
}
}
