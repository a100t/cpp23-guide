#for (i,route) in paths.enumerate() {
  let (heading-text,order)=route
  let col=tones.at(calc.rem(i,4))
  pagebreak()
  context assert(here().page()==58+i)
  grid(columns:(1fr,auto),align:horizon,go(1,caps("Find by intent",col:col)),digits(pad(i+1)+" / 06",col:muted))
  v(12pt)
  context {
    let k=calc.min(1,(cw - 2pt)/measure(title(heading-text)).width)
    heading(level:1,title(heading-text,size:k*26.5pt))
  }
  v(9pt)
  text(size:12.8pt)[Tap any answer to open the program it changes.]
  v(13pt)
  for id in order {
    let (p,topic,goal,prompt,key,target,answer,note)=tasks.at(id - 1)
    go(p,block(width:100%,above:0pt,below:15pt,{
      grid(columns:(1fr,auto),align:horizon,text(size:13.6pt,weight:725,topic),digits(pad(p)+" ↗",col:col))
      v(6pt)
      text(size:12.8pt,goal)
      v(8pt)
      codebox(answer)
      v(3pt)
      output(target)
      v(8pt)
      text(size:12.8pt,note)
    }))
  }
  grid(columns:(1fr,)*6,gutter:4pt,..range(6).map(j=>index-key(pad(j+1),58+j)))
}
