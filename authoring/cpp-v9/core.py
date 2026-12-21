"""Parse the core lessons and test each displayed pair of C++ programs."""
from pathlib import Path
import sys

root = Path(__file__).resolve().parent
project = root / 'timebox'
sys.path.insert(0, str(root.parent / 'cpp-v5'))
import cxx

chapters = ['Trace a call', 'Follow ownership', 'Work with data',
            'Read an interface', 'Handle real input', 'Build Timebox']


def read(path):
    return path.read_text(encoding='utf-8')


def lessons():
    rows = []
    for path in sorted(root.glob('0[1-5]-*.txt')):
        for entry in read(path).strip().removeprefix('@@ ').split('\n@@ '):
            header, rest = entry.split('\n', 1)
            number, title, term, related = header.split(' │ ')
            p = int(number)
            assert p == len(rows) + 3, number
            code, description = rest.split('\n==\n')
            output, a, b, c, edit, why = description.splitlines()
            old, new, result = edit.split(' │ ')
            assert code.count(old) == 1 and max(len(old),len(new)) <= 36, (p,old,new)
            other = code.replace(old, '' if new == '~' else new)
            notes = [part.split(' │ ') for part in (a,b,c)]
            assert all(piece in code and len(piece) <= 42 for piece, _ in notes), (p,notes)
            assert max(map(len, code.splitlines())) <= 42, (p, max(code.splitlines(),key=len))
            rows.append(dict(p=p, title=title, term=term, related=int(related), code=code,
                             answer=output.replace('\\n','\n'), notes=notes, old=old, new=new,
                             edited=other, result=result.replace('\\n','\n'), why=why))
    assert len(rows) == 30
    return rows


def verify(rows):
    jobs = []
    for r in rows:
        jobs.extend([(f"core{r['p']}a",r['code'],r['answer']),
                     (f"core{r['p']}b",r['edited'],r['result'])])
    cxx.run(jobs)


if __name__ == '__main__':
    verify(lessons())
