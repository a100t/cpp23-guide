"""Generate v10 without writing to an earlier edition's snapshots."""
from pathlib import Path
from zipfile import ZipFile, ZipInfo, ZIP_DEFLATED
import subprocess
import sys

from lessons import root, read, manual9, exercises, project, verify, actual
from web import export_site

q = manual9.q


def record(*values):
    def serialize(x):
        if isinstance(x,(list,tuple)):
            return record(*x)
        return q(x)
    return '(' + ', '.join(serialize(x) for x in values) + ')'


def project_rows():
    rows = project.chapters()
    for row, line in zip(rows,read(root/'project-traces.txt').splitlines(),strict=True):
        p,a,b,c,insight = line.split('|')
        assert int(p)==row['p']
        row['trace'] = [s.split(':',1) for s in (a,b,c)]
        row['insight'] = insight
    return rows


def pitfalls(rows):
    for r in rows:
        choice = 1
        line, = [s for s in r['gap'].splitlines() if '«»' in s]
        fragment = r['choices'][choice]
        wanted = line.replace('«»',r['choices'][0]).strip()
        line = line.replace('«»','' if fragment=='~' else fragment).strip()
        assert line and line in actual(r,fragment) and len(line)<=42, (r['p'],line)
        yield (r['p'],r['term'],r['goal'],line,wanted,r['outcomes'][choice].replace('\n',' ↵ '),r['mistakes'][choice-1])


def source(rows):
    files = project_rows()
    text = manual9.source(rows[:30]+files)
    traces = '\n'.join('  '+record(r['p'],r['trace'],r['insight'])+',' for r in rows+files)
    trace = read(root/'trace.typ').replace('  // INSERT TRACES',traces)
    traps = '\n'.join('  '+record(*parts)+',' for parts in pitfalls(rows))
    labs = '\n\n'.join(map(manual9.lesson,rows[30:]))
    appendix = read(root/'appendix.typ').replace('// INSERT LABS',labs).replace('  // INSERT PITFALLS',traps)
    for old, new in [
        ('Edition 09','Edition 10'),('EDITION  09','EDITION  10'), ('C++23  /  09','C++23  /  10'),
        ('#let total = 51','#let total = 64'), ('"Build Timebox")', '"Build Timebox", "Mini labs")'),
        ('in sections.enumerate()', 'in sections.slice(0,6).enumerate()'),
        ('else {45},"Compare"', 'else if p>=53 and p<=58 {52} else {45},"Compare"'),
        ('30 runnable examples · 6 project files', '36 programs · 42 execution traces'),
        ('72 lookup terms · 3 changes to implement','72 lookup terms · 36 common pitfalls'),
        ('#fff2c0','#bbadff'), ('#efb24b','#9276e9'), ('#9a521e','#5539ac'),
        ('#let lesson(',trace+'\n#let lesson('),
        ('let chapter=calc.floor((p - 3)/6)', 'let chapter=if p>=53 {6} else {calc.floor((p - 3)/6)}'),
        ('pad(calc.rem(p - 3,6)+1)', 'pad(if p>=53 {p - 52} else {calc.rem(p - 3,6)+1})'),
        ('  v(16pt)\n  if project {caps(edit', '  show-trace(p,i)\n  v(15pt)\n  if project {caps(edit'),
        ('#panel(43,"Find a program or project file","43 – 44",0)',
         '#grid(columns:(1fr,1fr),gutter:6pt,panel(43,"Index","43",0),panel(52,"Mini labs","52",1))'),
        ('Each program on pp. 3–32 stands alone. Pages 33–38 show six files from the same project. ↵ marks a new output line.',
         'Programs on pp. 3–32 and 53–58 stand alone. #jump(59,"Common pitfalls")  ↵ marks a new line.'),
        ('assert(all.len()==36)', 'assert(all.len()==42)'),
        ('#context assert(counter(page).final().first()==total)',appendix),
    ]:
        assert old in text, old
        text = text.replace(old,new)
    return text.rstrip()+'\n'


def bundle(rows):
    index = ['''# C++23 · Field manual 10

Each example has a directory named for its PDF page. Compile **one** file at a time with GCC 14.2 or a compatible C++23 toolchain. On MinGW GCC 14, append `-lstdc++exp` to the compiler command.

```sh
g++ -std=c++23 -Wall -Wextra -pthread p003/main.cpp -o demo
./demo
```

Start with `main.cpp`, then `edit.cpp`. In each `choices/` directory the first file is the target solution; the two alternatives are numbered independently of the shuffled website. Files ending in `.cpp.txt` are intentional compile errors. See `results.txt` for the outcomes. On p. 53 the failure branch prints to stderr and exits with status 1.

Build the separate [Timebox project](timebox/README.md) from its own directory. A version with all three requests implemented is in `solution/`.
''']
    files = {}
    for r in rows:
        prefix=f"p{r['p']:03}/"
        index.append(f"- {r['p']:02} [{r['title']}]({prefix}main.cpp) · [results]({prefix}results.txt)")
        files[prefix+'main.cpp']=r['code']+'\n'
        files[prefix+'edit.cpp']=r['edited']+'\n'
        outcomes=[r['title'],'main.cpp\n'+r['answer'],'edit.cpp\n'+r['result'],r['goal']]
        for i, (token,outcome) in enumerate(zip(r['choices'],r['outcomes'],strict=True)):
            path='choices/'+['0-solution','1-alternative','2-alternative'][i]+'.cpp'
            if outcome=='Compile error':
                path+='.txt'
            files[prefix+path]=actual(r,token)+'\n'
            outcomes.append(path+'\n'+outcome+'\n'+([r['solution']]+r['mistakes'])[i])
        files[prefix+'results.txt']='\n\n'.join(outcomes)+'\n'
    files['README.md']='\n'.join(index)+'\n'
    for folder,step in [('timebox',0),('solution',3)]:
        for name, data in project.sources(step).items():
            if step and name=='README.md':
                data=data.split('## Your change requests')[0]+'All three change requests are implemented.\n'
            files[f'{folder}/{name}']=data
    with ZipFile('cpp23-v10-examples.zip','w') as archive:
        for path, data in sorted(files.items()):
            info=ZipInfo('cpp23-v10-examples/'+path)
            info.create_system=3
            info.external_attr=0o100644 << 16
            archive.writestr(info,data.encode(),compress_type=ZIP_DEFLATED)


if __name__=='__main__':
    rows=exercises()
    verify(rows)
    text=source(rows)
    typ=Path('cpp23-v10.typ')
    typ.write_text(text,encoding='utf-8',newline='\n')
    subprocess.run(['typst','compile','--diagnostic-format','short',typ],check=True)
    if '--final' in sys.argv:
        project.verify()
        export_site(rows)
        bundle(rows)
