"""Compare rendered experiments, linked source downloads and the archive to the executed edits."""
from base64 import b64decode
import sys
from pathlib import Path
from zipfile import ZipFile
import pymupdf as pdf

import release20
from edition import load, paths, read, content
import audit19
from audit19 import audit18, check17, flat, lines, panels


def reference(guide,tasks,index,edits):
    prefix=f'cpp23-v{guide.edition}'
    assert read(Path(prefix+'.typ'))==release20.book(guide,tasks,index,edits)
    doc=pdf.open(prefix+'.pdf')
    total=index.start+index.size-1
    assert len(doc)==total and [p for _,_,p in doc.get_toc()]==list(range(1,total+1))
    links={}
    for p,pg in enumerate(doc,1):
        assert pg.rect.width==332
        pg.get_pixmap(matrix=pdf.Matrix(.8,.8))
        for block in pg.get_text('dict',clip=pdf.INFINITE_RECT())['blocks']:
            for line in block.get('lines',[]):
                for span in line['spans']:
                    x,y,u,v=span['bbox']
                    assert 14<=x<u<=318 and 2<y<v<pg.rect.height-3 and '\ufffd' not in span['text'],(p,span)
        regions=pg.get_links()
        assert all(a['kind']==1 and a['from'] in pg.rect and 0<=a['page']<total for a in regions),p
        dest=links[p]=[a['page']+1 for a in regions]
        half=3 if 4+6*guide.split<=p<guide.first_table else 2
        assert dest[-5:]==[1,half,guide.first_table,p-1 or total,p%total+1],(p,dest)
        if 4<=p<guide.first_table:
            row=guide.rows[p-4]
            headers,decls,body=row.fields
            expected=[s for s in (decls,body) if s]+['OUTPUT\n'+row.answer]+[s for s,_ in row.notes]
            if row.num==62:
                expected.insert(0,'SCORES.TXT\n'+content.fixture.strip())
            visible=panels(pg)
            assert list(map(lines,visible[:len(expected)]))==list(map(lines,expected)),(p,visible)
            assert flat(headers) in flat(pg.get_text()),(p,headers)
            assert row.related+3 in dest and guide.rows[row.related-1].title in flat(visible[-1]),p
            assert dest[-11:-5]==list(range(4+6*row.group,10+6*row.group)),p
        if guide.first_table<=p<=guide.last_page:
            items=guide.tables[p-guide.first_table][2]
            assert dest[2:12]==[n+3 for n,*_ in items],p
            assert [flat(s) for s in panels(pg)[:10]]==[flat(entry[2]) for entry in items],p
    chapters=[(4+(ch-1)*6,label) for _,section in paths for ch,label in section]
    assert links[1][2:-5]==[index.words,index.start,guide.first_table,guide.last_page+1,2,3,
                             *[p for p,_ in chapters],*range(guide.first_table,guide.last_page+1)]
    for j,(p,label) in enumerate(chapters,8):
        assert label in flat(doc[0].get_text(clip=doc[0].get_links()[j]['from'])),label
    for half in range(2):
        start=4+6*guide.split*half
        end=min(guide.first_table,start+6*guide.split)
        assert links[2+half][2:2+end-start]==list(range(start,end))
    print(f'{total} pages, {sum(map(len,links.values()))} link regions, source panels, chapter map and tables verified')
    return doc,links


def pages(guide,tasks,index,edits):
    doc,links=reference(guide,tasks,index,edits)
    check17.check_zip(guide)
    audit18.pages(guide,tasks,doc,links)
    audit19.pages(guide,index,doc,links)
    assert f'{len(tasks)} exercises' in doc[guide.last_page].get_text()
    name=f'cpp23-v{guide.edition}'
    with ZipFile(name+'-examples.zip') as archive:
        assert len(set(archive.namelist()))==len(archive.namelist())
        for e in edits:
            page=doc[e.n+2]
            expected=[e.before,e.after,'NOW\n'+e.output]
            assert list(map(lines,panels(page)[-5:-2]))==expected,e.n
            assert e.why.replace('`','') in flat(page.get_text()),e.n
            src=archive.read(f'{name}/edits/{e.filename}').decode()
            assert src==e.program+'\n' and e.after in src,e.n
            assert archive.read(f'{name}/edits/{e.n:02}.txt').decode()==e.output+'\n',e.n
    doc.close()
    print(f'PDF changes and source archive matched all {len(edits)} edited programs')


def experiments(tab,edits):
    assert tab.locator('.experiment').count()==len(edits)
    tab.locator('header .brand').click()
    for j,(name,chapters) in enumerate(paths):
        tab.locator(f'#topics a[href="#area{j}"]').click()
        area=tab.locator(f'#area{j}:target')
        assert area.locator('h2').first.inner_text()==name
        assert area.locator('.jump').evaluate_all('ls=>ls.map(a=>a.hash)')==[
            f'#t{n:02}' for ch,_ in chapters for n in range(6*ch-5,6*ch+1)]
    tab.locator('.jump[href="#t85"]').click()
    for e in edits:
        topic=tab.locator(f'#t{e.n:02}:target')
        box=topic.locator('.experiment')
        assert box.is_visible() and not box.locator('.result').is_visible(),e.n
        assert box.locator('.compare pre').all_inner_texts()==[e.before,e.after],e.n
        box.locator('summary').click()
        assert box.locator('.result pre').inner_text()==e.output,e.n
        assert box.locator('p').inner_text()==e.why.replace('`',''),e.n
        link=box.locator(f'[download="{e.filename}"]')
        data=link.get_attribute('href').split(',',1)[1]
        assert b64decode(data).decode()==e.program+'\n',e.n
        if e.n==92:
            with tab.expect_download() as info:
                link.click()
            assert info.value.path().read_text(encoding='utf-8')==e.program+'\n'
        topic.locator('.neighbors a').last.click()
    assert tab.locator('#choose:target').is_visible()
    for width in (320,360,390,820,1280):
        tab.set_viewport_size({'width':width,'height':850})
        for target in ['#all','#write15','#write16','#table9']:
            tab.evaluate('id=>document.querySelector(`a[href="${id}"]`).click()',target)
            assert tab.locator(target+':target').is_visible(),target
            assert tab.evaluate('document.documentElement.scrollWidth<=innerWidth'),(width,target)
            if target=='#all':
                assert tab.locator('.experiment .result:visible').count()==len(edits)
                assert tab.locator('.compare pre').evaluate_all('els=>els.every(el=>el.scrollWidth<=el.clientWidth+1)'),width
    print('All edited programs, reveals, offline download and small-screen layouts verified')


def site(guide,tasks,index,edits):
    def extra(tab):
        audit18.site(tab,tasks)
        audit19.site(tab,guide,index)
        experiments(tab,edits)
    check17.check_web(guide,release20.website(guide,tasks,index,edits),extra)


if __name__=='__main__':
    data=load()
    if '--site' not in sys.argv:
        pages(*data)
    if '--book' not in sys.argv:
        site(*data)
