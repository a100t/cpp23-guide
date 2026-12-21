"""One new transfer exercise for each core idiom, compiled as a third program."""
from dataclasses import dataclass, replace
from pathlib import Path
import sys
from zipfile import ZipFile, ZipInfo, ZIP_DEFLATED

root=Path(__file__).resolve().parent
sys.path.insert(0,str(root.parent/'cpp-v14'))
import release
from apply import exercises, verify_tests, add_tests, publish, syntax, read, cxx
from idioms import Example, separator

routes=[
    ('Read or modify data', [1,2,3,6,7,16]),
    ('Own and transfer values', [4,14,15,25,29,30]),
    ('Query a collection', [9,11,26,27,28,31]),
    ('Call and dispatch', [5,8,10,12,17,33]),
    ('Constrain generic code', [19,20,21,22,23,24]),
    ('Represent a result', [13,18,32,34,35,36]),
]


@dataclass
class Task:
    solution: Example
    goal: str
    line: str
    token: str
    reason: str

    @property
    def n(self): return self.solution.n

    @property
    def key(self):
        return next(58+i for i,(_,numbers) in enumerate(routes) if self.n in numbers)

    @property
    def prompt(self):
        return self.line.replace('«'+self.token+'»','___')

    @property
    def complete(self):
        return self.line.replace('«','').replace('»','')

    def excerpt(self, gap=False):
        # Preserve enough of the surrounding expression to solve the exercise on paper.
        spans={3:(0,2),5:(0,0),6:(1,1),8:(0,2),9:(1,1),10:(0,2),11:(0,1),
               20:(2,0),22:(1,0),31:(0,2),32:(0,1),33:(0,1),35:(0,1),36:(1,0)}
        before,after=spans.get(self.n,(0,0))
        lines=self.solution.snippet().splitlines()
        middle=next(i for i,line in enumerate(lines) if self.complete in line)
        if gap:
            lines[middle]=lines[middle].replace(self.complete,self.prompt)
        from textwrap import dedent
        return dedent('\n'.join(lines[middle-before:middle+after+1]))

    @property
    def starter(self):
        text=self.solution.program()
        return '#error Replace the ___ gap and remove this directive\n'+text.replace(self.complete,self.prompt,1)


def tasks(rows):
    assert sorted(n for _,group in routes for n in group)==list(range(1,37))
    items=[]
    for row,line in zip(rows,read(root/'tasks.txt').splitlines(),strict=True):
        n,goal,old,new,result,why,*deps=line.split(separator)
        old=old.replace('\\n','\n')
        marked=row.code.replace(old,new.replace('\\n','\n'))
        assert int(n)==row.n and row.code.count(old)==1,n
        key,=[s.strip() for s in marked.splitlines() if '«' in s]
        answer=key.split('«')[1].split('»')[0]
        code=marked.replace('«','').replace('»','')
        solved=replace(row,code=code,headers=row.headers+deps,output=result.replace('\\n','\n'))
        item=Task(solved,goal,key,answer,why)
        assert solved.program().count(item.complete)==1,n
        assert max(map(len,solved.snippet().splitlines()))<=42,n
        assert item.starter.count('___')==2,n
        items.append(item)
    return items


def verify(items):
    cxx.run([(f'transfer{t.n}',t.solution.program(),t.solution.output) for t in items])


def package(items,edition=15):
    with ZipFile(f'cpp23-v{edition}-examples.zip','a') as z:
        for item in items:
            files={'prompt.cpp':item.starter,'third.cpp':item.solution.program(),
                   'goal.txt':f'{item.goal}\n\nTarget:\n{item.solution.output}\n\n{item.reason}'}
            for name,text in files.items():
                info=ZipInfo(f'cpp23-v{edition}/{item.n:02}/{name}')
                info.create_system=3
                info.external_attr=0o100644 << 16
                z.writestr(info,(text+'\n').encode(),compress_type=ZIP_DEFLATED)


if __name__=='__main__':
    verify(tasks(publish.examples()))
