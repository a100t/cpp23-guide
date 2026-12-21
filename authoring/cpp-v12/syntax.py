"""V12 source records: «marked tokens» are the recall targets, not C++."""
from dataclasses import dataclass, field
from pathlib import Path
import os
import re
import subprocess
from zipfile import ZipFile, ZipInfo, ZIP_DEFLATED

root=Path(__file__).resolve().parent
groups=('Bindings & scope','Functions & lambdas','Classes & operators',
        'Templates & constraints','Containers & ranges','Expressions & results')
separator=' │ '


def read(file):
    return file.read_text(encoding='utf-8')


@dataclass
class Card:
    before: str
    answer: str
    after: str
    gloss: str

    @property
    def code(self):
        return self.before+self.answer+self.after


@dataclass
class Sheet:
    n: int
    title: str
    symbol: str
    headers: list
    kind: str
    context: str=''
    end: str=''
    checks: list=field(default_factory=list)
    cards: list=field(default_factory=list)

    @property
    def group(self):
        return groups[(self.n-1)//6]

    @property
    def filename(self):
        slug=re.sub('[^a-z]+','-',self.title.lower()).strip('-')
        return f'{self.n:02}-{slug}.cpp'

    def body(self,checks=False):
        parts=[self.context,*[card.code for card in self.cards],self.end]
        if checks:
            parts.extend(self.checks)
        code='\n\n'.join(p for p in parts if p)
        if self.kind=='scope':
            code='void example() {\n'+'\n'.join('    '+line if line else '' for line in code.splitlines())+'\n}'
        return code+'\n'


def sheets():
    results=[]
    for file in sorted(root.glob('0*.txt')):
        for item in read(file).strip().removeprefix('@@ ').split('\n@@ '):
            head,*lines=item.splitlines()
            n,title,symbol,headers,kind=head.split(separator)
            sheet=Sheet(int(n),title,symbol,[] if headers=='-' else headers.split(','),kind)
            assert sheet.n==len(results)+1 and kind in ('class','namespace','scope'),head
            for line in lines:
                if line.startswith('> '):
                    sheet.context=line[2:].replace('\\n','\n')
                elif line.startswith('< '):
                    sheet.end=line[2:]
                elif line.startswith('! '):
                    sheet.checks.append(line[2:])
                else:
                    code,gloss=line.split(separator)
                    a,b,c=re.split('[«»]',code.replace('\\n','\n'))
                    assert b and '\n' not in b and max(map(len,(a+b+c).splitlines()))<=42,(n,code)
                    sheet.cards.append(Card(a,b,c,gloss))
            assert len(sheet.cards)==5,n
            results.append(sheet)
    assert len(results)==36
    return results


def listings(data):
    return {s.filename:''.join('#include <'+name+'>\n' for name in s.headers)+'\n'+s.body() for s in data}


def check(data):
    flags=['-std=c++23','-pedantic-errors','-Wall','-Wextra','-Werror',
           '-Wno-unused-variable','-Wno-unused-but-set-variable','-fsyntax-only']
    cc=os.environ.get('CXX') or ('g++' if os.name=='nt' else 'g++-14')
    files=listings(data)
    # Test each archived file in isolation, then instantiate and check deduced types.
    def compile_source(text):
        run=subprocess.run([cc,*flags,'-x','c++','-'],input=text,encoding='utf-8',
                           capture_output=True,timeout=100)
        if run.returncode:
            raise RuntimeError(run.stderr[:1300])
    def check_one(sheet):
        try:
            compile_source(files[sheet.filename])
        except RuntimeError as exc:
            return f'{sheet.filename}: {exc}'
    from concurrent.futures import ThreadPoolExecutor
    with ThreadPoolExecutor(3) as pool:
        failures=[msg for msg in pool.map(check_one,data) if msg]
    if failures:
        raise RuntimeError('\n'.join(failures))
    headers={'concepts','utility'} | {name for sheet in data for name in sheet.headers}
    compile_source(''.join(f'#include <{name}>\n' for name in sorted(headers))+
                   ''.join(f'namespace test{s.n} {{\n'+s.body(True)+'}\n' for s in data))
    print('36 independent translation units and the type checks passed in C++23 mode')


def bundle(data):
    with ZipFile('cpp23-v12-examples.zip','w') as z:
        for name,text in listings(data).items():
            info=ZipInfo('cpp23-v12/'+name)
            info.create_system=3
            info.external_attr=0o100644 << 16
            z.writestr(info,text.encode(),compress_type=ZIP_DEFLATED)


if __name__=='__main__':
    check(sheets())
