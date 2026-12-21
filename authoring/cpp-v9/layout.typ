#let total = 51
#let sections = ("Trace a call", "Follow ownership", "Work with data", "Read an interface", "Handle real input", "Build Timebox")
#let target(p, name) = go(p,block(width:100%,above:0pt,below:0pt,inset:(y:9pt),align(center,text(fill:teal,size:11.7pt,weight:690,name))))
#let foot(p) = {
  rule()
  grid(columns:(38pt,34pt,60pt,44pt,1fr,auto),align:horizon,
    target(2,"Map"),target(50,"A–Z"),target(if p>=3 and p<=32 {45+calc.floor((p - 3)/6)} else {45},"Compare"),
    target(39,"Build"),target(if p==total {2} else {p+1},"Next →"),
    digits(pad(p)+" / "+str(total),size:11.4pt))
}
#let panel(p, name, tag, i) = go(p,block(width:100%,above:0pt,below:0pt,fill:soft.at(i),radius:5pt,inset:10pt,
  grid(columns:(1fr,auto),align:horizon,text(size:13.2pt,weight:720,fill:tones.at(i),name),digits(tag,col:tones.at(i)))))
#let cap(p, label, right, name) = {
  pagebreak(weak:true)
  context assert(here().page()==p, message:"Wrong page: "+name)
  let i = calc.rem(calc.floor((p - 3)/6),4)
  let col = tones.at(i)
  grid(columns:(1fr,auto),align:horizon,
    go(2,[#flag(col)#h(5pt)#caps(label,col:col)]), digits(right,col:muted,size:11.4pt))
  v(12pt)
  context {
    let k=calc.min(1,(cw - 2pt)/measure(title(name)).width)
    assert(k>.8,message:"Title: "+name)
    heading(level:1,title(name,size:k*26.5pt))
  }
  v(12pt)
}
#let lesson(p,name,term,program,result,notes,edit,why,related,project:false) = {
  let chapter=calc.floor((p - 3)/6)
  let i=calc.rem(chapter,4)
  let col=tones.at(i)
  cap(p,pad(chapter+1)+"   "+sections.at(chapter),if project {term} else {pad(calc.rem(p - 3,6)+1)+" / 06"},name)
  metadata((p:p,name:name,term:term,result:result,edit:edit))
  source(program,connected:true)
  if project {
    block(width:100%,above:0pt,below:0pt,fill:rgb("#1b3249"),radius:(bottom:7pt),inset:(x:11pt,y:8pt),
      text(fill:ivory,size:12.1pt,weight:640,result))
  } else {output(result,i)}
  v(14pt)
  grid(columns:(1fr,auto),align:horizon,if project {caps("Follow the file",col:col)} else {digits(term,col:col,size:13pt)},go(p,digits("↑ Code",col:col)))
  for (s,why) in notes {
    v(10pt)
    excerpt(s,why,i)
  }
  v(16pt)
  if project {caps(edit,col:col)} else {
    caps("Change one thing",col:col)
    v(7pt)
    let (old,new,answer) = edit
    block(width:100%,above:0pt,below:0pt,inset:10pt,fill:nightbg,radius:(top:7pt),{
      let line(s) = text(font:mono,fill:ivory,size:12.6pt,ligatures:false,s)
      grid(columns:(17pt,1fr),row-gutter:8pt,digits("−",col:honey),line(old),
        digits("+",col:mint),line(if new=="~" {"Remove that line."} else {new}))
    })
    output(answer,i)
  }
  v(8pt)
  why
  v(14pt)
  grid(columns:(1fr,auto),go(related,digits("Related · "+pad(related)+" ↗",col:col)),go(p,digits("↑ Code",col:col)))
}
#[
  #set page(fill:deep,margin:(x:edge,y:24pt))
  #set text(fill:ivory)
  #flag(mint)#h(6pt)#caps("Field manual",col:mint)#h(1fr)#digits("EDITION  09",col:mint)
  #v(24pt)
  #text(size:92pt,weight:820,tracking:-4pt)[C++#text(fill:mint)[23]]
  #v(8pt)
  #text(size:23pt,weight:660,tracking:-.6pt)[A working reference]
  #v(1fr)
  #artwork()
  #v(1fr)
  #text(size:16pt,weight:660)[One change. Two outcomes.]
  #v(9pt)
  #text(size:13.5pt,fill:rgb("#c5d4e3"))[30 runnable examples · 6 project files\ 72 lookup terms · 3 changes to implement]
  #v(16pt)
  #line(length:100%,stroke:.65pt+rgb("#466179"))
  #v(10pt)
  #grid(columns:(1fr,1fr,auto),..((2,"Map →"),(50,"A–Z →"),(45,"Compare →")).map(((n,t))=>go(n,text(fill:mint,weight:690,t))))
]
#set page(footer:context foot(here().page()),footer-descent:23%)
#flag(teal)#h(6pt)#caps("Start here",col:teal)#h(1fr)#digits("C++23  /  09",col:muted)
#v(14pt)
#heading(level:1,title("Find the rule"))
#v(12pt)
#grid(columns:(1fr,1fr),gutter:6pt,panel(50,"A–Z lookup","50",0), panel(45,"Compare","45",1))
#space
#for (j, section) in sections.enumerate() {
  let p=3+6*j
  panel(p,section,pad(p)+" – "+pad(p+5),calc.rem(j,4))
  v(5pt)
}
#space
#caps("Working in a repository",col:teal)
#v(8pt)
#grid(columns:(1fr,1fr),gutter:6pt,
  panel(39,"Build & test","39",0),panel(40,"3 requests","40",1),
  panel(41,"Solutions","41",2),panel(42,"Read syntax","42",3))
#space
#panel(43,"Find a program or project file","43 – 44",0)
#space
#text(size:12.6pt)[Each program on pp. 3–32 stands alone. Pages 33–38 show six files from the same project. ↵ marks a new output line.]
#set page(height:auto)
