#let capstone-index() = {
  pagebreak()
  context assert(here().page()==45)
  flag(teal)
  h(6pt)
  caps("12 exercises  /  48 cases",col:teal)
  v(11pt)
  heading(level:1,title("Write the function"))
  v(9pt)
  [Use the signature in `work.cpp`. Replace the `#error` line. The four calls below it check your code. A passing run is silent.]
  for (j,group) in labs.chunks(4).enumerate() {
    v(15pt)
    caps(("Text & paths","Searching & reduction","Lifetime & concurrency").at(j),col:tones.at(j))
    v(6pt)
    for (k,lab) in group.enumerate() {
      let p=46+j*4+k
      go(p,block(width:100%,above:0pt,below:0pt,stroke:(top:.55pt+hair),inset:(y:8pt),[
        #grid(columns:(1fr,24pt),align:horizon,text(size:13.6pt,weight:700,lab.first()),digits(str(p),col:tones.at(j)))
        #v(5pt)
        #text(size:12.7pt,lab.at(1))
        #v(6pt)
        #digits(str(p - 9)+"/work.cpp",col:tones.at(j),size:11.8pt)
      ]))
    }
  }
}
