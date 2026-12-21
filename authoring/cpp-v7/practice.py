"""Create the practice section and an offline deck from the tested C++ variants."""
import json
from pathlib import Path
import re
import subprocess
import sys

from pygments import highlight
from pygments.formatters import HtmlFormatter
from pygments.lexers import CppLexer

here = Path(__file__).resolve().parent
sys.path.insert(0, str(here.parent / 'cpp-v6'))
from assemble import replace, bundle, lexicon
from guide import lessons, read, quote, check


def prompts(rows):
    result = {}
    for i, line in enumerate(read(here / 'drills.txt').splitlines()):
        p, title, question, letter, a, b, reason = line.split(' │ ')
        p = int(p)
        assert (p - 6) // 15 == i // 2 and bool(rows[p-3].probes) == bool(i % 2)
        choices = [a, b]
        choices.insert('ABC'.index(letter), rows[p-3].variants['main'][1].replace('\n', ' ↵ '))
        assert len(set(choices)) == 3
        result[p] = dict(title=title, question=question, choices=choices, letter=letter, reason=reason)
    assert len(result) == 24
    return result


def practice_source(rows):
    data = ['#let drills = (']
    for p, item in prompts(rows).items():
        fields = [str(p), quote(item['title']), quote(item['question']),
                  '(' + ', '.join(map(quote, item['choices'])) + ')', quote(item['letter']), quote(item['reason'])]
        data.append('  (' + ', '.join(fields) + '),')
    data.append(')\n')
    return replace(read(Path('cpp23-v6.typ')), [
        ('Sixth edition', 'Seventh edition'), ('v6.typ', 'v7.typ'), ('EDITION  06', 'EDITION  07'),
        ('count = 217', 'count = 242'), ('#ffd38a', '#93deff'), ('#ed9046', '#529ede'),
        ('#b4522a', '#344f99'), ('#914629', '#174d7c'), ('#fff4ca', '#d1f6ff'),
        ('#let lesson(', '\n'.join(data) + '#let lesson('),
        ('case:revisit, issue:', 'case:revisit, program:program, issue:'),
        ('  output(value, i)\n  v(13pt)\n  body', '''  output(value, i)
  let quiz = drills.position(d=>d.first()==p)
  if quiz!=none {
    let d = drills.at(quiz)
    v(12pt)
    grid(columns:(1fr,auto),caps("Answer "+d.at(4)+"   /   "+pad(quiz+1),col:col),
      go(219+quiz,digits("Back to question ↗",col:col)))
    v(7pt)
    text(size:12.9pt,weight:580,d.last())
    v(8pt)
    go(if quiz==23 {218} else {220+quiz}, digits(if quiz==23 {"All questions →"} else {"Next question →"},col:col))
  }
  v(13pt)
  body'''),
        ('(1fr,1fr,1fr),align:center, ..((3,"183","Programs"),',
         '(1fr,1fr,1fr,1fr),align:center, ..((3,"183","Code"),(218,"24","Quizzes"),'),
        ('Predict the output. Read the three excerpts below each program, then try the edit.',
         '#jump(218,"Practice first")   Predict the output of 24 programs before opening the answers.'),
        ('#context if strict {', read(here / 'practice.typ') + '\n#context if strict {'),
    ])


def cards(rows):
    quiz = prompts(rows)
    terms = lexicon()
    lexer, formatter = CppLexer(), HtmlFormatter(nowrap=True)
    for row in rows:
        variants = []
        for label, (program, result) in row.variants.items():
            if label == 'rejected':
                result = ('Linker' if row.key == 105 else 'Compiler') + ' error: ' + row.fix[1]
            elif result.startswith('~'):
                result = 'Compile-time checks: ' + result[1:]
            variants.append([label, highlight(program, lexer, formatter).rstrip('\n'), result or 'No output'])
        yield dict(p=row.p, name=row.title, term=row.term, related=row.related,
                   aliases=[name for name, p in terms if p == row.p], review=bool(row.probes),
                   quiz=quiz.get(row.p), variants=variants)


def export(rows, text, edition):
    file = Path(f'cpp23-v{edition}.typ')
    file.write_text(text, encoding='utf-8', newline='\n')
    subprocess.run(['typst', 'compile', '--diagnostic-format', 'short', file], check=True)
    bundle(rows, edition)
    data = json.dumps(list(cards(rows)), ensure_ascii=False, separators=(',', ':')).replace('<', r'\u003c')
    html = read(here / 'deck.html').replace('@@VERSION@@', str(edition)).replace('@@CARDS@@', data)
    file.with_suffix('.html').write_text(html, encoding='utf-8', newline='\n')


if __name__ == '__main__':
    rows = lessons(verify=True)
    check(rows)
    export(rows, practice_source(rows), 7)
