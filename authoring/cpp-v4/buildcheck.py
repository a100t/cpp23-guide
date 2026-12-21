from pathlib import Path
import pymupdf as pdf, sys,subprocess as sp,os,shlex,re,json
root=Path(__file__).parent
doc=pdf.open('cpp23-v4.pdf')
data=json.loads((root/'programs.json').read_text())
work=root/'compile'
work.mkdir(exist_ok=True)
local=root/'gcc/usr/bin/x86_64-linux-gnu-g++-14'
g=os.environ.get('CXX') or (local if local.exists() else 'g++-14')
env={**os.environ,'CXX':str(g),'PATH':str(root/'cmake/data/bin')+':'+os.environ['PATH']}
def listings(page):
    pg=doc[page-1]
    return [pg.get_textbox(r['rect']) for r in pg.get_drawings() if abs(r['rect'].width-296)<.1 and r['fill'] and r['fill'][0]<.1 and r['rect'].height>20]
src=listings(6)[0]
(work/'main.cpp').write_text(src+'\n')
sanitize=listings(152)[1]
plain,cmaketxt,cmakecmd=listings(153)
(work/'CMakeLists.txt').write_text(cmaketxt+'\n')
def call(argv):
    r=sp.run(argv,cwd=work,env=env,capture_output=True,text=True)
    assert not r.returncode,(argv,r.stdout,r.stderr)
    return r.stdout
for script in [plain,sanitize,cmakecmd]:
    for line in script.replace('\\\n','').splitlines():
        cmd=shlex.split(line)
        if cmd[0]=='g++':cmd[0]=str(g)
        if cmd[0].startswith('./'):
            answer=call(cmd)
            assert answer=='3\n4\n',answer
        else:call(cmd)
print('Printed GCC, sanitizer and CMake builds and output passed')
(work/'assert.cpp').write_text(listings(90)[0]+'\n')
call([g,'-std=c++23','-DNDEBUG','assert.cpp','-o','release'])
assert call(['./release'])=='true false\n'
print('NDEBUG: same observable behavior')
for arg,out in [('7',1),('true',1),('1.0f',2),('7L','ambiguous'),('nullptr','no matching')]:
    (work/'overload.cpp').write_text('constexpr int f(int){return 1;} constexpr int f(double){return 2;}\n'+f'static_assert(f({arg})=={out if type(out)==int else 0});\n')
    r=sp.run([g,'-std=c++23','-pedantic-errors','-fsyntax-only','overload.cpp'],cwd=work,capture_output=True,text=True)
    if type(out)==int: assert r.returncode==0,r.stderr
    else:assert r.returncode!=0 and out in r.stderr,r.stderr
print('Verified the five overload resolutions in the reference')
