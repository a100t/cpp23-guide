from base64 import b64decode
from pathlib import Path
from zipfile import ZipFile
import sys

import publish15
from tasks import tasks, routes, exercises, root, publish, syntax, read
sys.path.insert(0,str(root.parent/'cpp-v14'))
from verify import quality, check_extra, check_web


def verify_paths(doc,links,items,edition=15):
    assert set(range(58,64))<=set(links[1])
    with ZipFile(f'cpp23-v{edition}-examples.zip') as z:
        for t in items:
            p=t.n+2
            assert t.key in links[p] and p in links[t.key],(p,t.key)
            assert quality.flat(t.excerpt(True)) in quality.flat(doc[p-1].get_text()),t.n
            folder=f'cpp23-v{edition}/{t.n:02}/'
            complete=z.read(folder+'third.cpp').decode()
            starter=z.read(folder+'prompt.cpp').decode().split('\n',1)[1]
            assert complete==t.solution.program()+'\n'==starter.replace('___',t.token),t.n
        for i,(title,indices) in enumerate(routes):
            answers=quality.blocks(doc[57+i])
            assert len(answers)==12,(i,answers)
            for j,num in enumerate(indices):
                t=items[num-1]
                assert quality.lines(answers[2*j])==quality.lines(t.excerpt()),(num,answers[2*j],t.excerpt())
                assert quality.flat(answers[2*j+1])==quality.flat('OUTPUT '+t.solution.output),num
    print('36 answer routes, program completions and matching targets verified')


def check_trials(tab,items):
    tab.locator('.mast a[href="#apply"]').click()
    assert tab.locator('.route-menu a').count()==36
    for t in items:
        tab.locator(f'.route-menu a[href="#try{t.n}"]').click()
        panel=tab.locator(f'#try{t.n}')
        field=panel.locator('input')
        field.fill('wrong!')
        assert panel.locator('.again').is_visible(),t.n
        field.fill(t.token)
        assert panel.locator('.passed').is_visible(),t.n
        actual=panel.locator('.sample').evaluate('''pre=>{const c=pre.cloneNode(true);
            c.querySelector('input').replaceWith(document.createTextNode(pre.querySelector('input').value));return c.textContent}''')
        assert actual==t.solution.snippet(), (t.n,actual)
        panel.locator('summary').click()
        assert panel.locator('.answer').text_content()==t.excerpt(),t.n
        href=panel.locator('[download]').get_attribute('href')
        assert b64decode(href.split(',',1)[1]).decode()==t.solution.program()+'\n'
        assert tab.evaluate('document.documentElement.scrollWidth<=innerWidth'),t.n
        panel.locator('.next a').first.click()
    print('36 transfer exercises verified in the offline browser')


if __name__=='__main__':
    rows=publish.examples()
    drills=exercises()
    items=tasks(rows)
    sheets=syntax.sheets()
    all_rows=rows+[d.run for d in drills]
    if '--site' not in sys.argv:
        assert read(Path('cpp23-v15.typ'))==publish15.book(rows,drills,items)
        book, links=quality.inspect_book(15,all_rows,sheets,63)
        quality.inspect_zip(15,all_rows,sheets)
        check_extra(15,drills,book,links)
        verify_paths(book,links,items)
    if '--book' not in sys.argv:
        assert read(Path('index.html'))==publish15.site(rows,sheets,drills,items)
        quality.inspect_web(15,all_rows,sheets,lambda tab: (check_web(tab,drills),check_trials(tab,items)))
