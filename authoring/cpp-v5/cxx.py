from pathlib import Path
import subprocess as sp,concurrent.futures as cf,hashlib,os,json,re,sys
root=Path(__file__).parent
prev=root.parent/'cpp-v4'
sys.path.insert(0,str(prev))
local=prev/'gcc/usr/bin/x86_64-linux-gnu-g++-14'
g=os.environ.get('CXX') or (local if local.exists() else 'g++-14')
flags='-std=c++23 -Wall -Wextra -pedantic-errors -pthread -D_GLIBCXX_ASSERTIONS -fsanitize=address,undefined -fno-sanitize-recover=undefined -fno-omit-frame-pointer -no-pie -fdiagnostics-color=never'.split()
out=root/'tests'
out.mkdir(exist_ok=True)
v4={p:(code,want,edit,res) for n,p,code,want,edit,res in json.loads((prev/'programs.json').read_text())}
def diag(p):
    file=out/(str(p)+'.err')
    if file.exists():return file.read_text()
    _,_,edit,err=v4[p]
    src=out/('broken'+str(p)+'.cpp')
    src.write_text(edit+'\n')
    cmd=[g,*flags,src,*(['-fsyntax-only'] if p!=105 else ['-o',out/'bad'])]
    c=sp.run(cmd,capture_output=True,text=True,env={**os.environ,'LC_ALL':'C'})
    assert c.returncode and err[1:].lower() in c.stderr.lower(),(p,c.stderr[:300])
    file.write_text(c.stderr)
    return c.stderr
def test(item):
    idx,code,want=item
    marker=out/(idx+'.ok')
    sig=hashlib.sha256(str((code,want,flags)).encode()).hexdigest()
    if marker.exists() and marker.read_text()==sig:return 'hit'
    if idx[0]=='v' and idx[-1] in 'ab' and idx[1:-1].isnumeric():
        check=prev/'tests'/(str(int(idx[1:-1])-3)+idx[-1]+'.ok')
        if check.exists() and check.read_text()==sig:return 'v4'
    src=out/(idx+'.cpp');src.write_text(code+'\n')
    exe=out/idx
    c=sp.run([g,*flags,src,'-o',exe],capture_output=True,text=True)
    if c.returncode or c.stderr:
        print(idx,'compile',c.stderr[:750],flush=True);return 'fail'
    try:t=sp.run([exe],capture_output=True,text=True,cwd=out,timeout=10)
    except sp.TimeoutExpired:print(idx,'timeout',flush=True);return 'fail'
    if t.returncode or t.stderr or t.stdout.rstrip()!=want:
        print(idx,'runtime',t.returncode,repr(t.stdout),repr(want),t.stderr[:400],flush=True);return 'fail'
    marker.write_text(sig)
    return 'ok'
def run(items):
    from collections import Counter
    with cf.ThreadPoolExecutor(5) as pool:counts=Counter(pool.map(test,items))
    print('verified',len(items),'program variants:',counts)
    assert not counts['fail']
if __name__=='__main__':
    ids=[p for p,d in v4.items() if d[-1].startswith('!')]
    with cf.ThreadPoolExecutor(5) as pool:
        for p,message in zip(ids,pool.map(diag,ids)):
            lines=[x.split('error: ',1)[-1] for x in message.splitlines() if 'error: ' in x or 'undefined reference' in x]
            print(p,' | '.join(x[:170] for x in lines[:2]))
