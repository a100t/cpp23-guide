#let find-tabs(titles, offset, active) = grid(columns:(1fr,)*3,gutter:4pt,..titles.enumerate().map(((i,label))=>{
  let dest=offset+i
  go(dest,block(width:100%,above:0pt,below:0pt,radius:5pt,inset:(y:8pt),fill:if dest==active {nightbg} else {soft.at(0)},
    align(center,digits(label,size:11.5pt,col:if dest==active {mint} else {teal}))))
}))
#for (i,section) in syntax-groups.enumerate() {
  let (title,tag,entries)=section
  let col=tones.at(calc.rem(i,4))
  let here-page=signs-page+i
  start(here-page,"Syntax decoder",tag,title,col:col)
  for (n,expression,meaning) in entries {
    go(n+3,block(width:100%,above:0pt,below:14pt,{
      codebox(expression)
      v(7pt)
      meaning
      v(6pt)
      grid(columns:(1fr,auto),column-gutter:5pt,align:horizon,
        text(size:12.3pt,weight:690,fill:col,topics.at(n - 1).at(1)),digits(pad(n+3)+" ↗",col:col))
    }))
  }
  find-tabs(syntax-groups.map(g=>g.at(1)),signs-page,here-page)
  v(6pt)
  chip(words-page,"A–Z lookup")
}
#for (i,section) in word-groups.enumerate() {
  let (name,entries)=section
  let here-page=words-page+i
  start(here-page,"A–Z lookup",pad(i+1)+" / "+pad(word-groups.len()),name)
  text(size:12.6pt,fill:muted)[Read down each column. Tap any name for its example.]
  v(15pt)
  grid(columns:(1fr,1fr),column-gutter:10pt,..entries.chunks(calc.ceil(entries.len()/2)).map(part=>{
    for (term,n) in part {
      let col=tones.at(color(n))
      go(n+3,block(width:100%,inset:(y:9pt),above:0pt,below:0pt,stroke:(top:.55pt+hair),{
        grid(columns:(1fr,20pt),column-gutter:3pt,align:horizon,
          text(size:12.3pt,weight:580,term),align(end,digits(pad(n+3),col:col,size:11.6pt)))
      }))
    }
  }))
  v(15pt)
  find-tabs(word-groups.map(g=>g.first()),words-page,here-page)
  v(6pt)
  chip(signs-page,"Syntax decoder",i:1)
}
