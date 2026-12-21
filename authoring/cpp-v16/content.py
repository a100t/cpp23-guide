"""One catalogue of complete C++ programs, exact extracts and explanatory text."""
from dataclasses import dataclass
from pathlib import Path
import json
import re
import sys
from textwrap import dedent
from zipfile import ZipFile, ZipInfo, ZIP_DEFLATED

root=Path(__file__).resolve().parent
sys.path.insert(0,str(root.parent/'cpp-v14'))
import apply
import idioms
from idioms import read, separator, cxx

chapters=[
    ('Values & calls','Initialization, deduction, arguments, returns'),
    ('Classes as values','Constructors, enums, special members, ordering'),
    ('Lifetime & ownership','RAII, borrows, moves, strong and weak owners'),
    ('Containers','Sequences, spans, maps, sets, hash tables'),
    ('Algorithms','Erase, search, sort, transform, reduce'),
    ('Text & ranges','Strings, views, splitting, pipes, zip, enumerate'),
    ('Optional & variant','Absence, alternatives, std::visit, overloads'),
    ('Results & errors','expected, parsing, chaining, exceptions'),
    ('Callables & dispatch','Captures, function objects, type erasure'),
    ('Generic code','Templates, concepts, forwarding, constants'),
    ('I/O, time & numbers','Streams, files, format, clocks, conversions'),
    ('Concurrency','jthread, locks, waits, futures, atomics'),
]
fixture='Bea 4\nAda 9\nCal 9\n'


@dataclass
class Topic:
    num: int
    key: str
    title: str
    term: str
    related: int
    notes: list
    rule: str
    program: str
    answer: str
    marker: str

    @property
    def page(self): return self.num+3

    @property
    def group(self): return (self.num-1)//6

    @property
    def fields(self):
        headers,code=self.program.split('\n\n',1)
        definitions,body=code.split('int main() {\n',1)
        return headers.replace('#include ',''),definitions.strip(),dedent(body.removesuffix('\n}'))

    @property
    def filename(self):
        return f'{self.num:02}-'+re.sub('[^a-z0-9]+','-',self.title.lower()).strip('-')+'.cpp'


def programs():
    # The source series are frozen. Retain their compiler cache keys only for byte-identical programs.
    base=root.parent
    rows={}
    for n,(code,want,_,_,key) in json.loads(read(base/'cpp-v5/lessons.json')).items():
        rows['b'+n]=(code,want,f'v{key}a')
    for file in sorted((base/'cpp-v9').glob('0[1-5]*.txt')):
        for entry in read(file).strip().removeprefix('@@ ').split('\n@@ '):
            head,rest=entry.split('\n',1)
            num=head.split(separator)[0]
            code,info=rest.split('\n==\n')
            rows['c'+num]=(code,info.splitlines()[0].replace('\\n','\n'),f'core{num}a')
    for r in idioms.examples()+[d.run for d in apply.exercises()]:
        series='i' if r.n<=36 else 't'
        rows[series+str(r.n)]=(r.program(),r.output,f'idiom{r.n}a')
    for entry in read(base/'cpp-v10/miniatures.txt').strip().removeprefix('@@ ').split('\n@@ '):
        header,body=entry.split('\n',1)
        num=header.split(separator)[0]
        code,desc=body.split('\n==\n')
        rows['m'+num]=(code,desc.splitlines()[0],f'core16-m{num}')
    for entry in read(root/'examples.txt').strip().removeprefix('@@ ').split('\n@@ '):
        head,rest=entry.split('\n',1)
        n,deps=head.split(separator)
        code,answer=rest.split('\n==\n')
        program=idioms.Example(int(n),'',['print',*deps.split(',')],code,'','','','','','').program()
        rows['n'+n]=(program,answer.replace('\\n','\n'),f'core16-{n}')
    return rows


def topics():
    data=programs()
    result=[]
    for path in sorted(root.glob('0*.txt')):
        for entry in read(path).strip().removeprefix('@@ ').split('\n@@ '):
            head,a,b,rule=entry.splitlines()
            n,key,name,term,related=head.split(separator)
            if key=='new': key='n'+n
            code,want,marker=data[key]
            notes=[s.split(separator) for s in (a,b)]
            r=Topic(int(n),key,name,term,int(related),notes,rule,code,want,marker)
            assert r.num==len(result)+1 and 1<=r.related<=72 and r.num!=r.related,n
            assert all(s in code and len(s)<=42 for s,_ in notes),(n,notes)
            for piece in r.fields[1:]:
                if piece:
                    longest=max(piece.splitlines(),key=len)
                    assert len(longest)<=42,(n,longest)
            result.append(r)
    assert len(result)==len({r.key for r in result})==72
    return result


def tables():
    result=[]
    for item in read(root/'lookup.txt').strip().removeprefix('@@ ').split('\n@@ '):
        head,*fields=item.splitlines()
        name,tag=head.split(separator)
        cells=[]
        for x in fields:
            n,task,expression,rule=x.split(separator)
            assert 1<=int(n)<=72 and len(expression)<=42,(n,expression)
            cells.append((int(n),task,expression,rule))
        assert len(cells)==10,name
        result.append((name,tag,cells))
    assert len(result)==9
    return result


def compile_all(rows):
    (cxx.out/'scores.txt').write_text(fixture,encoding='utf-8')
    cxx.run([(r.marker,r.program,r.answer) for r in rows])


def package(rows,edition=16):
    files={'scores.txt':fixture}
    index=[f'# Modern C++23 · Edition {edition}', '',
           'Each source file is a standalone program. Run the file example in this directory beside `scores.txt`. Programs using `<print>` need a recent standard library. For MinGW GCC 14 append `-lstdc++exp` to the link command.', '']
    for r in rows:
        if r.num%6==1: index.append('\n## '+chapters[r.group][0]+'\n')
        index.append(f'- p. {r.page:02} · [{r.title}]({r.filename}) · `{r.term}` · [result](output/{r.num:02}.txt)')
        files[r.filename]=r.program+'\n'
        files[f'output/{r.num:02}.txt']=r.answer+'\n'
    files['README.md']='\n'.join(index)+'\n'
    with ZipFile(f'cpp23-v{edition}-examples.zip','w') as z:
        for name,data in sorted(files.items()):
            info=ZipInfo(f'cpp23-v{edition}/'+name)
            info.create_system=3
            info.external_attr=0o100644<<16
            z.writestr(info,data.encode(),compress_type=ZIP_DEFLATED)


if __name__=='__main__':
    compile_all(topics())
