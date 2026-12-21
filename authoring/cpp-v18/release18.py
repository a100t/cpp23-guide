"""Generate the writing layer from the same records as the executable tests."""
from html import escape as h
import practice
from practice import root, read, catalogue, content
import render


def book(guide, exercises):
    entries=[]
    for ex in exercises:
        fields = [render.encode(ex.title), str(ex.topic),
                  render.encode('  '.join('<'+s+'>' for s in ex.headers)), f'[{ex.goal}]',
                  *[render.encode(x) for x in (ex.starter,ex.solution,ex.probe,ex.tests,ex.good,ex.bad)],
                  f'[{ex.hint}]', f'[{ex.why}]']
        entries.append('  (' + ', '.join(fields)+'),')
    data = '#let practice = (\n' + '\n'.join(entries) + '\n)\n'
    return render.transform(render.book(guide), [
        ('#let total=first-table+boards.len() - 1', data + '''#let practice-page=first-table+boards.len()
#let answers-page=practice-page+1+practice.len()
#let total=answers-page+practice.len() - 1'''),
        ('#v(15pt)\n#for (j,pair)', '''#v(6pt)
#chip(practice-page,"Write · one exercise per chapter")
#v(15pt)
#for (j,pair)'''),
        ('  chip(related+3,', '''  chip(practice-page+1+group(n),"Write · "+practice.at(group(n)).first(),i:i)
  v(6pt)
  chip(related+3,'''),
        ('columns:(1fr,19pt)', 'columns:(1fr,24pt)'),
        ('#context assert(counter(page).final().first()==total)', read(root/'pages.typ')+'\n#context assert(counter(page).final().first()==total)'),
    ])


def table(ex, compare=False):
    rows=[]
    for expr,want,miss in ex.tests:
        cls='differs' if want!=miss else 'agrees'
        extra=f'<td class="{cls}">{h(miss)}</td>' if compare else ''
        rows.append(f'<tr><td>{h(expr)}</td><td>{h(want)}</td>{extra}</tr>')
    return ('<table><thead><tr><th>Call</th><th>Expected</th>'+('<th>Near miss</th>' if compare else '')
            +'</tr></thead><tbody>'+''.join(rows)+'</tbody></table>')


def writing(guide, ex):
    code=lambda s:f'<pre class="listing"><code>{render.cpp(s)}</code></pre>'
    title=guide.groups[ex.number-1][0]
    links={v:render.download(f'{ex.key}-{v}.cpp',ex.program(v),label)
           for v,label in [('work','Starter + tests'),('answer','Solution'),('miss','Near miss')]}
    probe=f'<small>Test helper</small>{code(ex.probe)}' if ex.probe else ''
    next_id=f'#write{ex.number+1:02}' if ex.number<len(guide.groups) else '#write'
    return f'''<article class="exercise unit{(ex.number-1)%4}" id="write{ex.key}" tabindex="-1">
    <div class="over"><a href="#write">Write · {h(title)}</a><span>{ex.key} / {len(guide.groups)}</span></div>
    <h1>{h(ex.title)}</h1><p class="brief">{render.prose(ex.goal)}</p>
    <div class="panes"><div class="question"><div class="headers"><code>{h('  '.join('<'+x+'>' for x in ex.headers))}</code></div>
    {code(ex.starter)}{probe}<div class="files">{links['work']}<a href="{render.link(ex.topic)}">Worked example ↗</a></div>
    <p class="instructions">Replace the <code>#error</code> line in the starter. A silent exit with status zero passes all four checks.</p></div>
    <div class="checks"><small>Required behavior</small>{table(ex)}
    <details class="hint"><summary>Hint</summary><p>{render.prose(ex.hint)}</p></details>
    <details class="solution"><summary>Solution and counterexample</summary>
    {code(ex.solution)}<h3>One change</h3><small>Replace</small>{code(ex.good)}<small>With</small>{code(ex.bad)}
    {table(ex,True)}<p>{render.prose(ex.why)}</p><div class="files">{links['answer']}{links['miss']}</div>
    </details></div></div>
    <nav class="neighbors"><a href="#write">All exercises</a><a href="{next_id}">{'Next exercise' if next_id!='#write' else 'Finish'} →</a></nav></article>'''


def website(guide,exercises):
    links=[]
    for ex in exercises:
        title=guide.groups[ex.number-1][0]
        links.append(f'<a class="problem unit{(ex.number-1)%4}" href="#write{ex.key}"><small>{ex.key} / {h(title)}</small><h3>{h(ex.title)} →</h3>{render.prose(ex.goal)}</a>')
    hub=f'''<div id="write" tabindex="-1"><small>14 exercises · 56 checks</small><h1>Write the function</h1>
      <p>Each starter is a standalone C++23 file. Try your own implementation, then compare it with a solution and a plausible mistake.</p>
      <div class="grid">{''.join(links)}</div></div>'''
    page=render.transform(render.website(guide),[
        ('</style>',read(root/'practice.css')+'</style>'),
        ('<a href="#all">All code</a>','<a href="#write">Write</a><a href="#all">All code</a>'),
        ('<div id="all"', hub+'\n'+'\n'.join(writing(guide,e) for e in exercises)+'\n<div id="all"'),
    ])
    prefix,*topics=page.split('<article class="topic ')
    assert len(topics)==len(guide.rows)
    result=[prefix]
    for r,topic in zip(guide.rows,topics,strict=True):
        ex=exercises[r.group]
        jump=f'<a class="exercise-link" href="#write{ex.key}">Write · {h(ex.title)} <span>→</span></a>'
        result.append('<article class="topic '+topic.replace('<a class="related"',jump+'\n    <a class="related"'))
    return ''.join(result)


def export(guide,exercises,typ,html):
    content.compile_all(guide.rows)
    practice.verify(exercises)
    render.export(guide,typ,html)
    practice.package(guide,exercises)


if __name__=='__main__':
    guide=catalogue()
    guide.edition=18
    tasks=practice.exercises(guide)
    export(guide,tasks,book(guide,tasks),website(guide,tasks))
