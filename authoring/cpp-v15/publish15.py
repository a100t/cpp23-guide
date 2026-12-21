"""Task-oriented index and recall with answer keys tied to their original pages."""
from html import escape as h
from base64 import b64encode
import sys
from tasks import routes, tasks, root, verify, package, exercises, verify_tests, add_tests, publish, syntax, release, read


def book(rows,drills,items,edition=15,extra='',total=63):
    text=release.book(rows,drills,edition,read(root/'answers.typ')+'\n'+extra,total)
    entries=[]
    for t in items:
        s=t.solution
        entries.append('  '+publish.literal((t.n+2,s.title,t.goal,t.excerpt(True),t.key,s.output,t.excerpt(),t.reason))+',')
    definitions='#let tasks = (\n'+'\n'.join(entries)+'\n)\n#let paths = '+publish.literal(routes)+'\n'
    return (text.replace('#let practice(n)',definitions+read(root/'retrieval.typ')+'\n#let practice(n)')
        .replace('  why\n  v(17pt)','  why\n  transfer(n)\n  v(17pt)')
        .replace('#for (i,group) in sheets.chunks', '#index-routes()\n#for (i,group) in sheets.chunks')
        .replace('title("C++23 in practice",size:29pt)','title("Write modern C++",size:29pt)'))


def field(t):
    s=t.solution
    a,b=t.line.split('«'+t.token+'»')
    before,after=s.snippet().split(t.complete)
    code=before+a+'«»'+b+after
    rendered=[]
    paint=publish.atlas.cpp
    for line in code.splitlines():
        if '«»' not in line:
            rendered.append(paint(line))
            continue
        left,right=line.split('«»')
        # Python escapes # for verbose regexes; that escape is illegal in HTML patterns.
        pattern=publish.atlas.pattern(t.token).replace(r'\#','#')
        token=f'<input required autocomplete="off" autocapitalize="off" autocorrect="off" spellcheck="false" aria-label="Write the missing expression" placeholder="…" pattern="{h(pattern)}" style="--n:{max(3,len(t.token)+1)}">'
        rendered.append(paint(left)+token+paint(right))
    content='\n'.join(rendered)
    file=b64encode((s.program()+'\n').encode()).decode('ascii')
    download=f'<a download="{t.n:02}-third.cpp" href="data:text/plain;base64,{file}">Complete program ↓</a>'
    answer=f'''<details><summary>Reveal the line and rule</summary><pre class="answer">{h(t.excerpt())}</pre><p>{h(t.reason)}</p>{download}</details>'''
    return f'''<div class="transfer"><p class="goal">{h(t.goal)}</p>
    <div class="headers"><code>{h(s.includes)}</code></div><pre class="sample"><code>{content}</code></pre>
    <div class="output"><small>Target</small><pre>{h(s.output)}</pre></div>
    <div class="bar15"><span role="status"><b class="passed">✓ Match</b><b class="again">Check the spelling</b></span><a href="#s{t.n}">Original example ↗</a></div>{answer}</div>'''


def site(rows,sheets,drills,items):
    text=release.site(rows,sheets,drills)
    routes_html=[]
    articles=[]
    for title,ns in routes:
        links=[]
        for k,num in enumerate(ns):
            t=items[num-1]
            links.append(f'<a href="#try{num}"><code>{k+1:02}</code>{h(t.goal)}</a>')
            dest=f'try{ns[k+1]}' if k<5 else 'apply'
            articles.append(f'''<article id="try{num}" class="trial" tabindex="-1">
            <div class="over"><a href="#apply">{h(title)}</a><small>{k+1} / 6</small></div>
            <h1>{h(t.solution.title)}</h1>{field(t)}
            <nav class="next"><a href="#apply">All paths</a><a href="#{dest}">{'Next task' if k<5 else 'Pick another path'} →</a></nav></article>''')
            start=text.index(f'id="s{num}"')
            end=text.index('<nav class="next">',start)
            text=text[:end]+f'<a class="lab-strip" href="#try{num}">Try a third version <b>→</b></a>'+text[end:]
        routes_html.append(f'<section><h2>{h(title)}</h2>'+''.join(links)+'</section>')
    return (text.replace('</style>',read(root/'paths.css')+'</style>')
            .replace('<h1>Write the function</h1>', '<h1>Find by intent</h1><div class="route-menu">'+''.join(routes_html)+'</div><h1>Write the function</h1>')
            .replace('</body>','\n'.join(articles)+'</body>'))


if __name__=='__main__':
    rows=publish.examples()
    drills=exercises()
    sheets=syntax.sheets()
    items=tasks(rows)
    final='--final' in sys.argv
    if final:
        verify(items)
        verify_tests(drills)
    publish.publish(15,book(rows,drills,items),site(rows,sheets,drills,items),
                    rows+[d.run for d in drills],sheets,final)
    if final:
        add_tests(drills,15)
        package(items)
