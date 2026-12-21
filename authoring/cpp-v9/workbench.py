"""Compile the checked sources into a single, script-free HTML practice site."""
from html import escape as esc
import re
from pygments import highlight
from pygments.lexers import CppLexer
from pygments.formatters import HtmlFormatter
from core import chapters, read, root

lexer = CppLexer(stripnl=False, ensurenl=False)
formatter = HtmlFormatter(nowrap=True)


def cpp(code):
    return highlight(code,lexer,formatter).rstrip('\n')


def prose(text):
    return ''.join(f'<code>{esc(s)}</code>' if i%2 else esc(s)
                   for i,s in enumerate(text.split('`')))


def exercises(rows):
    items = []
    for r, raw in zip(rows,read(root/'exercises.txt').splitlines(),strict=True):
        p, version, fragment, goal, hint, feedback = raw.split('|')
        assert int(p) == r['p'] and version in ('main','edit')
        before, answer, after = re.split('[«»]',fragment)
        token = before + answer + after
        source = r['code' if version=='main' else 'edited']
        assert source.count(token)==1, (p,token)
        marked = source.replace(token,before+'«»'+after)
        assert marked.replace('«»',answer)==source
        items.append(dict(marked=marked,answer=answer,goal=goal,hint=hint,feedback=feedback,
                          output=r['answer' if version=='main' else 'result']))
    return items


def snippet(code, focus=None, gap=None):
    out = []
    for line in code.split('\n'):
        highlight_line = focus and focus in line
        if '«»' in line:
            a,b=line.split('«»')
            body=cpp(a)+gap+cpp(b)
            style='blank'
        else:
            body = cpp(line)
            style = 'changed' if highlight_line else ''
        out.append(f'<span class="line {style}">{body}</span>')
    return '<pre class="src" tabindex="0"><code>'+'\n'.join(out)+'</code></pre>'


def result(text,label='Output'):
    return f'<div class="result"><small>{esc(label)}</small><pre>{esc(text)}</pre></div>'


def pill(group, id_, text, first=False):
    return f'<label><input type="radio" name="{group}" value="{id_}" {"checked" if first else ""}><span>{text}</span></label>'


def render_lesson(r, x):
    p = r['p']
    num = p-2
    chapter = (p-3)//6
    project = 'edited' not in r
    filename = r['term'] if project else f'example_{num:02}.cpp'
    modes = pill(f'mode{p}','complete','Complete', True)
    if not project:
        modes += pill(f'mode{p}','predict','Predict')
    modes += pill(f'mode{p}','read','Explore')
    pattern = re.sub(r'([.\\^$*+?{}\[\]()|])',r'\\\1',x['answer'])
    gap = f'''<input type="text" class="gap" id="gap{p}" aria-label="Complete this line" aria-describedby="task{p}" required autocomplete="off" spellcheck="false" autocapitalize="none" autocorrect="off" placeholder="?" pattern="{esc(pattern)}" style="--chars:{max(3,len(x['answer'])+1)}">'''
    notes = ''.join(f'<div class="note"><pre>{cpp(piece)}</pre><p>{prose(text)}</p></div>' for piece,text in r['notes'])
    editor = f'<div class="editor"><div class="file"><i>++</i>{esc(filename)}<small>C++23</small></div>'
    tag = 'Example' if project else 'Target output'
    complete = f'''<div class="workspace complete">
      <div class="brief"><small class="eyebrow">Your task</small><h2 id="task{p}">{esc(x['goal'])}</h2>{result(x['output'],tag)}</div>
      {editor}{snippet(x['marked'],gap=gap)}<div class="editorfoot"><label for="gap{p}">Fill the gap ↗</label><button type="reset">Reset</button></div></div>
      <div class="assist">
        <div class="feedback" role="status"><div class="matched"><b>✓ Correct</b><p>{esc(x['feedback'])}</p></div>
        <span class="waiting">Type the missing C++ in the highlighted line.</span>
        <span class="retry">Not quite. Check the spelling or open a hint.</span></div>
        <details><summary>Hint</summary><p>{esc(x['hint'])}</p></details>
        <details><summary>Show solution</summary><p>Enter <code>{esc(x['answer'])}</code></p><p>{esc(x['feedback'])}</p></details>
      </div></div>'''
    original = snippet(r['code'],r.get('old'))
    predict = change = ''
    if not project:
        options = [(r['answer'],'right'), (r['result'],'other'), ('Does not compile','error')]
        priority = (num*7 + len(r['title'])) % 3
        options = options[priority:] + options[:priority]
        answers = ''.join(f'<label><input type="radio" name="answer{p}" value="{key}"><pre>{esc(value)}</pre></label>' for value,key in options)
        predict = f'''<div class="workspace predict"><div class="brief"><small class="eyebrow">Trace the program</small><h2>What does it print?</h2></div>
        {editor}{original}</div><div class="assist"><div class="answers">{answers}</div>
        <div role="status" class="explain"><b class="right">✓ Correct</b><b class="other">That’s the edited version.</b><b class="error">This program compiles.</b>
        <pre>{esc(r['answer'])}</pre><p>{prose(r['notes'][-1][1])}</p></div></div></div>'''
        change = f'''<div class="switch">{pill(f'rev{p}','base','Original',True)}{pill(f'rev{p}','edit','Edited')}</div>
          <div class="edited">{snippet(r['edited'],r['new'])}{result(r['result'])}</div>'''
    read_mode = f'''<div class="workspace read">{editor}{change}<div class="base">{original}{result(r['answer'],'Trace' if project else 'Output')}</div></div>
      <div class="excerpts"><small class="eyebrow">{'Follow the file' if project else 'Read the lines'}</small>
      <div class="base">{notes}</div><div class="edited"><h2>What changed?</h2><p>{prose(r['why'])}</p></div></div></div>'''
    previous, following = (p-1 if p>3 else 38),(p+1 if p<38 else 3)
    return f'''<article id="s{p}" class="lesson" tabindex="-1">
    <div class="intro"><div><a class="crumb" href="#topics">{chapter+1:02} / {esc(chapters[chapter])}</a>
    <h1>{esc(r['title'])}</h1><div class="topic">{esc(r['term'])}</div></div>
    <svg aria-hidden="true" class="art" viewBox="0 0 220 110"><use href="#art{chapter%3}"/></svg></div>
    <div class="tools"><div class="modes" role="group" aria-label="Activity">{modes}</div><small>{num:02} / 36</small></div>
    <form autocomplete="off"><button type="submit" disabled hidden></button>{complete}{predict}{read_mode}</form>
    <nav class="bottom"><a href="#s{previous}">← Back</a><a href="#s{r['related']}">Related ↗</a><a class="advance" href="#s{following}">{'Next' if p<38 else 'Restart'} →</a></nav></article>'''


def build(rows):
    articles, rules, groups, ticks = [], [], [], []
    for r,x in zip(rows,exercises(rows),strict=True):
        p=r['p']
        if (p-3)%6==0:
            groups.append([])
        articles.append(render_lesson(r,x))
        groups[-1].append(f'<a class="pick p{p}" href="#s{p}"><b>{p-2:02}</b><span>{esc(r["title"])}<small>{esc(r["term"])}</small></span></a>')
        rules.append(f'body:has(#gap{p}:valid) .p{p}{{--solved:var(--green);--tick:"✓"}} body:has(#gap{p}:valid) .meter .p{p}{{counter-increment:solved}}')
        ticks.append(f'<i class="p{p}"></i>')
    directory = ''.join(f'<section><h2>{j+1:02} · {esc(chapters[j])}</h2>{"".join(group)}</section>' for j,group in enumerate(groups))
    return (read(root/'reader.html').replace('@@RULES@@','\n'.join(rules)).replace('@@TICKS@@',''.join(ticks))
            .replace('@@DIRECTORY@@',directory).replace('@@LESSONS@@','\n'.join(articles)))
