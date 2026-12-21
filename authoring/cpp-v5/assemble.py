from repairs import load
from cxx import *
import pymupdf as pdf
final='--final' in sys.argv
fixes=load(verify=final or '--check' in sys.argv)
def q(s):return json.dumps(s,ensure_ascii=False)
def result(s):return q(s.replace('\n','\\n'))
def page(x):
    if isinstance(x,str) and not x.isnumeric():return 6+13*(int(x[:-1])-1)+(11 if x[-1]=='a' else 12)
    x=int(x)
    if x>143:return x+33
    if x<6:return x
    assert x<138,x
    return x+2*((x-6)//11)
def relocate(s):
    return re.sub(r'#(start-ref|end-ref|ref|jump)\((\d+)',lambda m:'#'+m[1]+'('+str(page(m[2])),s)
def flat(s):return ' '.join(s.split())
def text(s):
    return '['+re.sub(r'@(\d+[ab]?)',lambda m:'#ref('+str(page(m[1]))+')',s)+']'
v4src=Path('cpp23-v4.typ').read_text(encoding='utf-8')
head,tail=v4src.split('// Essential vocabulary',1)
original,back=tail.split('#set page(height:height)',1)
head=head.replace('v4.typ','v5.typ').replace('Fourth edition','Fifth edition').replace('EDITION  04','EDITION  05').replace('135 complete programs, with annotated excerpts and tested edits under each one.', '159 runnable C++23 programs with annotated excerpts, 12 case studies and 32 diagnostic repairs.').replace('135 programs','159 programs')
head=head.replace('// In a result,','// Optional repair: index term, diagnostic extract, replace this text in the broken variant, replacement, output, explanation.\n// In a result,')
head=head.replace('("Ubuntu Sans", "Ubuntu", "Noto Sans")','"Ubuntu Sans"').replace('("Ubuntu Mono", "Liberation Mono")','"Ubuntu Mono"')
head=head.replace('#let count = 153','#let count = 186').replace('6 + 11 *','6 + 13 *').replace('(p - 6) / 11','(p - 6) / 13').replace('138 + calc.floor((c - 1) / 2)','161 + c').replace('p > 137 {138}','p > 161 {162}')
head=head.replace('(53pt,54pt,57pt,1fr,auto)','(47pt,44pt,49pt,42pt,1fr,auto)').replace('target(144,[Syntax]), target(153,[Build])','target(177,[Syntax]), target(174,[Fixes]), target(186,[Build])')
head=head.replace('range(1,12)','range(1,14)').replace('h(1.8pt)','h(1.38pt)').replace('pad(pos)+" / 11"','pad(pos)+" / 13"')
head=head.replace('#go(144,','#go(177,').replace('pad(n+10)','pad(n+12)').replace('Run the first code block. Scroll down for the result, three annotated excerpts and one edit to try.', 'Run the first block. Follow the highlighted lines below it, then try the edit.').replace('Read at page width. ↵ separates output lines. *Types* marks a compile-time check. Tap *↑ Code* to return to the program or *↗* for a related example.', 'Read at page width. ↵ marks a new line. *Types* means a compile-time check. *Fixes* links directly to failed edits and their repairs.')
head=head.replace('((138,"Topic index"),(144,"Symbol decoder"),(148,"C++23 features"),(153,"Compile & run"))','((162,"Topic index"),(176,"In context"),(174,"Error finder"),(177,"Symbol decoder"),(181,"C++23 features"),(186,"Compile & run"))')
head=head.replace('y: 3.55pt','y: 3.15pt').replace('x:9pt,y:8pt','x:9pt,y:7pt')
head=head.replace('solid(k,-48,15,(mint,rgb("#2fb9a1"),rgb("#087d78")))','solid(k,-48,15,(sky,rgb("#579ce2"),rgb("#3559a5")))').replace('solid(k,8,12,(lavender,rgb("#9076dd"),rgb("#6342a3")))','solid(k,8,12,(honey,rgb("#e88852"),rgb("#ad4527")))').replace('solid(k,71,20,(sky,rgb("#579ce2"),rgb("#3559a5")))','solid(k,71,20,(mint,rgb("#2fb9a1"),rgb("#087d78")))').replace('#285993','#0c776b').replace('How the language works','How the language works')
head=head.replace('  #artwork()\n  #v(1fr)','''  #artwork()
  #v(1fr)
  #grid(columns:(1fr,1fr,1fr),align:center, ..((3,"159","Programs"),(176,"12","Case studies"),(174,"32","Repairs")).map(((p,n,s)) =>
    go(p,block(width:100%,inset:5pt,[
      #digits(n,size:19pt,col:mint)
      #v(4pt)
      #caps(s,col:ivory)
    ]))))
  #v(13pt)''')
head=head.replace('#let experiment(old,new,result,answer,i) = {','#let experiment(old,new,result,answer,i,fix) = {')
head=head[:head.index('  if result == "!"')] + (root/'repair.typ').read_text(encoding='utf-8')+'\n'+head[head.index('#let lesson('):]
head=head.replace('answer, tag, note) = {','answer, tag, note, repair: none, revisit: none) = {')
head=head.replace('metadata((page: p, name: name, term: term, rel: rel))','metadata((page:p, name:name, term:term, rel:rel, fix:if repair!=none {repair.first()}, case:revisit))')
head=head.replace('  grid(columns:(1fr,auto),align:horizon,\n    text(size:17pt','  [#block(width:100%,above:0pt,below:0pt,grid(columns:(1fr,auto),align:horizon,\n    text(size:17pt').replace('size:11.9pt)))\n  v(9pt)\n  experiment(old,new,result,answer,i)','size:11.9pt))))#label("edit-"+str(p))]\n  v(9pt)\n  experiment(old,new,result,answer,i,repair)')
head=head.replace('  detail(tag,note,i,rel)','''  detail(tag,note,i,rel)
  if revisit != none {
    v(15pt)
    grid(columns:(1fr,auto),align:horizon,caps("In context",col:col),go(176,digits("All cases ↗",col:col,size:11.9pt)))
    v(8pt)
    grid(columns:(1fr,1fr),column-gutter:7pt,..revisit.map(((p,t)) =>
      go(p,block(width:100%,radius:5pt,fill:nightbg,inset:(x:8pt,y:9pt),
        [#text(size:12pt,weight:650,fill:ivory,t)#h(1fr)#digits(pad(p),col:bright.at(i),size:11.6pt)]))))
  }''')
head=head.replace('  let name = go(topics(c), [#flag(col)#h(5pt)#caps(pad(c)+"   "+chapters.at(c - 1), col: col)])','''  let name = if pos==13 {
    go(176,[#flag(col)#h(5pt)#caps(pad(c)+"   In context",col:col)])
  } else {
    go(topics(c), [#flag(col)#h(5pt)#caps(pad(c)+"   "+chapters.at(c - 1), col: col)])
  }''')
items={};tests=[];raw={}
def record(id,code,ans,other,expect):
    p=page(id)
    raw[p]=(code,ans,other,expect,id)
    tests.append((f'v{id}a',code,'' if ans.startswith('~') else ans))
    if not expect.startswith('!'):tests.append((f'v{id}b',other,expect))
    if id in fixes:
        *_,outcome,note,source=fixes[id]
        tests.append((f'fix{id}',source,'' if outcome.startswith('~') else outcome))
for x in re.split(r'^#lesson\(',original,flags=re.M)[1:]:
    h,body=x.strip().split('\n',1)
    body=body.split('\n// Chapter')[0].strip()
    m=re.fullmatch(r'(\d+), (".*?"), (".*?"), (\d+),',h);n=int(m[1])
    p=page(n)
    code,ans,other,expect=v4[n]
    assert code==body.split('```cpp\n')[1].split('\n```')[0]
    if n in (9,16):ans=json.loads(body.split('\n```,\n')[1].split(',\n')[0].strip())
    record(n,code,ans,other,expect)
    if n in fixes:
        label,diagtext,old,new,out,reason,fixed=fixes[n]
        assert body.endswith('])'),(n,body[-50:])
        body=body[:-1]+',\n  repair: ('+', '.join(map(q,[label,diagtext]))+',\n    '+q(old)+', '+q(new)+', '+result(out)+',\n    '+text(reason)+'))'
    items[p]=f'#lesson({p}, {m[2]}, {m[3]}, {page(m[4])},\n'+relocate(body)
assert len(items)==135
for f in sorted(root.glob('new*.txt')):
    for entry in f.read_text(encoding='utf-8').strip().split('\n@@ '):
        title,rest=entry.removeprefix('@@ ').split('\n',1)
        id,name,term,rel,*returnlinks=title.split(' │ ')
        assert re.fullmatch(r'([1-9]|1[0-2])[ab]',id),id
        code,tail=rest.split('\n==\n')
        expect,body,why,intro,a,b,c,observation,edit,explanation,note=tail.splitlines()
        ans=expect.replace('\\n','\n')
        p=page(id)
        assert p not in items
        old,new,exp=edit.split(' │ ')
        assert code.count(old)==1,(id,old)
        alternate=code.replace(old,new if new!='~' else '')
        assert len(max(code.splitlines(),key=len))<=42,(id,max(code.splitlines(),key=len))
        assert max(len(old),len(new))<=36,(id,old,new)
        wanted=ans if exp=='=' else exp.replace('\\n','\n')
        record(id,code,ans,alternate,wanted)
        def excerpt(s):
            piece,desc=s.split(' │ ');piece=piece.replace('\\n','\n')
            norm=lambda t:flat(t).replace('( ','(').replace('{ ','{')
            assert norm(piece) in norm(code),(id,piece)
            assert max(map(len,piece.splitlines()))<=42,(id,piece)
            return f'({q(piece)}, {text(desc)})'
        rows=',\n  '.join(map(excerpt,[a,b,c]))
        tag,note=note.split(' │ ')
        revisit=''
        if returnlinks:
            assert id.endswith('b') and len(returnlinks)==2
            pairs=[t.split(' ',1) for t in returnlinks]
            assert len({page(dest) for dest,_ in pairs if 3<=page(dest)<p})==2,id
            revisit=',\n  revisit: ('+', '.join('('+str(page(dest))+', '+q(t)+')' for dest,t in pairs)+')'
        else:assert id.endswith('a')
        items[p]=f'''#lesson({p}, {q(name)}, {q(term)}, {page(rel)},
```cpp
{code}
```,
  {result(ans)},
  {text(body)},
  {q(why)},
  {text(intro)},
  {rows},
  {text(observation)},
  {q(old)}, {q(new)}, {result(wanted)},
  {text(explanation)},
  {q(tag)}, {text(note)}{revisit})'''
if final:
    assert set(items)==set(range(3,162)) and len(tests)==318
if '--check' in sys.argv or final:
    run(tests)
    if not final:sys.exit()
data=[]
for p in range(3,162):
    if p==3:data.append('// Essential vocabulary')
    if p>=6 and (p-6)%13==0:data.append(f'// Chapter {(p-6)//13+1:02d}')
    data.append(items.get(p,f'#pagebreak(weak:true)\n#metadata((page:{p},name:"Draft",term:"Draft",fix:none,case:none))\nDraft'))
back='#set page(height:height)'+back
back=back[:back.index('#let idx-row')] + (root/'index.typ').read_text(encoding='utf-8')+'\n'+back[back.index('// Quick references.'):]
back=relocate(back)
back=back.replace('"),144,p)','"),177,p)')
back=re.sub(r'\], (\d+)\),',lambda m:'], '+str(page(m[1]))+'),',back)
# Insert new destinations only after remapping the old page numbers.
def revise(before,after):
    global back
    assert back.count(before)==1,before
    back=back.replace(before,after)

revise('split:106pt, gap:5.45pt','split:106pt, gap:4.6pt')
revise('  ([`auto [a,b]`]',f'''  ([`g[r, c]`], [Two subscript arguments], {page('3a')}),
  ([`x ? a : b`], [Can select an lvalue], {page('1b')}),
  ([`auto [a,b]`]''')
revise('split:141pt, gap:5.8pt','split:141pt, gap:4.9pt')
revise('  ([`this auto const&`]',f'''  ([`grid[row, col]`], [Multi-index access], {page('3a')}),
  ([`string_view{{range}}`], [Borrow a field], {page('7a')}),
  ([`this auto const&`]''')
revise('  ([`views::zip`]',f'''  ([`views::as_rvalue`], [Expose rvalues], {page('12a')}),
  ([`views::zip`]''')
revise('Often clearer with a lambda.], 81)',f"Often clearer with a lambda.], {page('6a')})")
revise('`invoke`, `ref`, `less`, `function`','`invoke`, `ref`, `bind`, `less`, `function`')
revise('Save a lesson’s code as `main.cpp`. Checks used GCC 14.2 with matching libstdc++ on Linux. #ref(6) prints `3` and `4` on separate lines.',
       'Save the program on #ref(6) as `main.cpp`. With GCC 14.2 and libstdc++ it prints `3` then `4`.')
revise('`cxx_std_23` requests at least C++23. `PRIVATE` applies to the target, `PUBLIC` also to consumers, `INTERFACE` only to consumers. Missing `<print>`? Check library support too.',
       '`cxx_std_23` requests at least C++23. For `<print>` on MinGW GCC 14, append #box[`-lstdc++exp`] to the `g++` command or add `stdc++exp` after `Threads::Threads` in CMake.')
source=head+'\n\n'.join(data)+'\n\n'+back
if not final:source=source.replace('#let strict = true','#let strict = false')
file=Path('cpp23-v5.typ') if final else root/'draft.typ'
file.write_text(source,encoding='utf-8',newline='\n')
(root/'lessons.json').write_text(json.dumps(raw),encoding='utf-8')
compile=sp.run(['typst','compile','--diagnostic-format','short',file],capture_output=True,encoding='utf-8')
if compile.stderr:print(compile.stderr)
compile.check_returncode()
doc=pdf.open(file.with_suffix('.pdf'))
print(len(doc),'pages,',len(items),'listings,',len(fixes),'repairs,',len(doc.get_toc()),'bookmarks')
if final:
    from examples import write_archive
    assert len(doc)==186 and len(doc.get_toc())==198
    write_archive(raw,fixes,doc.get_toc())
