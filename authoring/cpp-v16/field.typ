#let total=84
#let group(n)=calc.floor((n - 1)/6)
#let color(n)=calc.rem(group(n),4)
#let footer(p)={
  rule()
  let button(n,t)=go(n,block(width:100%,above:0pt,below:0pt,inset:(y:10pt),text(size:11.6pt,weight:675,fill:teal,t)))
  grid(columns:(40pt,47pt,61pt,42pt,1fr,auto),align:horizon,
    button(1,"Map"),button(if p>=40 and p<=75 {3} else {2},"Index"),button(76,"Choose"),
    button(if p==1 {total} else {p - 1},"Prev"),button(if p==total {1} else {p+1},"Next →"),
    digits(pad(p)+" / "+str(total),size:11.5pt))
}
#let start(p,section,tag,name,col:teal)={
  pagebreak(weak:true)
  context assert(here().page()==p,message:"Pagination: "+name)
  grid(columns:(1fr,auto),align:horizon,go(1,[#flag(col)#h(5pt)#caps(section,col:col)]),digits(tag,size:11.9pt,col:muted))
  v(12pt)
  context {
    let scale=calc.min(1,(cw - 2pt)/measure(title(name)).width)
    assert(scale>.765,message:"Shorten title: "+name)
    heading(level:1,title(name,size:scale*26.5pt))
  }
  v(10pt)
}
#let chip(p,t,i:0)=go(p,block(width:100%,above:0pt,below:0pt,fill:soft.at(i),radius:5pt,inset:8pt,
  grid(columns:(1fr,19pt),column-gutter:4pt,align:horizon,text(size:12.55pt,weight:690,fill:tones.at(i),t),align(end,digits(pad(p),col:tones.at(i))))))
#let codebox(code,light:false,i:0)={
  let n=calc.max(..code.split("\n").map(s=>s.len()))
  assert(n<=42,message:"Line width: "+code)
  let fs=calc.min(if light {13.6pt} else {13.3pt},(cw - 22pt)/(.56*n))
  block(width:100%,above:0pt,below:0pt,breakable:false,radius:6pt,fill:if light {soft.at(i)} else {nightbg},inset:(x:10pt,y:9pt),{
    set raw(theme:if light {day} else {night})
    show raw.where(block:true): set text(font:mono,size:fs,weight:if light {550} else {470},ligatures:false,fill:if light {ink} else {ivory})
    set par(leading:5.45pt)
    raw(code,block:true,lang:"cpp")
  })
}
#let result(s,tag:"Output")=block(width:100%,above:0pt,below:0pt,fill:rgb("#203751"),radius:5pt,inset:9pt,
  grid(columns:(61pt,1fr),align:horizon,caps(tag,col:mint),text(font:mono,fill:white,size:13pt,weight:620,ligatures:false,s)))
#set page(height:auto,footer:context footer(here().page()),footer-descent:23%)
#start(1,"C++23   /   Modern idioms","EDITION 16","Modern C++23")
#grid(columns:(1fr,1fr),gutter:6pt,chip(2,"Index · 01–36"),chip(3,"Index · 37–72",i:1),chip(42,"std::variant",i:2),chip(43,"std::visit",i:3))
#v(15pt)
#for (j,pair) in groups.enumerate() {
  let col=tones.at(calc.rem(j,4))
  go(4+j*6,block(width:100%,inset:(y:9pt),above:0pt,below:0pt,stroke:(top:.55pt+hair),{
    grid(columns:(24pt,1fr,auto),align:horizon,digits(pad(j+1),col:col),text(size:14.7pt,weight:735,pair.first()),digits(pad(4+j*6)+"–"+pad(9+j*6),col:col))
    v(5pt)
    text(size:12.6pt,fill:muted,pair.last())
  }))
}
#v(13pt)
#caps("Quick decisions",col:teal)
#v(8pt)
#grid(columns:(1fr,1fr),gutter:5pt,..boards.enumerate().map(((i,entry))=>chip(76+i,entry.at(1),i:calc.rem(i,4))))
#v(13pt)
#text(size:12pt,fill:muted)[The first code block gives the declarations or the working expression. *Call* shows the code inside `main`. The listed headers and the example ZIP give you the complete programs.]
#for half in range(2) {
  start(2+half,"Topic index",str(half+1)+" / 2",if half==0 {"Values to ranges"} else {"Results to concurrency"})
  for j in range(6*half,6*half+6) {
    let col=tones.at(calc.rem(j,4))
    v(8pt)
    caps(pad(j+1)+"   "+groups.at(j).first(),col:col)
    v(6pt)
    for row in topics.slice(j*6,j*6+6) {
      let (n,title,term,..rest)=row
      go(n+3,block(width:100%,inset:(y:6pt),above:0pt,below:0pt,stroke:(top:.55pt+hair),{
        grid(columns:(1fr,auto,18pt),align:horizon,column-gutter:5pt,
          context {let k=calc.min(1,(cw - 33pt - measure(digits(term,size:11.8pt)).width)/measure(text(size:13.3pt,weight:650,title)).width)
            if k>.84 {text(size:k*13.3pt,weight:650,title)} else {text(size:12.9pt,weight:650,title)}},
          digits(term,col:muted,size:11.8pt),align(end,digits(pad(n+3),col:col)))
      }))
    }
    v(6pt)
  }
  chip(3 - half,if half==0 {"Next index"} else {"First index"})
}
#for row in topics {
  let (n,title,term,headers,decls,call,answer,notes,decision,related)=row
  let i=color(n)
  let col=tones.at(i)
  start(n+3,groups.at(group(n)).first(),pad(n)+" / 72",title,col:col)
  grid(columns:(1fr,auto),align:horizon,digits(term,col:col,size:13.3pt),go(76,digits("Choose ↗",size:11.7pt,col:teal)))
  v(6pt)
  text(size:11.7pt,fill:muted,font:mono,headers)
  if n==62 {
    v(8pt)
    result("Bea 4\nAda 9\nCal 9",tag:"scores.txt")
  }
  v(10pt)
  if decls!="" {
    codebox(decls)
    v(9pt)
    caps("Call",col:col)
    v(6pt)
  }
  codebox(call)
  v(4pt)
  result(answer)
  v(15pt)
  grid(columns:(1fr,auto),caps("Read the code",col:col),go(n+3,digits("↑ Code",col:col)))
  for (piece,note) in notes {
    v(10pt)
    codebox(piece,light:true,i:i)
    v(7pt)
    note
  }
  v(14pt)
  block(width:100%,above:0pt,below:0pt,inset:(left:10pt),stroke:(left:2pt+col),{
    set text(size:12.85pt)
    set par(leading:5.6pt)
    decision
  })
  v(14pt)
  chip(related+3,topics.at(related - 1).at(1),i:i)
  v(9pt)
  grid(columns:(1fr,)*6,gutter:4pt,..range(6).map(k=>{
    let dest=group(n)*6+4+k
    go(dest,block(above:0pt,below:0pt,width:100%,radius:4pt,inset:(y:7pt),fill:if dest==n+3 {nightbg} else {soft.at(i)},
      align(center,digits(pad(dest),col:if dest==n+3 {mint} else {col}))))
  }))
}
#for (i,board) in boards.enumerate() {
  let (title,tag,rows)=board
  let col=tones.at(calc.rem(i,4))
  start(76+i,"Decision table",pad(i+1)+" / 09",title,col:col)
  for (n,name,form,why) in rows {
    go(n+3,block(width:100%,above:0pt,below:0pt,inset:(y:8pt),stroke:(top:.6pt+hair),{
      grid(columns:(1fr,auto),column-gutter:5pt,align:horizon,text(size:13.6pt,weight:710,name),digits(pad(n+3)+" ↗",col:col))
      v(6pt)
      block(width:100%,above:0pt,below:0pt,inset:7pt,radius:5pt,fill:soft.at(calc.rem(i,4)),
        text(font:mono,fill:col,size:12.45pt,weight:610,ligatures:false,form))
      v(5pt)
      text(size:12.8pt,why)
    }))
  }
  v(10pt)
  grid(columns:(1fr,1fr),gutter:4pt,..boards.enumerate().map(((j,b))=>chip(76+j,b.at(1),i:calc.rem(j,4))))
}
#context assert(counter(page).final().first()==total)
