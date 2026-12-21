"""Render a portable, script-free practice site. Forms are isolated by activity."""
from base64 import b64encode
from html import escape as h
from pathlib import Path
from random import Random

from lessons import read, root, core
from workbench import cpp, prose

chapters = core.chapters[:5]+['Command-line tools']
modes = {'fill':'Fill the gap','predict':'Predict','review':'Check facts','study':'Walkthrough'}


def fonts():
    styles = []
    for package, family, weights in [('manrope','Manrope','200 800'),('jetbrains-mono','JetBrains','100 800')]:
        folder = Path('.venv/node_modules/@fontsource-variable')/package
        font = folder/'files'/f'{package}-latin-wght-normal.woff2'
        encoded = b64encode(font.read_bytes()).decode('ascii')
        styles.append('/*\n'+read(folder/'LICENSE').strip()+'\n*/')
        styles.append(f'@font-face{{font-family:{family};font-weight:{weights};font-display:swap;'
                      f'src:url(data:font/woff2;base64,{encoded}) format("woff2")}}')
    return '\n'.join(styles)


def order(n, mode):
    # Every six tasks use each answer position twice, with different distractor orders.
    positions=[0,1,2]*2
    random=Random(f'{mode}-{(n-1)//6}')
    random.shuffle(positions)
    items=[1,2]
    Random(f'{mode}-{n}').shuffle(items)
    items.insert(positions[(n-1)%6],0)
    return items


def trace(row):
    lines = ''.join(f'<li><span>{h(name)}</span><code>{h(value)}</code></li>'
                    for name,value in row['trace'])
    return f'<ol class="trace">{lines}</ol>'


def result(value, label='Output'):
    return f'<div class="result"><small>{label}</small><pre>{h(value)}</pre></div>'


def listing(program, label, *, options=None, highlight=None):
    lines=[]
    for line in program.splitlines():
        cls = 'mark' if highlight and highlight in line else ''
        if '«»' in line:
            left,right=line.split('«»')
            insert='<span class="socket" aria-live="polite"><span class="question">?</span>'
            for i, choice in enumerate(options):
                insert+=f'<span class="opt{i}">{h(choice) if choice!="~" else ""}</span>'
            markup=cpp(left)+insert+'</span>'+cpp(right)
            cls='patch'
        else:
            markup=cpp(line)
        lines.append(f'<span class="line {cls}">{markup}</span>')
    return (f'<div class="editor"><div class="bar"><i></i><b>{h(label)}</b><small>C++23</small></div>'
            '<pre class="source" tabindex="0" aria-label="C++ program"><code>'+ '\n'.join(lines)+'</code></pre></div>')


def next_step(row, mode):
    n = row['id']
    other = {'fill':'predict','predict':'review','review':'study','study':'fill'}[mode]
    return f'<a class="step" href="#{other}-{n}">{modes[other]} <span>→</span></a>'


def controls():
    return '<button class="reset" type="reset">↺ &nbsp; Reset</button>'


def deeper(row, changed=False):
    lead = ''
    if changed:
        lead = (f'<p>Compare the requested change with the original:</p>'
                f'<pre class="diff">− {h(row["old"])}\n+ {h(row["new"])}</pre>'
                f'<p>{prose(row["why"])}</p><small>Trace before the edit</small>')
    return (f'<details class="deeper"><summary>{"Compare the two versions" if changed else "Trace this program"}</summary>'
            f'{lead}{trace(row)}<p>{prose(row["insight"])}</p></details>')


def single(row, mode):
    n=row['id']
    fill=mode=='fill'
    if fill:
        choices=['Leave empty' if s=='~' else s for s in row['choices']]
        feedback=[row['solution'],*row['mistakes']]
        code=listing(row['gap'],'challenge.cpp',options=row['choices'])
        brief=row['goal']
        output=result(row['outcomes'][0],'Target message' if row['p']==53 else 'Target output')
        label='Choose a replacement'
    else:
        choices=[row['answer'],row['result'],row['alternative']]
        feedback=[row['notes'][-1][1], 'That would be the output after the one-line edit. '+row['why'],row['explanation']]
        code=listing(row['code'],'main.cpp')
        brief=row['question']
        output=''
        label='Choose the output'
    buttons=[]
    replies=[]
    for pos,i in enumerate(order(n,mode)):
        letter='ABC'[pos]
        buttons.append(f'''<label class="pick"><input type="radio" name="choice" value="{i}">
          <span class="key">{letter}</span><code>{h(choices[i])}</code><span class="symbol" aria-hidden="true"></span></label>''')
        title = 'Correct' if i==0 else ('Try another option' if fill else 'Check the trace')
        why = prose(feedback[i])
        outcome = ''
        if i:
            if fill:
                outcome = result(row['outcomes'][i],'GCC 14.2 · this choice')
            else:
                outcome = result(row['answer'],'Actual output')
        replies.append(f'''<section class="reply opt{i}"><h3>{'✓' if i==0 else '↳'} {title}</h3>
           <p>{why}</p>{outcome}{next_step(row,mode) if i==0 else ''}</section>''')
    return f'''<form class="task {mode}" aria-label="{modes[mode]}">
        <div class="prompt"><small>{label}</small><h2>{h(brief)}</h2>{output}</div>
        {code}
        <div class="respond"><fieldset><legend class="sr">{h(brief)}</legend>{''.join(buttons)}</fieldset>
        <div class="feedback" role="status">{''.join(replies)}</div>{deeper(row,fill and row['version']=='edit')}
        <div class="utilities">{controls()}<a href="#study-{n}">Explain the code ↗</a></div>
        </div></form>'''


def review(row):
    n=row['id']
    labels=[]
    for j, (claim, right, reason) in enumerate(row['claims']):
        truth='true' if right else 'false'
        labels.append(f'''<div class="fact {truth}"><label>
           <input type="checkbox" id="claim-{n}-{j}"><span>{h(claim)}</span></label>
           <div class="reason"><b>{truth.title()}.</b> {h(reason)}</div></div>''')
    return f'''<form class="task review" aria-label="Check facts">
        <div class="prompt"><small>Multiple answers possible</small><h2>Which statements hold for this program?</h2></div>
        {listing(row['code'],'main.cpp')}
        <div class="respond"><fieldset><legend class="sr">Select every true statement</legend>{''.join(labels)}</fieldset>
          <label class="grade"><input type="checkbox" id="grade-{n}"><span class="start">Check selections</span><span class="end">Hide explanations</span></label>
          <div role="status" class="verdict"><div class="pass"><b>✓ All three decisions are correct.</b>{next_step(row,'review')}</div>
          <div class="miss">Check the highlighted statements. Select all the true ones and leave the false ones clear.</div></div>
          {deeper(row)}<div class="utilities">{controls()}<a href="#study-{n}">Explain the code ↗</a></div>
        </div></form>'''


def study(row):
    n=row['id']
    steps=''.join(f'<div class="note"><pre>{h(s)}</pre><p>{prose(explanation)}</p></div>' for s,explanation in row['notes'])
    edit = 'Remove the marked line' if row['new']=='~' else row['new']
    return f'''<div class="study"><div class="compare"><small>Compare versions</small>
        <label class="toggle"><input type="checkbox" id="edit-{n}"><span>Original</span><span>Edited</span></label></div>
        <div class="study-grid"><div class="original">{listing(row['code'],'main.cpp',highlight=row['old'])}{result(row['answer'])}</div>
        <div class="edited">{listing(row['edited'],'edit.cpp',highlight=row['new'])}{result(row['result'])}</div>
        <section class="lesson-notes original"><small>Execution trace</small>{trace(row)}<p>{prose(row['insight'])}</p>
        <h2>Read the lines</h2>{steps}</section>
        <section class="lesson-notes edited"><small>What changed?</small><pre class="diff">− {h(row['old'])}\n+ {h(edit)}</pre>
        <p>{prose(row['why'])}</p>{result(row['answer'],'Original output')}{result(row['result'],'Edited output')}
        <p>Switch back to the original to trace its execution.</p></section></div></div>'''


def unit(row):
    n=row['id']
    chapter=(n-1)//6
    anchors=''.join(f'<span class="anchor {mode}-anchor" id="{mode}-{n}" tabindex="-1"></span>' for mode in modes)
    tabs=''.join(f'<a class="tab {mode}-tab" href="#{mode}-{n}">{name}</a>' for mode,name in modes.items())
    navigation=''.join(f'''<nav class="bottom {mode}-nav"><a href="#{mode}-{n-1 if n>1 else 36}">← Previous</a>
      <a class="topics-link" href="#topics">All topics</a><a class="next" href="#{mode}-{n+1 if n<36 else 1}">{'Next' if n<36 else 'Restart'} {('topic' if mode=='study' else 'quiz')} →</a></nav>''' for mode in modes)
    return f'''<article class="unit" id="unit-{n}">{anchors}
        <div class="intro"><div><a class="crumb" href="#topics">{chapter+1:02} &nbsp; / &nbsp; {h(chapters[chapter])}</a>
          <h1>{h(row['title'])}</h1></div><svg class="art" viewBox="0 0 234 104" aria-hidden="true"><use href="#art{chapter%3}"/></svg></div>
        <div class="tools"><nav class="tabs" aria-label="Choose activity">{tabs}</nav><small>Topic {n:02} / 36</small></div>
        {single(row,'fill')}{single(row,'predict')}{review(row)}{study(row)}{navigation}</article>'''


def progress(row):
    n=row['id']
    review_selector=f'body:has(#grade-{n}:checked)'
    for i, (_,truth,_) in enumerate(row['claims']):
        state=':checked' if truth else ':not(:checked)'
        review_selector+=f':has(#claim-{n}-{i}{state})'
    rules=[]
    for mode in ('fill','predict','review'):
        selector=review_selector if mode=='review' else f'body:has(#unit-{n} .{mode} input[value="0"]:checked)'
        rules.append(f'{selector} .done-{mode}-{n}'+'{--completed:1;--ink-dot:var(--green)}')
        rules.append(f'{selector} .score-{mode}-{n}'+'{counter-increment:solved}')
    return '\n'.join(rules)


def website(rows):
    solutions={int(p):s for p,s in (line.split('|',1) for line in read(root/'solutions.txt').splitlines())}
    groups=[]
    bars=[]
    for j,title in enumerate(chapters):
        entries=[]
        ticks=[]
        for row in rows[6*j:6*j+6]:
            n=row['id']
            row['solution']=solutions[row['p']]
            dots=[]
            for mode in ('fill','predict','review'):
                ticks.append(f'<i class="score-{mode}-{n} done-{mode}-{n}"></i>')
                dots.append(f'<a href="#{mode}-{n}" class="dot done-{mode}-{n}" title="{modes[mode]}" aria-label="{modes[mode]}: {h(row["title"])}">{mode[0].upper()}</a>')
            entries.append(f'''<div class="index-row"><a class="subject" href="#study-{n}"><b>{h(row['title'])}</b><code>{h(row['term'])}</code></a>{''.join(dots)}</div>''')
        groups.append(f'<section><h2>{j+1:02} / {h(title)}</h2>{"".join(entries)}</section>')
        bars.append('<div>'+''.join(ticks)+'</div>')
    return (read(root/'template.html').replace('@@FONTS@@',fonts()).replace('@@CSS@@',read(root/'style.css'))
            .replace('@@STATE@@','\n'.join(map(progress,rows))).replace('@@UNITS@@','\n'.join(map(unit,rows)))
            .replace('@@GROUPS@@','\n'.join(groups)).replace('@@BARS@@',''.join(bars)))


def export_site(rows):
    html = website(rows)
    for path in (Path('index.html'),Path('cpp23-v10.html')):
        path.write_text(html,encoding='utf-8',newline='\n')


if __name__=='__main__':
    from lessons import exercises, verify
    rows=exercises()
    verify(rows)
    export_site(rows)
