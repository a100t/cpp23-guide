#pagebreak()
#banner("Code review","12 challenges","It compiles. Is it right?")
#v(11pt)
Find the bug. Of the two extra tests on each page, only one exposes it.
#space
#context {
  let reviews = query(metadata).map(m=>m.value).filter(r=>r.issue!=none)
  assert(reviews.len()==12)
  for (j,r) in reviews.enumerate() {
    let i = tone(j+1)
    let col = tones.at(i)
    go(r.page,block(width:100%,breakable:false,above:0pt,below:0pt,inset:(y:4pt),stroke:(top:.55pt+hair),
      grid(columns:(23pt,1fr,22pt),column-gutter:6pt,align:horizon,
        block(width:100%,inset:(y:6pt),fill:soft.at(i),radius:4pt,align(center,digits(pad(j+1),col:col))),
        [#text(size:12.9pt,weight:700,r.name)#v(3pt)#text(size:11.6pt,fill:muted,r.issue)],
        align(end,digits(pad(r.page),col:col)))))
  }
}
#space
#go(198,block(width:100%,radius:6pt,inset:9pt,fill:nightbg,[#text(fill:ivory,weight:650)[Didn’t compile?]#h(1fr)#digits("Error finder →",col:mint)]))

// Entries below are sorted by spelling, ignoring case and the std:: prefix.
#let lexicon = (
  // INSERT ENTRIES
)
#let groups = lexicon.chunks(34)
#let prefix(s) = upper(s.slice(0,3))
#let labels = groups.map(g=>prefix(g.first().first())+"–"+prefix(g.last().first()))
#let column(entries,i) = {
  for (key,p) in entries {
    let label = context {
      let k = calc.min(1,110pt / measure(text(size:12.55pt,weight:580,key)).width)
      assert(k >= .83,message:"Shorten lookup: "+key)
      text(size:k*12.55pt,weight:580,key)
    }
    go(p,block(width:100%,above:0pt,below:0pt,inset:(x:3pt,y:8pt),stroke:(top:.55pt+hair),
      grid(columns:(1fr,23pt),align:horizon,label,align(end,digits(pad(p),col:tones.at(i),size:11.8pt)))))
  }
}
#for (j,group) in groups.enumerate() {
  pagebreak()
  banner("A–Z lookup",str(j+1)+" of 6",labels.at(j))
  v(10pt)
  text(size:12.3pt,fill:muted)[Read down each column. Tap a term for the program.]
  space
  grid(columns:(1fr,1fr),column-gutter:10pt,
    column(group.slice(0,17),tone(j+1)),column(group.slice(17),tone(j+1)))
  space
  tabs(labels,212,212+j,cols:3)
}
