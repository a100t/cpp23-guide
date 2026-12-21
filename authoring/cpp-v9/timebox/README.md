# Timebox

Build from this directory with CMake 3.20+, Ninja and a C++23 library supporting `std::expected`.

```sh
cmake -S . -B build -G Ninja
cmake --build build
ctest --test-dir build --output-on-failure
```

Run `./build/timebox < sample.txt` in a POSIX shell. In PowerShell use `Get-Content sample.txt | ./build/timebox.exe`.
Standard output should be `build 12` then `test 3`. Blank lines are ignored. The first colon separates a nonempty, case-sensitive task from an unsigned decimal number. Spaces in task names are significant. Bad input produces a diagnostic on stderr instead of a partial report. Exit codes: 0 success, 1 invalid input, 2 output failure.

## Your change requests

Run `./build/requests` (`.exe` on Windows). The original intentionally fails three **new** requirements. The exit code counts those failures. Keep `ctest` green as you change the implementation. Rebuild and rerun both commands after each step. No changes to the tests are necessary.

1. Also accept an equals sign as the delimiter. `test=3` and `test:4` together must produce `test 7`.
2. Ignore a line starting with `#`. Keep physical line numbers in diagnostics.
3. Hide zero totals by default. Still allow a caller to request an explicit minimum of zero.

Read the tests in `requests.cpp` first. The examples ZIP includes a separate `solution` directory containing a tested implementation. The chapter in the PDF follows `main.cpp` into the report library and back.
