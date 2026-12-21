#include "timebox.hpp"
#include <ostream>

namespace timebox {
void write(std::ostream& output,
           const Report& report,
           unsigned minimum) {
    for (const auto& [task, minutes]
         : report) {
        if (minutes < minimum) continue;
        output << task << ' '
               << minutes << '\n';
    }
}
}
