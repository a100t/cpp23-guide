#let jump-row(dest, name, term, p, i, extra: false, issue:false) = context {
  let col = tones.at(i)
  let label = text(size:13.2pt,weight:if extra {720} else {550},name)
  let sub = digits(term,size:11.55pt,col:if extra {col} else {muted})
  let k = calc.min(1,(cw - 43pt - measure(sub).width)/measure(label).width)
  assert(not strict or k >= .846,message:"Long index entry: "+name)
  link(dest,block(width:100%,above:0pt,below:0pt,inset:(x:4pt,y:if issue {7.6pt} else {9pt}),
    stroke:if extra {none} else {(top:.55pt+hair)},fill:if extra {soft.at(i)} else {none},radius:if extra {5pt} else {0pt},
    grid(columns:(1fr,auto,29pt),align:horizon,
      text(size:k*13.2pt,weight:if extra {735} else {550},fill:if extra {col} else {ink},name),
      sub,align(end,digits(pad(p),col:col,size:12.25pt)))))
}
#let pos(p) = (page:p,x:0pt,y:0pt)
#context {
  let list = query(metadata)
  assert(list.len() == 159)
  if strict {
    for m in list {
      assert(m.value.page == m.location().page(), message: "Check pagination before " + m.value.name)
    }
  }
  let all = list.map(m=>m.value)
  for j in range(12) {
    let c = j + 1
    let i = tone(c)
    let col = tones.at(i)
    pagebreak()
    banner("Chapter index","Chapter "+pad(c),chapters.at(j))
    v(11pt)
    go(start(c),block(width:100%,above:0pt,below:0pt,radius:5pt,inset:9pt,fill:nightbg,[
      #text(weight:690,size:12.9pt,fill:ivory)[Start chapter →]
      #h(1fr)#digits(pad(start(c))+" – "+pad(start(c)+12),col:bright.at(i))
    ]))
    space
    for row in all.slice(start(c)-3,start(c)+10) {
      jump-row(pos(row.page),row.name,row.term,row.page,i,extra:row.page==start(c)+12)
    }
    space
    caps("Jump to chapter",col:col)
    v(7pt)
    tabs(range(1,13).map(pad),162,162+j,cols:6)
  }
  let fixes=all.filter(row=>row.fix!=none)
  assert(fixes.len()==32)
  for i in range(2) {
    pagebreak()
    banner("Error finder","GCC 14.2  /  "+str(i+1)+" of 2",if i==0 {"Types & objects"} else {"Library & templates"})
    v(10pt)
    [Tap a symptom to jump to the failed edit. Read the diagnostic, then apply the repair to that version.]
    space
    for row in fixes.slice(i*16,(i+1)*16) {
      [#jump-row(label("edit-"+str(row.page)),row.fix,row.term,row.page,tone(chapter(row.page)),issue:true)#label("fix-"+row.fix)]
    }
    space
    tabs(("Types & objects","Library & templates"),174,174+i,cols:2)
  }
  pagebreak()
  banner("In context","12 case studies","Read the whole program")
  v(10pt)
  [Predict the output. Each case links back to the two lessons it draws on.]
  space
  let cases = all.filter(item => item.case!=none)
  assert(not strict or cases.len()==12)
  for row in cases {
    let i = tone(chapter(row.page))
    go(row.page,block(width:100%,breakable:false,inset:(y:4pt),above:0pt,below:0pt,stroke:(top:.55pt+hair),
      grid(columns:(25pt,1fr,auto),column-gutter:7pt,align:horizon,
        block(width:100%,fill:soft.at(i),inset:(y:6pt),radius:4pt,align(center,digits(pad(chapter(row.page)),col:tones.at(i)))),
        [#text(size:13.25pt,weight:715,row.name)#v(3pt)#text(size:11.75pt,fill:muted,row.case.map(r=>r.last()).join("   +   "))],
        digits(pad(row.page),col:tones.at(i)))))
  }
  space
  go(174,block(width:100%,inset:9pt,fill:nightbg,radius:6pt,[#text(fill:ivory,weight:670)[Find a diagnostic]#h(1fr)#digits("32 repairs →",col:mint)]))
}
