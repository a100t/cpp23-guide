#cap(52,"Mini labs","Six standalone files","Test one boundary")
Run these programs separately. Each isolates a decision from the Timebox project. Tap the dark heading for the full example or the file name to see the same rule in the project.
#v(12pt)
#context {
  let all = query(metadata).map(m=>m.value)
  for (i,row) in all.slice(36).enumerate() {
    let file=all.at(30+i)
    let (old,new,answer)=row.edit
    go(row.p,block(width:100%,above:0pt,below:0pt,fill:nightbg,radius:(top:6pt),inset:9pt,[
      #text(fill:ivory,weight:700,size:13.3pt,row.name)#h(1fr)#digits(str(row.p)+" ↗",col:mint)]))
    for (code,value) in ((old,row.result),(new,answer)) {
      go(row.p,block(width:100%,above:0pt,below:0pt,inset:8pt,stroke:(bottom:.55pt+hair),
        grid(columns:(1fr,auto),column-gutter:6pt,digits(if code=="~" {"(removed)"} else {code},col:teal),inline-result(value))))
    }
    v(6pt)
    go(file.p,[#digits(file.term,col:muted)#h(1fr)#digits("Project · "+str(file.p)+" ↗",col:teal)])
    v(14pt)
  }
}

// INSERT LABS

#let pitfalls = (
  // INSERT PITFALLS
)
#for (i,group) in pitfalls.chunks(6).enumerate() {
  cap(59+i,"Common pitfalls",str(i+1)+" / 6",if i==5 {"Command-line tools"} else {sections.at(i)})
  text(size:12.6pt,fill:muted)[The dark block shows the misstep and its result. The green line meets the stated goal.]
  v(13pt)
  for (p,term,goal,line,wanted,effect,reason) in group {
    go(p,block(width:100%,above:0pt,below:15pt,{
      grid(columns:(1fr,auto),align:horizon,text(weight:710,size:13.7pt,term),digits(pad(p)+" ↗",col:teal))
      v(6pt)
      text(size:12.7pt,goal)
      v(7pt)
      block(width:100%,above:0pt,below:0pt,inset:9pt,fill:nightbg,radius:(top:6pt),{
        show raw.where(block:true): set text(font:mono,size:12.1pt,ligatures:false,fill:ivory)
        raw(line,lang:"cpp",block:true)
        v(6pt)
        digits("→ "+effect,col:honey,size:12.4pt)
      })
      block(width:100%,above:0pt,below:0pt,inset:9pt,fill:soft.at(0),radius:(bottom:6pt),
        text(font:mono,weight:600,size:12.4pt,ligatures:false,fill:teal,wanted))
      v(7pt)
      text(size:13pt,reason)
    }))
  }
  grid(columns:(1fr,)*6,gutter:4pt,..range(6).map(j=>panel(59+j,pad(j+1),"",calc.rem(j,4))))
}
#context assert(counter(page).final().first()==total)
