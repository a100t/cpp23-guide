"""Shared field-guide renderer: derive all numbering from the catalogue."""
from html import escape as h
from pathlib import Path
import subprocess as sp
from zipfile import ZipFile, ZipInfo, ZIP_DEFLATED

from catalogue import catalogue, content, parent, read, root
from book16 import encode
from guide16 import cpp, prose, link, download, publish


def transform(text,pairs):
    for old,new in pairs:
        if old not in text:
            raise ValueError(f'Missing template anchor: {old}')
        text=text.replace(old,new)
    return text


def book(guide):
    base=read(Path('cpp23-v12.typ'))
    theme=base[base.index('#let ink ='):base.index('#let sheets =')]
    data=['#let topics = (']
    for r in guide.rows:
        headers,decls,body=r.fields
        args=[r.num,r.title,r.term,headers.replace('\n','  '),decls,body,r.answer]
        notes=',\n    '.join(f'({encode(piece)}, [{why}])' for piece,why in r.notes)
        data.append(f'  ({", ".join(map(encode,args))},\n    ({notes}),\n    [{r.rule}], {r.related}),')
    data.extend([')', '#let groups = '+encode(guide.groups), '#let boards = ('])
    data.extend('  '+encode(b)+',' for b in guide.tables)
    data.append(')')
    layout=transform(read(parent/'field.typ'),[
        ('#let total=84', '#let first-table=topics.len()+4\n#let total=first-table+boards.len() - 1\n#let split=calc.ceil(groups.len()/2)'),
        ('p>=40 and p<=75', 'p>=4+6*split and p < first-table'),
        ('button(76,','button(first-table,'),
        ('chip(76+','chip(first-table+'),('go(76,','go(first-table,'),('start(76+','start(first-table+'),
        ('EDITION 16',f'EDITION {guide.edition}'),
        ('"Index · 01–36"', '"Index · 01–"+pad(6*split)'),
        ('"Index · 37–72"','"Index · "+pad(6*split+1)+"–"+pad(topics.len())'),
        ('"Values to ranges"','"Values to variants"'),('"Results to concurrency"','"Errors to operations"'),
        ('range(6*half,6*half+6)','range(split*half,calc.min(groups.len(),split*(half+1)))'),
        ('pad(n)+" / 72"','pad(n)+" / "+pad(topics.len())'),
        ('pad(i+1)+" / 09"','pad(i+1)+" / "+pad(boards.len())'),
    ])
    return ('// Modern C++23 · Typst 0.15.1 · Ubuntu Sans + Ubuntu Mono\n'
            f'#set document(title:"Modern C++23 · Edition {guide.edition}",date:none)\n'
            +theme+'\n'.join(data)+'\n'+layout).rstrip()+'\n'


def render_topic(guide,r):
    a,token,b,question=guide.recall[r.num-1]
    headers,decls,body=r.fields
    pattern=publish.atlas.pattern(token).replace(r'\#','#')
    name=guide.groups[r.group][0]
    before=link(r.num-1) if r.num>1 else '#topics'
    after=link(r.num+1) if r.num<len(guide.rows) else '#choose'
    files=download(r.filename,r.program+'\n','Source')
    fixture=''
    if r.num==62:
        files+=download('scores.txt',content.fixture,'scores.txt')
        fixture=f'<div class="result"><small>scores.txt</small><pre>{h(content.fixture)}</pre></div>'
    notes=''.join(f'<div class="note"><pre>{cpp(s)}</pre><p>{prose(note)}</p></div>' for s,note in r.notes)
    definitions=f'<pre class="listing declarations"><code>{cpp(decls)}</code></pre><small class="call">Call</small>' if decls else ''
    return f'''<article class="topic unit{r.group%4}" id="t{r.num:02}" tabindex="-1">
    <div class="over"><a href="#topics">{r.group+1:02} · {h(name)}</a><span>{r.num:02} / {len(guide.rows)}</span></div>
    <h1>{h(r.title)}</h1><div class="signature"><code>{h(r.term)}</code><div>{files}</div></div>
    <div class="panes"><div class="left"><div class="headers"><code>{h(headers)}</code></div>
    {fixture}{definitions}<pre class="listing body"><code>{cpp(body)}</code></pre>
    <div class="result"><small>Output</small><pre>{h(r.answer)}</pre></div>
    <details class="complete"><summary>Complete program</summary><pre class="listing full"><code>{cpp(r.program)}</code></pre></details></div>
    <div class="right"><small>Read the code</small>{notes}<div class="rule">{prose(r.rule)}</div></div></div>
    <details class="practice"><summary>Write the expression</summary>
      <p>{h(question)}</p><form autocomplete="off"><button type="submit" disabled hidden></button>
      <pre class="listing challenge"><code>{cpp(a)}<input aria-label="Missing syntax for {h(r.title)}" required autocorrect="off" autocapitalize="off" spellcheck="false" placeholder="…" pattern="{h(pattern)}" style="--n:{max(3,len(token)+1)}">{cpp(b)}</code></pre>
      <div class="check"><details><summary>Reveal spelling</summary><code>{h(token)}</code></details>
      <span role="status"><b class="yes">✓ Match</b><b class="no">Check spelling</b></span><button type="reset">Reset</button></div></form>
    </details>
    <a class="related" href="{link(r.related)}">{h(guide.rows[r.related-1].title)} <span>↗</span></a>
    <nav class="neighbors"><a href="{before}">← Prev</a><a href="#topics">Topics</a><a href="{after}">Next →</a></nav></article>'''


def website(guide):
    groups=[]
    for i,(title,_) in enumerate(guide.groups):
        links=''.join(f'<a class="jump" href="{link(r.num)}"><span>{h(r.title)}</span><code>{h(r.term)}</code></a>' for r in guide.rows[6*i:6*i+6])
        groups.append(f'<section class="unit{i%4}"><h2>{i+1:02} · {h(title)}</h2>{links}</section>')
    boards=[]
    for i,(title,term,entries) in enumerate(guide.tables):
        cells=''.join(f'<a class="choice" href="{link(n)}"><b>{h(question)} ↗</b><code>{h(form)}</code><span>{h(answer)}</span></a>' for n,question,form,answer in entries)
        boards.append(f'<section class="unit{i%4}" id="table{i}"><h2>{h(title)}</h2>{cells}</section>')
    quick=[(2,'auto&'),(4,'Parameters'),(15,'Move'),(78,'Hashing'),(27,'Sort'),(34,'Ranges'),(37,'optional'),(39,'variant'),(40,'visit'),(43,'expected'),(51,'Callbacks'),(58,'Concepts'),(67,'Threads'),(73,'tuple'),(76,'queue'),(82,'Multi-visit')]
    template=read(parent/'shell.html')
    text=transform(template,[
        ('Edition 16 · 72 examples',f'Edition {guide.edition} · {len(guide.rows)} examples'),
        ('90 decisions',str(sum(len(t[2]) for t in guide.tables))+' decisions'),
        ('@@FONTS@@',publish.atlas.fonts()),('@@STYLE@@',read(parent/'style.css')),
        ('@@QUICK@@',''.join(f'<a href="{link(n)}">{h(t)}</a>' for n,t in quick)),
        ('@@CONTENTS@@','\n'.join(groups)),('@@BOARDS@@','\n'.join(boards)),
        ('@@MENU@@',''.join(f'<a href="#table{n}">{h(t[1])}</a>' for n,t in enumerate(guide.tables))),
        ('@@TOPICS@@','\n'.join(render_topic(guide,r) for r in guide.rows)),
    ])
    return '\n'.join(line.rstrip() for line in text.splitlines())+'\n'


def archive(guide):
    folder=f'cpp23-v{guide.edition}'
    files={'scores.txt':content.fixture}
    index=[f'# Modern C++23 · Edition {guide.edition}', '',
           'Each source file is a standalone program. Run the file example beside `scores.txt`. For MinGW GCC 14 append `-lstdc++exp` when linking programs with `<print>`.','']
    for r in guide.rows:
        if r.num%6==1: index.append('\n## '+guide.groups[r.group][0]+'\n')
        index.append(f'- p. {r.page:02} · [{r.title}]({r.filename}) · `{r.term}` · [result](output/{r.num:02}.txt)')
        files[r.filename]=r.program+'\n'
        files[f'output/{r.num:02}.txt']=r.answer+'\n'
    files['README.md']='\n'.join(index)+'\n'
    with ZipFile(f'{folder}-examples.zip','w') as z:
        for name,data in sorted(files.items()):
            info=ZipInfo(f'{folder}/{name}')
            info.create_system=3
            info.external_attr=0o100644 << 16
            z.writestr(info,data.encode(),compress_type=ZIP_DEFLATED)


def export(guide,typ,html):
    typst=Path(f'cpp23-v{guide.edition}.typ')
    typst.write_text(typ,encoding='utf-8',newline='\n')
    sp.run(['typst','compile','--diagnostic-format','short',typst],check=True)
    archive(guide)
    for target in (typst.with_suffix('.html'),Path('index.html')):
        target.write_text(html,encoding='utf-8',newline='\n')


if __name__=='__main__':
    guide=catalogue()
    content.compile_all(guide.rows)
    export(guide,book(guide),website(guide))
