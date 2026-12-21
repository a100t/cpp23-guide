#cap(39,"Build & test","GCC 14.2","Run the code")
#source(```sh
g++ -std=c++23 -Wall -Wextra -pthread \
    p003/main.cpp -o demo
./demo
```)
#v(10pt)
From the extracted examples directory, compile one file at a time. #ref(3) prints `cart 2  preview 3`. Replace `main.cpp` with `edit.cpp` for the second run. On MinGW GCC 14 append `-lstdc++exp` to the compiler command.
#v(18pt)
#caps("Timebox  /  from the timebox folder",col:teal)
#v(8pt)
#source(```sh
cmake -S . -B build -G Ninja
cmake --build build
ctest --test-dir build --output-on-failure
./build/timebox < sample.txt
```)
#v(9pt)
Use CMake 3.20+, Ninja and a C++23 compiler. In PowerShell the last command is `Get-Content sample.txt | ./build/timebox.exe`.
#v(14pt)
#source(```text
test:3
build:5
build:7
```,connected:true)
#output("build 12\\ntest 3",0)
#v(11pt)
The two build entries combine. The map orders the keys. Now change `build:7` to `build:7s`. Expect `3: minutes` on stderr, exit 1 and no partial report.
#v(14pt)
#panel(40,"Make the first change","→",1)

#cap(40,"Timebox","Your turn","Three change requests")
#source(```sh
./build/requests
```,connected:true)
#output("separator fail\\ncomments fail\\nzero fail",1)
#v(10pt)
These are new requirements. The existing tests must stay green. Read `requests.cpp`, then make one change at a time.
#v(16pt)
#excerpt("test=3\ntest:4",[Accept `=` as well as `:`. Both rows describe the same task. The report must print `test 7`. Which file owns the delimiter?],0)
#v(14pt)
#excerpt("# day one\ntest:3",[Ignore lines that start with `#`. The report must print `test 3`. If the second line is invalid, the error must still report line 2.],1)
#v(14pt)
#excerpt("idle:0\ntest:1",[Hide zero totals by default. Print only `test 1`. Don’t discard a zero record: an explicit minimum of zero must still work.],2)
#v(17pt)
#source(```sh
cmake --build build
ctest --test-dir build --output-on-failure
./build/requests
```)
#v(9pt)
Rebuild after every edit. The number of failing requests should fall from three to zero.
#v(14pt)
#panel(41,"Compare the patches","→",2)

#cap(41,"Timebox","Solutions","Three small patches")
// PATCHES
#v(18pt)
#source(```sh
./build/requests
```,connected:true)
#output("separator pass\\ncomments pass\\nzero pass",0)
#v(10pt)
Compare your changes with `solution/` in the ZIP. If your code differs but passes the tests, try `build:7s`, `test=3:4` and an empty file before deciding it’s equivalent.
#v(15pt)
#panel(33,"Trace the complete call again","33",0)

#cap(42,"Quick reference","Reading code","What am I looking at?")
#for (piece,meaning,p) in (
  ("Order& cart", "A required alias. Writes reach the caller.",3),
  ("const Job& job", "A read-only path to a borrowed object.",4),
  ("Tab* active", "An address. Check the null and lifetime contracts.",5),
  ("auto& [key, value]", "Unpack a stored entry without copying it.",6),
  ("Wallet(int n) : cents_(n)", "Initialize the member before the body.",7),
  ("std::move(owner)", "Permit a move. Look for the receiving operation.",12),
  ("[tax](int price)", "One value saved now, one supplied at the call.",21),
  ("template<class T>", "Substitute a concrete type at a call site.",22),
  ("log.write(message)", "If virtual, find the concrete object at construction.",24),
  ("std::expected<T, E>", "A value or an error. Test the state before access.",30),
  ("timebox::parse(line)", "Follow the namespace to the declaration, then the definition.",35),
) {
  go(p,block(width:100%,above:0pt,below:0pt,stroke:(top:.6pt+hair),inset:(y:9pt),[
    #digits(piece,col:teal,size:13.5pt)#h(1fr)#digits(pad(p),col:teal)
    #v(5pt)
    #text(size:12.9pt,meaning)
  ]))
}

#for i in range(2) {
  cap(43+i,"Program index",str(i+1)+" / 2",if i==0 {"Calls, owners & data"} else {"Interfaces to project"})
  context {
    let all = query(metadata).map(m=>m.value)
    assert(all.len()==36)
    for j in range(3*i,3*i+3) {
      let col=tones.at(calc.rem(j,4))
      caps(sections.at(j),col:col)
      v(7pt)
      for row in all.slice(6*j,6*j+6) {
        go(row.p,block(width:100%,above:0pt,below:0pt,stroke:(top:.55pt+hair),inset:(y:7pt),
          grid(columns:(1fr,auto),align:horizon,[
            #text(weight:690,size:13.5pt,row.name)
            #v(4pt)
            #digits(row.term,col:muted,size:12pt)
          ],digits(pad(row.p),col:col,size:13pt))))
      }
      v(14pt)
    }
  }
  panel(if i==0 {44} else {43},if i==0 {"Next index"} else {"Previous index"},"↗",i)
}
#let inline-result(s) = text(size:12pt,weight:690,font:mono,fill:muted,s.split("\\n").join(" ↵ "))
#context {
  let entries=query(metadata).map(m=>m.value)
  for i in range(5) {
    cap(45+i,"Compare",str(i+1)+" / 5",sections.at(i))
    for row in entries.slice(6*i,6*i+6) {
      let (old,new,changed)=row.edit
      go(row.p, block(width:100%,above:0pt,below:11pt,breakable:false,{
        grid(columns:(1fr,auto),text(weight:720,size:13.6pt,row.term),digits(pad(row.p)+" ↗",col:teal))
        v(6pt)
        for (piece,answer,shade) in ((old,row.result,2),(new,changed,0)) {
          block(width:100%,fill:soft.at(shade),above:0pt,below:0pt,inset:(x:9pt,y:7pt),{
            text(font:mono,ligatures:false,weight:600,size:13.1pt,fill:tones.at(shade),if piece=="~" {"(line removed)"} else {piece})
            v(4pt)
            inline-result(answer)
          })
        }
      }))
    }
    grid(columns:(1fr,)*5,gutter:4pt,..range(5).map(j=>panel(45+j,pad(j+1),"",calc.rem(j,4))))
  }
}
#let glossary = (
  // LOOKUP
)
#for (j,group) in glossary.chunks(36).enumerate() {
  cap(50+j,"A–Z lookup",str(j+1)+" / 2",group.first().first()+" – "+group.last().first())
  grid(columns:(1fr,1fr),column-gutter:10pt,..group.chunks(18).map(col=>{
    for (term,p) in col {
      go(p,block(width:100%,above:0pt,below:0pt,stroke:(top:.5pt+hair),inset:(y:9pt),
        grid(columns:(1fr,18pt),align:horizon,text(size:12.75pt,weight:585,term),digits(pad(p),col:teal))))
    }
  }))
  v(12pt)
  panel(51 - j,if j==0 {"Second half"} else {"First half"},"↗",0)
}
#context assert(counter(page).final().first()==total)
