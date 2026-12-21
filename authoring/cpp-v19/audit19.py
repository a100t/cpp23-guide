"""Check the visible index entries and their round trips to the tested examples."""
import sys

import lookup
import audit18
import check17
from audit import flat, lines, panels


def destinations(guide,index):
    terms=[(s.casefold(),n) for _,group in index.groups for s,n in group]
    assert terms==sorted(terms) and len({s for s,_ in terms})==index.terms
    assert {n for _,n in terms}=={r.num for r in guide.rows}
    for row,(word,sign) in zip(guide.rows,index.destinations,strict=True):
        assert any(n==row.num for _,n in index.groups[word][1]),row.num
        matches=[i for i,(_,_,group) in enumerate(index.signs) if any(n==row.num for n,_,_ in group)]
        assert sign in matches if matches else sign is None,row.num
        yield row,word,sign


def pages(guide,index,doc,links):
    assert {index.start,index.words}<=set(links[1])
    for row,word,sign in destinations(guide,index):
        assert links[row.page][4:6]==[index.words+word,index.start+(sign or 0)],row.num

    def check(p,entries,tabs,other):
        pg=doc[p-1]
        expected=entries+tabs+[other]
        assert links[p][2:-5]==[n for n,_ in expected],p
        for link,(_,text) in zip(pg.get_links()[2:-5],expected,strict=True):
            visible=flat(pg.get_text(clip=link['from']))
            assert visible==text,(p,visible,text)

    signs=[(index.start+i,tag) for i,(_,tag,_) in enumerate(index.signs)]
    words=[(index.words+i,title) for i,(title,_) in enumerate(index.groups)]
    for i,(title,_,group) in enumerate(index.signs):
        p=index.start+i
        assert title in flat(doc[p-1].get_text()),p
        assert list(map(lines,panels(doc[p-1])[:len(group)]))==[code for _,code,_ in group],p
        entries=[]
        for n,code,note in group:
            row=guide.rows[n-1]
            assert code in row.program,(p,code)
            entries.append((row.page,f'{code} {note.replace("`", "")} {row.title} {row.page:02} ↗'))
        check(p,entries,signs,(index.words,f'A–Z lookup {index.words}'))
    for i,(_,group) in enumerate(index.groups):
        entries=[(n+3,f'{word} {n+3:02}') for word,n in group]
        check(index.words+i,entries,words,(index.start,f'Syntax decoder {index.start}'))
    print(f'PDF: {len(signs)} decoder pages, {index.terms} terms, tabs and topic shortcuts matched')


def site(tab,guide,index):
    def links(selector):
        return tab.locator(selector).evaluate_all('items=>items.map(a=>[a.hash,a.innerText])')

    tab.locator('header a[href="#lookup"]').click()
    assert links('#lookup .shortcuts a')==[
        *[[f'#words{i}',name] for i,(name,_) in enumerate(index.groups)],['#symbols','Decode symbols ↗']]
    for i,(_,group) in enumerate(index.groups):
        tab.locator(f'#lookup a[href="#words{i}"]').click()
        assert tab.locator(f'#words{i}:target').is_visible()
        rows=tab.locator(f'#words{i} .all-terms a').evaluate_all('''items=>items.map(a=>
            [a.hash,a.querySelector('span').innerText,a.querySelector('small').innerText])''')
        assert rows==[[f'#t{n:02}',word,f'{n:02}'] for word,n in group],i
    tab.locator('#lookup a[href="#symbols"]').click()
    assert links('#symbols .shortcuts a')==[
        *[[f'#sign{i}',tag] for i,(_,tag,_) in enumerate(index.signs)],['#lookup','A–Z lookup ↗']]
    for i,(title,_,group) in enumerate(index.signs):
        tab.locator(f'#symbols a[href="#sign{i}"]').click()
        assert tab.locator(f'#sign{i}:target h2').inner_text()==title
        cards=tab.locator(f'#sign{i} .examples a').evaluate_all('''items=>items.map(a=>
            [a.hash,...Array.from(a.children,c=>c.innerText)])''')
        assert cards==[[f'#t{n:02}',code,note.replace('`',''),guide.rows[n-1].title+' ↗']
                       for n,code,note in group],i
    tab.locator('#symbols a[href="#lookup"]').click()
    assert tab.locator('#lookup:target').is_visible()
    shortcuts=tab.locator('.topic').evaluate_all('''items=>items.map(t=>
        [t.id,...Array.from(t.querySelectorAll('.lookup-pair a'),a=>a.hash)])''')
    assert shortcuts==[[f't{r.num:02}',f'#words{word}',f'#sign{sign}' if sign is not None else '#symbols']
                       for r,word,sign in destinations(guide,index)]

    for width in (320,360,390,820,1280):
        tab.set_viewport_size({'width':width,'height':850})
        for area,selector in (('#lookup','.all-terms a'),('#symbols','.examples a')):
            tab.locator('header .brand').click()
            tab.locator(f'.quick-index a[href="{area}"]').click()
            assert tab.locator(area+':target').is_visible()
            assert tab.evaluate('document.documentElement.scrollWidth<=innerWidth'),(width,area)
            assert tab.locator(area+' '+selector).evaluate_all('''links=>links.every(a=>{
                const rect=a.getBoundingClientRect();
                return rect.width>0 && rect.left>=0 && rect.right<=innerWidth &&
                    a.scrollWidth<=a.clientWidth+1 && a.getClientRects().length===1;
            })'''),(width,selector)
            anchor=tab.locator(f'{area} {selector}[href="#t42"]').first
            anchor.click()
            assert tab.locator('#t42:target').is_visible()
            back=tab.locator('#t42 .lookup-index' if area=='#lookup' else '#t42 .code-key')
            target=back.get_attribute('href')
            back.click()
            assert tab.locator(target+':target').is_visible() and anchor.is_visible(),(width,target)
    print('Offline A–Z and decoder text, links, topic round trips and widths 320–1280 passed')


def verify(guide,tasks,index,typ,html):
    if '--site' not in sys.argv:
        doc,links=check17.check_book(guide,typ,1+2*len(tasks)+index.size)
        check17.check_zip(guide)
        audit18.pages(guide,tasks,doc,links)
        pages(guide,index,doc,links)
        doc.close()
    if '--book' not in sys.argv:
        def extra(tab):
            audit18.site(tab,tasks)
            site(tab,guide,index)
        check17.check_web(guide,html,extra)


if __name__=='__main__':
    guide=lookup.catalogue()
    tasks=lookup.exercises(guide)
    index=lookup.make_index(guide,tasks)
    assert index.terms==192 and len(index.signs)==6 and index.start==126
    verify(guide,tasks,index,lookup.book(guide,tasks,index),lookup.website(guide,tasks,index))
