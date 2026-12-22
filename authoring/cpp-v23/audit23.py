"""Verify the reader's copy, including every accepted and rejected C++ spelling."""
from pathlib import Path
import sys
from zipfile import ZipFile

import pymupdf as pdf
import generic
import audit21
from audit20 import audit18, audit19, check17, content, flat, lines, panels, paths, read


def pages(guide,tasks,index,edits):
    name=f'cpp23-v{guide.edition}'
    assert read(Path(name+'.typ'))==generic.book(guide,tasks,index,edits)
    doc=pdf.open(name+'.pdf')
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

    route=[(4+6*(ch-1),label) for _,area in paths for ch,label in area]
    assert links[1][2:-5]==[index.words,index.start,guide.first_table,guide.last_page+1,2,3,
                             *[p for p,_ in route],*range(guide.first_table,guide.last_page+1)]
    for j,(_,label) in enumerate(route,8):
        assert label in flat(doc[0].get_text(clip=doc[0].get_links()[j]['from'])),label
    for half in range(2):
        start=4+6*guide.split*half
        end=min(guide.first_table,start+6*guide.split)
        assert links[2+half][2:2+end-start]==list(range(start,end))
        assert doc.get_toc()[1+half][1]==f'Examples {start-3:02}–{end-4:02}'
    for p,(_,_,items) in enumerate(guide.tables,guide.first_table):
        assert links[p][2:2+len(items)]==[n+3 for n,*_ in items],p
        assert list(map(flat,panels(doc[p-1])[:len(items)]))==[flat(cell[2]) for cell in items],p

    changes={e.n:e for e in edits}
    rejects={n:(bad,fix,note) for n,_,bad,fix,_,note in generic.diagnostics(guide)}
    assert len(changes)==len(edits) and len(rejects)==6
    for row in guide.rows:
        pg=doc[row.page-1]
        headers,decls,body=row.fields
        expected=[s for s in (decls,body) if s]+['OUTPUT\n'+row.answer]+[s for s,_ in row.notes]
        if row.num==62:
            expected.insert(0,'SCORES.TXT\n'+content.fixture.strip())
        if row.num in changes:
            e=changes[row.num]
            expected.extend([e.before,e.after,'NOW\n'+e.output])
            assert e.why.replace('`','') in flat(pg.get_text()),row.num
        if row.num in rejects:
            bad,fix,note=rejects[row.num]
            expected.extend([bad,fix])
            assert note.replace('`','') in flat(pg.get_text()),row.num
        visible=panels(pg)
        assert list(map(lines,visible[:-2]))==list(map(lines,expected)),(row.num,visible)
        assert flat(headers) in flat(pg.get_text()),row.num
        assert row.related+3 in links[row.page] and guide.rows[row.related-1].title in flat(visible[-1]),row.num
        assert links[row.page][-11:-5]==list(range(4+6*row.group,10+6*row.group)),row.num

    check17.check_zip(guide)
    audit18.pages(guide,tasks,doc,links)
    audit19.pages(guide,index,doc,links)
    with ZipFile(name+'-examples.zip') as z:
        assert len(set(z.namelist()))==len(z.namelist())
        assert all(Path(p).suffix in {'.cpp','.md','.txt'} for p in z.namelist())
        assert sum(p.endswith('.cpp') for p in z.namelist())==len(guide.rows)+len(edits)+3*len(tasks)
        for e in edits:
            row=guide.rows[e.n-1]
            old=z.read(f'{name}/{row.filename}').decode().splitlines()
            src=z.read(f'{name}/edits/{e.filename}').decode()
            assert src==e.program+'\n'
            assert [(a.strip(),b.strip()) for a,b in zip(old,src.splitlines(),strict=True) if a!=b]==[(e.before,e.after)]
            assert z.read(f'{name}/edits/{e.n:02}.txt').decode()==e.output+'\n'
    doc.close()
    print(f'{total} pages, {sum(map(len,links.values()))} links, {len(edits)} comparisons and {len(rejects)} repairs verified')


def site(guide,tasks,index,edits):
    def extra(tab):
        audit18.site(tab,tasks)
        audit19.site(tab,guide,index)
        audit21.experiments(tab,edits)
        for n,_,bad,repair,_,note in generic.diagnostics(guide):
            panel=tab.locator(f'#t{n:02} .diagnostic')
            assert panel.locator('pre:visible').all_inner_texts()==[bad],n
            panel.locator('summary').click()
            assert panel.locator('pre:visible').all_inner_texts()==[bad,repair],n
            assert panel.locator('p').inner_text()==note.replace('`',''),n
        for width in [320,360,390,820,1280]:
            tab.set_viewport_size({'width':width,'height':850})
            assert tab.evaluate('document.documentElement.scrollWidth<=innerWidth'),width
            assert tab.locator('.diagnostic pre').evaluate_all('els=>els.every(el=>el.scrollWidth<=el.clientWidth+1)'),width
        print(f'{3*len(tasks)} exercise downloads and all correction reveals checked')
    check17.check_web(guide,generic.website(guide,tasks,index,edits),extra)


def verify(data):
    if '--site' not in sys.argv:
        pages(*data)
    if '--book' not in sys.argv:
        site(*data)


if __name__=='__main__':
    data=generic.load()
    with generic.layout():
        verify(data)
