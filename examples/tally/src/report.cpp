#include "tally.hpp"
#include <istream>
#include <ostream>

int report(std::istream& in,
           std::ostream& out,
           std::ostream& err) {
    Totals t;
    std::string line;
    int status{};
    std::size_t row{};
    while (std::getline(in, line)) {
        ++row;
        auto e = parse(line);
        if (!e || !add(t, *e)) {
            Text why = e ? "overflow"
                         : e.error();
            err << row << ": " << why
                << '\n';
            status = 1;
        }
    }
    if (in.bad() || !in.eof()) return 2;
    for (const auto& r : rank(t))
        out << r.key << ' ' << r.units
            << '\n';
    return out.flush() ? status : 2;
}
