"""Exercise the commands and reference examples as printed in the v5 PDF."""
import os
import re
import shlex
import shutil
import subprocess as sp

import pymupdf as pdf

from cxx import g, libs, root, windows

doc = pdf.open('cpp23-v5.pdf')
work = root / 'compile'
work.mkdir(exist_ok=True)
env = dict(os.environ, CXX=shutil.which(g) or g, LC_ALL='C')
if windows:
    env['CMAKE_GENERATOR'] = 'Ninja'


def listings(number):
    page = doc[number - 1]
    return [page.get_textbox(d['rect']) for d in page.get_drawings()
            if abs(d['rect'].width - 296) < .1 and d['rect'].height > 20
            and d['fill'] and d['fill'][0] < .1]


def call(cmd, rejection=None):
    proc = sp.run(cmd, cwd=work, env=env, capture_output=True, text=True, timeout=90)
    if rejection:
        assert proc.returncode and rejection in proc.stderr, (cmd, proc.stderr)
    else:
        assert not proc.returncode, (cmd, proc.stdout, proc.stderr)
    return proc.stdout


def execute(name):
    return call([work / (name + ('.exe' if windows else ''))])


def build(script, executable):
    *steps, run = script.replace('\\\n', '').splitlines()
    assert run == './' + executable, run
    for step in steps:
        cmd = shlex.split(step)
        if cmd[0] == 'g++':
            cmd = [g, *cmd[1:], *libs]
        else:
            assert cmd[0] == 'cmake', step
        call(cmd)
    assert execute(executable) == '3\n4\n', executable


(work / 'main.cpp').write_text(listings(6)[0] + '\n', encoding='utf-8')
plain, cmake, commands = listings(186)
if windows:
    # Follow the platform-specific note below the printed commands.
    assert '-lstdc++exp' in doc[185].get_text() and 'Threads::Threads)' in cmake
    cmake = cmake.replace('Threads::Threads)', 'Threads::Threads stdc++exp)')
(work / 'CMakeLists.txt').write_text(cmake + '\n', encoding='utf-8')
build(plain, 'demo')
build(commands, 'build/demo')
print('GCC and CMake: both printed 3, then 4')
if windows:
    print('Linux ASan/UBSan command not run on MinGW')
else:
    build(listings(185)[1], 'a.out')
    print('ASan/UBSan build and output passed')

(work / 'assert.cpp').write_text(listings(104)[0] + '\n', encoding='utf-8')
call([g, '-std=c++23', '-DNDEBUG', 'assert.cpp', '-o', 'release', *libs])
assert execute('release') == 'true false\n'
print('NDEBUG: program still prints true false')

examples = re.findall(r'f\(([^()]+)\)\s*(int|double|Ambiguous|No match)\.', doc[183].get_text())
assert len(examples) == 5, examples
for arg, result in examples:
    expected = {'int': 1, 'double': 2}.get(result, 0)
    body = ('constexpr int f(int) { return 1; }\n'
            'constexpr int f(double) { return 2; }\n'
            f'static_assert(f({arg}) == {expected});\n')
    (work / 'overload.cpp').write_text(body, encoding='utf-8')
    call([g, '-std=c++23', '-pedantic-errors', '-fsyntax-only', 'overload.cpp'],
         {'Ambiguous': 'ambiguous', 'No match': 'no matching'}.get(result))
print('Five overload outcomes verified from the reference table')
