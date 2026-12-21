"""Chapter exercises, with standalone C++ tests and intentionally failing variants."""
from concurrent.futures import ThreadPoolExecutor
from dataclasses import dataclass
from pathlib import Path
import json
import subprocess
import sys
from zipfile import ZIP_DEFLATED, ZipFile, ZipInfo

root = Path(__file__).resolve().parent
sys.path.insert(0, str(root.parent / 'cpp-v17'))
from catalogue import catalogue, content, read, separator


@dataclass
class Exercise:
    number: int
    title: str
    topic: int
    headers: list
    goal: str
    starter: str
    solution: str
    probe: str
    tests: list
    good: str
    bad: str
    hint: str
    why: str

    @property
    def key(self):
        return f'{self.number:02}'

    def program(self, variant):
        if variant == 'work':
            body = self.starter.replace('…', '#error Replace this line')
        elif variant == 'answer':
            body = self.solution
        elif variant == 'miss':
            body = self.solution.replace(self.good, self.bad)
        else:
            raise ValueError(variant)
        parts = [''.join(f'#include <{h}>\n' for h in sorted({*self.headers, 'format', 'iostream', 'string_view'})), body]
        if self.probe:
            parts.append(self.probe)
        checks = '\n'.join(f'    check({j}, {call}, {json.dumps(want)});'
                           for j, (call, want, _) in enumerate(self.tests, 1))
        parts.append('''int main() {
    int failures{};
    auto check = [&](int id, const auto& value, std::string_view wanted) {
        auto got = std::format("{}", value);
        if (got != wanted) {
            ++failures;
            std::cout << "case " << id << ": expected " << wanted
                      << ", got " << got << '\\n';
        }
    };
''' + checks + '''
    return failures;
}''')
        return '\n\n'.join(parts)+'\n'


def exercises(guide):
    result = []
    for file in sorted(root.glob('0*.txt')):
        for record in read(file).strip().removeprefix('@@ ').split('\n@@ '):
            head, goal, body = record.split('\n', 2)
            number, title, topic, headers = head.split(separator)
            marked, tail = body.split('\n===\n')
            probe, details = ('\n'+tail).split('\n==\n')
            before, rest = marked.split('«')
            hole, after = rest.split('»')
            indent = hole[:len(hole)-len(hole.lstrip())]
            starter = before+indent+'…'+after
            solution = before+hole+after
            *cases, edit, hint, why = details.splitlines()
            tests = [x.split(separator) for x in cases]
            good, bad = [s.replace('\\n','\n') for s in edit.split(separator)]
            ex = Exercise(int(number), title, int(topic), headers.split(','), goal, starter,
                          solution, probe.strip(), tests, good, bad, hint, why)
            assert ex.number == len(result)+1 and guide.rows[ex.topic-1].group == ex.number-1, number
            assert good in hole and solution.count(good)==1 and good != bad, number
            assert len(tests)==len({t[0] for t in tests})==4, number
            assert {expected==wrong for _,expected,wrong in tests}=={True,False}, number
            for block in (starter, solution, ex.probe, good, bad):
                assert all(len(s)<=42 for s in block.splitlines()), (number, block)
            result.append(ex)
    assert len(result)==len(guide.groups)
    return result


def verify(examples):
    # Check the exit code as well as every report line, including intentionally failing tests.
    cxx = content.cxx
    cxx.toolchain()
    out = root/'tests'
    out.mkdir(exist_ok=True)
    def run(pair):
        ex, variant = pair
        program = ex.program(variant)
        errors = [f'case {i}: expected {want}, got {wrong}'
                  for i, (_,want,wrong) in enumerate(ex.tests,1) if variant=='miss' and want!=wrong]
        stem = out/(ex.key+'-'+variant)
        marker = stem.with_suffix('.ok')
        sig = cxx.signature(program,errors)
        if marker.exists() and read(marker)==sig:
            return
        src = stem.with_suffix('.cpp')
        exe = stem.with_suffix('.exe') if cxx.windows else stem
        src.write_text(program, encoding='utf-8')
        cmd = [cxx.g,*cxx.flags,'-Werror',src,'-o',exe,*cxx.libs]
        result = subprocess.run(cmd,capture_output=True,encoding='utf-8',timeout=120)
        assert result.returncode==0, (stem.name,result.stderr[:900])
        proc = subprocess.run([exe],capture_output=True,encoding='utf-8',timeout=10)
        exe.unlink()
        assert (proc.returncode,proc.stdout.splitlines(),proc.stderr)==(len(errors),errors,''), (stem.name,proc,errors)
        marker.write_text(sig,encoding='ascii')
    with ThreadPoolExecutor(3) as pool:
        list(pool.map(run,[(ex,v) for ex in examples for v in ('answer','miss')]))
    caught=sum(a!=b for ex in examples for _,a,b in ex.tests)
    print(f'{len(examples)} passing solutions, {len(examples)} near misses, {4*len(examples)} cases per set; {caught} failing observations confirmed')


def package(guide, examples):
    name = f'cpp23-v{guide.edition}'
    with ZipFile(name+'-examples.zip','a') as z:
        for ex in examples:
            folder = f'{name}/practice/{ex.key}/'
            files = {f'{v}.cpp':ex.program(v) for v in ('work','answer','miss')}
            files['README.md'] = f'# {ex.title}\n\n{ex.goal}\n\nReplace the `#error` line in `work.cpp`. Compile only that file. A passing run is silent and exits with 0. `answer.cpp` solves the task; `miss.cpp` is a deliberately incorrect version.\n\n' + '\n'.join(f'- `{call}` → `{wanted}`' for call,wanted,_ in ex.tests)+'\n'
            for key,value in files.items():
                info=ZipInfo(folder+key)
                info.create_system=3
                info.external_attr=0o100644 << 16
                z.writestr(info,value.encode(),compress_type=ZIP_DEFLATED)


if __name__=='__main__':
    verify(exercises(catalogue()))
