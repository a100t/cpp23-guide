from pathlib import Path
import re,json,subprocess as sp,sys,os
root=Path(__file__).parent
orig=Path('cpp23-v3.typ').read_text()
final='--final' in sys.argv
def page(n):return int(n)+3
def q(s):return json.dumps(s,ensure_ascii=False)
head,rest=orig.split('// 01   Reading a declaration\n',1)
src,back=rest.split('// Linked index.',1)
src=src.replace('    Row b = std::move(a);','    [[maybe_unused]] Row b = std::move(a);')
head=head.replace('cpp23-v3','cpp23-v4').replace('The language in practice','How the language works').replace('Third edition','Fourth edition').replace('EDITION  03','EDITION  04')
head=head.replace('#let count = 150','#let count = 153').replace('A pocket field guide to the C++ type system, library and object model.','135 complete programs, with annotated excerpts and tested edits under each one.')
head=head.replace('// Entry: page, title, index term, related page, lead, code, result, explanation, note title, note.', '''// Lesson: page, title, index term, related page, program, expected result, explanation;
// section title, introduction, three (excerpt, explanation) pairs and an observation;
// before, after (tilde for removal), result (! for rejection, !! for link error), reason, note title and note.''')
head=head.replace('3 + 11 * (c - 1)','6 + 11 * (c - 1)').replace('((p - 3) / 11)','((p - 6) / 11)').replace('135 + calc.floor','138 + calc.floor')
head=head.replace('p < 3 or p > 134 {135}', 'p < 6 or p > 137 {138}').replace('target(141,','target(144,').replace('target(143,[Tables])','target(153,[Build])')
head=head[:head.index('#let entry(')] + (root/'lesson.typ').read_text() + '\n'+head[head.index('// A projected pair'):]
head=head.replace('solid(k,-48,15,(lavender,rgb("#9076dd"),rgb("#6342a3")))','solid(k,-48,15,(mint,rgb("#2fb9a1"),rgb("#087d78")))').replace('solid(k,71,20,(mint,rgb("#2fb9a1"),rgb("#087d78")))','solid(k,71,20,(sky,rgb("#579ce2"),rgb("#3559a5")))').replace('solid(k,8,12,(honey,rgb("#ec884e"),rgb("#b94930")))','solid(k,8,12,(lavender,rgb("#9076dd"),rgb("#6342a3")))').replace('rgb("#0d736d")','rgb("#285993")').replace('rgb("#b7ffea")','rgb("#d7faff")')
head=head.replace('  #go(141,','  #go(144,').replace('132 programs','135 programs')
head=head.replace('Tap a chapter to begin. Each lesson’s dark panel contains a complete program. Tap the tinted note for a related example.', '''Run the first code block. Scroll down for the result, three annotated excerpts and one edit to try.
#v(8pt)
#go(3,block(width:100%,radius:5pt,inset:(x:8pt,y:7pt),fill:soft.first(),[#text(weight:735,fill:teal)[Start here · Three essentials]#h(1fr)#digits("03–05",col:teal)]))''')
head=head.replace('y: 4.15pt','y: 3.55pt')
head=head.replace('((135,"Topic index"),(141,"Symbol decoder"),(145,"C++23 features"),(150,"Compile & run"))','((138,"Topic index"),(144,"Symbol decoder"),(148,"C++23 features"),(153,"Compile & run"))')
head=head.replace('`std::` names the standard namespace. `println` from `<print>` formats one argument per `{}`. In outputs, ↵ separates lines. *Types* marks compile-time checks that print nothing.','Read at page width. ↵ separates output lines. *Types* marks a compile-time check. Tap *↑ Code* to return to the program or *↗* for a related example.')
head+='\n#set page(height:auto)\n'
entries={}
def parse(txt):
    for x in re.split(r'^#entry\(',txt,flags=re.M)[1:]:
        x=re.split(r'\n// \d\d   ',x,1)[0].strip()
        raw,n,t,term,rel,content=re.split(r'^(\d+), (".*?"), (".*?"), (\d+),\n',x,maxsplit=1)
        entries[int(n)]=(t,term,page(rel),content)
parse((root/'intro.typ').read_text())
parse(src)
assert len(entries)==135
walks={}
for f in sorted(root.glob('[0-9][0-9].txt')):
    for e in f.read_text().strip().split('\n\n'):
        first,*lines=e.strip().splitlines()
        n,name=first.lstrip('@').split(' ',1)
        assert int(n) not in walks
        walks[int(n)]=(name,*lines)
excerpts={}
for line in (root/'quotes.txt').read_text().splitlines():
    if line:
        n,rest=line.split(' ',1)
        excerpts[int(n)]=rest.split(' │ ')
def txt(s):return '['+re.sub(r'@(\d+)',lambda m:'#ref('+str(page(m[1]))+')',s)+']'
data=[];alltests=[];missing=[]
def flat(s):return ' '.join(s.split())
for n,(title,term,rel,entry) in entries.items():
    p=page(n)
    if n==0:data.append('// Essential vocabulary')
    if n>=3 and (n-3)%11==0:data.append(f'// Chapter {(n-3)//11+1:02d}')
    code,output,body,note=re.search(r'```cpp\n(.*?)\n```,\n  (".*?"),\n  (\[.*?\]),\n  (".*?\]\))$',entry,re.S).groups()
    expected=json.loads(output).replace('\\n','\n')
    if expected.startswith('~'):expected=''
    quotes=[s.replace('\\n','\n') for s in excerpts.get(n,['Draft']*3)]
    assert len(quotes)==3
    for excerpt in quotes:
        canon=lambda s:flat(s).replace('( ','(').replace('{ ','{').replace('< ','<')
        if excerpt!='Draft' and (canon(excerpt) not in canon(code) or max(map(len,excerpt.splitlines()))>42): missing.append((n,excerpt))
    if n not in walks:
        data.append('#pagebreak(weak:true)\n#metadata((page:'+str(p)+',name:'+title+',term:'+term+'))\nDraft '+str(n))
        continue
    why,lead,a,b,d,further,edit,answer=walks[n]
    before,after,outcome=edit.split(' -> ')
    where=0
    if before.startswith('^'):
        idx,before=before.split(':',1)
        where=int(idx[1:])-1
    else:assert code.count(before)==1,(n,before,code)
    assert code.count(before)>where,(n,before)
    loc=[x.start() for x in re.finditer(re.escape(before),code)][where]
    alternate=code[:loc]+(after if after!='~' else '')+code[loc+len(before):]
    assert alternate!=code
    if max(len(before),len(after))>36:print('wide edit',n,before,after)
    outcome=expected if outcome=='.' else '' if outcome=='~' else outcome.replace('\\n','\n')
    alltests.append([n,p,code,expected,alternate,outcome])
    rows=',\n  '.join('('+q(s)+', '+txt(i.split(' | ',1)[1])+')' for s,i in zip(quotes,[a,b,d]))
    outcome='!!' if outcome=='!undefined reference' else '!' if outcome.startswith('!') else outcome.replace('\n','\\n')
    data.append(f'#lesson({p}, {title}, {term}, {rel},\n```cpp\n{code}\n```,\n  {output},\n  {body},\n  {q(why)},\n  {txt(lead)},\n  {rows},\n  {txt(further)},\n  {q(before)}, {q(after)}, {q(outcome)},\n  {txt(answer)},\n  {note}')
if missing:print('Check excerpts',missing)
if final:assert len(walks)==len(excerpts)==135 and not missing
back='#set page(height:height)\n// Linked index.'+back
back=back.replace('chapter(m.value.page) == c','m.value.page >= 6 and chapter(m.value.page) == c').replace('list.len() == 132','list.len() == 135')
back=back.replace('),135,135+i', '),138,138+i').replace('"),141,p)','"),144,p)')
back=re.sub(r'(#(?:start-ref|end-ref|ref|jump)\()(\d+)',lambda m:m[1]+str(2 if m[2]=='2' else page(m[2])),back)
back=re.sub(r'\], (\d+)\),',lambda m:'], '+str(page(m[1]))+'),',back)
back=back.replace('The checks here used GCC 14.2','Checks used GCC 14.2')
result=head+'\n\n'.join(data)+'\n\n'+back
if not final:result=result.replace('#let strict = true','#let strict = false')
file=Path('cpp23-v4.typ') if final else root/'draft.typ'
file.write_text(result)
(root/'programs.json').write_text(json.dumps(alltests,ensure_ascii=False))
sp.run(['typst','compile',file],check=True)
import pymupdf as pdf
doc=pdf.open(file.with_suffix('.pdf'))
print(len(doc),'pages',len(walks),'walkthroughs,',len(excerpts)*3,'excerpts')
print([(x+1,round(doc[x].rect.height),doc[x].get_text().splitlines()[0][:20]) for x in (0,1,2,3,4,5,6,137,138,142,143,len(doc)-1)])
