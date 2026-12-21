"""Validate prompts, answer keys, actual downloads and case-by-case feedback."""
from base64 import b64decode
from pathlib import Path
import sys
from zipfile import ZipFile

import release18
import practice
import check17
from audit import lines, panels


def pages(guide, tasks, doc, links):
    hub=guide.last_page+1
    assert hub in links[1]
    assert links[hub][2:2+len(tasks)]==list(range(hub+1,hub+1+len(tasks)))
    for ex in tasks:
        task=hub+ex.number
        answer=task+len(tasks)
        assert all(task in links[r.page] for r in guide.rows if r.group==ex.number-1)
        assert {answer,hub,ex.topic+3}<=set(links[task]) and task in links[answer]
        steps=panels(doc[task-1])
        assert lines(steps[0])==lines(ex.starter),task
        if ex.probe:
            assert lines(steps[1])==lines(ex.probe),task
        assert [lines(x) for x in panels(doc[answer-1])[:3]]==list(map(lines,[ex.solution,ex.good,ex.bad])),answer
        for page,columns in [(task,2),(answer,3)]:
            text=''.join(doc[page-1].get_text().split())
            for case in ex.tests:
                assert ''.join(''.join(case[:columns]).split()) in text,(page,case)
    with ZipFile(f'cpp23-v{guide.edition}-examples.zip') as z:
        for ex in tasks:
            for variant in ('work','answer','miss'):
                name=f'cpp23-v{guide.edition}/practice/{ex.key}/{variant}.cpp'
                assert z.read(name).decode()==ex.program(variant),name
    print('All chapter exercises, answers, edits, case tables and ZIP files verified')


def site(tab,tasks):
    tab.locator('header').get_by_text('Write',exact=True).click()
    assert tab.locator('.problem:visible').count()==len(tasks)
    tab.locator('.problem').first.click()
    for ex in tasks:
        pg=tab.locator('#write'+ex.key)
        assert pg.is_visible() and not pg.locator('.solution pre').first.is_visible()
        assert pg.locator('.question pre').first.inner_text()==ex.starter
        assert pg.locator('.checks > table td').all_inner_texts()==[s for c in ex.tests for s in c[:2]]
        pg.locator('.hint summary').click()
        assert pg.locator('.hint p').is_visible()
        pg.locator('.solution summary').click()
        assert pg.locator('.solution pre').all_inner_texts()==[ex.solution,ex.good,ex.bad]
        assert pg.locator('.solution td').all_inner_texts()==[s for c in ex.tests for s in c]
        assert pg.locator('.solution .differs').count()==sum(want!=bad for _,want,bad in ex.tests)
        for variant in ('work','answer','miss'):
            url=pg.locator(f'[download="{ex.key}-{variant}.cpp"]').get_attribute('href')
            assert b64decode(url.split(',',1)[1]).decode()==ex.program(variant)
        assert tab.evaluate('document.documentElement.scrollWidth<=innerWidth'),ex.key
        pg.locator('.neighbors a').last.click()
    assert tab.locator('#write').is_visible()
    tab.locator('a[href="#write07"].problem').click()
    with tab.expect_download() as info:
        tab.locator('#write07 [download="07-work.cpp"]').click()
    assert info.value.path().read_text(encoding='utf-8')==tasks[6].program('work')
    print('All practice pages, solution reveals, 42 embedded C++ files and offline starter download passed')


if __name__=='__main__':
    guide=practice.catalogue()
    guide.edition=18
    tasks=practice.exercises(guide)
    if '--site' not in sys.argv:
        doc,links=check17.check_book(guide,release18.book(guide,tasks),1+2*len(tasks))
        check17.check_zip(guide)
        pages(guide,tasks,doc,links)
    if '--book' not in sys.argv:
        check17.check_web(guide,release18.website(guide,tasks),lambda t:site(t,tasks))
