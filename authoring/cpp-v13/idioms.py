"""Runnable counterparts for the syntax sheets. A line containing --- starts main."""
from dataclasses import dataclass
from pathlib import Path
import sys
from zipfile import ZipFile, ZipInfo, ZIP_DEFLATED

root=Path(__file__).resolve().parent
v12=root.parent/'cpp-v12'
sys.path.insert(0,str(v12))
import syntax
from syntax import read, separator
sys.path.append(str(root.parent/'cpp-v5'))
import cxx


@dataclass
class Example:
    n: int
    title: str
    headers: list
    code: str
    output: str
    rule: str
    old: str
    new: str
    changed: str
    why: str

    def program(self,edited=False):
        code=self.code.replace(self.old,self.new) if edited else self.code
        globals_,_,body=code.rpartition('\n---\n')
        includes=''.join(f'#include <{name}>\n' for name in self.headers)
        prefix=globals_+'\n\n' if globals_ else ''
        indented='\n'.join('    '+s if s else '' for s in body.splitlines())
        return includes+'\n'+prefix+'int main() {\n'+indented+'\n}'

    def snippet(self,edited=False):
        text=self.code.replace('\n---\n','\n\n')
        return text.replace(self.old,self.new) if edited else text

    @property
    def includes(self):
        return '  '.join(f'<{name}>' for name in self.headers)


def examples(folder=root,start=1):
    rows=[]
    for f in sorted(folder.glob('0*.txt')):
        for item in read(f).strip().removeprefix('@@ ').split('\n@@ '):
            head,rest=item.split('\n',1)
            n,title,headers=head.split(separator)
            code,tail=rest.split('\n==\n')
            output,rule,change,why=tail.splitlines()
            old,new,changed=change.split(separator)
            assert int(n)==start+len(rows) and code.count(old)==1,(n,old)
            assert len(old)<=36 and len(new)<=36 and new!=old,n
            deps=['print']+([] if headers=='-' else headers.split(','))
            row=Example(int(n),title,deps,code,output.replace('\\n','\n'),rule,old,new,changed.replace('\\n','\n'),why)
            assert max(map(len,row.snippet().splitlines()))<=42,n
            rows.append(row)
    return rows


def verify(rows):
    jobs=[]
    for row in rows:
        jobs.extend([(f'idiom{row.n}a',row.program(),row.output),
                     (f'idiom{row.n}b',row.program(True),row.changed)])
    cxx.run(jobs)


def archive(rows,sheets,edition):
    files={}
    index=[f'# Modern C++23 · edition {edition}', '',
           'Each numbered directory contains a complete `main.cpp`, a one-change `edit.cpp` and both results. The `forms/` directory contains independent syntax examples for compile-only checks.', '',
           'Compile one runnable file at a time. GCC 14.2: `g++ -std=c++23 -pthread 01/main.cpp -o demo`. For `<print>` on MinGW GCC 14 append `-lstdc++exp`.', '']
    for r in rows:
        name=f'{r.n:02}'
        files[f'{name}/main.cpp']=r.program()+'\n'
        files[f'{name}/edit.cpp']=r.program(True)+'\n'
        files[f'{name}/results.txt']=f'main.cpp\n{r.output}\n\nedit.cpp\n{r.changed}\n'
        index.append(f'- {name} [{r.title}]({name}/main.cpp) · [Edit]({name}/edit.cpp) · [Output]({name}/results.txt)')
    files['README.md']='\n'.join(index)+'\n'
    files.update({'forms/'+path:text for path,text in syntax.listings(sheets).items()})
    with ZipFile(f'cpp23-v{edition}-examples.zip','w') as archive:
        for path,text in sorted(files.items()):
            info=ZipInfo(f'cpp23-v{edition}/'+path)
            info.create_system=3
            info.external_attr=0o100644 << 16
            archive.writestr(info,text.encode(),compress_type=ZIP_DEFLATED)


if __name__=='__main__':
    verify(examples())
