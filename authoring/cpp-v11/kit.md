# Write C++23 · Practice kit

Use a recent C++23 compiler and standard library (tested on GCC 14.2), an editor and Python 3.10+ for the optional test runner. No Python packages required. Open a terminal in this directory. If your compiler has a different name, set `CXX` to its executable path. The examples and solutions each have their own main: compile **one** at a time.

1. Run `python check.py 01 --demo`. Read `examples/01.cpp`, then close it.
2. Read `work/01.md`. Write the requested statements inside `work/01.cpp` and save. A blank file on a later exercise means write the entire program. For function exercises keep the supplied main.
3. Run `python check.py 01`. It builds your source and runs it on the specified inputs in temporary working directories. Use `python check.py 01 path/to/yours.cpp` to check another local file. Only run code you trust.
4. When your checks pass, compare with `solutions/01.cpp`. Try it again from memory with different data. Use `python check.py 01 --answer` to run the supplied solution.

Checks compare observable output and exit status, ignoring trailing spaces and a final newline. They don't grade implementation style. Use the requested construct even if an easier shortcut fits the examples. Inputs are small and well formed unless a task says otherwise. `~` is not an input. In the task files `''` means empty input; `None` for lesson 25 means the file is absent. That lesson runs with a generated `data.txt`. A newline is displayed as `\n` in the task files.

To build directly, use `g++ -std=c++23 -Wall -Wextra -pthread work/01.cpp -o app` and run `./app` (PowerShell: `.\app.exe`). With MinGW GCC 14 add `-lstdc++exp` to commands using `<print>`.

## Stockroom · build a small inventory tool

Write `work/stockroom/stock.cpp` and `work/stockroom/main.cpp`. The header specifies the interface. Use `python check.py project` as you work. The demo is `python check.py project --demo`. Compare only after trying with `solutions/stockroom`. CMake is optional: from `work/stockroom` run `cmake -S . -B build -G Ninja` and `cmake --build build`.

Read whitespace-separated commands until EOF. Assume valid command names, a one-word product name and integer counts. There is one store across all commands. Print no prompts. Successful updates are silent. For any rejected update print `refused` and leave the entire table unchanged.

- `add name n` adds a strictly positive count. A new name starts at zero. Reject signed overflow before adding.
- `show name` prints its current count, including zero, or `missing` if the name has never been added.
- `sell name n` deducts a strictly positive amount only if enough units exist. Keep sold-out keys. A failed sale must not create a key.
- `list` prints all entries in ascending name order, one `name count` per line. An empty store prints nothing.

Implement in order: add and show, then sell, then list. The first two commands already let you observe state. Run `python check.py project --answer` for the complete reference implementation. All test data are in `cases.json`.
