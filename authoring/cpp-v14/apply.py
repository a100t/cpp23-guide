"""Testable write-first exercises for the v14 reference."""
from dataclasses import dataclass
from pathlib import Path
import sys
from zipfile import ZipFile, ZipInfo, ZIP_DEFLATED

root=Path(__file__).resolve().parent
sys.path.insert(0,str(root.parent/'cpp-v13'))
import publish
from idioms import Example, cxx, read, separator, syntax


@dataclass
class Drill:
    run: Example
    goal: str
    destination: int
    starter: str
    tests: list

    @property
    def p(self):
        return self.run.n+9

    def test_program(self, kind):
        code=self.run.snippet(kind=='edit').split('\n\nstd::println(')[0]
        if kind=='work':
            code=self.starter
        parts=[''.join(f'#include <{name}>\n' for name in self.run.headers+['format','string_view']),code,
               '\nint main() {','    int failed{};',
               '    auto check = [&](int test, auto value, std::string_view expected) {',
               '        if (std::format("{}", value) != expected) {',
               '            std::println("case {}: got {}, expected {}", test, value, expected);',
               '            ++failed;', '        }', '    };']
        for i,(call,out,_) in enumerate(self.tests,1):
            parts.append(f'    check({i}, {call}, {publish.q(out)});')
        parts.extend(['    return failed;', '}'])
        return '\n'.join(parts)


def exercises():
    result=[]
    for file in sorted(root.glob('0*.txt')):
        for record in read(file).strip().removeprefix('@@ ').split('\n@@ '):
            head,goal,body=record.split('\n',2)
            n,title,deps,dest=head.split(separator)
            program,notes=body.split('\n==\n')
            before,rest=program.split('«')
            hole,after=rest.split('»')
            assert program.count('«')==program.count('»')==1
            starter=before+'    #error Replace this line'+after
            *entries,diff,why,changed=notes.splitlines()
            cases=[line.split(separator) for line in entries]
            assert len(cases)==4 and len({case[0] for case in cases})==4,n
            call,answer,other=cases[0]
            assert answer!=other,n
            old,new=diff.split(separator)
            if new=='~':
                new=''
            assert old in hole and program.count(old)==1,n
            driver=f'std::println("{{}}", {call});'
            if len(driver)>42:
                driver=driver.replace('"{}", ','"{}",\n    ')
            code=before+hole+after+'\n---\n'+driver
            run=Example(int(n),title,['print',*deps.split(',')],code,answer,why,old,new,other,changed)
            assert run.n==37+len(result)
            assert max(map(len,run.snippet().splitlines()))<=42,(n,max(run.snippet().splitlines(),key=len))
            assert max(len(old),len(new))<=36,(n,old,new)
            result.append(Drill(run,goal,int(dest),starter,cases))
    assert len(result)==12
    return result


def verify_tests(drills):
    jobs=[]
    for d in drills:
        for edit in (False,True):
            code=d.run.program(edit).split('int main() {')[0]
            prints='\n'.join(f'    std::println("{{}}", {call});' for call,_,_ in d.tests)
            expected='\n'.join(t[2 if edit else 1] for t in d.tests)
            jobs.append((f'apply{d.run.n}-{int(edit)}',code+'int main() {\n'+prints+'\n}',expected))
        jobs.append((f'answer{d.run.n}',d.test_program('answer'),''))
    cxx.run(jobs)


def add_tests(drills,edition):
    with ZipFile(f'cpp23-v{edition}-examples.zip','a') as z:
        for d in drills:
            files={'work.cpp':d.test_program('work')+'\n','answer.cpp':d.test_program('answer')+'\n',
                   'task.md':f'# {d.run.title}\n\n{d.goal}\n\nComplete `work.cpp` above `main`. Run it to check four inputs. A silent exit with status 0 passes. Compare with `answer.cpp` after trying.\n\n'+
                   '\n'.join(f'- `{call}` → `{expected}`' for call,expected,_ in d.tests)+'\n'}
            for name,text in files.items():
                info=ZipInfo(f'cpp23-v{edition}/{d.run.n}/{name}')
                info.create_system=3
                info.external_attr=0o100644 << 16
                z.writestr(info,text.encode(),compress_type=ZIP_DEFLATED)


if __name__=='__main__':
    drills=exercises()
    publish.verify([d.run for d in drills])
    verify_tests(drills)
