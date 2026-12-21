from pathlib import Path
import pymupdf as pdf, sys,re,json,statistics as st,hashlib
root=Path(__file__).parent
s=Path('cpp23-v4.typ').read_text()
doc=pdf.open('cpp23-v4.pdf')
programs=json.loads((root/'programs.json').read_text())
assert len(doc)==153 and len(doc.get_toc())==165
rows=re.findall(r'^#lesson\((\d+), (".*?"), ".*?", (\d+),\n```cpp\n.*?\n```,\n  (".*?"),',s,re.M|re.S)
assert len(rows)==135
snips=list(map(json.loads,re.findall(r'^  \((".*?"), \[',s.split('// Linked index.')[0],re.M)))
edits=re.findall(r'^  (".*?"), (".*?"), ("(?:\\.|[^"\\])*"),\n  \[',s.split('#set page(height:auto)')[1].split('// Linked index.')[0],re.M)
assert len(snips)==405 and len(edits)==135,(len(snips),len(edits))
def norm(s):return '\n'.join(l.rstrip() for l in s.splitlines() if l.strip())
def flat(s):return ' '.join(s.split())
def rects(pg):return [r['rect'] for r in pg.get_drawings() if abs(r['rect'].width-296)<.1 and r['rect'].height>10 and r['fill']]
def size(pg,rect):return min(s['size'] for b in pg.get_text('dict',clip=rect)['blocks'] if b['type']==0 for l in b['lines'] for s in l['spans'] if s['text'].strip())
minimum=[];mini=[];heights=[];titles=[];links=0;urls=set();targets={}
for i,pg in enumerate(doc,1):
    bounds=pg.rect
    assert bounds.width==332
    spans=[sp for b in pg.get_text('dict')['blocks'] if b['type']==0 for l in b['lines'] for sp in l['spans'] if sp['text'].strip()]
    for sp in spans:
        a,b,c,d=sp['bbox']
        assert 14<=a<c<=318 and 2<b<d<bounds.height-4,(i,sp)
        assert '\ufffd' not in sp['text']
    ls=pg.get_links();targets[i]=set()
    for l in ls:
        if l['kind']==2:
            urls.add(l['uri']);continue
        assert l['kind']==1 and 0<=l['page']<len(doc) and l['from'] in bounds,(i,l)
        targets[i].add(l['page']+1)
        links+=1
    if i!=1:
        assert {2,144,153}<=targets[i],(i,targets[i])
        assert pg.get_text().endswith(f'{i:02} / 153\n')
    if not 3<=i<=137:
        assert bounds.height==636
        continue
    n=i-3
    heights.append(bounds.height)
    _,p,code,want,alt,want2=programs[n]
    page,name,rel,disp=rows[n];title=json.loads(name)
    assert i==int(page)==p and [2,title,p] in doc.get_toc()
    assert int(rel) in targets[p] and p in targets[p] and 138+max(0,(p-6)//22) in targets[p]
    assert pg.get_text().count('↑ Code')==2
    assert f'↗ {int(rel):02}' in pg.get_text()
    blocks=rects(pg)
    assert len(blocks)==8,(i,blocks)
    first,output,*more=blocks
    assert first.y0<85 and abs(first.y1-output.y0)<.1
    titles.append(max(x['size'] for x in spans if x['bbox'][1]<first.y0))
    actual=pg.get_textbox(first)
    assert norm(actual)==norm(code),(n,actual)
    minimum.append(size(pg,first))
    def result(raw):
        return 'TYPES '+raw[1:] if raw.startswith('~') else 'OUTPUT '+raw.replace('\\n',' ↵ ')
    assert flat(pg.get_textbox(output))==flat(result(json.loads(disp))),(n,pg.get_textbox(output),disp)
    for j,block in enumerate(more[:3]):
        excerpt=snips[3*n+j]
        assert pg.get_textbox(block)==excerpt,(n,j,excerpt,pg.get_textbox(block))
        mini.append(size(pg,block))
        assert more[j+1].y0-block.y1>20
    old,new,edited=map(json.loads,edits[n])
    before,after=pg.get_textbox(more[3]).split('\n')
    assert before.startswith('−') and after.startswith('+'),(p,before,after)
    prev=before[1:].lstrip(); nxt=after[1:].lstrip()
    assert prev==old and nxt==('Remove the marked text.' if new=='~' else new),(p,prev,old,nxt,new)
    assert norm(actual.replace(prev,'' if new=='~' else nxt,1))==norm(alt),(p,old,new)
    rendered=flat(pg.get_textbox(more[4]))
    assert rendered==flat({'!!':'LINKER ERROR','!':'DOES NOT COMPILE','':'NO OUTPUT'}.get(edited,result(edited))),(n,edited,rendered)
    assert more[5].y1<=bounds.height-41
    assert min(minimum)>11.54 and min(mini)>11.54
    pg.get_pixmap(matrix=pdf.Matrix(.7,.7))
assert {2,3,144}==targets[1] and {3,138,144,148,153,*range(6,138,11)}<=targets[2]
for n in range(6):
    assert set(range(6+22*n,28+22*n))|set(range(138,144))<=targets[138+n]
for p in range(144,154):assert set(range(144,154))<=targets[p]
assert len(urls)==4
print(len(programs),'complete programs,',len(mini),'excerpts and',len(edits),'edits match PDF exactly')
print(len(doc),'pages;',len(doc.get_toc()),'bookmarks;',links,'internal regions;',len(urls),'external addresses')
print('Page heights',round(min(heights)),round(st.mean(heights)),round(max(heights)),'minimum type sizes (titles, source, excerpts)',*[round(min(x),2) for x in (titles,minimum,mini)])
