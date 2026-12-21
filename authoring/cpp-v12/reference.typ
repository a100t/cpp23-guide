#let sheets = (
  // ENTRIES
)
#let groups = ("Bindings & scope", "Functions & lambdas", "Classes & operators", "Templates & constraints", "Containers & ranges", "Expressions & results")
#let index-key(s,p) = go(p,block(width:100%,above:0pt,below:0pt,inset:(x:6pt,y:7pt),fill:nightbg,radius:4pt,
  align(center,digits(s,col:mint,size:12.6pt))))
#let page-count = 38
#let footer(p) = {
  rule()
  let button(n, s) = go(n,block(width:100%,above:0pt,below:0pt,inset:(y:10pt),text(size:11.9pt,weight:685,fill:teal,s)))
  grid(columns:(54pt,68pt,52pt,1fr,auto),align:horizon,
    button(1,"Topics"),button(2,"Symbols"),button(if p==1 {38} else {p - 1},"← Prev"),button(if p==38 {1} else {p+1},"Next →"),
    digits(pad(p)+" / 38",col:muted,size:11.5pt))
}
#set page(height:auto,footer:context footer(here().page()),footer-descent:23%)
#let codebox(s,light:false) = {
  let n=calc.max(..s.split("\n").map(line=>line.len()))
  assert(n<=42,message:"Long line: "+s)
  let fs=calc.min(14pt,(cw - 22pt)/(.56*n))
  block(width:100%,above:0pt,below:0pt,breakable:false,fill:if light {soft.at(1)} else {nightbg},radius:6pt,inset:(x:10pt,y:9pt),{
    set par(leading:5.7pt)
    show raw.where(block:true): set text(font:mono,size:fs,weight:470,ligatures:false,fill:if light {ink} else {ivory})
    set raw(theme:if light {day} else {night})
    raw(s,lang:"cpp",block:true)
  })
}
#flag(teal)#h(6pt)#caps("C++23  /  Edition 12",col:teal)#h(1fr)#digits("180 forms",col:muted)
#v(13pt)
#heading(level:1,title("Syntax index",size:32pt))
#v(9pt)
#grid(columns:(1fr,)*4,gutter:5pt,index-key("&  &&",3),index-key(".*  ->*",11),index-key("T...",26),index-key("Symbols",2))
#for (i,group) in sheets.chunks(6).enumerate() {
  let col=tones.at(calc.rem(i,4))
  v(14pt)
  caps(groups.at(i),col:col)
  v(7pt)
  for (p,title,symbol,..rest) in group {
    go(p,block(width:100%,above:0pt,below:0pt,inset:(y:6pt),stroke:(top:.55pt+hair),
      grid(columns:(1fr,auto,23pt),column-gutter:4pt,align:horizon,text(size:13pt,weight:620,title),
        digits(symbol,col:muted,size:11.8pt),align(end,digits(pad(p),col:col)))))
  }
}
#pagebreak()
#flag(teal)#h(6pt)#caps("C++23  /  Symbols",col:teal)
#v(14pt)
#heading(level:1,title("Same token, different job"))
#v(14pt)
#for (symbol,rows) in (
  ("&  /  &&", (("int& ref = x;", "lvalue reference",3),("int* p = &x;", "address",4),("[&total]", "reference capture",12),("int&& r", "rvalue reference",3),("T&& arg", "can forward",14),("get() &&", "rvalue receiver",18))),
  ("*  /  .*  /  ->*", (("int* p", "pointer",4),("*p = 7;", "dereference",4),("int (*fn)(int)", "function pointer",10),("int Row::*field", "data member pointer",11),("row.*field", "member on object",11),("(ptr->*fn)()", "call via pointer",11))),
  ("::  /  :  /  ->", (("using db::Row;", "qualified name",7),(": text(value)", "member initializer",16),(": public Base", "base class",19),("enum class E : int", "underlying type",15),("auto f() -> T", "return type",9),("{ x } -> C;", "type requirement",25))),
  ("[ ]  /  { }  /  ( )", (("auto& [k, v]", "structured binding",8),("[x = 0]", "init-capture",12),("[[nodiscard]]", "attribute",9),("grid[r, c]", "multi-index call",20),("Row{.id = 7}", "designator",15),("decltype((x))", "expression type",5))),
  ("< >  /  ...  /  |", (("Box<int>", "template argument",21),("[]<class T>", "lambda template",13),("class... Ts", "pack declaration",26),("f(args...)", "pack expansion",26),("(0 + ... + xs)", "left fold",26),("xs | views::take(3)", "range adaptor",30))),
) {
  block(width:100%,above:0pt,below:5pt,inset:7pt,fill:nightbg,radius:4pt,digits(symbol,col:mint))
  for (form,meaning,p) in rows {
    go(p,block(width:100%,above:0pt,below:0pt,inset:(y:6pt),stroke:(bottom:.5pt+hair),
      grid(columns:(136pt,1fr,20pt),align:horizon,digits(form,size:12.55pt,col:teal),text(size:12.45pt,meaning),digits(pad(p),col:muted))))
  }
  v(12pt)
}
#for (p,name,symbol,headers,pre,items,post) in sheets {
  pagebreak()
  context assert(here().page()==p,message:"Check "+name)
  let group=calc.floor((p - 3)/6)
  let col=tones.at(calc.rem(group,4))
  grid(columns:(1fr,auto),align:horizon,
    go(1,[#flag(col)#h(5pt)#caps(groups.at(group),col:col)]),
    go(2,digits(symbol,col:col,size:12pt)))
  v(12pt)
  context {
    let k=calc.min(1,(cw - 2pt)/measure(title(name)).width)
    assert(k>.80,message:"Long title: "+name)
    heading(level:1,title(name,size:k*26.5pt))
  }
  if headers!="" {
    v(6pt)
    digits(headers,size:11.8pt,col:muted)
  }
  if pre!="" {
    v(11pt)
    codebox(pre,light:true)
  }
  for (s,gloss) in items {
    v(12pt)
    codebox(s)
    v(6pt)
    text(size:13pt,gloss)
  }
  if post!="" {
    v(8pt)
    codebox(post,light:true)
  }
  v(16pt)
  grid(columns:(1fr,)*6,gutter:4pt,..sheets.slice(group*6,group*6+6).map(row=>{
    let dest=row.first()
    go(dest,block(width:100%,above:0pt,below:0pt,inset:(y:7pt),fill:if p==dest {nightbg} else {soft.at(calc.rem(group,4))},radius:4pt,
      align(center,digits(pad(dest),col:if p==dest {mint} else {col}))))
  }))
}
#context assert(counter(page).final().first()==page-count)
