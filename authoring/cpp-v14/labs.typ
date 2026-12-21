#capstone-index()
#for (j,lab) in labs.enumerate() {
  let (name,goal,headers,sample,answer,logic,old,new,other,why,cases,related) = lab
  pagebreak()
  context assert(here().page()==46+j)
  let col=tones.at(calc.rem(calc.floor(j/4),4))
  grid(columns:(1fr,auto),align:horizon,go(45,[#flag(col)#h(5pt)#caps("Write it  /  "+pad(j+1),col:col)]),
    go(related,digits("Rule · "+pad(related)+" ↗",col:col)))
  v(11pt)
  context {
    let k=calc.min(1,(cw - 2pt)/measure(title(name)).width)
    heading(level:1,title(name,size:k*26.5pt))
  }
  v(9pt)
  goal
  v(10pt)
  text(size:11.8pt,font:mono,fill:muted,headers)
  v(7pt)
  codebox(sample)
  v(3pt)
  output(answer)
  v(9pt)
  logic
  v(15pt)
  caps("One change",col:col)
  v(7pt)
  block(width:100%,above:0pt,below:0pt,inset:10pt,radius:6pt,fill:nightbg,{
    let token(s)=text(font:mono,fill:ivory,ligatures:false,size:12.6pt,s)
    grid(columns:(15pt,1fr),row-gutter:6pt,align:horizon,
      digits("−",col:honey),token(old),digits("+",col:mint),token(if new=="" {"Remove this line."} else {new}))
  })
  v(3pt)
  output(other)
  v(9pt)
  why
  v(16pt)
  let line(a,b,c) = grid(columns:(1fr,47pt,44pt),column-gutter:3pt,align:horizon,a,align(end,b),align(end,c))
  line(caps("Test call"),caps("Target"),caps("Edit"))
  v(6pt)
  for (call,before,after) in cases {
    block(width:100%,above:0pt,below:0pt,inset:(y:7pt),stroke:(top:.55pt+hair),{
      line(digits(call,col:ink,size:11.8pt),digits(before,col:teal,size:11.8pt),digits(after,col:if after==before {muted} else {tones.last()},size:11.8pt))
    })
  }
  v(12pt)
  grid(columns:(1fr,auto),go(45,digits("All exercises ↑",col:teal)),go(if j==11 {45} else {47+j},digits(if j==11 {"Index ↗"} else {"Next exercise →"},col:teal)))
}
