#include "stock.hpp"
#include <iostream>
#include <string>

int main() {
    shop::Stock stock;
    std::string command;
    while (std::cin >> command) {
        if (command == "list") {
            stock.list(std::cout);
            continue;
        }

        std::string name;
        if (!(std::cin >> name)) return 1;
        if (command == "show") {
            auto n = stock.find(name);
            if (n)
                std::cout << *n << '\n';
            else std::cout << "missing\n";
            continue;
        }

        int count{};
        if (!(std::cin >> count))
            return 1;
        bool ok{};
        if (command == "add")
            ok = stock.add(name, count);
        else if (command == "sell")
            ok = stock.sell(name, count);
        else return 1;

        if (!ok) std::cout << "refused\n";
    }
}
