"""Build a standalone sixth edition from the frozen v5 source and v6 inputs."""
from pathlib import Path
import re
import subprocess
import sys
from zipfile import ZipFile, ZipInfo, ZIP_DEFLATED

from guide import back, check, head, lessons, page, quote, read, relocate, root


def replace(s, pairs):
    for old, new in pairs:
        assert old in s, old
        s = s.replace(old, new)
    return s


def front():
    s = relocate(head)
    s = replace(s, [
        ('Fifth edition', 'Sixth edition'), ('v5.typ', 'v6.typ'), ('EDITION  05', 'EDITION  06'),
        ('159 runnable C++23 programs with annotated excerpts, 12 case studies and 32 diagnostic repairs.',
         '183 runnable C++23 programs, 12 case studies, 12 code reviews and 32 diagnostic repairs.'),
        ('// In a result,', '// Review: symptom, input to replace, control and its shared output, probe and its two outputs.\n// In a result,'),
        ('count = 186', 'count = 217'), ('6 + 13 *', '6 + 15 *'), ('(p - 6) / 13', '(p - 6) / 15'),
        ('161 + c', '185 + c'), ('p > 161 {162}', 'p > 185 {186}'),
        ('(47pt,44pt,49pt,42pt,1fr,auto)', '(45pt,40pt,36pt,44pt,44pt,1fr,auto)'),
        ('target(177,[Syntax]), target(174,[Fixes]), target(186,[Build])',
         'target(212,[A–Z]), target(201,[Syntax]), target(198,[Fixes]), target(210,[Build])'),
        ('range(1,14)', 'range(1,16)'), ('h(1.38pt)', 'h(.9pt)'), (' / 13"', ' / 15"'),
        ('box(width: 2.4pt', 'box(width: 2.05pt'),
        ('let name = if pos==13 {', '''let name = if pos==15 {
    go(211,[#flag(col)#h(5pt)#caps(pad(c)+"   Code review",col:col)])
  } else if pos==13 {'''),
        ('#let lesson(', read(root / 'lesson.typ') + '\n#let lesson('),
        ('revisit: none)', 'revisit: none, review: none)'), ('case:revisit)', 'case:revisit, issue:if review!=none {review.first()})'),
        ('  detail(tag,note,i,rel)', '  if review!=none {check-pair(review,i); v(15pt)}\n  detail(tag,note,i,rel)'),
        ('  }\n}\n\n// A projected', '  }\n  lesson-nav(p,c,review!=none)\n}\n\n// A projected'),
        ('"Change one thing"', 'if review==none {"Change one thing"} else {"Fix one thing"}'),
        ('(sky,rgb("#579ce2"),rgb("#3559a5"))', '(lavender,rgb("#9076dd"),rgb("#64439a"))'),
        ('(honey,rgb("#e88852"),rgb("#ad4527"))', '(mint,rgb("#2fb9a1"),rgb("#087d78"))'),
        ('solid(k,71,20,(mint,rgb("#2fb9a1"),rgb("#087d78")))',
         'solid(k,71,20,(rgb("#ffd38a"),rgb("#ed9046"),rgb("#b4522a")))'),
        ('#0c776b', '#914629'), ('#d7faff', '#fff4ca'),
        ('(3,"159","Programs"),(176,"12","Case studies"),(174,"32","Repairs")',
         '(3,"183","Programs"),(211,"12","Reviews"),(198,"32","Repairs")'),
        ('#go(201,[Decode syntax', '#go(212,[A–Z lookup'),
        ('159 programs', '183 programs'), ('pad(n+12)', 'pad(n+14)'),
        ('Run the first block. Follow the highlighted lines below it, then try the edit.', 'Predict the output. Read the three excerpts below each program, then try the edit.'),
        ('((162,"Topic index"),(176,"In context"),(174,"Error finder"),(177,"Symbol decoder"),(181,"C++23 features"),(186,"Compile & run"))',
         '((186,"Topic index"),(212,"A–Z lookup"),(200,"Case studies"),(211,"Code reviews"),(198,"Error finder"),(201,"Symbol decoder"),(205,"C++23 features"),(210,"Compile & run"))'),
        ('Read at page width. ↵ marks a new line. *Types* means a compile-time check. *Fixes* links directly to failed edits and their repairs.',
         '↵ means a new line. *Types* marks a compile-time check. *Fixes* opens the error finder.'),
    ])
    return s


def lexicon():
    entries = [line.split(' ', 1) for line in read(root / 'terms.txt').splitlines()]
    terms = sorted([(key, page(p)) for p, key in entries], key=lambda pair: pair[0].casefold())
    assert len(terms) == len({key for key, _ in terms}) == 204
    assert {p for _, p in terms} == set(range(3, 186))
    return terms


def appendix():
    s = relocate(back)
    s = re.sub(r'\], (\d+)\),', lambda m: f'], {page(m[1])}),', s)
    s = replace(s, [
        ('list.len() == 159', 'list.len() == 183'), ('start(c)+12', 'start(c)+14'),
        ('all.slice(start(c)-3,start(c)+10)', 'all.slice(start(c)-3,start(c)+12)'),
        ('else {9pt}', 'else {8pt}'), ('162,162+j', '186,186+j'), ('174,174+i', '198,198+i'),
        ('"Build"),177,p)', '"Build"),201,p)'),
        ('#rows(split:141pt, gap:4.9pt', '#rows(split:141pt, gap:3.7pt'),
        ('  ([`bind_back`]', f'''  ([`invoke_r`], [Specify the result], {page('6a')}),
  ([`string_view::contains`], [Find a substring], {page('5r')}),
  ([`views::chunk`], [Batch a range], {page('7a')}),
  ([`transform_error`], [Translate errors], {page('8a')}),
  ([`ospanstream`], [Fixed output buffer], {page('10a')}),
  ([`bind_back`]'''),
        ('These are C++23 additions used in the guide. Select a spelling to see it in context.', 'Tap a C++23 addition to see it in use.'),
        ('For a null pointer use `nullptr`. Zero is still an `int` in overload resolution.], 172)',
         f"For a null pointer use `nullptr`. Zero is still an `int` in overload resolution.], {page('1a')})"),
    ])
    lookup = read(root / 'lookup.typ').replace('  // INSERT ENTRIES', '\n'.join(
        f'  ({quote(key)}, {p}),' for key, p in lexicon()))
    return '#set page(height:height)' + s.replace('#context if strict {', lookup + '\n#context if strict {')


def source(rows):
    return front() + '// Essential vocabulary\n\n' + '\n\n'.join(
        (f'// Chapter {(row.p-6)//15+1:02}\n' if (row.p-6) % 15 == 0 else '') + row.typst()
        for row in rows) + '\n\n' + appendix()


def bundle(rows, edition=6):
    index = ['''# C++23 · Sixth edition

Pick a PDF page and compile one file at a time. With GCC 14.2 and matching libstdc++:

```sh
g++ -std=c++23 -Wall -Wextra -pthread p006/main.cpp -o demo
./demo
```

On MinGW GCC 14 append `-lstdc++exp` to the compiler command. Page 6 prints 3, then 4.

Start with **main**. Try **edit** or compare a deliberately **rejected** edit with its **repair**.
For code reviews, run the **control** and **probe** pairs before checking the results.
The control passes either way; the probe exposes the bug. All files are standalone.
''']
    files = {}
    for row in rows:
        folder = f'p{row.p:03}/'
        if row.p == 3 or (row.p - 6) % 15 == 0:
            index.append('\n## ' + ('Essentials' if row.p == 3 else f'Chapter {(row.p-6)//15+1}') + '\n')
        links = [f'- {row.p:03} **{row.title}**']
        results = [row.title]
        for name, (program, want) in row.variants.items():
            files[folder + name + '.cpp'] = program + '\n'
            links.append(f'[{name}]({folder}{name}.cpp)')
            if name == 'rejected':
                want = ('Linker' if row.key == 105 else 'Compiler') + ' error: ' + row.fix[1]
            if want.startswith('~'):
                want = 'Compile-time checks: ' + want[1:]
            results.append(f'{name}.cpp\n' + (want or 'No output'))
        files[folder + 'results.txt'] = '\n\n'.join(results) + '\n'
        index.append(' · '.join(links + [f'[results]({folder}results.txt)']))
    files['README.md'] = '\n'.join(index).replace('Sixth edition', f'Edition {edition}') + '\n'
    with ZipFile(f'cpp23-v{edition}-examples.zip', 'w') as archive:
        for path, text in sorted(files.items()):
            entry = ZipInfo(f'cpp23-v{edition}-examples/' + path)
            entry.create_system = 3
            entry.external_attr = 0o100644 << 16
            archive.writestr(entry, text.encode(), compress_type=ZIP_DEFLATED)


if __name__ == '__main__':
    final = '--final' in sys.argv
    rows = lessons(verify=final)
    if final:
        check(rows)
    file = Path('cpp23-v6.typ') if final else root / 'draft.typ'
    text = source(rows)
    if not final:
        text = text.replace('#let strict = true', '#let strict = false')
    file.write_text(text, encoding='utf-8', newline='\n')
    subprocess.run(['typst', 'compile', '--diagnostic-format', 'short', file], check=True)
    if final:
        bundle(rows)
