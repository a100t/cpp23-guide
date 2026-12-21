"""Render book, standalone offline reference and runnable source archive."""
from base64 import b64encode
from html import escape as h
from pathlib import Path
import sys
import book16
import content
from content import chapters, root, read, separator
from apply import publish

cpp=publish.atlas.cpp
prose=publish.prose


def drills(rows):
    exercises=[]
    for row,line in zip(rows,read(root/'recall.txt').splitlines(),strict=True):
        n,marked,goal=line.split(separator)
        assert int(n)==row.num
        a,t=marked.split('«')
        token,b=t.split('»')
        assert a+token+b in row.program and len(a+token+b)<=42, (n,marked)
        exercises.append((a,token,b,goal))
    return exercises


def link(n):
    return f'#t{n:02}'


def download(name,text,title):
    data=b64encode(text.encode()).decode('ascii')
    return f'<a class="download" download="{name}" href="data:text/plain;base64,{data}">{h(title)} ↓</a>'


def render_topic(row,rows,drill):
    headers,decls,body=row.fields
    n=row.num
    a,token,b,goal=drill
    pattern=publish.atlas.pattern(token).replace(r'\#','#')
    label=chapters[row.group][0]
    back=link(n-1) if n>1 else '#topics'
    after=link(n+1) if n<72 else '#choose'
    file=download(row.filename,row.program+'\n','Source')
    fixture=''
    if n==62:
        file+=download('scores.txt',content.fixture,'scores.txt')
        fixture=f'<div class="result"><small>scores.txt</small><pre>{h(content.fixture)}</pre></div>'
    notes=''.join(f'<div class="note"><pre>{cpp(part)}</pre><p>{prose(text)}</p></div>' for part,text in row.notes)
    prefix=f'<pre class="listing declarations"><code>{cpp(decls)}</code></pre><small class="call">Call</small>' if decls else ''
    return f'''<article class="topic unit{row.group%4}" id="t{n:02}" tabindex="-1">
    <div class="over"><a href="#topics">{row.group+1:02} · {h(label)}</a><span>{n:02} / 72</span></div>
    <h1>{h(row.title)}</h1><div class="signature"><code>{h(row.term)}</code><div>{file}</div></div>
    <div class="panes"><div class="left"><div class="headers"><code>{h(headers)}</code></div>
    {fixture}{prefix}<pre class="listing body"><code>{cpp(body)}</code></pre>
    <div class="result"><small>Output</small><pre>{h(row.answer)}</pre></div>
    <details class="complete"><summary>Complete program</summary><pre class="listing full"><code>{cpp(row.program)}</code></pre></details></div>
    <div class="right"><small>Read the code</small>{notes}
    <div class="rule">{prose(row.rule)}</div></div></div>
    <details class="practice"><summary>Write the expression</summary>
      <p>{h(goal)}</p><form autocomplete="off"><button type="submit" disabled hidden></button>
      <pre class="listing challenge"><code>{cpp(a)}<input aria-label="Missing syntax for {h(row.title)}" required autocorrect="off" autocapitalize="off" spellcheck="false" placeholder="…" pattern="{h(pattern)}" style="--n:{max(3,len(token)+1)}">{cpp(b)}</code></pre>
      <div class="check"><details><summary>Reveal spelling</summary><code>{h(token)}</code></details>
      <span role="status"><b class="yes">✓ Match</b><b class="no">Check spelling</b></span><button type="reset">Reset</button></div></form>
    </details>
    <a class="related" href="{link(row.related)}">{h(rows[row.related-1].title)} <span>↗</span></a>
    <nav class="neighbors"><a href="{back}">← Prev</a><a href="#topics">Topics</a><a href="{after}">Next →</a></nav>
    </article>'''


def website(rows,tables):
    groups=[]
    for i,(title,label) in enumerate(chapters):
        links=''.join(f'<a class="jump" href="{link(r.num)}"><span>{h(r.title)}</span><code>{h(r.term)}</code></a>' for r in rows[6*i:6*i+6])
        groups.append(f'<section class="unit{i%4}"><h2>{i+1:02} · {h(title)}</h2>{links}</section>')
    choices=[]
    for i,(title,term,entries) in enumerate(tables):
        cells=''.join(f'<a class="choice" href="{link(n)}"><b>{h(question)} ↗</b><code>{h(form)}</code><span>{h(answer)}</span></a>' for n,question,form,answer in entries)
        choices.append(f'<section class="unit{i%4}" id="table{i}"><h2>{h(title)}</h2>{cells}</section>')
    quick=[(2,'auto&'),(4,'Parameters'),(15,'Move'),(21,'Hash maps'),(27,'Sort'),(34,'Ranges'),(37,'optional'),(39,'variant'),(40,'visit'),(43,'expected'),(51,'Callbacks'),(58,'Concepts'),(67,'Threads')]
    topics=[render_topic(r,rows,d) for r,d in zip(rows,drills(rows),strict=True)]
    replacements={
        'FONTS':publish.atlas.fonts(), 'STYLE':read(root/'style.css'), 'CONTENTS':'\n'.join(groups),
        'QUICK':''.join(f'<a href="{link(n)}">{h(name)}</a>' for n,name in quick),
        'TOPICS':'\n'.join(topics),'BOARDS':'\n'.join(choices),
        'MENU':''.join(f'<a href="#table{n}">{h(t[1])}</a>' for n,t in enumerate(tables)),
    }
    text=read(root/'shell.html')
    for name,value in replacements.items():
        text=text.replace('@@'+name+'@@',value)
    return '\n'.join(line.rstrip() for line in text.splitlines())+'\n'


def build():
    rows=content.topics()
    tables=content.tables()
    content.compile_all(rows)
    content.package(rows)
    book16.export(rows,tables)
    html=website(rows,tables)
    for target in ['index.html','cpp23-v16.html']:
        Path(target).write_text(html,encoding='utf-8',newline='\n')


if __name__=='__main__':
    build()
