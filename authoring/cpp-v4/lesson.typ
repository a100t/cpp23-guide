// One continuous phone-width page per program. Each excerpt is followed by its explanation.
#let excerpt(s, body, i) = {
  block(width:100%,above:0pt,below:0pt,inset:(x:10pt,y:8pt),radius:5pt,fill:soft.at(i),{
    let longest = calc.max(..s.split("\n").map(line => line.len()))
    let fs = calc.min(13.9pt, (cw - 21pt) / (.56 * longest))
    assert(not strict or fs >= 11.55pt, message:"Shorten excerpt: "+s)
    show raw.where(block:true): set text(font:mono, size:fs, weight:545, ligatures:false)
    set raw(theme:day)
    set par(leading:5pt)
    raw(s, lang:"cpp", block:true)
  })
  v(8pt)
  body
}
#let experiment(old,new,result,answer,i) = {
  block(width:100%,above:0pt,below:0pt,fill:nightbg,radius:(top:7pt),inset:(x:11pt,y:11pt),{
    let code(s) = text(font:mono, size:13.1pt,weight:475,fill:ivory,ligatures:false,s)
    grid(columns:(17pt,1fr),row-gutter:8pt,align:horizon,
      digits("−",col:honey,size:14pt),code(old),
      digits("+",col:mint,size:14pt),if new=="~" {text(fill:mint,size:12pt,"Remove the marked text.")} else {code(new)})
  })
  if result == "!" or result == "!!" or result == "" {
    block(width:100%,above:0pt,below:0pt,fill:rgb("#1b3249"),radius:(bottom:7pt),inset:(x:11pt,y:8pt),
      if result=="!!" {caps("Linker error",col:honey)} else if result=="!" {caps("Does not compile",col:honey)} else {caps("No output",col:bright.at(i))})
  } else {output(result,i)}
  v(10pt)
  answer
}
#let lesson(p, name, term, rel, program, value, body, why, intro, a, b, d, insight, old, new, result, answer, tag, note) = {
  pagebreak(weak: true)
  let c = chapter(p)
  let i = tone(c)
  let col = tones.at(i)
  if p < 6 {
    let name = go(2,[#flag(col)#h(5pt)#caps("The essentials",col:col)])
    grid(columns:(1fr,auto),if p==3 {heading(level:1,name)} else {name},digits(pad(p - 2)+" / 03",col:muted))
  } else {topline(c,p - start(c) + 1)}
  v(14pt)
  context {
    let scale = calc.min(1, (cw - 2pt) / measure(title(name)).width)
    assert(not strict or scale > .815, message: "Shorten title: " + name)
    heading(level: 2, title(name, size: 26.5pt * scale))
  }
  metadata((page: p, name: name, term: term, rel: rel))
  v(13pt)
  source(program, connected: true)
  output(value, i)
  v(13pt)
  body
  v(19pt)
  context {
    let subhead(sz) = text(size:sz,weight:775,tracking:-.32pt,why)
    let scale = calc.min(1,(cw - 52pt) / measure(subhead(18pt)).width)
    grid(columns:(1fr,auto),column-gutter:8pt,align:horizon,
      subhead(calc.max(16.1pt,scale * 18pt)),
      go(p,digits("↑ Code",col:col,size:11.9pt)))
  }
  v(9pt)
  intro
  for (s,explanation) in (a,b,d) {
    v(13pt)
    excerpt(s,explanation,i)
  }
  v(12pt)
  insight
  v(19pt)
  grid(columns:(1fr,auto),align:horizon,
    text(size:17pt,weight:765,tracking:-.28pt,"Change one thing"),
    go(p,digits("↑ Code",col:col,size:11.9pt)))
  v(9pt)
  experiment(old,new,result,answer,i)
  v(15pt)
  detail(tag,note,i,rel)
}
