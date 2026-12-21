#let total = 40
#let nav(p, t) = go(p,block(width:100%,inset:(y:9pt),above:0pt,below:0pt,
  align(center,text(weight:650,fill:teal,size:11.6pt,t))))
#let foot(p) = {
  rule()
  grid(columns:(38pt,42pt,53pt,49pt,1fr,auto),align:horizon,
    nav(2,"Map"),nav(3,"Run"),nav(34,"Project"),nav(39,"Syntax"),
    nav(if p==40 {2} else {p+1},"Next →"),digits(pad(p)+" / 40",size:11pt))
}
#let top(p,section,topic,title-text,i:0) = {
  pagebreak(weak:true)
  context assert(here().page()==p,message:"Check page "+str(p))
  let col=tones.at(i)
  grid(columns:(1fr,auto),align:horizon,
    go(2,[#flag(col)#h(5pt)#caps(section,col:col)]),digits(topic,size:11.7pt,col:muted))
  v(12pt)
  context {
    let size=calc.min(1,(cw - 1pt)/measure(title(title-text)).width)
    assert(size>.76,message:"Title too long: "+title-text)
    heading(level:1,title(title-text,size:size*26.5pt))
  }
  v(12pt)
}
#let tile(p,t,n,i) = go(p,block(width:100%,inset:10pt,above:0pt,below:0pt,
    fill:soft.at(i),radius:6pt,grid(columns:(1fr,auto),align:horizon,
    text(weight:735,fill:tones.at(i),size:13pt,t),digits(n,col:tones.at(i)))))
#let io(label,value) = block(width:100%,above:0pt,below:0pt,inset:(x:10pt,y:8pt),
  fill:rgb("#203751"),grid(columns:(67pt,1fr),align:horizon,
    caps(label,col:mint),text(font:mono,size:13pt,weight:600,fill:ivory,ligatures:false,value)))
#let section(s,i) = {
  v(15pt)
  caps(s,col:tones.at(i))
  v(8pt)
}
#let lesson(n,title,unit,term,example,input,answer,notes,rule,task,trial,expected) = {
  let i=calc.rem(calc.floor((n - 1)/6),4)
  top(n+3,unit,pad(n)+" / 30",title,i:i)
  metadata((n:n,title:title,unit:unit))
  source(example,connected:true)
  if input!="" {io(if n==25 {"data.txt"} else {"Input"},input)}
  io("Output",answer)
  v(14pt)
  grid(columns:(1fr,auto),align:horizon,digits(term,size:12.7pt,col:tones.at(i)),go(n+3,digits("↑ Code",col:tones.at(i))))
  for (line,why) in notes {
    v(10pt)
    excerpt(line,why,i)
  }
  v(11pt)
  rule
  v(15pt)
  block(width:100%,inset:11pt,above:0pt,below:0pt,fill:soft.at(i),radius:(top:7pt),{
    let col=tones.at(i)
    grid(columns:(1fr,auto),align:horizon,caps("Write it",col:col),digits("work/"+pad(n)+".cpp",size:12pt,col:col))
    v(9pt)
    task
  })
  if trial!="" {io(if n==25 {"data.txt"} else {"Input"},trial)}
  io("Expected",expected)
  v(10pt)
  go(3,digits("python check.py "+pad(n),size:12.6pt,col:teal))
  h(1fr)
  if n < 30 {go(n+4,digits("Lesson "+pad(n+1)+" →",col:teal))} else {go(34,digits("Build it →",col:teal))}
}
#[
  #set page(fill:deep,margin:(x:edge,y:24pt))
  #set text(fill:ivory)
  #flag(mint)#h(6pt)#caps("Write modern C++",col:mint)#h(1fr)#digits("EDITION  11",col:mint)
  #v(23pt)
  #text(size:92pt,weight:820,tracking:-4pt)[C++#text(fill:mint)[23]]
  #v(7pt)
  #text(size:24pt,weight:710,tracking:-.6pt)[From a blank file]
  #v(1fr)
  #artwork()
  #v(1fr)
  #text(size:16.5pt,weight:660)[30 lessons. 30 programs you write.]
  #v(9pt)
  #text(size:13.5pt,fill:rgb("#c5d4e3"))[Start with a line of output. Finish with a working inventory tool built across three source files.]
  #v(16pt)
  #line(length:100%,stroke:.65pt+rgb("#466179"))
  #v(10pt)
  #grid(columns:(1fr,1fr,auto),..((2,"Map →"),(3,"Set up →"),(4,"Start writing →")).map(((p,t))=>go(p,text(fill:mint,weight:690,t))))
]
#set page(footer:context foot(here().page()),footer-descent:23%)
#set page(height:auto)
#top(2,"Course map","30 lessons","What you’ll write")
#tile(3,"Compile your first file","03",0)
#v(14pt)
#context {
  let lessons=query(metadata).map(m=>m.value)
  assert(lessons.len()==30)
  for (i,group) in lessons.chunks(6).enumerate() {
    let col=tones.at(calc.rem(i,4))
    caps(group.first().unit,col:col)
    v(7pt)
    for row in group {
      go(row.n+3,block(width:100%,above:0pt,below:0pt,inset:(y:7pt),stroke:(top:.5pt+hair),
        grid(columns:(24pt,1fr,21pt),align:horizon,digits(pad(row.n),col:col),text(size:13.3pt,weight:610,row.title),digits(pad(row.n+3),col:muted))))
    }
    v(13pt)
  }
}
#tile(34,"Build Stockroom","34 – 38",1)
#v(6pt)
#grid(columns:(1fr,1fr),gutter:6pt,tile(39,"Syntax","39",2),tile(40,"Older code","40",3))

#top(3,"Setup","Start here","Compile a file")
#source(```cpp
#include <iostream>

int main() {
    std::cout << "ready\n";
}
```,connected:true)
#io("Output","ready")
#v(11pt)
Type the program into `main.cpp`. Open a terminal in that directory. Use GCC 14.2 with its C++ library or another compiler and library with equivalent C++23 support.
#section("Build, then run",0)
#source(```sh
g++ -std=c++23 -Wall -Wextra -pthread \
    main.cpp -o app
./app
```)
#v(10pt)
The compiler translates your source. The linker connects it to library code and creates `app`. In PowerShell, write the build command on one line without the backslash, then run `.\app.exe`.
#section("Practice kit",1)
#source(```sh
python check.py 01 --demo
python check.py 01
```)
#v(9pt)
Extract the examples ZIP first. Run the first command in its top folder. Edit `work/01.cpp`, save it, then run the second. The checker uses Python 3.10+ and your real C++ compiler. It compares results, so different correct implementations can pass.
#v(10pt)
The exercise tells you what to write. Keep any supplied caller. A blank file means start from scratch. Compare with `solutions/01.cpp` after trying. Use small, representable inputs in these examples.
#v(10pt)
When `while` reads until input ends, signal EOF with Ctrl+D on Unix or Ctrl+Z then Enter in a Windows console. The checker supplies EOF for you.
#v(10pt)
On MinGW GCC 14 add `-lstdc++exp` when linking programs that use `<print>`. The checker handles this.
#v(15pt)
#tile(4,"Write your first two lines","01 →",0)
