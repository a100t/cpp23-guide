"""Build the standalone v9 core guide and its two companions from the same records."""
from pathlib import Path
from zipfile import ZipFile, ZipInfo, ZIP_DEFLATED
import json
import subprocess
import sys

import core
import project
from core import root, read


def q(value):
    return json.dumps(value, ensure_ascii=False)


def output(value):
    return q(value.replace('\n', '\\n'))


def lesson(r):
    notes = ',\n    '.join(f'({q(s)}, [{explanation}])' for s, explanation in r['notes'])
    edit = q(r['label']) if 'label' in r else f"({q(r['old'])}, {q(r['new'])}, {output(r['result'])})"
    return f'''#lesson({r['p']}, {q(r['title'])}, {q(r['term'])},
```cpp
{r['code']}
```, {output(r['answer'])},
  ({notes}),
  {edit}, [{r['why']}], {r['related']}, project:{str('label' in r).lower()})'''


def lookup():
    entries = []
    for line in read(root/'lookup.txt').splitlines():
        p, terms = line.split(' ',1)
        entries.extend((term, int(p)) for term in terms.split(', '))
    assert len(entries) == len(set(entries)) == 72, len(entries)
    return sorted(entries, key=lambda entry: entry[0].casefold())


def source(rows):
    # Keep the guide's original illustration, code palette and sizing rules.
    v5 = read(Path('cpp23-v5.typ'))
    def block(a, b):
        return v5[v5.index(a):v5.index(b)]
    common = (block('#let ink =', '#let count =') + block('#let pad(', '#let footer(')
              + block('#let theme(', '#let flow(') + block('#let excerpt(', '#let experiment(')
              + block('#let artwork()', '// Cover and chapter map'))
    common = common.replace('solid(k,71,20,(mint,rgb("#2fb9a1"),rgb("#087d78")))',
                            'solid(k,71,20,(rgb("#fff2c0"),rgb("#efb24b"),rgb("#9a521e")))')
    common = common.replace('solid(k,8,12,(honey,rgb("#e88852"),rgb("#ad4527")))',
                            'solid(k,8,12,(mint,rgb("#2fb9a1"),rgb("#087d78")))')
    patches = []
    for i, ((name, old, new), reason) in enumerate(zip(project.changes, [
        'Find the first separator of either kind. A later separator still fails number validation on #ref(35).',
        'Short-circuiting protects the subscript. Count the physical line first, then skip it. #ref(36)',
        'Change the default at the declaration. Existing calls with an explicit zero still pass zero. Recompile callers. #ref(34)',
    ], strict=True)):
        new = new.replace('\n            ', '\n    ')
        patches.append(f'#caps("{i+1}   /   {name}",col:teal)\n#v(7pt)\n'
                       f'#excerpt({q(old)}, [Replace with:], {i})\n#v(6pt)\n'
                       f'#excerpt({q(new)}, [{reason}], {i})')
    return ('// Standalone. Typst 0.15.1, Ubuntu Sans and Ubuntu Mono.\n'
            '#set document(title:"C++23 · Field manual · Edition 09", date:none)\n'
            '#let strict = true\n' + common + read(root/'layout.typ') + '\n\n'
            + '\n\n'.join(map(lesson, rows)) + '\n\n'
            + read(root/'end.typ').replace('// PATCHES', '\n#v(18pt)\n'.join(patches)).replace(
                '// LOOKUP', '\n'.join(f'  ({q(term)},{p}),' for term,p in lookup())))


def bundle(rows):
    files = {}
    index = ['# C++23 · Field manual', '', 'Start with `p003/main.cpp`. Predict what changes in `edit.cpp`, then check `results.txt`.',
             '', '```sh', 'g++ -std=c++23 -Wall -Wextra -pthread p003/main.cpp -o demo', './demo', '```',
             '', 'Use GCC 14.2 and matching libstdc++. On MinGW GCC 14 add `-lstdc++exp`.',
             'For the multi-file project start with [Timebox](timebox/README.md). The three change requests are solved in `solution/`.']
    for row in rows[:30]:
        p = row['p']
        if (p-3)%6 == 0:
            index.append('\n## ' + core.chapters[(p-3)//6] + '\n')
        folder = f'p{p:03}/'
        index.append(f"- {p:02} [{row['title']}]({folder}main.cpp) · [edit]({folder}edit.cpp)")
        files[folder+'main.cpp'] = row['code']+'\n'
        files[folder+'edit.cpp'] = row['edited']+'\n'
        files[folder+'results.txt'] = f"main.cpp\n{row['answer']}\n\nedit.cpp\n{row['result']}\n"
    files['README.md'] = '\n'.join(index)+'\n'
    for folder, step in [('timebox', 0), ('solution', 3)]:
        for name, data in project.sources(step).items():
            if step and name == 'README.md':
                data = data.split('## Your change requests')[0] + 'All three change requests are implemented. Run `./build/requests` after building.\n'
            files[f'{folder}/{name}'] = data
    with ZipFile('cpp23-v9-examples.zip', 'w') as z:
        for path, data in sorted(files.items()):
            info = ZipInfo('cpp23-v9-examples/' + path)
            info.create_system = 3
            info.external_attr = 0o100644 << 16
            z.writestr(info, data.encode(), compress_type=ZIP_DEFLATED)


def offline(rows):
    import workbench
    return workbench.build(rows)


if __name__ == '__main__':
    rows = core.lessons() + project.chapters()
    if '--final' in sys.argv:
        core.verify(rows[:30])
        project.verify()
    path = Path('cpp23-v9.typ')
    path.write_text(source(rows), encoding='utf-8', newline='\n')
    subprocess.run(['typst','compile','--diagnostic-format','short',path],check=True)
    if '--final' in sys.argv:
        bundle(rows)
        html = offline(rows)
        for file in (path.with_suffix('.html'),Path('index.html')):
            file.write_text(html,encoding='utf-8',newline='\n')
