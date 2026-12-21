"""V6 lesson model. Numeric input references use the stable v5 page map."""
from dataclasses import dataclass, field
import json
from pathlib import Path
import re
import sys

root = Path(__file__).resolve().parent
prev = root.parent / 'cpp-v5'
sys.path.insert(0, str(prev))
import cxx
import repairs


def read(path):
    return path.read_text(encoding='utf-8')


def quote(s):
    return json.dumps(s, ensure_ascii=False)


def page(ref):
    if re.fullmatch(r'(?:[1-9]|1[0-2])[ar]', str(ref)):
        return 19 + 15 * (int(ref[:-1]) - 1) + (ref[-1] == 'r')
    n = int(ref)
    assert 1 <= n <= 186, ref
    return n + (24 if n >= 162 else 2 * max(0, (n - 6) // 13))


def relocate(s):
    # Inline markup uses #go; expressions inside code blocks use bare go.
    return re.sub(r'(#(?:ref|jump|start-ref|end-ref)|\bgo)\((\d+)',
                  lambda m: f'{m[1]}({page(m[2])}', s)


@dataclass
class Lesson:
    p: int
    title: str
    term: str
    related: int
    key: str
    body: str
    variants: dict = field(default_factory=dict)
    symptom: str = ''
    probes: list = field(default_factory=list)
    fix: tuple = ()

    def typst(self):
        return f'#lesson({self.p}, {quote(self.title)}, {quote(self.term)}, {self.related},\n' + self.body


base = read(Path('cpp23-v5.typ'))
head, tail = base.split('// Essential vocabulary', 1)
sections, back = tail.split('#set page(height:height)', 1)


def inherited(verify):
    data = json.loads(read(prev / 'lessons.json'))
    fixes = repairs.load(verify=verify)
    for entry in sections.split('#lesson(')[1:]:
        header, body = entry.split('\n', 1)
        n, title, term, related = json.loads('[' + header[:-1] + ']')
        body = relocate(body.split('\n// Chapter')[0].strip())
        if 'revisit: ' in body:
            original, links = body.split('revisit: ')
            body = original + 'revisit: ' + re.sub(r'\((\d+), ', lambda m: f'({page(m[1])}, ', links)
        code, want, edit, result, key = data[str(n)]
        assert body.split('```cpp\n')[1].split('\n```')[0] == code, n
        row = Lesson(page(n), title, term, page(related), key, body)
        row.variants['main'] = code, want
        if key in fixes:
            row.fix = fixes[key]
            assert edit == cxx.v4[key][2]
            row.variants['rejected'] = edit, result
            row.variants['repair'] = row.fix[-1], row.fix[4]
        else:
            row.variants['edit'] = edit, result
        yield row


def new_entry(entry):
    sep = ' │ '
    header, content = entry.split('\n', 1)
    key, title, term, related, *issue = header.split(sep)
    code, tail = content.split('\n==\n')
    want, body, why, intro, a, b, c, insight, edit, answer, note, *extra = tail.splitlines()
    old, new, result = edit.split(sep)
    tag, note = note.split(sep)
    assert code.count(old) == 1 and max(len(old), len(new)) <= 36, (key, old, new)
    assert max(map(len, code.splitlines())) <= 42, key
    assert len(issue) == len(extra) == int(key.endswith('r')), key
    row = Lesson(page(key), title, term, page(related), '6_' + key, '')
    changed = code.replace(old, new)
    row.variants['main'] = code, want.replace('\\n', '\n')
    row.variants['edit'] = changed, result.replace('\\n', '\n')
    snippets = []
    for raw in (a, b, c):
        snippet, explanation = raw.split(sep)
        snippet = snippet.replace('\\n', '\n')
        assert ''.join(snippet.split()) in ''.join(code.split()), (key, snippet)
        assert max(map(len, snippet.splitlines())) <= 42, key
        snippets.append(f'({quote(snippet)}, [{explanation}])')
    review = ''
    if issue:
        row.symptom, = issue
        token, first, same, second, before, after = extra[0].split(sep)
        assert want != result and before != after and len({token, first, second}) == 3, key
        for name, value, x, y in [('control', first, same, same), ('probe', second, before, after)]:
            row.probes.append((value, x, y))
            for label, program, expected in [('before', code, x), ('after', changed, y)]:
                assert program.count(token) == 1, (key, token)
                row.variants[f'{name}-{label}'] = program.replace(token, value), expected
        review = ',\n  review: (' + ', '.join(map(quote, [row.symptom, token, first, same, second, before, after])) + ')'
    row.body = f'''```cpp
{code}
```,
  {quote(want)},
  [{body}],
  {quote(why)},
  [{intro}],
  {snippets[0]},
  {snippets[1]},
  {snippets[2]},
  [{insight}],
  {quote(old)}, {quote(new)}, {quote(result)},
  [{answer}],
  {quote(tag)}, [{note}]{review})'''
    return row


def lessons(verify=False):
    rows = {r.p: r for r in inherited(verify)}
    assert len(rows) == 159
    for path in sorted(root.glob('lessons*.txt')):
        for entry in read(path).strip().removeprefix('@@ ').split('\n@@ '):
            row = new_entry(entry)
            assert row.p not in rows
            rows[row.p] = row
    assert set(rows) == set(range(3, 186))
    return [rows[p] for p in sorted(rows)]


def check(rows):
    jobs = []
    for r in rows:
        for variant, (code, expected) in r.variants.items():
            if variant == 'rejected':
                continue  # Diagnostic fragments checked by repairs.load(verify=True).
            name = {'main': f'v{r.key}a', 'edit': f'v{r.key}b', 'repair': f'fix{r.key}'}.get(
                variant, f'v{r.key}-{variant}')
            jobs.append((name, code, '' if expected.startswith('~') else expected))
    assert len(jobs) == len({name for name, _, _ in jobs}) == 414
    cxx.run(jobs)


if __name__ == '__main__':
    check(lessons(verify=True))
