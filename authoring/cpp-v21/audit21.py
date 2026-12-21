"""Audit sparse experiments and compare each link and panel to a checked translation unit."""
from base64 import b64decode
from pathlib import Path
import sys
from zipfile import ZipFile

import checked
import audit20
from audit20 import audit18, audit19, check17, release20, paths


def pages(guide,tasks,index,edits):
    audit20.pages(guide,tasks,index,edits)
    folder=f'cpp23-v{guide.edition}'
    with ZipFile(folder+'-examples.zip') as z:
        assert all(Path(p).suffix in {'.cpp','.md','.txt'} for p in z.namelist())
        assert sum(p.endswith('.cpp') for p in z.namelist())==len(guide.rows)+len(edits)+3*len(tasks)
        for e in edits:
            row=guide.rows[e.n-1]
            old=z.read(f'{folder}/{row.filename}').decode().splitlines()
            new=z.read(f'{folder}/edits/{e.filename}').decode().splitlines()
            assert [(a.strip(),b.strip()) for a,b in zip(old,new,strict=True) if a!=b]==[(e.before,e.after)]


def experiments(tab,edits):
    tab.locator('header .brand').click()
    for j,(name,chapters) in enumerate(paths):
        tab.locator(f'#topics a[href="#area{j}"]').click()
        area=tab.locator(f'#area{j}:target')
        assert area.locator('h2').first.inner_text()==name
        assert area.locator('.jump').evaluate_all('ls=>ls.map(a=>a.hash)')==[
            f'#t{n:02}' for ch,_ in chapters for n in range(6*ch-5,6*ch+1)]
    tab.locator('header a[href="#all"]').click()
    assert tab.locator('.experiment:visible').count()==len(edits)
    for e in edits:
        box=tab.locator(f'#t{e.n:02} .experiment')
        assert box.locator('.compare pre').all_inner_texts()==[e.before,e.after],e.n
        assert not box.locator('.result').is_visible(),e.n
        box.locator('summary').click()
        assert box.locator('.result pre').inner_text()==e.output,e.n
        assert box.locator('p').inner_text()==e.why.replace('`',''),e.n
        link=box.locator(f'[download="{e.filename}"]')
        assert b64decode(link.get_attribute('href').split(',',1)[1]).decode()==e.program+'\n',e.n
        if e.n==28:
            with tab.expect_download() as info:
                link.click()
            assert info.value.path().read_text(encoding='utf-8')==e.program+'\n'
    for width in (320,360,390,820,1280):
        tab.set_viewport_size({'width':width,'height':850})
        assert tab.evaluate('document.documentElement.scrollWidth<=innerWidth'),width
        assert tab.locator('.compare pre').evaluate_all('els=>els.every(el=>el.scrollWidth<=el.clientWidth+1)'),width
    print(f'{len(edits)} one-line experiments verified, including outputs and source downloads')


def site(guide,tasks,index,edits):
    def extra(tab):
        audit18.site(tab,tasks)
        audit19.site(tab,guide,index)
        experiments(tab,edits)
    check17.check_web(guide,release20.website(guide,tasks,index,edits),extra)


def verify(data):
    if '--site' not in sys.argv:
        pages(*data)
    if '--book' not in sys.argv:
        site(*data)


if __name__=='__main__':
    verify(checked.load())
