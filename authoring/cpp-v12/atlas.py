"""Generate the reference and recall views without client-side code."""
from html import escape as h
from pathlib import Path
import re
import sys

from syntax import read, root, groups

v10=root.parent/'cpp-v10'
original_path=sys.path.copy()
try:
    sys.path.insert(0,str(v10))
    from web import fonts, cpp
finally:
    sys.path[:]=original_path


def pattern(token):
    # Keep punctuation tokens intact; permit layout changes between tokens.
    alternatives={'const auto&':'auto const&','const int*':'int const*',
                  'int* const':'int *const','const int* const':'int const* const',
                  'typename T':'class T','const File&':'File const&',
                  'const Base&':'Base const&','const auto& [k, v]':'auto const& [k, v]'}
    def spelling(s):
        if s.startswith('{') and (':' in s or '}' in s[:-1]):
            # Format strings contain significant whitespace.
            return re.escape(s)
        tokens=re.findall(r'\w+|::|&&|\.\.\.|->|<=>|\+=|\[\[|\]\]|\S',s)
        result=''
        for i,t in enumerate(tokens):
            if i:
                result+=r'\s+' if tokens[i-1][-1].isalnum() and t[0].isalnum() else r'\s*'
            result+=re.sub(r'([\\.^$*+?{}\[\]()|])',r'\\\1',t)
        return result
    options=[spelling(token)]
    if token in alternatives:
        options.append(spelling(alternatives[token]))
    return r'\s*(?:'+'|'.join(options)+r')\s*'


def drill(c,n,idx):
    identifier=f'{n}-{idx}'
    attrs=f'id="gap-{identifier}" aria-label="Missing syntax {n}.{idx}" aria-describedby="hint-{identifier}"'
    size=max(3,len(c.answer)+1)
    field=f'<input {attrs} required autocomplete="off" autocapitalize="off" autocorrect="off" spellcheck="false" placeholder="…" size="{size}" style="--n:{size}" pattern="{h(pattern(c.answer))}">'
    # Pygments removes final newlines on fragments. A gap may start its own line.
    before=cpp(c.before)+'\n'*(len(c.before)-len(c.before.rstrip('\n')))
    return f'''<div class="form">
      <pre class="example"><code>{cpp(c.code)}</code></pre>
      <pre class="challenge"><code>{before}{field}{cpp(c.after)}</code></pre>
      <div class="caption"><label id="hint-{identifier}" for="gap-{identifier}">{h(c.gloss)}</label>
        <span class="status" role="status"><span class="yes">✓ Match</span><span class="no">Try again</span></span></div>
      <details><summary>Reveal spelling</summary><pre><code>{h(c.answer)}</code></pre></details></div>'''


def render(sheet):
    n=sheet.n
    headers=' '.join(f'&lt;{s}&gt;' for s in sheet.headers)
    def context(code):
        return f'<pre class="given"><code>{cpp(code)}</code></pre>' if code else ''
    return f'''<article id="s{n}" class="sheet" tabindex="-1">
      <div class="over"><a href="#topics">{h(sheet.group)}</a><small>{n:02} / 36</small></div>
      <h1>{h(sheet.title)}</h1><div class="headers"><code>{headers}</code></div>
      <form autocomplete="off"><button type="submit" hidden disabled></button>
        <div class="actions"><span>Write the missing syntax</span><strong>✓ 5 / 5</strong><button type="reset">Reset</button></div>
        {context(sheet.context)}
        {''.join(drill(c,n,j) for j,c in enumerate(sheet.cards,1))}
        {context(sheet.end)}
      </form>
      <nav class="next"><a href="#s{n-1 if n>1 else 36}">← Previous</a><a href="#topics">All topics</a><a href="#s{n+1 if n<36 else 1}">Next →</a></nav>
    </article>'''


def website(data):
    sections=[]
    for i,group in enumerate(groups):
        links=[]
        for s in data[i*6:i*6+6]:
            links.append(f'<a class="jump j{s.n}" href="#s{s.n}"><span>{h(s.title)}</span><code>{h(s.symbol)}</code></a>')
        sections.append(f'<section><h2>{i+1:02} / {h(group)}</h2>{"".join(links)}</section>')
    selected='\n'.join(f'body:has(#s{s.n}:target) .j{s.n}{{background:var(--wash);color:var(--accent)}}' for s in data)
    marks=[('&',1),('T* const',2),('decltype',3),('::',5),('auto& [ ]',6),('(*fn)',8),('->*',9),
           ('[&]',10),('T&&',12),(': init',14),('= delete',15),('const &&',16),('<=>',18),
           ('<T*>',20),('typename',21),('requires',22),('...',24),('|',28),('{:04}',36)]
    shortcuts=''.join(f'<a href="#s{n}">{h(token)}</a>' for token,n in marks)
    html = (read(root/'shell.html').replace('@@FONTS@@',fonts()).replace('@@CSS@@',read(root/'syntax.css'))
            .replace('@@SELECTED@@',selected).replace('@@SYMBOLS@@',shortcuts)
            .replace('@@INDEX@@',''.join(sections)).replace('@@SHEETS@@','\n'.join(map(render,data))))
    return re.sub(r'(?m)^[ \t]+$', '', html)


def export(data):
    site=website(data)
    for path in (Path('index.html'),Path('cpp23-v12.html')):
        path.write_text(site,encoding='utf-8',newline='\n')
