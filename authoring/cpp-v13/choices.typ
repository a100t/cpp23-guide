#for (i,section) in choices.enumerate() {
  let (name,brief,rows)=section
  let col=tones.at(calc.rem(i,4))
  pagebreak()
  context assert(here().page()==39+i)
  go(1,[#flag(col)#h(6pt)#caps("Choose a spelling",col:col)])
  h(1fr)
  digits(pad(i+1)+" / 06",col:col)
  v(13pt)
  context {
    let k=calc.min(1,(cw - 2pt)/measure(title(name)).width)
    heading(level:1,title(name,size:k*26.5pt))
  }
  v(10pt)
  text(size:13.3pt,brief)
  v(11pt)
  for (p,task,form,reason) in rows {
    go(p,block(width:100%,inset:(y:9pt),above:0pt,below:0pt,stroke:(top:.55pt+hair),{
      grid(columns:(1fr,auto),align:horizon,text(weight:710,size:13.65pt,task),digits(pad(p)+" ↗",col:col))
      v(6pt)
      block(width:100%,inset:7pt,radius:5pt,fill:soft.at(calc.rem(i,4)),above:0pt,below:0pt,
        text(font:mono,size:12.8pt,weight:600,fill:col,ligatures:false,form))
      v(6pt)
      text(size:12.9pt,reason)
    }))
  }
  v(9pt)
  grid(columns:(1fr,)*6,gutter:4pt,..range(6).map(j=>index-key(pad(j+1),39+j)))
}
