#include "src/tally.hpp"
#include <cassert>
#include <sstream>

int main() {
    std::istringstream in{
        "tea 4\npear 3\ntea 2\n"
        "rice 6\npear 3x\n"};
    std::ostringstream out, err;
    auto rc = report(in, out, err);

    assert(rc == 1);
    assert(out.str() ==
        "rice 6\ntea 6\npear 3\n");
    assert(err.str() == "5: units\n");
}
