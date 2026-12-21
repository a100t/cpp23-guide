#include <iostream>
#include <map>
#include <sstream>
#include <string>

int main() {
    std::istringstream in{
        "red blue red"};
    std::map<std::string, int> freq;
    std::string word;
    while (in >> word) ++freq[word];
    for (const auto& [w, n] : freq)
        std::cout << w << ' ' << n
                  << '\n';
}
