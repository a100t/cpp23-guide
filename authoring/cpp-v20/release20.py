"""Publish the examples and single-line experiments from the same tested records."""
from html import escape as h
from textwrap import fill
from zipfile import ZIP_DEFLATED, ZipFile, ZipInfo

import edition
from edition import lookup, practice, read, root
from lookup import render


def book(guide,tasks,index,edits):
    records=[]
    for e in edits:
        values=', '.join(map(render.encode,[e.n,e.before,e.after,e.output]))
        records.append(f'  ({values}, [{e.why}]),')
    changes='#let edits = (\n'+'\n'.join(records)+'\n)\n'
    base=lookup.book(guide,tasks,index)
    for row in guide.rows:
        headers=row.fields[0].replace('\n','  ')
        base=base.replace(render.encode(headers),render.encode(fill(headers,42)))
    front=base[base.index('#start(1,'):base.index('#for half in range(2)')]
    routes=f'#let edition={guide.edition}\n#let paths={render.encode(edition.paths)}\n'
    return render.transform(base,[
        (front,routes+read(root/'map.typ')+'\n'),
        ('"Values to variants"','"Values to templates"'),
        ('"Errors to operations"','"I/O and applied idioms"'),
        ('columns:(1fr,auto,18pt)','columns:(1fr,auto,25pt)'),
        ('cw - 33pt','cw - 40pt'),
        ('"14 exercises"','str(practice.len())+" exercises"'),
        ('#for row in topics {',changes+'#for row in topics {'),
        ('  let (word-page,sign-page)=',read(root/'experiment.typ')+'  let (word-page,sign-page)='),
    ])


def experiment(edit):
    download=render.download(edit.filename,edit.program+'\n','Edited source')
    return f'''<section class="experiment">
      <h2>Change one line</h2>
      <div class="compare"><div><small>Replace</small><pre class="listing">{render.cpp(edit.before)}</pre></div>
      <div><small>With</small><pre class="listing">{render.cpp(edit.after)}</pre></div></div>
      <details><summary>Show the new output</summary>
      <div class="result"><small>Output</small><pre>{h(edit.output)}</pre></div>
      <p>{render.prose(edit.why)}</p>{download}</details></section>'''


def entry(guide):
    shortcuts=[]
    sections=[]
    for j,(name,chapters) in enumerate(edition.paths):
        shortcuts.append(f'<a href="#area{j}">{h(name)}</a>')
        cards=[]
        for ch,task in chapters:
            rows=guide.rows[6*(ch-1):6*ch]
            links=''.join(f'<a class="jump" href="{render.link(r.num)}"><span>{h(r.title)}</span><code>{h(r.term)}</code></a>' for r in rows)
            cards.append(f'<section class="unit{(ch-1)%4}"><h2>{h(task)}</h2>{links}</section>')
        sections.append(f'<div class="area" id="area{j}"><h2>{h(name)}</h2><div class="grid">{"".join(cards)}</div></div>')
    return f'''<div id="topics" class="index" tabindex="-1"><small>C++23 · Field guide</small><h1>Modern C++23</h1>
    <div class="quick-index unit0"><a class="lookup-index" href="#lookup">A–Z lookup</a><a class="code-key" href="#symbols">Read syntax</a><a href="#choose">Compare options</a><a href="#write">Write a function</a></div>
    <div class="shortcuts">{''.join(shortcuts)}</div>
    {''.join(sections)}</div>'''


def website(guide,tasks,index,edits):
    base=lookup.website(guide,tasks,index)
    home=base[base.index('<div id="topics"'):base.index('<div id="choose"')]
    page=render.transform(base,[
        (home,entry(guide)+'\n'),
        ('14 exercises · 56 checks',f'{len(tasks)} exercises · {sum(len(t.tests) for t in tasks)} checks'),
        ('</style>',read(root/'experiment.css')+'</style>'),
    ])
    parts=page.split('<article class="topic ')
    assert len(parts)==1+len(guide.rows)
    marker='<details class="practice">'
    for e in edits:
        assert parts[e.n].count(marker)==1
        parts[e.n]=parts[e.n].replace(marker,experiment(e)+'\n    '+marker)
    return '<article class="topic '.join(parts)


def package(guide,edits):
    folder=f'cpp23-v{guide.edition}'
    files={}
    intro=['# Change one line','',
           'Each edited file is a complete program. Compare it with the same numbered example in the parent directory.','']
    for e in edits:
        row=guide.rows[e.n-1]
        files[e.filename]=e.program+'\n'
        files[f'{e.n:02}.txt']=e.output+'\n'
        intro.extend([f'## {row.title}', '',
                      f'[Original](../{row.filename}) · [Edited]({e.filename}) · [New output]({e.n:02}.txt)',
                      '',f'`{e.before}` → `{e.after}`','',e.why,''])
    files['README.md']='\n'.join(intro)
    with ZipFile(folder+'-examples.zip','a') as z:
        for name,text in files.items():
            entry=ZipInfo(f'{folder}/edits/{name}')
            entry.create_system=3
            entry.external_attr=0o100644 << 16
            z.writestr(entry,text.encode(),compress_type=ZIP_DEFLATED)


if __name__=='__main__':
    guide,tasks,index,edits=edition.load()
    edition.verify(guide,tasks,edits)
    render.export(guide,book(guide,tasks,index,edits),website(guide,tasks,index,edits))
    practice.package(guide,tasks)
    package(guide,edits)
