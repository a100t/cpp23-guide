"""Local practice runner. Needs Python 3.10+ and a C++23 compiler, no pip packages."""
import argparse
import json
import os
from pathlib import Path
import subprocess
import sys
import tempfile


def check(files, cases, *, file_input=False, strict=False, quiet=False):
    compiler = os.environ.get('CXX') or 'g++'
    flags = ['-std=c++23', '-Wall', '-Wextra', '-pedantic-errors', '-pthread']
    if strict:
        flags += ['-Werror', '-D_GLIBCXX_ASSERTIONS']
    libs = []
    if os.name == 'nt' and any('#include <print>' in file.read_text(encoding='utf-8') for file in files):
        version = subprocess.check_output([compiler,'-dumpversion'],text=True).strip()
        if version.split('.')[0]=='14':
            libs.append('-lstdc++exp')
    with tempfile.TemporaryDirectory(prefix='cpp23-') as tmp:
        exe = Path(tmp)/('practice.exe' if os.name=='nt' else 'practice')
        build = subprocess.run([compiler,*flags,*files,'-o',exe,*libs],timeout=150)
        if build.returncode:
            print('Build failed. Start with the first compiler error above.')
            return False
        passed = 0
        for i,(data,wanted) in enumerate(cases,1):
            folder = Path(tmp)/str(i)
            folder.mkdir()
            if file_input and data is not None:
                (folder/'data.txt').write_text(data,encoding='utf-8')
            try:
                run = subprocess.run([exe],cwd=folder,input='' if file_input else data,
                                     encoding='utf-8',errors='replace',capture_output=True,timeout=5)
            except subprocess.TimeoutExpired:
                print(f'Case {i} timed out. Check whether the loop advances or stops at EOF.')
                continue
            # Allow a missing final newline or spaces at the ends of lines.
            got = '\n'.join(s.rstrip() for s in run.stdout.removesuffix('\n').split('\n'))
            if not run.returncode and not run.stderr and got==wanted:
                passed += 1
                if not quiet:
                    print(f'  {i}: pass')
            else:
                label = 'data.txt' if file_input else 'stdin'
                print(f'  {i}: {label} = {data!r}\n     expected {wanted!r}\n     received {got!r}')
                if run.returncode or run.stderr:
                    print(f'     exit {run.returncode}, stderr: {run.stderr}')
        if not quiet:
            print(f'{passed}/{len(cases)} checks passed')
        return passed==len(cases)


def main():
    parser = argparse.ArgumentParser(description='Compile and test your own practice program.')
    parser.add_argument('lesson',help='lesson number 1–30, or project')
    parser.add_argument('source',nargs='?',type=Path,help='optional custom .cpp file or project folder')
    mode=parser.add_mutually_exclusive_group()
    mode.add_argument('--answer',action='store_true',help='test the supplied solution instead')
    mode.add_argument('--demo',action='store_true',help='run the worked example and show its output')
    args=parser.parse_args()
    base=Path(__file__).resolve().parent
    tests=json.loads((base/'cases.json').read_text(encoding='utf-8'))
    key=args.lesson.zfill(2)
    if key not in tests:
        parser.error('Choose a lesson from 1 to 30 or project.')
    if args.source and (args.answer or args.demo):
        parser.error('Use a source path, --answer or --demo, not more than one.')
    folder='examples' if args.demo else 'solutions' if args.answer else 'work'
    if key=='project':
        path=args.source or base/('solutions' if args.demo else folder)/'stockroom'
        files=[path/'main.cpp',path/'stock.cpp']
    else:
        files=[args.source or base/folder/(key+'.cpp')]
    for path in files:
        if not path.is_file():
            parser.error(f'File not found: {path}')
        if not path.read_text(encoding='utf-8').strip():
            parser.error(f'Write a complete program in {path} first.')
    cases=tests[key]['demo' if args.demo else 'checks']
    if args.demo:
        print('Input:',cases[0][0] or '(none)')
    try:
        ok=check(files,cases,file_input=key=='25')
    except FileNotFoundError as error:
        parser.error(f'Missing executable {error.filename}. Put g++ on PATH or set CXX to a compiler path.')
    if args.demo and ok:
        print('Output:',cases[0][1],sep='\n')
    return 0 if ok else 1


if __name__=='__main__':
    sys.exit(main())
