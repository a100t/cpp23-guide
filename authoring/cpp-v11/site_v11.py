"""The writing edition is an offline book, scratchpad and downloadable compiler kit."""
from base64 import b64encode
from html import escape as h
from pathlib import Path
import json
import re
import sys

import book
from course import root, lessons, read, units, project_cases

v10=root.parent/'cpp-v10'
sys.path.insert(0,str(v10))
from web import fonts, listing, prose, cpp


def io(label, value):
    return f'<div class="io"><small>{label}</small><pre>{h(value)}</pre></div>'


def table(cases, file=False):
    parts=[]
    for data,want in cases:
        s = h(data) if data else '<i>File absent</i>' if data is None else '<i>Empty</i>'
        target = h(want) if want else '<i>No output</i>'
        parts.append(f'<tr><td><pre>{s}</pre></td><td><pre>{target}</pre></td></tr>')
    return ('<table><thead><tr><th>'+('data.txt' if file else 'Input')+'</th><th>Expected</th></tr></thead>'
            '<tbody>'+''.join(parts)+'</tbody></table>')


def task(r):
    n=r['n']
    number=r['id']
    next_link=f'#learn-{number+1:02}' if number<30 else '#project'
    prev_link=f'#learn-{number-1:02}' if number>1 else '#setup'
    next_name='Next lesson' if number<30 else 'Start Stockroom'
    sample,output=r['demo']
    example=listing(r['code'],f'examples/{n}.cpp')
    if sample:
        example+=io('data.txt' if number==25 else 'Input',sample)
    example+=io('Output',output)
    details=''.join(f'<div class="note"><pre>{cpp(fragment)}</pre><p>{prose(why)}</p></div>' for fragment,why in r['notes'])
    stage='From a blank file' if not r['starter'] else ('Write the statements' if number<=6 else 'Complete the program')
    return f'''<article class="lesson" id="lesson-{n}">
      <span class="route learn-route" id="learn-{n}" tabindex="-1"></span>
      <span class="route write-route" id="write-{n}" tabindex="-1"></span>
      <div class="intro"><div><a class="crumb" href="#lessons">{(number-1)//6+1:02} / {h(r['unit'])}</a>
      <h1>{h(r['title'])}</h1><code class="topic">{h(r['topic'])}</code></div>
      <svg class="art" aria-hidden="true" viewBox="0 0 234 104"><use href="#art{(number-1)//6%3}"/></svg></div>
      <nav class="tabs"><a class="learn-tab" href="#learn-{n}">1 · Learn</a><a class="write-tab" href="#write-{n}">2 · Write</a><small>Lesson {n} / 30</small></nav>
      <div class="learn pane">
       <div>{example}<a class="cmd" href="#setup">python check.py {n} --demo</a></div>
       <div><small>How to read it</small>{details}<div class="rule">{prose(r['rule'])}</div>
        <a class="button" href="#write-{n}">Try writing it →</a></div>
      </div>
      <div class="write pane">
        <div class="brief"><small>{stage}</small><h2>Your assignment</h2><p>{prose(r['task'])}</p>
         {table(r['checks'],number==25)}
         <details><summary>Give me a hint</summary><p>{prose(r['hint'])}</p></details>
        </div>
        <div class="draft"><form><div class="bar"><i></i><b>work/{n}.cpp</b><button type="reset">Reset draft</button></div>
          <textarea id="draft-{n}" aria-label="Your C++ source for lesson {n}" rows="{max(12,len(r['starter'].splitlines())+4)}" wrap="off" spellcheck="false" autocapitalize="off" autocomplete="off" autocorrect="off" placeholder="Start with #include …">{h(r['starter'])}</textarea></form>
          <p class="tip">Draft here or work in your editor. Copy your code to <code>work/{n}.cpp</code> in the kit and run this command in its top folder. Drafts last until reload.</p>
          <a class="cmd" href="#setup">python check.py {n}</a>
          <details class="solution"><summary>Compare a working solution</summary>
          {listing(r['solution'],f'solutions/{n}.cpp')}<p>{prose(r['reason'])}</p></details>
        </div>
        <div class="finish"><label><input id="done-{n}" type="checkbox"> I wrote it and checked the result</label>
          <a class="button" href="{next_link}">{next_name} →</a></div>
      </div>
      <nav class="bottom"><a href="{prev_link}">{'← Previous' if number>1 else '← Setup'}</a>
        <a href="#lessons">All lessons</a><a href="{next_link}">{next_name} →</a></nav>
    </article>'''


def decoding():
    tail=read(root/'project.typ').split('#top(40,')[1]
    pattern=r'^  \(("(?:\\.|[^"\\])*"),("(?:\\.|[^"\\])*"),("(?:\\.|[^"\\])*"),(\d+)\),$'
    pairs=re.findall(pattern,tail,re.M)
    assert len(pairs)==7
    result=[]
    for old,new,why,p in pairs:
        old,new,why=map(json.loads,(old,new,why))
        result.append(f'<section class="legacy"><small>When you see</small><pre>{cpp(old)}</pre>'
                      f'<small>Modern form</small><pre>{cpp(new)}</pre><p>{h(why)}</p>'
                      f'<a href="#learn-{int(p)-3:02}">Review lesson {int(p)-3:02} →</a></section>')
    return ''.join(result)


def website(rows):
    template=read(root/'site.html')
    art=read(v10/'template.html').split('<body>')[1].split('<header>')[0]
    groups=[]
    for i,unit in enumerate(units):
        items=''.join(f'''<a class="entry l{r['n']}" href="#learn-{r['n']}"><b>{r['n']}</b><span>{h(r['title'])}<code>{h(r['topic'])}</code></span></a>''' for r in rows[6*i:6*i+6])
        groups.append(f'<section><h2>{i+1:02} / {unit}</h2>{items}</section>')
    rules='\n'.join(f'body:has(#done-{n:02}:checked) .l{n:02}{{--done:var(--green);--symbol:"✓"}} body:has(#done-{n:02}:checked) .meter .l{n:02}{{counter-increment:solved}}' for n in range(1,31))
    meter=''.join(f'<i class="l{n:02}"></i>' for n in range(1,31))
    sources=''.join(f'<details><summary>{name}</summary>{listing(read(root/"stockroom"/name).strip(),name)}</details>' for name in ('stock.cpp','main.cpp','CMakeLists.txt'))
    zipped=b64encode(Path('cpp23-v11-examples.zip').read_bytes()).decode('ascii')
    style=read(v10/'style.css')
    theme=style[:style.index('.meter{')]+style[style.index('.editor{'):style.index('.socket{')]
    return (template.replace('@@FONTS@@',fonts()).replace('@@STYLE@@',theme+'\n'+read(root/'site.css')+'\n'+rules)
            .replace('@@ART@@',art).replace('@@KIT@@',zipped).replace('@@METER@@',meter)
            .replace('@@UNITS@@',''.join(groups)).replace('@@LESSONS@@','\n'.join(map(task,rows)))
            .replace('@@API@@',listing(read(root/'stockroom/stock.hpp').strip(),'stock.hpp'))
            .replace('@@DEMO@@',table([(read(root/'stockroom/demo.txt').strip(),'refused\n2\nbook 2\npen 2')]))
            .replace('@@TESTS@@',table(project_cases())).replace('@@FILES@@',sources)
            .replace('@@LEGACY@@',decoding()))


def export(rows):
    html=website(rows)
    for file in ('cpp23-v11.html','index.html'):
        Path(file).write_text(html,encoding='utf-8',newline='\n')


if __name__=='__main__':
    import course
    rows=lessons()
    data=course.kit(rows)
    course.verify(data)
    course.package(data)
    book.export(rows)
    export(rows)
