"""Check source identity, PDF navigation and script-free syntax recall in Chromium."""
import os
from pathlib import Path
from zipfile import ZipFile

import pymupdf as pdf
from playwright.sync_api import sync_playwright

import atlas
import build
import syntax


def verify_pdf(data):
    assert syntax.read(Path('cpp23-v12.typ'))==build.source(data)
    doc=pdf.open('cpp23-v12.pdf')
    assert len(doc)==38 and [p for _,_,p in doc.get_toc()]==list(range(1,39))
    links=0
    for n,pg in enumerate(doc,1):
        assert pg.rect.width==332
        pg.get_pixmap(matrix=pdf.Matrix(.8,.8))
        for block in pg.get_text('dict',clip=pdf.INFINITE_RECT())['blocks']:
            for line in block.get('lines',[]):
                for span in line['spans']:
                    x,y,u,v=span['bbox']
                    assert 14<=x<u<=318 and 2<y<v<pg.rect.height-3 and '\ufffd' not in span['text'],(n,span)
        refs=pg.get_links()
        assert all(l['kind']==pdf.LINK_GOTO and l['from'] in pg.rect and 0<=l['page']<38 for l in refs)
        links+=len(refs)
        dest=[l['page']+1 for l in refs]
        assert dest[-4:]==[1,2,38 if n==1 else n-1,1 if n==38 else n+1],n
        if n==1:
            assert dest[4:-4]==list(range(3,39))
        elif n==2:
            assert len(refs)==34
            for ref in refs[:-4]:
                assert pg.get_text('text',clip=ref['from']).strip().endswith(f"{ref['page']+1:02}")
        else:
            sheet=data[n-3]
            start=3+6*((n-3)//6)
            assert dest[-10:-4]==list(range(start,start+6))
            blocks=[pg.get_text('text',clip=r['rect']).rstrip('\n') for r in pg.get_drawings()
                    if r['fill'] and abs(r['rect'].width-296)<.1 and r['rect'].height>10]
            assert blocks==[s for s in [sheet.context,*[c.code for c in sheet.cards],sheet.end] if s],n
            for c in sheet.cards:
                assert ' '.join(c.gloss.split()) in ' '.join(pg.get_text().replace('-\n','-').split()),(n,c.gloss)
    print('38 pages, 180 code fragments, 30 symbol readings and',links,'links checked')


def verify_site(data):
    html=syntax.read(Path('index.html'))
    assert html==atlas.website(data)==syntax.read(Path('cpp23-v12.html'))
    assert '<script' not in html and '@@' not in html
    with sync_playwright() as pw:
        browser=pw.chromium.launch(channel=os.getenv('BROWSER_CHANNEL') or None)
        tab=browser.new_page(java_script_enabled=False,offline=True,viewport={'width':1280,'height':820})
        tab.goto(Path('index.html').resolve().as_uri())
        assert tab.locator('article:visible').count()==1
        tab.locator('.mast a[href="#all"]').click()
        assert tab.locator('.form .example:visible').count()==180
        assert tab.evaluate('Array.from(document.links).every(a=>document.getElementById(a.hash.slice(1)))')
        assert tab.locator('.form .example').all_inner_texts()==[card.code for s in data for card in s.cards]
        tab.get_by_text('Write',exact=True).click()
        assert tab.locator('.challenge input:visible').count()==180
        # Run checks in the Playwright test world; the file has no client script.
        failures=tab.evaluate('''items=>items.flatMap(([key,text,answer])=>{
          const field=document.getElementById(key);
          const card=field.closest('.form');
          const errors=[];
          field.value='incorrect!';
          if(field.validity.valid || !card.querySelector('.no').getClientRects().length) errors.push('accepted wrong spelling');
          field.value=answer;
          if(!field.validity.valid || !card.querySelector('.yes').getClientRects().length) errors.push('rejected correct spelling');
          const copy=card.querySelector('.challenge code').cloneNode(true);
          copy.querySelector('input').replaceWith(document.createTextNode(answer));
          if(copy.textContent!==text) errors.push('altered source');
          return errors.map(error=>[key,error]);
        })''',[(f'gap-{s.n}-{i}',c.code,c.answer) for s in data for i,c in enumerate(s.cards,1)])
        assert not failures,failures
        assert tab.locator('.actions strong:visible').count()==36
        tab.locator('#s1 button[type=reset]').click()
        assert tab.locator('.challenge input:valid').count()==175
        tab.locator('#gap-1-2').fill('auto &')
        assert tab.locator('#gap-1-2:valid').count()==1
        tab.locator('#s1 summary').first.click()
        assert tab.locator('#s1 details[open] code').inner_text()=='auto'
        tab.get_by_text('Read',exact=True).click()
        tab.locator('.theme').click()
        for width in (320,390,820,1200):
            tab.set_viewport_size({'width':width,'height':820})
            for dest in ('#topics','#s8','#s21','#s36'):
                tab.evaluate('dest=>document.querySelector(`a[href="${dest}"]`).click()',dest)
                assert tab.evaluate('document.documentElement.scrollWidth<=innerWidth'),(width,dest)
        browser.close()
    print('180 offline recall prompts: spelling acceptance, rejection, reveal, navigation and reset checked')


if __name__=='__main__':
    data=syntax.sheets()
    with ZipFile('cpp23-v12-examples.zip') as z:
        assert len(z.infolist())==36 and z.testzip() is None
        for name,text in syntax.listings(data).items():
            assert z.read('cpp23-v12/'+name).decode()==text
    verify_pdf(data)
    verify_site(data)
