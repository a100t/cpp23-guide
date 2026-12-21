"""One source for the manual, quiz programs and compiler checks."""
import concurrent.futures
import json
import os
from pathlib import Path
import subprocess as sp
import sys

root = Path(__file__).resolve().parent
v9 = root.parent / 'cpp-v9'
sys.path.insert(0, str(v9))
import assemble as manual9
import core
import project
from core import read, cxx


def extras():
    new = []
    for block in read(root/'miniatures.txt').strip().removeprefix('@@ ').split('\n@@ '):
        header, rest = block.split('\n',1)
        p, title, term, related = header.split(' │ ')
        code, desc = rest.split('\n==\n')
        answer, a, b, c, diff, why = desc.splitlines()
        notes = [s.split(' │ ') for s in (a,b,c)]
        old, replacement, result = diff.split(' │ ')
        assert code.count(old)==1 and max(map(len,code.splitlines()))<=42, p
        assert all(part in code for part, _ in notes), p
        edited = code.replace(old, '' if replacement=='~' else replacement)
        new.append(dict(p=int(p), title=title, term=term, related=int(related), code=code,
                        answer=answer, notes=notes, old=old, new=replacement, edited=edited,
                        result=result, why=why))
    assert [r['p'] for r in new] == list(range(53,59))
    return new


def exercises():
    rows = core.lessons()+extras()
    for i, (row, line) in enumerate(zip(rows,read(root/'fills.txt').splitlines(),strict=True),1):
        p, version, marked, goal, alt1, alt2, why1, why2 = line.split('|')
        assert row['p']==int(p) and version in ('main','edit')
        program = row['code' if version=='main' else 'edited']
        left, rest = marked.split('«')
        answer, right = rest.split('»')
        fragment = left+answer+right
        assert program.count(fragment)==1, (p,fragment)
        template = program.replace(fragment,left+'«»'+right)
        assert len({answer,alt1,alt2})==3 and template.replace('«»',answer)==program
        row.update(id=i, gap=template, goal=goal, solution=answer, version=version,
                   choices=[answer,alt1,alt2], mistakes=[why1,why2])
    reasoning = {}
    for path in sorted(root.glob('reasoning*.txt')):
        for entry in read(path).strip().removeprefix('@@ ').split('\n@@ '):
            header, stages, insight, *statements = entry.splitlines()
            p, question, alternative, explanation = header.split('|')
            claims = []
            for statement in statements:
                claim, why = statement[2:].split('|')
                assert statement[:2] in ('+ ','- ')
                claims.append((claim, statement[0]=='+', why))
            assert len(claims)==3 and 0 < sum(c[1] for c in claims) < 3
            trace = [s.split(':',1) for s in stages.split('|')]
            assert len(trace)==3 and all(len(s)==2 for s in trace)
            assert int(p) not in reasoning
            reasoning[int(p)] = dict(question=question,alternative=alternative.replace('\\n','\n'),
                                     explanation=explanation, insight=insight, trace=trace, claims=claims)
    assert len(reasoning)==len(rows)==36
    for row in rows:
        row.update(reasoning[row['p']])
        assert len({row['answer'],row['result'],row['alternative']})==3, row['p']
    return rows


def actual(row, value):
    return row['gap'].replace('«»','' if value=='~' else value)


def run_trial(job):
    """An incorrect option can be valid C++. Record its real outcome, including stderr."""
    tag, code, reject = job
    out = root/'tests'
    signature = cxx.signature('v10-trial',code,reject)
    cache = out/(tag+'.json')
    if cache.exists():
        data = json.loads(read(cache))
        if data['signature']==signature:
            return data['outcome']
    src = out/(tag+'.cpp')
    src.write_text(code+'\n', encoding='utf-8')
    exe = out/(tag+('.exe' if cxx.windows else ''))
    cmd = [cxx.g,*cxx.flags,src] + (['-fsyntax-only'] if reject else ['-o',exe,*cxx.libs])
    c = sp.run(cmd, capture_output=True, encoding='utf-8',env={**os.environ,'LC_ALL':'C'},timeout=120)
    if reject:
        assert c.returncode and 'error:' in c.stderr and 'fatal error:' not in c.stderr, (tag,c.stderr[:500])
        result = 'Compile error'
    else:
        assert c.returncode==0, (tag,c.stderr[:600])
        t = sp.run([exe],capture_output=True,text=True,timeout=8)
        exe.unlink()
        if tag.startswith('53-') and t.returncode==1:
            assert t.stderr=='invalid\n' and not t.stdout,tag
            result = 'invalid'
        else:
            assert t.returncode==0 and not t.stderr,(tag,t.stderr)
            result = t.stdout.rstrip() or 'No output'
    cache.write_text(json.dumps(dict(signature=signature,outcome=result)),encoding='utf-8')
    return result


def verify(rows):
    core.verify(rows[:30])
    (root/'tests').mkdir(exist_ok=True)
    rejected = {3:[2],4:[2],5:[2],6:[2],12:[1,2],13:[1,2],14:[2],16:[1,2],18:[2],
                21:[2],22:[2],24:[2],26:[1,2],32:[1,2],56:[2]}
    jobs = []
    for row in rows:
        p = row['p']
        if p>=53:
            jobs += [(f'{p}-main',row['code'],False),(f'{p}-edit',row['edited'],False)]
        for j, token in enumerate(row['choices'][1:],1):
            jobs.append((f'{p}-{j}',actual(row,token),j in rejected.get(p,[])))
    with concurrent.futures.ThreadPoolExecutor(4) as pool:
        outcomes = {job[0]:result for job,result in zip(jobs,pool.map(run_trial,jobs))}
    for row in rows:
        p=row['p']
        if p>=53:
            assert outcomes[f'{p}-main']==row['answer'] and outcomes[f'{p}-edit']==row['result'],p
        row['outcomes']=[row['answer' if row['version']=='main' else 'result'],
                         outcomes[f'{p}-1'],outcomes[f'{p}-2']]
    print('36 originals, 36 edits and 72 distractors checked;',
          sum(result=='Compile error' for result in outcomes.values()),'compiler rejections')


if __name__=='__main__':
    rows = exercises()
    verify(rows)
    for row in rows:
        print(row['p'],row['outcomes'])
