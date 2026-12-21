"""Lesson records, sample runs, independent tests and portable practice kit."""
from concurrent.futures import ThreadPoolExecutor
import hashlib
import json
import os
from pathlib import Path
import subprocess as sp
from zipfile import ZipFile, ZipInfo, ZIP_DEFLATED

from check import check

root=Path(__file__).resolve().parent
units=['First programs','Functions & data','Design an interface','Ownership & lifetime','Inputs, errors & tools']


def read(path):
    return path.read_text(encoding='utf-8')


def pair(line):
    def unescape(s):
        if s=='~': return ''
        if s=='!missing': return None
        return s.replace('\\n','\n')
    a,b=line.split(' │ ')
    return unescape(a),unescape(b)


def lessons():
    items=[]
    for f in sorted(root.glob('0*.txt')):
        for item in read(f).strip().removeprefix('@@ ').split('\n@@ '):
            header,rest=item.split('\n',1)
            n,title,topic=header.split(' │ ')
            assert int(n)==len(items)+1
            code,tail=rest.split('\n==\n')
            desc,marked=tail.split('\n--\n')
            demo,a,b,c,rule,task,hint,reason,*tests=desc.splitlines()
            notes=[s.split(' │ ') for s in (a,b,c)]
            before,body=marked.split('«')
            write,after=body.split('»')
            solution=before+write+after
            starter=(before+'\n'+after).strip('\n')
            assert all(fragment in code for fragment,_ in notes),n
            for source in [code,solution]:
                assert max(map(len,source.splitlines()))<=42,n
                assert source.count('int main()')==1,n
            assert tests and write.strip()
            items.append(dict(n=n,id=int(n),title=title,topic=topic,code=code,demo=pair(demo),
                notes=notes,rule=rule,task=task,hint=hint,reason=reason,checks=list(map(pair,tests)),
                solution=solution,starter=starter,write=write,unit=units[(int(n)-1)//6]))
    assert len(items)==30
    return items


def project_cases():
    return [
        ('add pen 4\nshow pen','4'),
        ('show pen\nlist','missing'),
        ('add pen 4\nadd pen 3\nshow pen','7'),
        ('add pen 3\nsell pen 3\nshow pen','0'),
        ('sell pen 1\nshow pen','refused\nmissing'),
        ('add pen 4\nsell pen 5\nshow pen','refused\n4'),
        ('add pen 0\nshow pen','refused\nmissing'),
        ('add pen 2\nsell pen -1\nshow pen','refused\n2'),
        ('add tea 3\nadd ink 2\nsell tea 1\nlist','ink 2\ntea 2'),
        ('list',''),
        ('add ink -2\nadd pen 1\nsell pen 0\nlist','refused\nrefused\npen 1'),
        ('add pen 1\nsell pen 1\nadd pen 3\nlist','pen 3'),
    ]


def kit(rows):
    files={'check.py':read(root/'check.py'),'README.md':read(root/'kit.md')}
    tasks={}
    for r in rows:
        n=r['n']
        tasks[n]={'demo':[r['demo']],'checks':r['checks']}
        files[f'examples/{n}.cpp']=r['code']+'\n'
        files[f'work/{n}.cpp']=r['starter']+'\n'
        files[f'solutions/{n}.cpp']=r['solution']+'\n'
        files[f'work/{n}.md']=(f"# {n} · {r['title']}\n\n{r['task']}\n\n"
            f"From the kit root: `python check.py {n}`. Example: `python check.py {n} --demo`.\n\n"
            +('The input for this exercise is a file named `data.txt`.\n\n' if n=='25' else '')
            +''.join(f'Input: `{a!r}` → output: `{b!r}`\n\n' for a,b in r['checks'])
            +f"<details><summary>Hint</summary>\n\n{r['hint']}\n\n</details>\n")
    demo=read(root/'stockroom/demo.txt').strip()
    tasks['project']={'demo':[(demo,'refused\n2\nbook 2\npen 2')], 'checks':project_cases()}
    files['cases.json']=json.dumps(tasks,ensure_ascii=False,indent=2)+'\n'
    for name in ('CMakeLists.txt','stock.hpp','stock.cpp','main.cpp','demo.txt'):
        files['solutions/stockroom/'+name]=read(root/'stockroom'/name)
        files['work/stockroom/'+name]=(read(root/'stockroom'/name) if name not in ('stock.cpp','main.cpp')
                                       else '#include "stock.hpp"\n')
    return files


def package(files):
    with ZipFile('cpp23-v11-examples.zip','w') as archive:
        for name,source in sorted(files.items()):
            info=ZipInfo('cpp23-v11/'+name)
            info.create_system=3
            info.external_attr=0o100644 << 16
            archive.writestr(info,source.encode(),compress_type=ZIP_DEFLATED)


def verify(files):
    out=root/'tests'
    out.mkdir(exist_ok=True)
    for name,data in files.items():
        path=out/name
        path.parent.mkdir(exist_ok=True,parents=True)
        if not path.exists() or data!=read(path):
            path.write_text(data,encoding='utf-8',newline='\n')
    tests=json.loads(files['cases.json'])
    compiler=os.environ.get('CXX') or 'g++'
    version=sp.check_output([compiler,'--version'],text=True).splitlines()[0]
    def test(job):
        n,mode=job
        cases=tests[n][mode]
        if n=='project':
            folder=out/'solutions/stockroom'
            paths=[folder/'main.cpp',folder/'stock.cpp']
            cases=tests[n]['demo']+cases
        else:
            paths=[out/('examples' if mode=='demo' else 'solutions')/(n+'.cpp')]
        tag=out/(n+mode+'.ok')
        signature=hashlib.sha256(repr((version,compiler,files['check.py'],cases,
            [read(path) for path in paths],files['solutions/stockroom/stock.hpp'] if n=='project' else '')).encode()).hexdigest()
        if tag.exists() and read(tag)==signature: return True
        if not check(paths,cases,file_input=n=='25',strict=True,quiet=True):
            print('Failed:',n,mode,flush=True)
            return False
        tag.write_text(signature,encoding='ascii')
        return True
    jobs=[(n,mode) for n in tests for mode in ('demo','checks') if not(n=='project' and mode=='demo')]
    with ThreadPoolExecutor(3) as pool:
        results=list(pool.map(test,jobs))
    assert all(results)
    print(version, '· 30 examples, 30 independent solutions and Stockroom;',sum(len(t['checks'])+1 for t in tests.values()),'runs verified')


if __name__=='__main__':
    files=kit(lessons())
    verify(files)
    package(files)
