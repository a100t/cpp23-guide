  if fix != none {
    let (index, clue, before, after, outcome, reason) = fix
    block(width:100%,above:0pt,below:0pt,fill:rgb("#322939"),radius:(bottom:7pt),inset:(x:11pt,y:10pt),{
      set par(leading:5.2pt)
      caps(if result=="!!" {"Linker error"} else {"Compile error"},col:honey)
      h(1fr)
      link(label("fix-"+index),caps("GCC 14.2  /  Finder ↗",col:ivory))
      v(7pt)
      text(font:mono,weight:490,fill:white,size:12.65pt,ligatures:false,clue)
    })
    v(10pt)
    answer
    v(14pt)
    caps("Repair the edited version",col:tones.at(i))
    v(8pt)
    for (sign,s,tint,colour) in (("−",before,rgb("#fff0e5"),tones.last()),("+",after,soft.first(),teal)) {
      let lines = s.split("\n")
      let longest = calc.max(..lines.map(t=>t.len()))
      let fs = calc.min(13pt,(cw - 31pt) / (.56 * longest))
      assert(not strict or fs >= 11.45pt, message:"Repair too wide: "+s)
      block(width:100%,above:0pt,below:0pt,inset:(x:7pt,y:9pt),fill:tint,
        radius:if sign=="−" {(top:7pt)} else {0pt}, {
          set par(leading:5pt)
          show raw.where(block:true): set text(font:mono, size:fs, weight:490, ligatures:false)
          set raw(theme:day)
          grid(columns:(16pt,1fr),digits(sign,col:colour,size:13pt),raw(s,lang:"cpp",block:true))
      })
    }
    output(outcome,i)
    v(10pt)
    reason
  } else {
    if result == "" {
      block(width:100%,above:0pt,below:0pt,fill:rgb("#1b3249"),radius:(bottom:7pt),inset:(x:11pt,y:8pt),caps("No output",col:bright.at(i)))
    } else {output(result,i)}
    v(10pt)
    answer
  }
}
