import sys,subprocess as sp,hashlib,json,concurrent.futures as cf,os
from pathlib import Path
root=Path(__file__).parent
data=json.loads((root/'programs.json').read_text())
local=root/'gcc/usr/bin/x86_64-linux-gnu-g++-14'
g=os.environ.get('CXX') or (local if local.exists() else 'g++-14')
out=root/'tests'
out.mkdir(exist_ok=True)
flags='-std=c++23 -Wall -Wextra -pedantic-errors -pthread -D_GLIBCXX_ASSERTIONS -fsanitize=address,undefined -fno-sanitize-recover=undefined -fno-omit-frame-pointer -no-pie -fdiagnostics-color=never'.split()
if '--final' in sys.argv:
    import pymupdf as pdf
    doc=pdf.open('cpp23-v4.pdf')
    assert len(data)==135
    def norm(s):return [l.rstrip() for l in s.splitlines() if l.strip()]
    for n,p,code,want,alt,want2 in data:
        pg=doc[p-1]
        rect=next(r['rect'] for r in pg.get_drawings() if abs(r['rect'].width-296)<.1 and r['rect'].height>100)
        assert norm(pg.get_textbox(rect))==norm(code),n
        rect=next(r['rect'] for r in pg.get_drawings() if abs(r['rect'].width-296)<.1 and 30<r['rect'].height<70 and r['fill'] and r['fill'][0]<.1)
        s=pg.get_textbox(rect)
        assert '−' in s and '+' in s,(p,s)
def run(args):
    n,src,expect=args
    sig=hashlib.sha256(str((src,expect,flags)).encode()).hexdigest()
    marker=out/(n+'.ok')
    if marker.exists() and marker.read_text()==sig:return 0,0
    f=out/(n+'.cpp');exe=out/n;f.write_text(src+'\n')
    rejected=expect.startswith('!')
    cmd=[g,*flags,f,*(['-fsyntax-only'] if rejected and expect!='!undefined reference' else ['-o',exe])]
    c=sp.run(cmd,capture_output=True,text=True)
    if rejected:
        if not c.returncode or expect[1:].lower() not in c.stderr.lower():
            print(n,'rejection:',expect,c.stderr[:600],flush=True);return 1,1
    else:
        if c.returncode or c.stderr:
            print(n,'compiler:',c.stderr[:650],flush=True);return 1,1
        try:r=sp.run([exe],capture_output=True,text=True,cwd=out,timeout=10)
        except sp.TimeoutExpired:print(n,'timeout',flush=True);return 1,1
        if r.returncode or r.stderr or r.stdout.rstrip()!=expect:
            print(n,'runtime:',r.returncode,repr(r.stdout),'needed',repr(expect),r.stderr[:600],flush=True);return 1,1
    marker.write_text(sig)
    return 1,0
work=[]
for n,p,code,ans,alt,exp in data:
    work.extend([(str(n)+'a',code,ans),(str(n)+'b',alt,exp)])
with cf.ThreadPoolExecutor(max_workers=5) as pool:ran,fail=map(sum,zip(*pool.map(run,work)))
print(len(work),'checks,',sum(x[2].startswith('!') for x in work),'intentional rejections;',ran,'new;',fail,'failed')
sys.exit(bool(fail))
