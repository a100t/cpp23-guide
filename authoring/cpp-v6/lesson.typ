// The first input is a control. The second distinguishes the two implementations.
#let check-pair(review, i) = {
  let (_, token, control, same, probe, before, after) = review
  let col = tones.at(i)
  v(17pt)
  grid(columns: (1fr,auto),align:horizon,
    text(weight:750,size:17pt,tracking:-.3pt,"Would your test catch it?"),
    go(211,digits("Reviews ↗",col:col,size:11.9pt)))
  v(10pt)
  [Replace #raw(token) in both versions. Compare the original with the fix.]
  v(10pt)
  let row(a,b,c,first:false,hit:false) = {
    let cell(x) = if first {caps(x,col:ivory)} else {digits(x,size:12.9pt,col:if hit {col} else {ink})}
    block(width:100%,above:0pt,below:0pt,inset:(x:11pt,y:10pt),
      radius:if first {(top:6pt)} else if hit {(bottom:6pt)} else {0pt},
      fill:if first {nightbg} else if hit {soft.at(i)} else {rgb("#eaf0f2")},
      grid(columns:(1.35fr,1fr,1fr),column-gutter:6pt,align:horizon,cell(a),cell(b),cell(c)))
  }
  row("Input", "Original", "Fixed", first:true)
  row(control, same, same)
  row(probe, before, after, hit:true)
}
#let lesson-nav(p, c, reviewing) = {
  v(16pt)
  let button(n, s) = go(n,block(width:100%,inset:(y:9pt),radius:5pt,fill:rgb("#eaf0f2"),
    align(center,text(weight:680,fill:teal,size:11.7pt,s))))
  grid(columns:(1fr,1.2fr,1fr),column-gutter:5pt,
    button(p,"↑ Code"),
    if reviewing or p < 6 {button(211,"All reviews")} else {button(start(c)+14,"Review "+pad(c))},
    if p==185 {button(212,"A–Z →")} else {button(p+1,"Next →")})
}
