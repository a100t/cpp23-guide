#set page(height:height)
#pagebreak(weak:true)
#banner("Workshops","12 programs","Put the pieces together")
#v(10pt)
Each route joins three related problems. Run any step on its own. The links below the code take you to the rules it uses.
#space
#for (i,route) in routes.enumerate() {
  let col = tones.at(i)
  block(width:100%,above:0pt,below:0pt,inset:(x:8pt,y:7pt),radius:5pt,fill:soft.at(i),[
    #digits(pad(i+1),col:col)#h(8pt)#text(size:14pt,weight:750,fill:col,route)
  ])
  for j in range(3) {
    let offset = 3*i+j
    let dest = 244+offset
    go(dest,block(width:100%,above:0pt,below:0pt,inset:(x:8pt,y:7pt),stroke:(bottom:.5pt+hair),[
      #digits(str(j+1),col:muted)#h(10pt)#text(weight:590,size:13.3pt,projects.at(offset))#h(1fr)#digits(str(dest),col:col)
    ]))
  }
  space
}
#go(218,block(width:100%,radius:5pt,inset:10pt,fill:nightbg,[#text(weight:690,fill:ivory)[Test yourself]#h(1fr)#digits("24 predictions →",col:mint)]))
#set page(height:auto)
