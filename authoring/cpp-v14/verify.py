from base64 import b64decode
from pathlib import Path
from zipfile import ZipFile
import sys

import release
from apply import exercises, syntax, read, publish, root
sys.path.insert(0,str(root.parent/'cpp-v13'))
import quality


def check_extra(edition, drills, book, links):
    assert 45 in links[1] and set(range(46,58))<=set(links[45])
    with ZipFile(f'cpp23-v{edition}-examples.zip') as z:
        for d in drills:
            r=d.run
            pg=book[d.p-1]
            assert {45,d.destination+2}<=set(links[d.p]),d.p
            panels=quality.blocks(pg)
            assert quality.lines(panels[0])==quality.lines(r.snippet()),d.p
            assert quality.flat(panels[1])==quality.flat('OUTPUT '+r.output),d.p
            assert quality.flat(panels[3])==quality.flat('OUTPUT '+r.changed),d.p
            before,after=panels[2].replace('−\n','−').replace('+\n','+').splitlines()
            assert before[1:].lstrip()==r.old and after[1:].lstrip()==(r.new or 'Remove this line.'),d.p
            compact=lambda s: ''.join(s.split())
            for test in d.tests:
                assert compact(''.join(test)) in compact(pg.get_text()),(r.n,test)
            for kind in ('work','answer'):
                assert z.read(f'cpp23-v{edition}/{r.n}/{kind}.cpp').decode()==d.test_program(kind)+'\n'
    print('12 extra solutions, edits, 48 result pairs and both source downloads checked')


def check_web(tab,drills):
    tab.locator('.mast a[href="#apply"]').click()
    assert tab.locator('.brief-card:visible').count()==12
    tab.locator('.brief-card').first.click()
    for d in drills:
        panel=tab.locator(f'#d{d.run.n}')
        assert panel.is_visible() and not panel.locator('.version:visible').count()
        assert panel.locator('table:visible tbody tr').count()==4
        panel.locator('.solution > summary').click()
        for edited in (False,True):
            if edited: panel.locator('.switch').click()
            assert panel.locator('.version:visible .sample').inner_text()==d.run.snippet(edited)
            assert panel.locator('.version:visible .output pre').inner_text()==(d.run.changed if edited else d.run.output)
        assert panel.locator('.solution tbody td').all_inner_texts()==[x for case in d.tests for x in case]
        for kind in ('work','answer'):
            link=panel.locator(f'a[download="{d.run.n}-{kind}.cpp"]')
            assert b64decode(link.get_attribute('href').split(',',1)[1]).decode()==d.test_program(kind)+'\n'
        assert tab.evaluate('document.documentElement.scrollWidth<=innerWidth')
        panel.locator('.next a').last.click()
    tab.set_viewport_size({'width':360,'height':820})
    tab.locator('.brief-card').nth(6).click()
    assert tab.evaluate('document.documentElement.scrollWidth<=innerWidth')
    with tab.expect_download() as download:
        tab.locator('#d43 a[download="43-work.cpp"]').click()
    assert download.value.path().read_text(encoding='utf-8')==drills[6].test_program('work')+'\n'
    print('All 12 offline exercises, local downloads, answer reveals and edit switches passed')


if __name__=='__main__':
    rows=publish.examples()
    sheets=syntax.sheets()
    drills=exercises()
    all_rows=rows+[d.run for d in drills]
    if '--site' not in sys.argv:
        assert read(Path('cpp23-v14.typ'))==release.book(rows,drills)
        book,links=quality.inspect_book(14,all_rows,sheets,57)
        quality.inspect_zip(14,all_rows,sheets)
        check_extra(14,drills,book,links)
    if '--book' not in sys.argv:
        assert read(Path('index.html'))==release.site(rows,sheets,drills)
        quality.inspect_web(14,all_rows,sheets,lambda tab: check_web(tab,drills))
