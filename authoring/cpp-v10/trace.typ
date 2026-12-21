#let walkthroughs = (
  // INSERT TRACES
)
#let show-trace(p,i) = {
  let (_,rows,insight) = walkthroughs.find(t=>t.first()==p)
  v(16pt)
  grid(columns:(1fr,auto),align:horizon,caps("Trace the values",col:tones.at(i)),
    if p>=33 and p<=38 {go(52,digits("Mini labs ↗",col:tones.at(i)))} else {
      go(if p>=53 {64} else {59+calc.floor((p - 3)/6)},digits("Pitfalls ↗",col:tones.at(i)))
    })
  v(8pt)
  for (k,pair) in rows.enumerate() {
    let (stage,state) = pair
    block(width:100%,above:0pt,below:0pt,inset:(x:8pt,y:8pt),
      fill:if k==2 {soft.at(i)} else {rgb("#eef2f3")},
      radius:if k==0 {(top:6pt)} else if k==2 {(bottom:6pt)} else {0pt},
      grid(columns:(17pt,93pt,1fr),column-gutter:5pt,align:horizon,
        digits(str(k+1),col:tones.at(i),size:12pt),
        text(size:12.3pt,weight:620,stage),
        text(font:mono,fill:ink,size:12.6pt,weight:550,ligatures:false,state)))
  }
  v(10pt)
  text(size:13.2pt,insight)
}
