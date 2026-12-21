#let transfer(n) = {
  let (p,topic,goal,prompt,key,target,answer,note)=tasks.at(n)
  v(16pt)
  block(width:294pt,above:0pt,below:0pt,fill:soft.at(1),radius:6pt,inset:9pt,{
    grid(columns:(1fr,auto),align:horizon,caps("Write it · "+pad(n+1),col:tones.at(1)),go(key,digits("Answer · "+str(key)+" ↗",col:tones.at(1))))
    v(7pt)
    text(size:12.8pt,goal)
    v(7pt)
    set par(leading:4.5pt)
    text(size:12.1pt,font:mono,fill:ink,weight:600,ligatures:false,prompt)
    v(7pt)
    grid(columns:(50pt,1fr),align:horizon,caps("Target",col:muted),digits(target,col:teal))
  })
}
#let index-routes() = {
  v(12pt)
  caps("Find by intent  /  six paths",col:teal)
  v(6pt)
  grid(columns:(1fr,1fr),gutter:5pt,..paths.enumerate().map(((j,pair))=>go(58+j,
    block(width:100%,above:0pt,below:0pt,inset:7pt,radius:5pt,fill:nightbg,
      grid(columns:(1fr,16pt),column-gutter:5pt,align:horizon,text(fill:ivory,size:12.2pt,weight:680,pair.first()),digits(str(j+58),col:mint))))))
}
