"""V8 workshops extend v7 without renumbering existing lessons or challenges."""
import json
from pathlib import Path
import re
import subprocess
import sys
from zipfile import ZipFile, ZIP_DEFLATED

root = Path(__file__).resolve().parent
sys.path.insert(0, str(root.parent / 'cpp-v7'))
from practice import cards, lessons, replace, check, quote, read, bundle, here
from guide import new_entry, page, cxx

routes = ['Sensor reports', 'Event lifetimes', 'Range pipelines', 'Concurrent jobs']


def workshops():
    labs = []
    for path in ['data.txt', 'pipelines.txt']:
        for entry in read(root / path).strip().removeprefix('@@ ').split('\n@@ '):
            header, text = entry.split('\n', 1)
            base, *links = header.rsplit(' │ ', 2)
            lab = new_entry(base + '\n' + text)
            assert lab.key == f'6_{len(labs)+1}a'
            lab.p = 244 + len(labs)
            lab.key = f'8_{lab.p}'
            lab.prereqs = [(page(n), name) for n, name in (s.split(' ', 1) for s in links)]
            lab.body = lab.body[:-1] + ',\n  revisit: (' + ', '.join(
                f'({dest}, {quote(name)})' for dest, name in lab.prereqs) + '))'
            labs.append(lab)
    assert len(labs) == 12
    return labs


def render(labs):
    defs = '#let routes = (' + ', '.join(map(quote, routes)) + ')\n'
    defs += '#let projects = (' + ', '.join(quote(l.title) for l in labs) + ')\n'
    appendix = read(root / 'workshop.typ') + '\n\n' + '\n\n'.join(l.typst() for l in labs)
    return replace(read(Path('cpp23-v7.typ')), [
        ('Seventh edition', 'Eighth edition'), ('v7.typ', 'v8.typ'), ('EDITION  07', 'EDITION  08'),
        ('count = 242', 'count = 255'), ('183 runnable C++23 programs', '195 runnable C++23 programs in 12 chapters and four workshops'),
        ('183 programs', '195 programs'), ('(3,"183","Code")', '(3,"195","Listings")'),
        ('#93deff', '#a5f5c2'), ('#529ede', '#47c298'), ('#344f99', '#187069'), ('#174d7c', '#14665a'),
        ('solid(k,8,12,(mint,rgb("#2fb9a1"),rgb("#087d78")))',
         'solid(k,8,12,(sky,rgb("#529ede"),rgb("#344f99")))'),
        ('(211,"12","Reviews")', '(243,"4","Routes")'),
        ('#go(212,[A–Z lookup', '#go(211,[Reviews  #text(fill: mint)[→]])#h(1fr)\n  #go(212,[A–Z lookup'),
        ('#jump(218,"Practice first")   Predict the output of 24 programs before opening the answers.',
         '#jump(218,"Predict the output") #h(1fr) #jump(243,"Four workshops")'),
        ('#let lesson-nav(', defs + '#let lesson-nav('),
        ('if reviewing or p < 6', 'if p>=244 {button(243,"Workshops")} else if reviewing or p < 6'),
        ('if p==185 {button(212,"A–Z →")}', 'if p==255 {button(2,"Map →")} else if p==185 {button(212,"A–Z →")}'),
        ('  let i = tone(c)\n  let col = tones.at(i)\n  if p < 6 {',
         '''  let i = if p>=244 {calc.floor((p - 244)/3)} else {tone(c)}
  let col = tones.at(i)
  if p>=244 {
    context assert(here().page()==p,message:"Workshop pagination: "+name)
    grid(columns:(1fr,auto),align:horizon,
      go(243,[#flag(col)#h(6pt)#caps(routes.at(i),col:col)]),
      digits("Step "+str(calc.rem(p - 244,3)+1)+" / 3",col:muted))
  } else if p < 6 {'''),
        ('  metadata((page:p,', '  if p < 244 {metadata((page:p,'), ('{review.first()}))', '{review.first()}))}'),
        ('caps("In context",col:col),go(200,digits("All cases ↗",col:col,size:11.9pt))',
         '''if p>=244 {caps("Rules in use",col:col)} else {caps("In context",col:col)},
      if p>=244 {go(243,digits("All workshops ↗",col:col,size:11.9pt))} else {go(200,digits("All cases ↗",col:col,size:11.9pt))}'''),
        ('#context if strict {', appendix+'\n\n#context if strict {'),
    ])


def publish_zip(rows):
    bundle(rows, 8)
    path = 'cpp23-v8-examples.zip'
    with ZipFile(path) as z:
        files = [(e, z.read(e)) for e in z.infolist()]
    with ZipFile(path, 'w') as z:
        for entry, data in files:
            if entry.filename.endswith('/README.md'):
                text = data.decode().replace('\n## Chapter 17\n', '')
                for i, name in enumerate(routes):
                    marker = f'- {244+3*i} **'
                    text = text.replace(marker, f'\n## Workshop {i+1} · {name}\n\n' + marker)
                data = text.encode()
            z.writestr(entry, data, compress_type=ZIP_DEFLATED)


def offline(rows):
    records = list(cards(rows))
    for card, row in zip(records, rows):
        if row.p >= 244:
            card['aliases'].append(routes[(row.p-244)//3])
        pieces = re.findall(r'^  \(("(?:\\.|[^"\\])*"), \[(.*)\]\),$', row.body, re.M)
        assert len(pieces) == 3, (row.p, pieces)
        card['notes'] = [[json.loads(code), re.sub(r'#ref\((\d+)\)', r'p. \1', note).replace('`', '')]
                         for code, note in pieces]
    template = replace(read(here / 'deck.html'), [
        ('<option value="all">', '<option value="workshop">Workshops</option><option value="all">'),
        ("return mode.value==='quiz'?", "return mode.value==='workshop'?r.p>=244:mode.value==='quiz'?"),
        ('<p id="reason"></p>', '<p id="reason"></p><div id="notes"></div>'),
        ("el('answer').hidden=false;", """const notes=el('notes'); notes.replaceChildren();
  if (current[0]==='main') {
    for (const [code, explanation] of card.notes) {
      const example=document.createElement('pre'), note=document.createElement('p');
      example.textContent=code; note.textContent=explanation; notes.append(example,note);
    }
  }
  el('answer').hidden=false;"""),
        ('#foot{font-size:', '#notes pre{margin-top:14px}#notes p{margin:7px 0 17px}#foot{font-size:'),
    ])
    data = json.dumps(records, ensure_ascii=False, separators=(',', ':')).replace('<', r'\u003c')
    Path('cpp23-v8.html').write_text(template.replace('@@VERSION@@','8').replace('@@CARDS@@',data),
                                    encoding='utf-8', newline='\n')


if __name__ == '__main__':
    core = lessons(verify=True)
    labs = workshops()
    check(core)
    cxx.run([(f'lab{r.p}-{name}', code, want) for r in labs for name, (code, want) in r.variants.items()])
    Path('cpp23-v8.typ').write_text(render(labs), encoding='utf-8', newline='\n')
    subprocess.run(['typst', 'compile', '--diagnostic-format', 'short', 'cpp23-v8.typ'], check=True)
    publish_zip(core + labs)
    offline(core + labs)
