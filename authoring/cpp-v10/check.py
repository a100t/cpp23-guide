"""Validate release files and interaction paths. Run after build.py --final."""
from pathlib import Path
import os
import re
import sys
from zipfile import ZipFile

import pymupdf as pdf
from playwright.sync_api import sync_playwright

from build import source, project_rows, pitfalls
from lessons import exercises, verify, actual, read, manual9, project, root
from web import website


def flat(text):
    return ' '.join(text.split())


def lines(text):
    return '\n'.join(s.rstrip() for s in text.splitlines() if s.strip())


def output(value):
    return 'OUTPUT '+flat(value.replace('\n',' ↵ '))


def panels(pg):
    return [d['rect'] for d in pg.get_drawings() if d['fill'] and d['rect'].height>10
            and abs(d['rect'].width-296)<.1]


def pdf_check(rows):
    assert read(Path('cpp23-v10.typ')) == source(rows)
    d=pdf.open('cpp23-v10.pdf')
    assert len(d)==64 and [p for _,_,p in d.get_toc()]==list(range(2,65))
    links={}
    targets={}
    for p,pg in enumerate(d,1):
        assert pg.rect.width==332
        for block in pg.get_text('dict',clip=pdf.INFINITE_RECT())['blocks']:
            for line in block.get('lines',[]):
                for s in line['spans']:
                    x,y,u,v=s['bbox']
                    assert 14<=x<u<=318 and 2<y<v<pg.rect.height-3 and '\ufffd' not in s['text'], (p,s)
        pg.get_pixmap(matrix=pdf.Matrix(.75,.75))
        links[p]=pg.get_links()
        for link in links[p]:
            assert link['kind']==pdf.LINK_GOTO and link['from'] in pg.rect and 0<=link['page']<64,p
        targets[p]={l['page']+1 for l in links[p]}
        if p>1:
            compare=45+(p-3)//6 if 3<=p<=32 else 52 if 53<=p<=58 else 45
            assert [l['page']+1 for l in links[p][-5:]]==[2,50,compare,39,p+1 if p<64 else 2],p
            assert pg.get_text().endswith(f'{p:02} / 64\n'),p
    assert {3,9,15,21,27,33,39,40,41,42,43,45,50,52,59}<=targets[2]
    assert set(range(3,21))<=targets[43] and set(range(21,39))<=targets[44]
    assert {*range(53,59),*range(33,39)}<=targets[52]
    for r in rows + project_rows():
        p=r['p']
        pg=d[p-1]
        boxes=[pg.get_text('text',clip=b).rstrip('\n') for b in panels(pg)]
        assert len(boxes)==(10 if 'edited' in r else 8), (p,boxes)
        assert lines(boxes[0])==lines(r['code']),p
        assert boxes[2:5]==[part for part,_ in r['notes']],p
        for i,(label,state) in enumerate(r['trace']):
            assert flat(boxes[i+5])==flat(f'{i+1} {label} {state}'),(p,i,boxes[i+5],label,state)
        assert r['related'] in targets[p] and p in targets[p]
        if 'edited' in r:
            assert flat(boxes[1])==output(r['answer']) and flat(boxes[9])==output(r['result']),p
            before,after=boxes[8].replace('−\n','−').replace('+\n','+').splitlines()
            assert before[1:].lstrip()==r['old'] and after[1:].lstrip()==('Remove that line.' if r['new']=='~' else r['new']),p
            assert 59+(r['id']-1)//6 in targets[p], p
        else:
            assert 52 in targets[p] and flat(boxes[1])==flat(r['answer']),p
    for i,(p,term,goal,wrong,right,effect,_) in enumerate(pitfalls(rows)):
        n=59+i//6
        pg=d[n-1]
        section=panels(pg)[2*(i%6):2*(i%6)+2]
        assert p in targets[n] and flat(goal) in flat(pg.get_text())
        assert flat(pg.get_text('text',clip=section[0]))==flat(wrong+' → '+effect),(p,wrong,effect)
        assert flat(pg.get_text('text',clip=section[1]))==flat(right),(p,right)
        colors=[span['color'] for b in pg.get_text('dict',clip=section[0])['blocks'] for line in b['lines'] for span in line['spans']]
        assert 0x142436 not in colors,(p,'dark text on dark panel')
    for i,(word,page) in enumerate(manual9.lookup()):
        n=50+i//36
        entry=links[n][2+i%36]
        assert entry['page']+1==page and word in d[n-1].get_text('text',clip=entry['from']),word
    print('64 pages, 42 traces, 126 excerpts, 36 pitfall pairs and',sum(map(len,links.values())),'links verified')


def zip_check(rows):
    with ZipFile('cpp23-v10-examples.zip') as z:
        assert z.testzip() is None
        base='cpp23-v10-examples/'
        for row in rows:
            folder=base+f"p{row['p']:03}/"
            results=z.read(folder+'results.txt').decode()
            for filename,program in [('main',row['code']),('edit',row['edited'])]:
                assert z.read(folder+filename+'.cpp').decode()==program+'\n'
            for token,outcome,stem in zip(row['choices'],row['outcomes'],['0-solution','1-alternative','2-alternative'],strict=True):
                name=folder+'choices/'+stem+'.cpp'+('.txt' if outcome=='Compile error' else '')
                assert z.read(name).decode()==actual(row,token)+'\n' and outcome in results,name
        for step,folder in [(0,'timebox'),(3,'solution')]:
            for name,text in project.sources(step).items():
                if name!='README.md':
                    assert z.read(base+folder+'/'+name).decode()==text
    print('72 programs, 108 choices and both Timebox versions match their verified inputs')


def browser_check(rows):
    html=read(Path('cpp23-v10.html'))
    assert html==read(Path('index.html'))==website(rows)
    assert not re.search(r'<script\b|\son\w+=|\.pdf|<link\b|\bsrc=',html,re.I)
    with sync_playwright() as pw:
        browser=pw.chromium.launch(channel=os.getenv('BROWSER_CHANNEL') or None)
        tab=browser.new_page(viewport={'width':1280,'height':900},java_script_enabled=False,offline=True)
        path=Path('index.html').resolve().as_uri()
        tab.goto(path+'#review-32',timeout=60000)
        assert tab.locator('#unit-32 .review').is_visible()
        assert tab.evaluate('Array.from(document.links).every(a => a.hash && document.getElementById(a.hash.slice(1)))')
        # Execute only in Playwright's test world. The page has no scripts.
        for r in rows:
            tab.evaluate(read(root/'interactions.js'),r)
        tab.locator('header .catalog').click()
        assert tab.locator('.subject:visible').count()==36
        assert tab.evaluate('Array.from(document.querySelectorAll(".meter i")).every(el=>getComputedStyle(el).counterIncrement!=="none")')
        tab.locator('.theme').click()
        tab.locator('.directory a[href="#fill-1"]').click()
        tab.locator('#unit-1 .fill .reset').click()
        assert tab.locator('#unit-1 .fill .reply:visible').count()==0
        assert tab.evaluate('getComputedStyle(document.querySelector(".score-fill-1")).counterIncrement')=='none'
        for width in [320,390,820,1360]:
            tab.set_viewport_size({'width':width,'height':820})
            for anchor in ['#fill-1','#predict-8','#review-28','#study-31','#topics']:
                tab.evaluate('id=>document.querySelector(`a[href="${id}"]`).click()',anchor)
                assert tab.evaluate('document.documentElement.scrollWidth <= innerWidth'),(width,anchor)
        browser.close()
    print('108 quizzes, all choices, 288 checkbox combinations, deep links, reset, progress and responsive layout passed offline')


if __name__=='__main__':
    rows=exercises()
    verify(rows)
    if '--web' not in sys.argv:
        pdf_check(rows)
        zip_check(rows)
    if '--book' not in sys.argv:
        browser_check(rows)
