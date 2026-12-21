"""Bind the task statements, verified solutions, and four-case comparisons together."""
from base64 import b64encode
from html import escape as h
import sys

from apply import exercises, root, publish, read, verify_tests, add_tests, syntax


def book(rows,drills,edition=14,more='',total=57):
    items=[]
    for d in drills:
        r=d.run
        parts=[publish.q(r.title),f'[{d.goal}]',publish.q(r.includes),publish.q(r.snippet()),
               publish.q(r.output),f'[{r.rule}]',publish.q(r.old),publish.q(r.new),publish.q(r.changed),
               f'[{r.why}]',publish.literal(d.tests),str(d.destination+2)]
        items.append('  ('+', '.join(parts)+'),')
    extra=('#let labs = (\n'+'\n'.join(items)+'\n)\n'+read(root/'map.typ')+'\n'
           +read(root/'labs.typ')+'\n'+more)
    text=publish.source(rows,edition,extra,total)
    return text.replace('index-key("T...",26)','index-key("Write",45)').replace(
        'title("Modern C++ idioms",size:29pt)', 'title("C++23 in practice",size:29pt)').replace(
        '#for (i,group) in sheets.chunks', '#v(6pt)\n#go(45,block(width:100%,radius:5pt,fill:nightbg,inset:8pt,[#text(fill:ivory,weight:700)[Write the function]#h(1fr)#digits("12 exercises → 45",col:mint)]))\n#for (i,group) in sheets.chunks')


def cases(d,edited=False):
    data=[]
    for call,expected,actual in d.tests:
        cls='different' if actual!=expected else ''
        extra=f'<td class="{cls}">{h(actual)}</td>' if edited else ''
        data.append(f'<tr><td>{h(call)}</td><td>{h(expected)}</td>{extra}</tr>')
    col='<th>Edit</th>' if edited else ''
    return f'<table><thead><tr><th>Call</th><th>Target</th>{col}</tr></thead><tbody>{"".join(data)}</tbody></table>'


def download(d,kind,label):
    data=b64encode((d.test_program(kind)+'\n').encode()).decode('ascii')
    return f'<a download="{d.run.n}-{kind}.cpp" href="data:text/plain;base64,{data}">{label} ↓</a>'


def lab(d):
    r=d.run
    starter=d.starter.replace('#error Replace this line','…')
    next_id='apply' if r.n==48 else f'd{r.n+1}'
    code=publish.case(r).replace('<h3>'+h(r.title)+'</h3>','')
    return f'''<article class="lab" id="d{r.n}" tabindex="-1">
    <div class="over"><a href="#apply">Write the function</a><small>{r.n-36:02} / 12</small></div>
    <h1>{h(r.title)}</h1><p class="goal">{publish.prose(d.goal)}</p>
    <div class="lab-grid"><div><div class="headers"><code>{h(r.includes)}</code></div>
      <pre class="sample starter"><code>{publish.atlas.cpp(starter)}</code></pre>
      <div class="lab-links">{download(d,'work','Starter + tests')}<a href="#s{d.destination}">Related rule ↗</a></div>
      <p>Replace the <code>#error</code> line in the downloaded file. Four passing checks produce no output.</p></div>
      <div><h3>Required behavior</h3>{cases(d)}
      <details class="solution"><summary>Compare a solution and one edit</summary>{code}
      {cases(d,True)}<div class="lab-links">{download(d,'answer','Solution + tests')}</div></details></div></div>
    <nav class="next"><a href="#apply">All exercises</a><a href="#{next_id}">{'Finish' if r.n==48 else 'Next exercise'} →</a></nav>
    </article>'''


def site(rows,sheets,drills):
    links=''.join(f'''<a class="brief-card" href="#d{d.run.n}"><small>{d.run.n-36:02} / 12</small>
      <h3>{h(d.run.title)}</h3><p>{publish.prose(d.goal)}</p></a>''' for d in drills)
    hub=f'''<section id="apply" tabindex="-1"><h1>Write the function</h1>
      <p>One function, four checks. Each starter is a standalone C++23 file. Download it, replace the marked line, then run it locally.</p>
      <div class="apply-grid">{links}</div></section>'''
    page=publish.website(rows,sheets)
    for d in drills:
        anchor=f'id="s{d.destination}"'
        start=page.index(anchor)
        end=page.index('<nav class="next">',start)
        page=page[:end]+f'<a class="lab-strip" href="#d{d.run.n}">Try it · {h(d.run.title)} <b>→</b></a>'+page[end:]
    return (page.replace('</style>',read(root/'labs.css')+'</style>')
            .replace('<nav><a href="#choose">','<nav><a href="#apply">Apply</a><a href="#choose">')
            .replace('</body>',hub+''.join(lab(d) for d in drills)+'</body>'))


if __name__=='__main__':
    rows=publish.examples()
    sheets=syntax.sheets()
    drills=exercises()
    final='--final' in sys.argv
    if final:
        verify_tests(drills)
    publish.publish(14,book(rows,drills),site(rows,sheets,drills),rows+[d.run for d in drills],sheets,final)
    if final:
        add_tests(drills,14)
