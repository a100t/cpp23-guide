#pagebreak()
#banner("Practice","24 predictions","Read before you run")
#v(11pt)
Trace code on the left or hunt bugs on the right. Choose A, B or C. ↵ marks a new line.
#space
#context {
  let prompts = drills.chunks(2)
  for (j,pair) in prompts.enumerate() {
    let i = tone(j+1)
    let col = tones.at(i)
    let card(k) = go(219+2*j+k,block(width:100%,inset:(x:6pt,y:8pt),radius:5pt,
      fill:if k==0 {soft.at(i)} else {nightbg},above:0pt,below:0pt,
      text(size:12.2pt,weight:670,fill:if k==0 {col} else {ivory},pair.at(k).at(1))))
    grid(columns:(20pt,1fr,1fr),column-gutter:5pt,align:horizon,
      digits(pad(j+1),col:col),card(0),card(1))
    v(4pt)
  }
}
#space
#go(219,block(fill:nightbg,width:100%,radius:6pt,inset:10pt,[#text(fill:ivory,weight:700)[Start the first trace]#h(1fr)#digits("01 / 24 →",col:mint)]))

#set page(height:auto)
#context {
  let examples = query(metadata).map(m=>m.value)
  for (j, drill) in drills.enumerate() {
    let (p,title,prompt,choices,answer,reason) = drill
    let i = tone(1+calc.floor(j/2))
    let col = tones.at(i)
    pagebreak(weak:true)
    context assert(here().page()==219+j)
    go(218,caps("Practice   /   "+(if calc.even(j) {"Trace"} else {"Bug hunt"}),col:col))
    h(1fr)
    digits(pad(j+1)+" / 24",col:muted)
    v(12pt)
    heading(level:2,text(size:23pt,weight:780,tracking:-.55pt,title))
    v(12pt)
    source(examples.at(p - 3).program)
    v(12pt)
    text(weight:620,prompt)
    v(9pt)
    for (k,s) in choices.enumerate() {
      block(width:100%,radius:5pt,above:0pt,below:5pt,fill:soft.at(i),inset:10pt,
        grid(columns:(23pt,1fr),align:horizon,digits(("A","B","C").at(k),col:col),digits(s,size:13.2pt)))
    }
    v(9pt)
    go(p,block(width:100%,radius:6pt,above:0pt,below:0pt,inset:12pt,fill:nightbg,[
      #text(fill:ivory,weight:730)[Check my prediction]#h(1fr)#digits("Answer ↗",col:bright.at(i))]))
    v(11pt)
    grid(columns:(1fr,auto),go(218,digits("All challenges",col:col)),
      go(if j==23 {219} else {220+j},digits(if j==23 {"Start over →"} else {"Next →"},col:col)))
  }
}
