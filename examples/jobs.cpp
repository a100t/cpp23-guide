#include <iostream>
#include <memory>
#include <utility>

struct Job {
    virtual void run() = 0;
    virtual ~Job() = default;
};
struct Ping : Job {
    void run() override {
        std::cout << "ping\n";
    }
};
void execute(std::unique_ptr<Job> job) {
    if (job) job->run();
}
int main() {
    auto p = std::make_unique<Ping>();
    execute(std::move(p));
}
