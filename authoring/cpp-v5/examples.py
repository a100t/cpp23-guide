"""Package the exact v5 sources checked by the assembler, indexed by PDF page."""
from zipfile import ZIP_DEFLATED, ZipFile, ZipInfo


def describe(result):
    if result.startswith('~'):
        return 'Compile-time checks: ' + result[1:]
    return result or 'No output'


def write_archive(programs, fixes, toc):
    index = ['''# C++23 · Fifth edition · Examples

Pick a PDF page below. Compile **one file at a time**: each has its own `main`.
For example, from this directory with GCC 14.2 and matching libstdc++:

```sh
g++ -std=c++23 -Wall -Wextra -pthread p006/main.cpp -o demo
./demo
```

On MinGW GCC 14, append `-lstdc++exp` to the compiler command.
The original on page 6 prints 3 and 4 on separate lines.

Try the edit before opening the answer. A **rejected** edit deliberately
fails to compile (or to link on page 123). Its repair starts from that edit.
Each results file lists the expected output or a GCC 14.2 diagnostic excerpt.
''']
    files = {}
    for level, title, page in toc:
        if page not in programs:
            continue
        if level == 1:
            index.append(f'\n## {title}\n')
            continue
        original, answer, edited, result, key = programs[page]
        prefix = f'p{page:03}/'
        files[prefix + 'main.cpp'] = original + '\n'
        row = f'- {page:03} [{title}]({prefix}main.cpp)'
        outcomes = [f'Page {page} · {title}', 'main.cpp\n' + describe(answer)]
        if key in fixes:
            _, msg, _, _, repaired, _, code = fixes[key]
            files[prefix + 'rejected.cpp'] = edited + '\n'
            files[prefix + 'repair.cpp'] = code + '\n'
            row += f' · [rejected]({prefix}rejected.cpp) · [repair]({prefix}repair.cpp)'
            stage = 'Linker' if key == 105 else 'Compiler'
            outcomes += [f'rejected.cpp\n{stage} error: {msg}', 'repair.cpp\n' + describe(repaired)]
        else:
            files[prefix + 'edit.cpp'] = edited + '\n'
            row += f' · [edit]({prefix}edit.cpp)'
            outcomes.append('edit.cpp\n' + describe(result))
        files[prefix + 'results.txt'] = '\n\n'.join(outcomes) + '\n'
        index.append(row + f' · [results]({prefix}results.txt)')
    files['README.md'] = '\n'.join(index) + '\n'
    # Fixed entry timestamps and order keep the ZIP stable between builds.
    with ZipFile('cpp23-v5-examples.zip', 'w') as archive:
        for path, contents in sorted(files.items()):
            info = ZipInfo('cpp23-v5-examples/' + path)
            info.create_system = 3
            info.external_attr = 0o100644 << 16
            archive.writestr(info, contents.encode('utf-8'), compress_type=ZIP_DEFLATED)
