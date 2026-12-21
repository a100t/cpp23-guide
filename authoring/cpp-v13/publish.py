"""Build the idiom layer while preserving the original syntax cards and recall targets."""
from html import escape as h
import json
from pathlib import Path
import subprocess
import sys

from idioms import archive, examples, read, root, separator, syntax, verify, v12
import atlas


def decisions():
    tables=[]
    for item in read(root/'choose.txt').strip().removeprefix('@@ ').split('\n@@ '):
        head,*entries=item.splitlines()
        title,brief=head.split(separator)
        rows=[]
        for line in entries:
            n,task,form,rule=line.split(separator)
            assert 1<=int(n)<=36 and len(form)<=42,form
            rows.append((int(n)+2,task,form,rule))
        assert len(rows)==8
        tables.append((title,brief,rows))
    assert len(tables)==6
    return tables


def q(s):
    return json.dumps(s,ensure_ascii=False)


def literal(row):
    return '('+', '.join(literal(x) if isinstance(x,(tuple,list)) else q(x) for x in row)+')'


def source(rows,edition=13,extra='',count=44):
    assert len(rows)==36
    base=read(Path('cpp23-v12.typ'))
    runs=[]
    for r in rows:
        fields=[q(r.title),q(r.includes),q(r.snippet()),q(r.output),f'[{r.rule}]',
                q(r.old),q(r.new),q(r.changed),f'[{r.why}]']
        runs.append('  ('+', '.join(fields)+'),')
    data='#let runs = (\n'+'\n'.join(runs)+'\n)\n#let choices = '+literal(decisions())+'\n'
    menu='''#grid(columns:(1fr,1fr),column-gutter:6pt,row-gutter:4pt,
  ..choices.enumerate().map(((i,t))=>go(39+i,block(width:100%,fill:soft.at(calc.rem(i,4)),radius:4pt,inset:6pt,
    grid(columns:(1fr,auto),align:horizon,text(size:11.6pt,weight:690,t.first()),digits(str(39+i),size:11.6pt,col:teal))))))'''
    for old,new in [
        ('Syntax · Edition 12',f'Modern idioms · Edition {edition}'),('Edition 12',f'Edition {edition}'),
        ('#let page-count = 38',f'#let page-count = {count}'),
        ('(54pt,68pt,52pt,1fr,auto)','(43pt,55pt,53pt,48pt,1fr,auto)'),
        ('button(2,"Symbols"),button(if p==1 {38}', 'button(2,"Symbols"),button(39,"Choose"),button(if p==1 {page-count}'),
        ('p==38 {1}', 'p==page-count {1}'),('pad(p)+" / 38"','pad(p)+" / "+str(page-count)'),
        ('#flag(teal)#h(6pt)#caps("C++23  /  Edition',data+read(root/'guide.typ')+'\n#flag(teal)#h(6pt)#caps("C++23  /  Edition'),
        ('title("Syntax index",size:32pt)', 'title("Modern C++ idioms",size:29pt)'),
        ('#for (i,group) in sheets.chunks', '#v(9pt)\n'+menu+'\n#for (i,group) in sheets.chunks'),
        ('  if headers!="" {','  practice(p - 3)\n  if headers!="" {'),
        ('#context assert(counter(page).final().first()==page-count)', read(root/'choices.typ')+'\n'+extra+'\n#context assert(counter(page).final().first()==page-count)'),
    ]:
        assert old in base,old
        base=base.replace(old,new)
    return base.rstrip()+'\n'


def prose(text):
    return ''.join(f'<code>{h(x)}</code>' if i%2 else h(x) for i,x in enumerate(text.split('`')))


def case(r):
    versions=[]
    for i,kind in enumerate(('base','edit')):
        output=r.changed if i else r.output
        rule=r.why if i else r.rule
        tokens=r.new if i else r.old
        code=[]
        for line in r.snippet(i).splitlines():
            painted=atlas.cpp(line)
            code.append(f'<mark>{painted}</mark>' if tokens in line else painted)
        versions.append(f'''<div class="version {kind}"><pre class="sample"><code>{chr(10).join(code)}</code></pre>
<div class="output"><small>Output</small><pre>{h(output)}</pre></div>
<p>{prose(rule)}</p><details><summary>Complete program</summary><pre class="full"><code>{atlas.cpp(r.program(i))}</code></pre></details></div>''')
    return f'''<div class="idiom"><div class="case-head"><h3>{h(r.title)}</h3>
<label class="switch"><input type="checkbox" aria-label="Switch to edited code"><span>Original</span><span>One edit</span></label></div>
<div class="headers"><code>{h(r.includes)}</code></div>{''.join(versions)}</div>'''


def website(rows,sheets):
    assert len(sheets)==len(rows)==36
    template=read(v12/'shell.html')
    groups=[]
    rules=[]
    content=[]
    for j,name in enumerate(syntax.groups):
        links=[]
        for s in sheets[6*j:6*j+6]:
            links.append(f'<a class="jump j{s.n}" href="#s{s.n}"><span>{h(s.title)}</span><code>{h(s.symbol)}</code></a>')
            rules.append(f'body:has(#s{s.n}:target) .j{s.n}{{background:var(--wash);color:var(--accent)}}')
            markup=atlas.render(s)
            content.append(markup.replace('</h1>', '</h1>'+case(rows[s.n-1])+'<h2 class="forms-title">Syntax · five forms</h2>'))
        groups.append(f'<section><h2>{j+1:02} / {h(name)}</h2>'+''.join(links)+'</section>')
    chooser=[]
    for title,brief,entries in decisions():
        options=''.join(f'<a class="choice" href="#s{p-2}"><b>{h(task)} ↗</b><code>{h(form)}</code><span>{h(why)}</span></a>' for p,task,form,why in entries)
        chooser.append(f'<section><h3>{h(title)}</h3><p>{h(brief)}</p>{options}</section>')
    menu='<div id="choose" tabindex="-1"><h1>Choose a spelling</h1><div class="choices">'+''.join(chooser)+'</div></div>'
    shortcuts=[('&',1),('T* const',2),('decltype',3),('::',5),('auto& [ ]',6),('(*fn)',8),('->*',9),('[&]',10),('T&&',12),(': init',14),('= delete',15),('const &&',16),('<=>',18),('typename',21),('requires',22),('...',24),('|',28),('{:04}',36)]
    signs=''.join(f'<a href="#s{n}">{h(value)}</a>' for value,n in shortcuts)
    for old,new in [
        ('C++23 / Syntax','Modern C++23 idioms'),('<span>Syntax</span>','<span>Idioms</span>'),
        ('<span>Read</span></label>', '<span>Use</span></label><label><input type="radio" name="mode" id="forms"><span>Forms</span></label>'),
        ('<nav><a href="#topics">','<nav><a href="#choose">Choose</a><a href="#topics">'),
        ('All 180','All forms'), ('@@INDEX@@',''.join(groups)),('@@SYMBOLS@@',signs),
        ('@@SHEETS@@','\n'.join(content)),('</main></div>', '</main></div>'+menu),
        ('@@FONTS@@',atlas.fonts()),('@@CSS@@',read(v12/'syntax.css')+read(root/'idioms.css')),('@@SELECTED@@','\n'.join(rules)),
    ]:
        assert old in template,old
        template=template.replace(old,new)
    return '\n'.join(line.rstrip() for line in template.splitlines())+'\n'


def publish(edition,text,html,rows,sheets,final):
    target=Path(f'cpp23-v{edition}.typ')
    target.write_text(text,encoding='utf-8',newline='\n')
    subprocess.run(['typst','compile','--diagnostic-format','short',target],check=True)
    target.with_suffix('.html').write_text(html,encoding='utf-8',newline='\n')
    if final:
        verify(rows)
        archive(rows,sheets,edition)
        Path('index.html').write_text(html,encoding='utf-8',newline='\n')


if __name__=='__main__':
    rows=examples()
    sheets=syntax.sheets()
    publish(13,source(rows),website(rows,sheets),rows,sheets,'--final' in sys.argv)
