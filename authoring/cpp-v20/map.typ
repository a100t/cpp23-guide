#start(1,"C++23   /   Field guide","EDITION "+str(edition),"Modern C++23")
#grid(columns:(1fr,1fr),gutter:6pt,
  chip(words-page,"A–Z lookup"),chip(signs-page,"Read syntax",i:1),
  chip(first-table,"Compare options",i:2),chip(practice-page,"Write a function",i:3),
  chip(2,"Index · 01–"+pad(6*split)),chip(3,"Index · "+pad(6*split+1)+"–"+pad(topics.len()),i:1))
#for (j,path) in paths.enumerate() {
  let (task,chapters)=path
  let col=tones.at(calc.rem(j,4))
  v(18pt)
  caps(task,col:col)
  v(6pt)
  for (ch,name) in chapters {
    let p=4+(ch - 1)*6
    go(p,block(width:100%,inset:(y:8pt),above:0pt,below:0pt,stroke:(top:.55pt+hair),{
      grid(columns:(1fr,auto),align:horizon,text(size:13.8pt,weight:685,name),digits(pad(p)+"–"+pad(p+5),col:col))
    }))
  }
}
#v(18pt)
#caps("Quick decisions",col:teal)
#v(8pt)
#grid(columns:(1fr,1fr),gutter:5pt,..boards.enumerate().map(((i,entry))=>chip(first-table+i,entry.at(1),i:calc.rem(i,4))))
#v(13pt)
#text(size:12pt,fill:muted)[*Call* shows the body of `main`. The headers above the code and the source archive give you the complete program.]
