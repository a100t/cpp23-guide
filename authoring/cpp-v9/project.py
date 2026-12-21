"""Build, modify and retest the exact project that goes in the examples archive."""
from pathlib import Path
import os
import shutil
import subprocess as sp
from core import cxx, project, read, root

changes = [
    ('parse.cpp', "line.find(':')", 'line.find_first_of(":=")'),
    ('summarize.cpp', 'if (line.empty()) continue;',
     "if (line.empty() || line[0] == '#')\n            continue;"),
    ('timebox.hpp', 'unsigned minimum = 0', 'unsigned minimum = 1'),
]


def sources(step):
    files = {p.name:read(p) for p in project.iterdir()
             if p.is_file() and p.suffix in ('.cpp','.hpp','.md','.txt')}
    for name, old, new in changes[:step]:
        assert files[name].count(old) == 1
        files[name] = files[name].replace(old, new)
    return files


def chapters():
    rows = []
    for p, item in enumerate(read(root/'files.txt').strip().removeprefix('@@ ').split('\n@@ '),33):
        header, result, *parts = item.splitlines()
        name, title, target = header.split(' │ ')
        code = read(project/name).strip()
        notes = [s.split(' │ ') for s in parts]
        label, question = notes.pop()
        assert len(notes) == 3 and all(piece in code for piece, _ in notes)
        assert max(map(len, code.splitlines())) <= 42, name
        rows.append(dict(p=p, title=title, term=name, code=code, notes=notes, answer=result,
                         label=label, why=question, related=int(target)))
    assert len(rows) == 6
    return rows


def verify():
    work = root/'build'
    work.mkdir(exist_ok=True)
    env = dict(os.environ, CXX=shutil.which(cxx.g) or cxx.g)

    def run(*args, data='', status=0):
        r = sp.run(args, env=env, cwd=work, input=data, text=True, capture_output=True, timeout=150)
        assert r.returncode == status, (args, r.returncode, r.stdout, r.stderr)
        return r.stdout, r.stderr

    def binary(name):
        return work/'out'/(name+'.exe' if cxx.windows else name)

    cases = [('', '', ''), ('test:3\nbuild:5\nbuild:7', 'build 12\ntest 3\n',''),
             ('test:3\n\nbuild:7s','', '3: minutes\n'), ('no colon','', '1: task\n'),
             (':42','','1: task\n'), ('a:','','1: minutes\n'), ('a:-1','','1: minutes\n'),
             ('a:9999999999999999999999','','1: minutes\n'), ('a:4294967295\na:1','','2: overflow\n')]
    for step in range(4):
        for name, value in sources(step).items():
            path = work/name
            if not path.exists() or read(path) != value:
                path.write_text(value, encoding='utf-8', newline='\n')
        if step == 0:
            run('cmake','-S','.', '-B','out','-G','Ninja')
        run('cmake','--build','out','--parallel','3')
        run('ctest','--test-dir','out','--output-on-failure')
        actual, _ = run(binary('requests'), status=3-step)
        assert actual.splitlines() == [name + (' pass' if i<step else ' fail')
                                      for i,name in enumerate(('separator','comments','zero'))]
        for data, answer, err in cases:
            assert run(binary('timebox'), data=data, status=int(bool(err))) == (answer,err), (step,data)
        assert run(binary('timebox'), data='idle:0') == ('' if step==3 else 'idle 0\n', '')
        if step >= 2:
            assert run(binary('timebox'),data='# note\n\na:3s',status=1)==('', '3: minutes\n')
        print(f'Timebox {step}/3: CTest and CLI checks passed; {3-step} open requests')


if __name__ == '__main__':
    verify()
