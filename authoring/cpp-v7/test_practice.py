"""Check every quiz route and run the downloaded deck offline in a real browser."""
import os
from pathlib import Path
import sys
from zipfile import ZipFile

import pymupdf as pdf
from playwright.sync_api import sync_playwright
from practice import prompts, lessons

edition = sys.argv[1] if len(sys.argv) > 1 else '7'
rows = lessons()
doc = pdf.open(f'cpp23-v{edition}.pdf')
if edition == '7':
    assert len(doc) == 242 and len(doc.get_toc()) == 254


def targets(p):
    return {link['page'] + 1 for link in doc[p-1].get_links() if link['kind'] == 1}


def flat(s):
    return ' '.join(s.split())


assert 218 in targets(2) and set(range(219, 243)) <= targets(218)
for i, (p, quiz) in enumerate(prompts(rows).items(), 219):
    pg = doc[i-1]
    text = flat(pg.get_text())
    assert 'OUTPUT' not in text and 'ANSWER ' not in text and flat(quiz['question']) in text, i
    assert flat(rows[p-3].variants['main'][0]) in text, i
    for letter, choice in zip('ABC', quiz['choices']):
        assert f'{letter} {choice}' in text, (i, choice)
    assert {p, 218, 219 if i==242 else i+1} <= targets(i), i
    assert {i, 218 if i==242 else i+1} <= targets(p), p
    assert 'ANSWER ' + quiz['letter'] in doc[p-1].get_text(), p
    assert flat(quiz['reason']) in flat(doc[p-1].get_text()), p
print('All 24 questions, choices, answer explanations and round trips verified')

with sync_playwright() as pw, ZipFile(f'cpp23-v{edition}-examples.zip') as z:
    browser = pw.chromium.launch(channel=os.getenv('BROWSER_CHANNEL') or None)
    tab = browser.new_page(viewport={'width': 360, 'height': 780}, offline=True)
    errors = []
    tab.on('pageerror', lambda error: errors.append(error))
    tab.goto(Path(f'cpp23-v{edition}.html').resolve().as_uri())
    programs = tab.evaluate('''() => all.flatMap(c=>c.variants.map(([name,html])=>{
      const tmp=document.createElement('pre'); tmp.innerHTML=html;
      return [`p${String(c.p).padStart(3,'0')}/${name}.cpp`,tmp.textContent];
    }))''')
    assert len(programs) == sum(name.endswith('.cpp') for name in z.namelist())
    for filename, program in programs:
        assert z.read(f'cpp23-v{edition}-examples/{filename}').decode().rstrip() == program.rstrip(), filename
    assert tab.locator('#jump option').count() == 24 and not tab.is_visible('#answer')
    tab.locator('#choices button').first.click()
    assert 'Try again' in tab.inner_text('#verdict') and tab.inner_text('#actual') == '3\n4'
    tab.reload()
    tab.select_option('#mode', 'saved')
    assert tab.locator('#jump option').count() == 1
    tab.locator('#choices button').nth(1).click()
    assert 'Correct' in tab.inner_text('#verdict') and '0 saved' in tab.inner_text('#state')
    tab.select_option('#mode', 'review')
    assert tab.locator('#jump option').count() == 12
    tab.select_option('#mode', 'fix')
    assert tab.locator('#jump option').count() == 32
    tab.select_option('#variant', label='Broken edit')
    tab.click('#go')
    assert 'Compiler error' in tab.inner_text('#actual')
    tab.fill('#find', 'std::views::chunk')
    assert '109' in tab.inner_text('#page')
    tab.fill('#find', '170')
    assert tab.locator('#jump option').count() == 1
    tab.select_option('#variant', label='probe after')
    assert not tab.is_visible('#answer')
    tab.click('#go')
    assert tab.inner_text('#actual') == '1'
    tab.fill('#find', 'nonesuch0000')
    assert tab.is_visible('#empty')
    tab.select_option('#mode', 'all')
    for width in (320, 390, 1024):
        tab.set_viewport_size({'width':width, 'height':800})
        assert tab.evaluate('document.documentElement.scrollWidth<=innerWidth'), width
    assert not errors, errors
    browser.close()
    print('Offline search, retry persistence, answers, mobile layout and', len(programs), 'listings passed')
