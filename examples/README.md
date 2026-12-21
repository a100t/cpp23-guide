# Reading modern C++ · companion programs

These are the complete examples from the C++23 pocket guide, plus `names.cpp`, the repair from page 20. Every directory with a `main.cpp` is a separate project.

Use a compiler and standard library with C++23 `std::expected` support (tested with GCC 13.3 on Linux). From this directory:

```sh
g++ -std=c++23 -Wall -Wextra hello.cpp -o hello
./hello
```

Substitute another filename for `hello.cpp` to try a different program. For `counter.cpp`, also pass `-pthread`.

| Page | File | Expected output |
| ---: | --- | --- |
| 4 | `hello.cpp` | `Cups: 3` |
| 11 | `peak.cpp` | `-2` |
| 20 | `names.cpp` | `Ada` |
| 29 | `words.cpp` | `blue 1`, then `red 2` |
| 38 | `scores.cpp` | `9`, then `6` |
| 47 | `jobs.cpp` | `ping` |
| 56 | `port.cpp` | `443` |
| 65 | `total.cpp` | `16` |
| 66–67, 74 | `scale/` | `14` |
| 83 | `counter.cpp` | `2000` |
| 84–92 | `tally/` | See `tally/expected.txt` |

## Scale — two translation units

```sh
cd scale
g++ -std=c++23 main.cpp scale.cpp -o demo
./demo
```

For the CMake version, run `cmake -S . -B build`, then `cmake --build build` and `./build/demo` from `scale/`.

## Tally — the code walk

From `examples/tally/`:

```sh
g++ -std=c++23 -Wall -Wextra main.cpp src/*.cpp -o tally
./tally < orders.txt > totals.txt
echo $?
diff -u expected.txt totals.txt
```

The last input line is deliberately malformed. Expect `5: units` on standard error, status **1**, and no differences from `expected.txt`. Delete the last line for status **0**. An input or results-stream error returns **2**.

Build the test with its own entry point:

```sh
g++ -std=c++23 -Wall -Wextra test.cpp src/*.cpp -o check
./check
```

Successful assertions are silent. Page 92 changes the report to show only two items; the supplied source and test are the starting version.
