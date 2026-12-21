from pathlib import Path
from functools import cache
import subprocess as sp,concurrent.futures as cf,hashlib,os,json,re,sys
if not __debug__:
    raise RuntimeError('Verification requires Python assertions. Run without -O.')
root=Path(__file__).resolve().parent
prev=root.parent/'cpp-v4'
local=prev/'gcc/usr/bin/x86_64-linux-gnu-g++-14'
windows=os.name=='nt'
g=os.environ.get('CXX') or ('g++' if windows else str(local) if local.exists() else 'g++-14')
flags='-std=c++23 -Wall -Wextra -pedantic-errors -pthread -D_GLIBCXX_ASSERTIONS -fdiagnostics-color=never'.split()
# MinGW GCC 14 needs the experimental library for <print> and lacks ASan/UBSan.
libs=['-lstdc++exp'] if windows else []
if not windows:
    flags+='-fsanitize=address,undefined -fno-sanitize-recover=undefined -fno-omit-frame-pointer -no-pie'.split()
out=root/'tests'
out.mkdir(exist_ok=True)
v4={p:(code,want,edit,res) for n,p,code,want,edit,res in json.loads((prev/'programs.json').read_text(encoding='utf-8'))}

@cache
def toolchain():
    version=sp.check_output([g,'--version'],text=True).splitlines()[0]
    target=sp.check_output([g,'-dumpmachine'],text=True).strip()
    print(version, target, 'no sanitizers (MinGW)' if windows else 'ASan + UBSan',flush=True)
    return g,version,target,flags,libs

def signature(*inputs):
    return hashlib.sha256(repr((toolchain(),inputs)).encode()).hexdigest()

def diag(p):
    _,_,edit,err=v4[p]
    file=out/f'{p}-{signature(edit,err)}.err'
    if file.exists():return file.read_text(encoding='utf-8')
    src=out/('broken'+str(p)+'.cpp')
    src.write_text(edit+'\n',encoding='utf-8')
    cmd=[g,*flags,src,*(['-fsyntax-only'] if p!=105 else ['-o',out/'bad',*libs])]
    c=sp.run(cmd,capture_output=True,encoding='utf-8',env={**os.environ,'LC_ALL':'C'})
    assert c.returncode and err[1:].lower() in c.stderr.lower(),(p,c.stderr[:300])
    file.write_text(c.stderr,encoding='utf-8')
    return c.stderr
def test(item):
    idx,code,want=item
    marker=out/(idx+'.ok')
    sig=signature(code,want)
    if marker.exists() and marker.read_text()==sig:return 'hit'
    src=out/(idx+'.cpp');src.write_text(code+'\n',encoding='utf-8')
    exe=out/(idx+'.exe' if windows else idx)
    c=sp.run([g,*flags,src,'-o',exe,*libs],capture_output=True,encoding='utf-8')
    if c.returncode or c.stderr:
        print(idx,'compile',c.stderr[:750],flush=True);return 'fail'
    try:t=sp.run([exe],capture_output=True,text=True,cwd=out,timeout=10)
    except sp.TimeoutExpired:print(idx,'timeout',flush=True);return 'fail'
    if t.returncode or t.stderr or t.stdout.rstrip()!=want:
        print(idx,'runtime',t.returncode,repr(t.stdout),repr(want),t.stderr[:400],flush=True);return 'fail'
    exe.unlink()
    marker.write_text(sig)
    return 'ok'
def run(items):
    from collections import Counter
    toolchain()
    with cf.ThreadPoolExecutor(5) as pool:counts=Counter(pool.map(test,items))
    print('verified',len(items),'program variants:',counts)
    assert not counts['fail']
if __name__=='__main__':
    toolchain()
    ids=[p for p,d in v4.items() if d[-1].startswith('!')]
    with cf.ThreadPoolExecutor(5) as pool:
        for p,message in zip(ids,pool.map(diag,ids)):
            lines=[x.split('error: ',1)[-1] for x in message.splitlines() if 'error: ' in x or 'undefined reference' in x]
            print(p,' | '.join(x[:170] for x in lines[:2]))
