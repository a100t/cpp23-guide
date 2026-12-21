#let output(s) = block(width:100%,above:0pt,below:0pt,inset:(x:10pt,y:8pt),radius:5pt,
  fill:rgb("#203751"),grid(columns:(56pt,1fr),align:horizon,
    caps("Output",col:mint),text(font:mono,size:13pt,weight:610,fill:ivory,ligatures:false,s)))
#let practice(n) = {
  let (name,includes,source,result,rule,old,new,other,why)=runs.at(n)
  v(12pt)
  text(size:15.4pt,weight:720,fill:teal,name)
  v(6pt)
  text(size:11.7pt,font:mono,fill:muted,includes)
  v(9pt)
  codebox(source)
  v(3pt)
  output(result)
  v(9pt)
  rule
  v(14pt)
  grid(columns:(1fr,auto),align:horizon,caps("One change",col:teal),go(39,digits("Decisions ↗",col:teal)))
  v(7pt)
  block(width:100%,above:0pt,below:0pt,inset:10pt,radius:6pt,fill:nightbg,{
    let token(s) = text(font:mono,fill:ivory,ligatures:false,size:12.6pt,s)
    grid(columns:(15pt,1fr),row-gutter:6pt,align:horizon,
      digits("−",col:honey),token(old),digits("+",col:mint),token(new))
  })
  v(3pt)
  output(other)
  v(9pt)
  why
  v(17pt)
  line(length:100%,stroke:.65pt+hair)
  v(12pt)
  grid(columns:(1fr,auto),align:horizon,caps("Related forms",col:teal),go(n+3,digits("↑ Example",col:teal)))
}
