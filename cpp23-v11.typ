// Portable Typst source · 0.15.1 · Ubuntu Sans and Ubuntu Mono
#set document(title:"Write modern C++23 · From a blank file",date:none)
#let strict = true
#let ink = rgb("#142436")
#let nightbg = rgb("#102035")
#let deep = rgb("#0a192c")
#let ivory = rgb("#fcfcf9")
#let muted = rgb("#445b70")
#let hair = rgb("#cdd9df")
#let mint = rgb("#75efd2")
#let honey = rgb("#ffbe72")
#let lavender = rgb("#c6b6ff")
#let sky = rgb("#8ecfff")
#let teal = rgb("#006957")
#let tones = (teal,rgb("#314f99"),rgb("#64439a"),rgb("#93411b"))
#let soft = (rgb("#e1f4ee"),rgb("#e7efff"),rgb("#f0ebfe"),rgb("#ffeddd"))
#let bright = (mint,sky,lavender,honey)
#let sans = "Ubuntu Sans"
#let mono = "Ubuntu Mono"
#let width = 332pt
#let height = 636pt
#let edge = 18pt
#let cw = width - 2 * edge
#let pad(n) = if n < 10 {"0" + str(n)} else {str(n)}
#let go(p, body) = link((page: p, x: 0pt, y: 0pt), body)
#let ref(p) = go(p, text(fill: teal, weight: 700, "p. " + str(p)))
#let jump(p, label) = go(p, text(fill: teal, weight: 690, label + " ↗"))
#set page(width: width, height: height, margin: (x: edge, top: 18pt, bottom: 42pt), fill: ivory)
#set text(font: sans, size: 13.35pt, fill: ink, weight: 435, lang: "en")
#set par(leading: 6.6pt, spacing: 9pt, justify: false)
#show strong: set text(weight: 750)
#show heading: set block(above: 0pt, below: 0pt)
#show heading: set text(font: sans, size: 1em, weight: 435)
#show raw.where(block: false): obj => {
  set text(font: mono, size: 1.128em, weight: 525, fill: teal, ligatures: false)
  set smartquote(enabled: false)
  if obj.text.contains(" ") and obj.text.len() <= 12 {box(text(obj.text))} else {text(obj.text)}
}
#let caps(s, col: muted) = text(size: 9.5pt, tracking: .84pt, fill: col, weight: 760, upper(s))
#let digits(s, col: ink, size: 12pt) = text(font: mono, size: size, weight: 635, fill: col, s)
#let title(s, size: 26.5pt) = text(size: size, weight: 805, tracking: -.67pt, s)
#let rule() = line(length: 100%, stroke: .65pt + hair)
#let space = [#v(7pt)#v(1fr)]
#let flag(col) = box(width: 15pt, height: 10pt, baseline: 1pt, {
  for i in range(3) {
    place(left + top, dx: (3 - i * 1.5) * 1pt, dy: i * 4pt,
      polygon(fill: col, (0pt, 2.1pt), (1.2pt, 0pt), (12pt, 0pt), (10.8pt, 2.1pt)))
  }
})
#let theme(dark) = {
  let colors = if dark {
    ("EDF6F9", "CBB8FF", "8AEAD2", "FFD697", "FFAB89", "AAC1D3", "86D7FF")
  } else {
    ("112D40", "62459C", "006B61", "8F480D", "AA3A26", "465F70", "155587")
  }
  let scopes = (
    "", "keyword, storage, entity.name.tag", "entity.name.function, support.function, variable.function",
    "string, constant.other.placeholder", "constant.numeric, constant.language, constant.character",
    "comment, punctuation.definition.comment", "entity.name.type, support.type, support.class, storage.type",
  )
  let items = (scopes.enumerate().map(((i, scope)) => {
    let key = if i == 0 {""} else {"<key>scope</key><string>" + scope + "</string>"}
    "<dict>" + key + "<key>settings</key><dict><key>foreground</key><string>#" + colors.at(i) + "</string></dict></dict>"
  })).join()
  bytes("<?xml version=\"1.0\" encoding=\"UTF-8\"?><plist version=\"1.0\"><dict><key>name</key><string>Guide</string><key>settings</key><array>" + items + "</array></dict></plist>")
}
#let night = theme(true)
#let day = theme(false)

#let code-size(it) = {
  let rows = it.text.split("\n")
  let n = calc.max(..rows.map(row => row.clusters().len()))
  assert(not strict or n <= 42, message: "Line too long: " + it.text)
  calc.min(if rows.len() > 19 {12.1pt} else if rows.len() > 16 {12.38pt} else {12.9pt}, (cw - 24pt) / (.56 * n))
}
#set raw(theme: night)
#let source(it, shade: nightbg, connected: false) = {
  let n = it.text.split("\n").len()
  block(width: 100%, above: 0pt, below: 0pt, radius: if connected {(top: 8pt)} else {8pt},
    fill: shade, inset: (x: 11pt, y: 10.5pt), breakable: false, {
      show raw: set text(font: mono, size: code-size(it), weight: 445, ligatures: false, fill: ivory)
      set par(leading: if n > 19 {5.34pt} else if n > 16 {5.65pt} else {6.2pt})
      it
    })
}
#let output(s, i) = {
  let check = s.starts-with("~")
  let value = if check {s.slice(1)} else {s}
  block(width: 100%, above: 0pt, below: 0pt, fill: rgb("#1b3249"), radius: (bottom: 8pt),
    inset: (x: 11pt, y: 7.6pt), grid(columns: (auto,1fr), column-gutter: 11pt, align: horizon,
      caps(if check {"Types"} else {"Output"}, col: bright.at(i)),
      text(font: mono, size: if check or value.len() > 24 {12.2pt} else {13.2pt}, weight: 605, fill: white, ligatures: false,
        value.split("\\n").map(v => box(text(v))).join(text(fill: bright.at(i), " ↵ ")))))
}
#let excerpt(s, body, i) = {
  block(width:100%,above:0pt,below:0pt,inset:(x:10pt,y:8pt),radius:5pt,fill:soft.at(i),{
    let longest = calc.max(..s.split("\n").map(line => line.len()))
    let fs = calc.min(13.9pt, (cw - 21pt) / (.56 * longest))
    assert(not strict or fs >= 11.55pt, message:"Shorten excerpt: "+s)
    show raw.where(block:true): set text(font:mono, size:fs, weight:545, ligatures:false)
    set raw(theme:day)
    set par(leading:5pt)
    raw(s, lang:"cpp", block:true)
  })
  v(8pt)
  body
}
#let artwork() = block(width: cw, height: 285pt, {
  let xy(x, y, z) = ((148 + x - y)*1pt, (150 + (x + y) * .475 - z)*1pt)
  let path(a,b,col, thick: .6pt, dash: "solid") = place(top + left,
    line(start: a, end: b, stroke: (paint: col, thickness: thick, dash: dash)))
  let face(col, a) = place(top + left,polygon(fill: col,..a))
  let shape = ((-17,-47),(17,-47),(17,-17),(47,-17),(47,17),(17,17),
    (17,47),(-17,47),(-17,17),(-47,17),(-47,-17),(-17,-17))
  let solid(k,z,t,cs) = {
    let proj(p,d) = xy(p.first()+k,p.last()-k,z - d)
    for j in (1,7,3,5,2,8,4,6) {
      let a=shape.at(j)
      let b=shape.at(j+1)
      if a.last() < b.last() or a.first() > b.first() {
        face(cs.at(if a.last()==b.last(){1}else{2}), (proj(a,0),proj(b,0),proj(b,t),proj(a,t)))
      }
    }
    face(cs.first(),shape.map(p => proj(p,0)))
  }
  for k in range(-6,7) {
    let off = 20*k
    let x = 146 - calc.abs(k)*10
    for s in (-1,1) {
      path(((148-x)*1pt,(142+off - s*.475*x)*1pt),((148+x)*1pt,(142+off+s*.475*x)*1pt),rgb("#1a3449"))
    }
  }
  for k in (-36,36) {
    for x in (-64,64) {
      path(xy(k+x/2,-k - x/2,93),xy(k+x/2,-k - x/2,-97),rgb("#517086"),dash:"dashed")
    }
    for y in (-64,64) {
      path(xy(k+y/2,-k+y/2,99),xy(k+y/2,-k+y/2,-98),rgb("#48637a"),dash:"dashed")
    }
  }
  for k in (-36,36) {
    solid(k,-48,15,(sky,rgb("#579ce2"),rgb("#3559a5")))
    solid(k,8,12,(honey,rgb("#e88852"),rgb("#ad4527")))
    solid(k,71,20,(rgb("#80ecce"),rgb("#31b196"),rgb("#09685f")))
    for (u,v) in ((0,-34),(-34,0),(34,0),(0,34)) {
      let pt=xy(k+u,-k+v,71)
      place(left+top,dx:pt.first()-3.5pt,dy:pt.last()-1.8pt,
        ellipse(width:7pt,height:3.6pt,fill:rgb("#0c776b"),stroke:.6pt+rgb("#d7faff")))
    }
    for j in (0,6,12) {
      path(xy(k+47,-k - 9+j,65),xy(k+47,-k - 9+j,57),deep,thick:1.8pt)
    }
  }
  for (x,y) in ((11,38),(285,205),(251,22),(45,256)) {
    path(((x - 4)*1pt,y*1pt),((x+4)*1pt,y*1pt),mint,thick:1.15pt)
    path((x*1pt,(y - 4)*1pt),(x*1pt,(y+4)*1pt),mint,thick:1.15pt)
  }
})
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


#lesson(1, "Start a program", "First programs", "main · cout",
```cpp
#include <iostream>

int main() {
    std::cout << "Stockroom" << '\n';
    std::cout << 12 << " pens\n";
}
```, "", "Stockroom\n12 pens",
  (("#include <iostream>", [Include the standard header that declares the console streams. A directive ends at the newline. An ordinary statement ends with `;`.]),
    ("int main() {", [Execution starts in `main`. The empty parentheses mean no parameters here. Braces enclose its body. Reaching its closing brace returns success.]),
    ("std::cout << 12 << \" pens\\n\";", [`std::` selects a standard library name. Each `<<` sends another value to the same output stream. Double quotes enclose text. Single quotes like `'\n'` name one character, here a newline.])),
  [Build a console tool by first making it print one known result. Replace the fixed pieces with computed values one at a time.],
  [Write two output statements. Print `Inventory` on the first line and `7 books` on the next. Send 7 as a number and the rest as text.], "", "Inventory\n7 books")

#lesson(2, "Name the values", "First programs", "int · const · auto",
```cpp
#include <iostream>

int main() {
    const int price{125};
    int units{3};
    ++units;
    auto cents = price * units;

    std::cout << cents << '\n';
}
```, "", "500",
  (("const int price{125};", [Write a type, name and initial value. `int` stores a whole number. `const` rejects later assignment. Braces reject narrowing such as `int price{1.5};`.]),
    ("int units{3};", [Leave off `const` when the value changes. `++units` adds one. `units += 2` would add two. An empty `{}` initializes an integer to zero.]),
    ("auto cents = price * units;", [`auto` asks the compiler to derive the type from the initializer. Two integers multiply to an integer here. The variable keeps that type.])),
  [Use cents for small money calculations. For fractions, `5 / 2` gives 2 but `5.0 / 2` gives 2.5. The operand types decide before the assignment.],
  [Start with 24 tickets. Sell 7, return 2, then print the number left. Use one mutable integer and two updates.], "", "19")

#lesson(3, "Read two numbers", "First programs", "cin · early return",
```cpp
#include <iostream>

int main() {
    int units{}, price{};
    if (!(std::cin >> units >> price)) {
        std::cout << "invalid\n";
        return 0;
    }
    std::cout << units * price << '\n';
}
```, "4 125", "500",
  (("int units{}, price{};", [Declare two integers and start each at zero. Input needs existing objects to write into.]),
    ("std::cin >> units >> price", [`>>` extracts one value at a time. Numeric input skips leading whitespace. A space or newline can separate the two numbers.]),
    ("if (!(std::cin >> units >> price))", [The stream tests true on success. `!` reverses that test. A failed read prints a message and `return` exits before the calculation.])),
  [Choose the input order, declare the destinations, then guard the read. In these exercises invalid input is a normal result, so the program still exits with status zero.],
  [Read two small integers: starting stock and units sold. Print the difference. If either extraction fails, print `invalid` instead.], "15 4", "11")

#lesson(4, "Work with text", "First programs", "string · getline",
```cpp
#include <iostream>
#include <string>

int main() {
    std::string product;
    std::getline(std::cin, product);

    std::string label =
        "Item: " + product;
    std::cout << label << '\n';
    std::cout << product.size() << '\n';
}
```, "blue pen", "Item: blue pen\n8",
  (("std::string product;", [A string owns a sequence of characters. It starts empty, grows as needed and releases its storage automatically.]),
    ("std::getline(std::cin, product);", [Read through the end of a line, keeping spaces but discarding the newline. `std::cin >> product` stops at whitespace instead.]),
    ("\"Item: \" + product", [With a string operand, `+` joins text. `.size()` calls a member function. The eight bytes here include the space in blue pen.])),
  [Use token input for separate fields and line input for names or sentences. After numeric extraction, a pending newline can make the next line read empty.],
  [Read a whole line. Print it inside square brackets, then print its byte count on the next line. Preserve spaces. An empty line is valid.], "red mug", "[red mug]\n7")

#lesson(5, "Choose a branch", "First programs", "bool · if · else",
```cpp
#include <iostream>

int main() {
    int stock{}, order{};
    if (!(std::cin >> stock >> order))
        return 1;

    bool fits =
        order > 0 && order <= stock;
    if (fits) {
        stock -= order;
        std::cout << stock << '\n';
    } else {
        std::cout << "refused\n";
    }
}
```, "9 4", "5",
  (("bool fits", [A boolean stores true or false. Comparisons produce booleans. `==` compares values; `=` initializes or assigns.]),
    ("order > 0 && order <= stock", [Both conditions must hold. `&&` stops at the first false condition. `||` instead stops at the first true condition.]),
    ("if (fits) {", [Only the chosen block runs. The subtraction belongs in the accepting branch. A variable declared inside the braces would be local to that block.])),
  [Write down the boundary before choosing the operator. Here exact stock is enough. An order for zero items still fails the first condition.],
  [Read one integer score. Print `invalid` outside 0–100, `pass` for 60–100, otherwise `retry`. All inputs are integers.], "60", "pass")

#lesson(6, "Process a stream", "First programs", "while · continue · break",
```cpp
#include <iostream>

int main() {
    int total{};
    int change{};
    while (std::cin >> change) {
        if (change == 0) break;
        if (change < 0) continue;
        total += change;
    }
    std::cout << total << '\n';
}
```, "4 -2 6 0 9", "10",
  (("int total{};", [Put accumulated state outside the loop. Initializing it inside would start over on every pass.]),
    ("while (std::cin >> change)", [Try the read before each iteration. End of input or a failed conversion stops the loop. Each successful read replaces change.]),
    ("if (change == 0) break;", [`break` exits the loop. `continue` skips just the current iteration. A negative input therefore skips addition but still allows the next read.])),
  [Trace the state: 4 contributes, −2 is skipped, 6 brings the total to 10, zero ends the loop. The final 9 is never read.],
  [Read integers until input ends or you read −1. Count how many strictly positive integers you saw. Ignore zero and other negatives.], "3 0 -5 4 -1 9", "2")

#lesson(7, "Write a function", "Functions & data", "parameters · return",
```cpp
#include <iostream>

int packs(int items, int size) {
    int full = items / size;
    if (items % size != 0) ++full;
    return full;
}

int main() {
    int needed = packs(13, 6);
    std::cout << needed << '\n';
}
```, "", "3",
  (("int packs(int items, int size)", [Write the result type, function name and typed parameters. Each call initializes fresh local parameters. Here `items` must be nonnegative and `size` positive.]),
    ("items % size != 0", [`%` computes the remainder. Thirteen items fill two packs with one item left. `!=` means unequal.]),
    ("return full;", [Stop this call and give its result to the caller. The expression `packs(13, 6)` now supplies 3 to the initializer of `needed`.])),
  [Start a function by writing an example call. Ask what information it needs and what one value it should produce. Put the definition above `main` for now.],
  [Write `int shipping(int cents)`. Orders of at least 5000 cents ship free. Smaller orders cost 350 cents to ship. The supplied main prints the returned fee.], "4999", "350")

#lesson(8, "Define your own type", "Functions & data", "struct · members",
```cpp
#include <iostream>
#include <string>

struct Product {
    std::string name;
    int price;
    int units;
};

int value(Product item) {
    return item.price * item.units;
}

int main() {
    Product pen{"pen", 125, 4};
    std::cout << pen.name << ' '
              << value(pen) << '\n';
}
```, "", "pen 500",
  (("struct Product {", [Define a type by listing the data each product owns. The members of a struct are public by default. End the definition with `};`.]),
    ("Product pen{\"pen\", 125, 4};", [Create an object. This aggregate initializes its members in declaration order. The string is part of the product.]),
    ("int value(Product item)", [A type you define works as a parameter type. This parameter receives a copy of pen. Use `.` to access a member of that copy.])),
  [When the same fields travel together through several calls, give them a name. The compiler can now distinguish a Product from another struct with the same fields.],
  [Define a struct `Size` with integer fields `width` then `height`. Write `int perimeter(Size box)` returning the distance around a rectangle.], "3 5", "16")

#lesson(9, "Choose how to pass data", "Functions & data", "T · const T& · T&",
```cpp
#include <iostream>
#include <string>

struct Product {
    std::string name;
    int units;
};

bool empty(const Product& item) {
    return item.units == 0;
}

void restock(Product& item, int count) {
    item.units += count;
}

int main() {
    Product pen{"pen", 0};
    if (empty(pen)) restock(pen, 5);
    std::cout << pen.units << '\n';
}
```, "", "5",
  (("const Product& item", [A reference is another name for an existing object. Borrow the product for reading. This avoids copying its string and forbids writes through `item`.]),
    ("void restock(Product& item, int count)", [`void` means no result. A mutable reference lets the function update the original product. The small count travels by value.]),
    ("restock(pen, 5)", [The call itself doesn’t mark the reference. Follow the declaration to see which argument can change. The five units belong to pen after the call.])),
  [Start with values for small independent data. Use a const reference to inspect a larger object, and a mutable reference for an intentional update. Never return a reference to a local variable.],
  [Write `bool sell(Product& item, int count)`. Accept only a positive count that fits. Deduct it on success. On failure leave the stock alone. The caller prints the success flag and remaining stock.], "7 2", "1 5")

#lesson(10, "Store and visit a sequence", "Functions & data", "vector · range-for",
```cpp
#include <iostream>
#include <vector>

int main() {
    std::vector<int> prices;
    int price{};
    while (std::cin >> price)
        prices.push_back(price);

    for (int& cents : prices)
        cents += 10;

    for (int cents : prices)
        std::cout << cents << '\n';
}
```, "20 30", "30\n40",
  (("std::vector<int> prices;", [A vector owns a growable sequence. The angle brackets give its element type. `push_back` appends one value. The vector cleans up its elements automatically.]),
    ("for (int& cents : prices)", [Read the colon as “in”. Each iteration binds the reference to the next stored integer. The update reaches the vector.]),
    ("for (int cents : prices)", [This second loop copies each small integer to read it. For larger elements, `const auto&` avoids copying while still preventing writes.])),
  [Use a vector by default for a sequence. If you only need a running sum, accumulate as you read instead. Don’t append to a vector while a range-for is traversing it.],
  [The caller reads small integers into a vector. Write `void double_all(std::vector<int>& values)` to double every stored value. The caller prints one value per line.], "2 0 -3", "4\n0\n-6")

#lesson(11, "Visit neighboring elements", "Functions & data", "for · size · indexing",
```cpp
#include <cstddef>
#include <iostream>
#include <vector>

int main() {
    std::vector<int> levels{4, 9, 7};

    for (std::size_t i = 1;
         i < levels.size(); ++i) {
        int change =
            levels[i] - levels[i - 1];
        std::cout << change << '\n';
    }
}
```, "", "5\n-2",
  (("std::vector<int> levels{4, 9, 7};", [Braces list three values. In contrast, `std::vector<int> levels(3)` creates three zero-initialized integers. `reserve(3)` alone creates no elements.]),
    ("for (std::size_t i = 1;", [The classic loop has an initializer, a condition and a step. `std::size_t` is an unsigned size type. Start at one so there is a previous element.]),
    ("levels[i] - levels[i - 1]", [Indices start at zero. `size()` is one past the last valid index. `[]` needs an in-range index. `.at(i)` checks and throws on a bad index.])),
  [The loop tests its condition before accessing either neighbor. It naturally does nothing for zero or one element. Avoid `size() - 1` on an empty vector: unsigned subtraction wraps.],
  [Write `int rises(const std::vector<int>& values)` to count how often a reading is strictly greater than the one immediately before it. Equal neighbors do not count.], "1 4 4 2 8", "2")

#lesson(12, "Group records by key", "Functions & data", "map · structured bindings",
```cpp
#include <iostream>
#include <map>
#include <string>

int main() {
    std::map<std::string, int> stock;
    std::string name;
    int quantity{};
    while (std::cin >> name >> quantity)
        stock[name] += quantity;

    for (const auto& [key, units] : stock)
        std::cout << key << ' '
                  << units << '\n';
}
```, "pen 3 book 2 pen 4", "book 2\npen 7",
  (("std::map<std::string, int> stock;", [A map associates each unique key with one value. Here each product name identifies an integer. Iteration follows key order.]),
    ("stock[name] += quantity;", [A missing key gets an integer initialized to zero. The subscript returns a writable reference. A later occurrence adds to the same entry.]),
    ("const auto& [key, units]", [A structured binding gives names to parts of the stored pair. The key comes first, then the value. This binding borrows the entry without copying its string.])),
  [Use a map when you need ordered keys. `std::unordered_map` offers average constant-time lookup but no sorted traversal. A set is enough when you need only membership.],
  [Write a complete program. Read whitespace-separated words. Print each distinct word and its frequency, one pair per line in ascending key order. Treat case as significant.], "tea ink tea", "ink 1\ntea 2")

#lesson(13, "Look up a missing value", "Design an interface", "optional · iterators",
```cpp
#include <iostream>
#include <map>
#include <optional>
#include <string>

using Stock = std::map<std::string, int>;

std::optional<int> quantity(
    const Stock& stock,
    const std::string& name) {
    auto item = stock.find(name);
    if (item == stock.end())
        return std::nullopt;
    return item->second;
}

int main() {
    Stock stock{{"pen", 0}};
    auto n = quantity(stock, "pen");
    if (n) std::cout << *n << '\n';
    else std::cout << "missing\n";
}
```, "", "0",
  (("using Stock = std::map<std::string, int>;", [`using` gives an existing type a shorter name. `Stock` still has all the operations of that map.]),
    ("auto item = stock.find(name);", [Find returns an iterator, a position in the container. `end()` means no match. After ruling out end, `item->second` reads the mapped value.]),
    ("if (n)", [`optional<int>` holds either an integer or nothing. Test for presence, then `*n` reads the integer. Zero is a present value. `std::nullopt` means absent.])),
  [Use `find` when a read must not insert. Return an optional value when the answer can be missing but the caller doesn’t need a reason.],
  [Write `std::optional<int> first_even(const std::vector<int>& values)`. Return the first even number, including zero or a negative even number. Return an empty optional if none exists.], "3 5 0 2", "0")

#lesson(14, "Give an algorithm a rule", "Design an interface", "lambda · count_if",
```cpp
#include <algorithm>
#include <iostream>
#include <vector>

int main() {
    std::vector<int> prices{4, 10, 15};
    int limit{10};
    auto affordable = [limit](int price) {
        return price <= limit;
    };

    auto count = std::ranges::count_if(
        prices, affordable);
    std::cout << count << '\n';
}
```, "", "2",
  (("[limit](int price)", [A lambda creates a callable object. `[limit]` saves a copy now. The parameter `price` is supplied later, once per call.]),
    ("return price <= limit;", [A function that returns a yes/no answer is called a predicate. You can test this one directly with `affordable(10)`.]),
    ("prices, affordable", [Pass the collection and the callable itself. `count_if` handles traversal and counts true results. Passing `affordable(10)` here would pass a bool instead.])),
  [`[]` captures nothing. `[&limit]` borrows the local and sees subsequent changes. If you return or store a callback, ask whether every borrowed object survives until the call.],
  [Write a complete program. Read a minimum, then any number of scores. Use a lambda and `std::ranges::count_if` to print how many scores meet or exceed that minimum.], "60 50 60 70 100", "3")

#lesson(15, "Sort whole records", "Design an interface", "sort · projection",
```cpp
#include <algorithm>
#include <iostream>
#include <string>
#include <vector>

struct Item {
    std::string name;
    int price;
};

int main() {
    std::vector<Item> items{
        {"pen", 3}, {"ink", 1}};

    std::ranges::sort(items, {},
                      &Item::price);
    for (const auto& item : items)
        std::cout << item.name << '\n';
}
```, "", "ink\npen",
  (("std::ranges::sort(items, {},", [Sort the vector in place. The second slot is a comparator. Empty braces select the default ascending comparison.]),
    ("&Item::price", [A pointer to a member says which field to compare. The algorithm applies this projection to each object. It moves the whole record, keeping name and price together.]),
    ("const auto& item", [A read-only reference to the current Item. The loop sees the new order without copying the strings.])),
  [For a custom order, pass a comparator such as `[](int a, int b) { return a > b; }`. A value must never come before itself. Use `stable_sort` to retain the original order of ties.],
  [Write `void rank(std::vector<Player>& team)`. Sort by descending score. Tied players must stay in arrival order. Use `std::ranges::stable_sort` and the score field.], "Ana 8 Bo 3 Cy 8", "Ana\nCy\nBo")

#lesson(16, "Model a state", "Design an interface", "enum class · switch",
```cpp
#include <iostream>
#include <string>

enum class State { open, paid, voided };

std::string label(State state) {
    switch (state) {
    case State::open:   return "due";
    case State::paid:   return "done";
    case State::voided: return "cancel";
    }
    return "unknown";
}

int main() {
    State order = State::open;
    order = State::paid;
    std::cout << label(order) << '\n';
}
```, "", "done",
  (("enum class State", [Define a type with named alternatives. One state avoids contradictory flags such as paid and voided both being true.]),
    ("order = State::paid;", [Qualify the name with the enum type. A scoped enum does not implicitly turn into an integer. You cannot accidentally assign a different enum’s value.]),
    ("case State::paid:   return \"done\";", [`switch` jumps to the matching label. A `return` exits the function. If a case performs work without returning, use `break` to prevent fallthrough.])),
  [Name stable concepts in the type. Keep display text and policy in functions. If states also need different payloads, look up `std::variant` when you need it.],
  [Write `int fee(Delivery method)` using a switch. Pickup costs 0, standard costs 5, express costs 12. The caller converts text to a Delivery.], "pickup", "0")

#lesson(17, "Protect an invariant", "Design an interface", "class · constructor",
```cpp
#include <iostream>

class Wallet {
    unsigned cents_;
public:
    explicit Wallet(unsigned start)
        : cents_(start) {}

    bool pay(unsigned cost) {
        if (cost > cents_) return false;
        cents_ -= cost;
        return true;
    }
    unsigned left() const {
        return cents_;
    }
};

int main() {
    Wallet wallet{500};
    wallet.pay(125);
    std::cout << wallet.left() << '\n';
}
```, "", "375",
  (("class Wallet {", [Members of a class are private by default. After `public:` callers can use the operations. The private field cannot be edited directly from main.]),
    (": cents_(start)", [The constructor has the class name and no return type. Its initializer list builds members before the body. `explicit` rules out implicit conversions from unsigned.]),
    ("unsigned left() const", [The trailing `const` promises a read-only operation on this wallet. Inside a member function `cents_` refers to the current object’s field.])),
  [Use a struct when the fields are freely editable. Use a class when operations must preserve a rule. Here `unsigned` is nonnegative, but a subtraction below zero would wrap, so check before subtracting.],
  [Write a `Seats` class. Construct it from an unsigned capacity. `reserve(n)` returns false without changing anything if too few seats remain, otherwise deducts n and returns true. `free() const` reports remaining seats.], "5 3 2", "1 1 0")

#lesson(18, "Write one rule for two types", "Design an interface", "function templates",
```cpp
#include <iostream>
#include <string>

template<class T>
T earlier(T a, T b) {
    if (b < a) return b;
    return a;
}

int main() {
    std::string first{"pear"};
    std::string next{"apple"};
    std::cout << earlier(8, 3) << '\n';
    std::cout << earlier(first, next)
              << '\n';
}
```, "", "3\napple",
  (("template<class T>", [Introduce a type parameter. `typename T` is equivalent in this position. Read the next declaration with a real type in place of T.]),
    ("T earlier(T a, T b)", [Both parameters deduce the same T. The compiler forms a version for integers and another for strings. Mixed types can give conflicting deductions.]),
    ("if (b < a) return b;", [The meaning of `<` comes from the type. Integers compare numerically; strings compare lexicographically. Both types support the operation.])),
  [Start with a concrete function. Generalize when two real uses differ only in type. In C++20 and later `void log(auto x)` is shorthand for a function template with one deduced type.],
  [Write `template<class T> T larger(T a, T b)` using only `<` for comparison. Return the larger value. The harness calls your function once on integers and once on strings.], "3 8 ant bee", "8 bee")

#lesson(19, "Borrow an optional object", "Ownership & lifetime", "pointers · nullptr",
```cpp
#include <iostream>

struct Tab { int unread; };

void dismiss(Tab* selected) {
    if (!selected) return;
    selected->unread = 0;
}

int main() {
    Tab inbox{4};
    Tab* active = &inbox;
    dismiss(active);
    dismiss(nullptr);
    std::cout << inbox.unread << '\n';
}
```, "", "0",
  (("Tab* active = &inbox;", [`Tab*` declares a pointer. In this expression `&` takes an address. The pointer is a separate object that can be copied or made to point elsewhere.]),
    ("if (!selected) return;", [`nullptr` means no target. Check before accessing it. A non-null pointer can still dangle if the original object no longer exists.]),
    ("selected->unread = 0;", [`*selected` accesses the object. `selected->unread` means `(*selected).unread`. The caller sees the write because the address points to inbox.])),
  [A local object lives to the end of its scope. Never return its address. Use a reference for a required borrow and a pointer when absence or changing the target is meaningful.],
  [Write `int read_or(const int* value, int fallback)`. Return the pointed-to integer when available, otherwise the fallback. The caller passes null if there is no input number.], "0", "0")

#lesson(20, "Slice text without copying", "Ownership & lifetime", "string_view · lifetime",
```cpp
#include <iostream>
#include <string>
#include <string_view>

std::string_view key(std::string_view row)
{
    auto colon = row.find(':');
    return row.substr(0, colon);
}

int main() {
    std::string row{"pen:4"};
    auto field = key(row);
    std::string copy{field};
    row[0] = 'P';
    std::cout << field << ' ' << copy;
}
```, "", "Pen pen",
  (("std::string_view row", [A view borrows a range of characters. Copying it copies a small descriptor. Passing a string here does not copy its text.]),
    ("return row.substr(0, colon);", [The arguments are start and count. A view’s substring is another view. If no colon exists, `npos` as a count takes the remainder.]),
    ("std::string copy{field};", [Build an owning copy before mutating the original. Replacing one existing character keeps the view valid. The copy still reads the old value.])),
  [The caller’s row outlives the view. If the caller passed a temporary string instead, a saved result could dangle. Calling `substr` on an owning string also makes an owning string, not a view.],
  [Write `std::string_view after_colon(std::string_view row)`. Return everything after the first colon, including spaces. If the colon is absent, return an empty view.], "task:build app", "[build app]")

#lesson(21, "Pass a slice of numbers", "Ownership & lifetime", "span · invalidation",
```cpp
#include <iostream>
#include <span>
#include <vector>

void silence(std::span<int> audio) {
    for (int& sample : audio) sample = 0;
}

int main() {
    std::vector<int> track{4, 9, 8, 2};
    std::span<int> all{track};
    silence(all.subspan(1, 2));
    for (int n : track)
        std::cout << n << ' ';
}
```, "", "4 0 0 2",
  (("std::span<int> audio", [Borrow consecutive integers and their count. A span can accept a vector or an array. Use `std::span<const int>` for read-only elements.]),
    ("all.subspan(1, 2)", [Start at offset one and select two elements. In C++23 you must ensure the requested range fits before forming the slice.]),
    ("int& sample", [The descriptor is passed by value, but the loop borrows the actual elements. Changing them changes the vector.])),
  [When vector growth reallocates, pointers, references, iterators and spans into the old storage become invalid. Take your views after building the vector or rebuild them after growth.],
  [Write `int sum(std::span<const int> values)`. The caller gives you a suffix of a vector starting at an input offset. Sum only that suffix. Empty sums are zero.], "1 4 9 8 2", "19")

#lesson(22, "Transfer ownership", "Ownership & lifetime", "unique_ptr · move",
```cpp
#include <iostream>
#include <memory>
#include <utility>

struct Job { int id; };

void run(std::unique_ptr<Job> job) {
    std::cout << job->id << '\n';
}

int main() {
    auto pending =
        std::make_unique<Job>(42);
    run(std::move(pending));
    if (!pending) std::cout << "empty\n";
}
```, "", "42\nempty",
  (("std::make_unique<Job>(42)", [Construct a Job and return its sole owning handle. `unique_ptr` cannot be copied. Its destructor deletes the owned object automatically.]),
    ("run(std::move(pending));", [`std::move` allows a move. Initializing the by-value parameter transfers ownership and leaves this unique pointer empty. The Job itself stays at its address.]),
    ("std::unique_ptr<Job> job", [The parameter owns the job. By the end of the call statement its destructor has released that job. A plain `const Job&` parameter would only borrow it.])),
  [Start with a local value. Use a unique owner for independent dynamic lifetime. Use `shared_ptr` only for genuinely shared lifetime. Don’t assume every moved-from object is empty: that guarantee here belongs to `unique_ptr`.],
  [Write `void enqueue(Queue& queue, Owner job)` to transfer the job into the supplied vector. The caller should see an empty original handle and find the id in the queue.], "42", "1 42")

#lesson(23, "Implement an interface", "Ownership & lifetime", "virtual · override",
```cpp
#include <iostream>
#include <string_view>

struct Output {
    virtual ~Output() = default;
    virtual void send(std::string_view s)
        = 0;
};

struct Console : Output {
    void send(std::string_view s) override
    {
        std::cout << "log: " << s << '\n';
    }
};

void start(Output& output) {
    output.send("ready");
}

int main() {
    Console screen;
    start(screen);
}
```, "", "log: ready",
  (("virtual ~Output() = default;", [`~Output` names the destructor. `= default` requests the generated implementation. A virtual destructor supports destruction through an owning base pointer.]),
    ("struct Console : Output", [Public inheritance lets a Console be used through an Output reference. The base’s `= 0` marks a pure virtual operation that a concrete class must implement.]),
    ("output.send(\"ready\");", [Dispatch selects the implementation of the actual object, here Console. `override` tells the compiler to check the derived signature against the base.])),
  [Reach for a virtual interface when implementations vary at runtime. For one implementation, an ordinary function or a concrete class is often enough. Pass a base by reference to preserve the derived object.],
  [Implement `struct DoubleRate : Rate`. Override `int cost(int units) const` to charge twice the supplied number. The caller invokes your method through a const base reference.], "3", "6")

#lesson(24, "Remove matching elements", "Ownership & lifetime", "erase_if · captures",
```cpp
#include <algorithm>
#include <iostream>
#include <vector>

int main() {
    std::vector<int> scores{2, 4, 5, 9};
    int minimum{5};
    auto too_low = [minimum](int score) {
        return score < minimum;
    };
    auto count =
        std::erase_if(scores, too_low);

    std::cout << count << " removed\n";
    for (int score : scores)
        std::cout << score << ' ';
}
```, "", "2 removed\n5 9",
  (("auto too_low = [minimum](int score)", [First write a rule for one element. The captured threshold is a snapshot and each call receives the current score.]),
    ("std::erase_if(scores, too_low)", [A true answer means remove. The vector overload compacts the survivors and shrinks the size in a linear pass. It returns the number removed.]),
    ("for (int score : scores)", [Traverse the resulting vector after mutation. Don’t reuse iterators or references into the changed suffix.])),
  [Earlier code often combines `std::remove_if` and `erase`. The first step only moves survivors to the front; it cannot shrink the vector itself. `std::erase_if` does both.],
  [Write a complete program. Read integers to the end of input. Remove all negative values using `std::erase_if`. Print the number removed, then each survivor on its own line in the original order.], "3 -1 -2 0 3", "2\n3\n0\n3")

#lesson(25, "Read a file", "Inputs, errors & tools", "ifstream · RAII",
```cpp
#include <fstream>
#include <iostream>

int total(std::istream& input) {
    int sum{};
    int n{};
    while (input >> n) sum += n;
    return sum;
}

int main() {
    std::ifstream file{"data.txt"};
    if (!file) {
        std::cout << "missing\n";
        return 0;
    }
    std::cout << total(file) << '\n';
}
```, "4 7 9", "20",
  (("std::ifstream file{\"data.txt\"};", [Open a file relative to the program’s working directory. This object owns the open file. Its destructor closes it on scope exit, including an early return.]),
    ("if (!file)", [Check the stream state. By default a failed open sets a failure flag instead of throwing. Use `std::ofstream` for file output.]),
    ("int total(std::istream& input)", [Accept the shared input interface. You can call `total(std::cin)` too. The stream is mutable because reading advances its position.])),
  [Tying resource cleanup to an object’s lifetime is called RAII. Write the owner as a local and pass references to the parts of the program that use it. This example assumes a file of valid integers.],
  [Write a complete program. Open `data.txt` and print the number of nonempty lines. Count a line of spaces as nonempty. Print `missing` if opening fails. Test inputs are file contents, not console input.], "pen\n\nbook", "2")

#lesson(26, "Convert text to a number", "Inputs, errors & tools", "from_chars · bounds",
```cpp
#include <charconv>
#include <iostream>
#include <string>
#include <system_error>

int main() {
    std::string text;
    std::cin >> text;
    int value{};
    auto end = text.data() + text.size();
    auto [next, error] = std::from_chars(
        text.data(), end, value);

    if (error != std::errc{}
        || next != end)
        std::cout << "invalid\n";
    else
        std::cout << value << '\n';
}
```, "12ms", "invalid",
  (("text.data() + text.size()", [`data()` points to the first character. Adding the count gives a boundary just past the input. The parser reads up to, but not including, that position.]),
    ("auto [next, error] = std::from_chars(", [Pass the two boundaries and the destination. The result tells you where parsing stopped and whether a representable number was converted.]),
    ("|| next != end", [For `12ms`, conversion obtains 12 but stops at the letter m. Reject that suffix. Also reject any conversion error before using the destination.])),
  [For simple streams of whitespace-separated numbers, use `>>`. For strict validation of a single token, check both results of `from_chars`. Its integer overload does not skip whitespace or accept a leading plus.],
  [Write `std::optional<unsigned> number(std::string_view text)`. Accept only a nonempty, fully consumed unsigned decimal that fits. Reject suffixes, signs and overflow. The caller prints `invalid` on a miss.], "007", "7")

#lesson(27, "Return a reason for failure", "Inputs, errors & tools", "expected · unexpected",
```cpp
#include <expected>
#include <iostream>
#include <string>

using Result =
    std::expected<int, std::string>;

Result remaining(int stock, int order) {
    if (order <= 0)
        return std::unexpected("count");
    if (order > stock)
        return std::unexpected("short");
    return stock - order;
}

int main() {
    auto left = remaining(4, 4);
    if (left) std::cout << *left;
    else std::cout << left.error();
}
```, "", "0",
  (("std::expected<int, std::string>", [This C++23 type holds one of two alternatives: an integer success or a string error. The alias `Result` names the entire type.]),
    ("return std::unexpected(\"short\");", [Construct the failure alternative. A plain integer return constructs success instead. Returning zero would therefore be a successful result.]),
    ("if (left) std::cout << *left;", [Test the state first. Read `*left` on success or `left.error()` on failure. Neither access checks the state for you.])),
  [Use `optional` when the caller just needs to know whether a value exists. Use `expected` when different failures should lead to different actions.],
  [Write `Result charge(int balance, int cost)`. Return `invalid` as an error for either negative argument, `funds` if the cost exceeds the balance, otherwise the remaining balance. Exact payment succeeds.], "500 125", "ok 375")

#lesson(28, "Handle a thrown error", "Inputs, errors & tools", "try · catch",
```cpp
#include <exception>
#include <iostream>
#include <stdexcept>

int checked(int age) {
    if (age < 0)
        throw std::invalid_argument(
            "age");
    return age;
}

int main() {
    try {
        int age = checked(-3);
        std::cout << age;
    }
    catch (const std::exception& error) {
        std::cout << error.what();
    }
}
```, "", "age",
  (("throw std::invalid_argument(", [Throw an exception instead of returning a value. Control leaves the current path and looks for a matching handler.]),
    ("int age = checked(-3);", [Initialization never completes here. The next print in the try block is skipped. Completed local objects are destroyed on the way to the handler.]),
    ("catch (const std::exception& error)", [Catch by const reference to preserve the derived exception. `what()` supplies a description. Catch more specific exceptions before broader ones.])),
  [When using a throwing API, catch where you can recover or report a useful error. Let local owners perform cleanup. Don’t depend on catching every exit just to release resources.],
  [Write a complete program. Read an integer size. A function `int checked(int n)` must throw `std::invalid_argument` with message `size` for n below 1. Print the valid size or catch and print the message.], "3", "3")

#lesson(29, "Format a report", "Inputs, errors & tools", "format · println",
```cpp
#include <format>
#include <print>
#include <string>

int main() {
    std::string item{"pen"};
    int cents{125};
    auto label = std::format(
        "{}: {} cents", item, cents);
    std::println("[{}]", label);
    std::println("id {:04}", 7);
}
```, "", "[pen: 125 cents]\nid 0007",
  (("auto label = std::format(", [`format` returns an owning string you can store or send elsewhere. The first argument is the format string. Each `{}` consumes a value in order.]),
    ("std::println(\"[{}]\", label);", [C++23 `println` formats and prints with a newline. `std::print` leaves off the newline. For literal braces use `{{` or `}}`.]),
    ("std::println(\"id {:04}\", 7);", [After the colon come formatting options. Here zero requests zero padding and 4 is the minimum field width. Longer integers are not truncated.])),
  [Use cout when inserting values into an existing stream. Use a format string when the layout itself communicates meaning. Literal format strings are checked against the argument types during compilation.],
  [Write a complete program. Read a nonnegative number of cents and print dollars and cents with exactly two digits after the decimal point. Use integer division, the remainder and `std::println`.], "105", "1.05")

#lesson(30, "Wait for shared work", "Inputs, errors & tools", "jthread · lock_guard",
```cpp
#include <iostream>
#include <mutex>
#include <thread>

int main() {
    int total{};
    std::mutex guard;
    auto add = [&](int units) {
        std::lock_guard lock{guard};
        total += units;
    };

    {
        std::jthread first{add, 3};
        std::jthread second{add, 7};
    }
    std::cout << total;
}
```, "", "10",
  (("auto add = [&](int units)", [The lambda borrows the shared counter and mutex. Each invocation receives its own units. Both borrowed objects must outlive the calls.]),
    ("std::lock_guard lock{guard};", [Construction locks the mutex. Destruction unlocks it. Both workers use that same lock around the entire read, addition and write.]),
    ("std::jthread second{add, 7};", [Launch the callable with 7. At the inner closing brace each joinable jthread requests stop and joins. These callables run to completion. Only then does main read total.])),
  [The mutex prevents overlapping writes. Joining makes main wait. These are different guarantees. Prefer independent data for independent tasks; use a lock when an update really must be shared.],
  [Write a complete program. Read two small integers. Launch two `std::jthread` workers. Each stores the square of its input in its own integer. After both finish, print the sum of the squares. Use no shared accumulator.], "3 4", "25")

#top(34,"Build Stockroom","01 / 05","Plan the behavior")
#source(```text
add pen 5
add book 2
sell pen 3
sell book 8
show pen
list
```,connected:true)
#io("Output","refused\n2\nbook 2\npen 2")
#v(10pt)
Write a terminal program that remembers stock across commands. Input is whitespace-separated. Names are one word, commands are known and counts fit `int`. Read until EOF. Print no prompts.
#section("First make it observable",0)
#excerpt("add pen 5",[Store a positive count. Repeated adds accumulate. Reject nonpositive values and signed overflow. A successful change prints nothing.],0)
#v(10pt)
#excerpt("show pen",[Print the quantity or `missing`. A sold-out product still exists. Look up without creating a new record.],1)
#section("Then add two operations",2)
#excerpt("sell pen 3",[Require a positive count and sufficient stock. Every rejected update prints `refused` and leaves the table unchanged.],2)
#v(10pt)
#excerpt("list",[Print every product and its count, one pair per line in name order. An empty store prints nothing.],3)
#v(14pt)
In `work/stockroom/` the header is supplied. Implement the two source files before reading the answer pages. Try `add` and `show` first. Then `sell`. Then `list`.
#v(12pt)
#tile(38,"Build and check your version","38",0)

#top(35,"Build Stockroom","02 / 05","Design the interface")
#source(```cpp
#pragma once
#include <iosfwd>
#include <map>
#include <optional>
#include <string>

namespace shop {
class Stock {
    std::map<std::string, int> units_;
public:
    bool add(const std::string& name,
             int count);
    bool sell(const std::string& name,
              int count);
    std::optional<int> find(
        const std::string& name) const;
    void list(std::ostream& out) const;
};
}
```)
#v(10pt)
This header is a promise to other files. The class owns the table. A caller can name the operations, but cannot change the table directly.
#v(12pt)
#excerpt("#pragma once",[A widely supported directive that prevents repeated inclusion in one translation unit. A traditional include guard serves the same purpose.],0)
#v(10pt)
#excerpt("namespace shop",[Group project names together. Outside the namespace, spell the type `shop::Stock`. This is the same lookup syntax as `std::string`.],1)
#v(10pt)
#excerpt("void list(std::ostream& out) const;",[A declaration ends in a semicolon. The final const makes the stock read-only through this member. The output stream must stay writable.],2)
#v(12pt)
Use `<iosfwd>` for the stream declaration here. The file that actually writes through the stream includes `<ostream>`.

#top(36,"Stockroom answer","03 / 05","Implement the rules")
#source(```cpp
#include "stock.hpp"
#include <limits>
#include <ostream>

namespace shop {
bool Stock::add(const std::string& name,
                int count) {
    if (count <= 0) return false;
    auto& current = units_[name];
    auto limit =
        std::numeric_limits<int>::max();
    if (count > limit - current)
        return false;
    current += count;
    return true;
}

bool Stock::sell(const std::string& name,
                 int count) {
    auto it = units_.find(name);
    if (it == units_.end() || count <= 0)
        return false;
    if (count > it->second) return false;
    it->second -= count;
    return true;
}

std::optional<int> Stock::find(
    const std::string& name) const {
    auto it = units_.find(name);
    if (it == units_.end())
        return std::nullopt;
    return it->second;
}

void Stock::list(std::ostream& out) const
{
    for (const auto& [name, n] : units_)
        out << name << ' ' << n << '\n';
}
}
```)
#v(10pt)
Write definitions outside the class as `Stock::add` and `Stock::sell`. Match the header, including parameter types and any trailing const. Include your own header first to catch missing dependencies.
#v(12pt)
#excerpt("auto& current = units_[name];",[Only add may create a key. Check for a positive count first. A new key starts at zero, so its first positive int always fits.],0)
#v(10pt)
#excerpt("if (count > limit - current)",[Current stock is nonnegative. Subtract it from the maximum first to find the available room. Adding first could cause signed overflow.],1)
#v(10pt)
#excerpt("it->second -= count;",[This statement is the sale. All rejection paths must finish before it runs. The key remains present even when its value reaches zero.],2)

#top(37,"Stockroom answer","04 / 05","Connect the commands")
#source(```cpp
#include "stock.hpp"
#include <iostream>
#include <string>

int main() {
    shop::Stock stock;
    std::string command;
    while (std::cin >> command) {
        if (command == "list") {
            stock.list(std::cout);
            continue;
        }

        std::string name;
        if (!(std::cin >> name)) return 1;
        if (command == "show") {
            auto n = stock.find(name);
            if (n)
                std::cout << *n << '\n';
            else std::cout << "missing\n";
            continue;
        }

        int count{};
        if (!(std::cin >> count))
            return 1;
        bool ok{};
        if (command == "add")
            ok = stock.add(name, count);
        else if (command == "sell")
            ok = stock.sell(name, count);
        else return 1;

        if (!ok) std::cout << "refused\n";
    }
}
```)
#v(10pt)
The command loop handles text. The Stock class handles business rules. That split lets a different interface reuse the same operations.
#v(12pt)
#excerpt("shop::Stock stock;",[Construct the store once, outside the loop. Moving this line inside would forget every update before the next command.],0)
#v(10pt)
#excerpt("if (command == \"list\")",[Dispatch in order of required input. List needs no more values. Show needs a name. Add and sell need both a name and count.],1)
#v(10pt)
#excerpt("if (!ok) std::cout << \"refused\\n\";",[Both updates return a decision. Report refusal in one place rather than making the model print to a specific output device.],2)

#top(38,"Build Stockroom","05 / 05","Compile and extend")
#source(```sh
g++ -std=c++23 -Wall -Wextra \
    main.cpp stock.cpp -o stockroom
./stockroom < demo.txt
```)
#v(10pt)
Run these from `work/stockroom`. Each `.cpp` is compiled separately. The linker needs both. The header is included by each source file. For PowerShell use `Get-Content demo.txt | .\stockroom.exe` for the run.
#section("From the kit root",0)
#source(```sh
python check.py project
```)
#v(8pt)
The checker runs 12 command sequences. Start by fixing the first failed case. Verify a failed sale leaves the old count intact and never inserts an unknown key.
#section("The same build with CMake",1)
#source(```cmake
cmake_minimum_required(VERSION 3.20)
project(stockroom LANGUAGES CXX)
add_executable(stockroom
    main.cpp stock.cpp)
target_compile_features(stockroom
    PRIVATE cxx_std_23)
```)
#v(8pt)
From `work/stockroom`, run `cmake -S . -B build -G Ninja`, then `cmake --build build`. The executable target names its source files and requests C++23. This alternative needs CMake 3.20+ and Ninja.
#section("Your next independent feature",2)
#source(```text
add pen 5
add book 2
low 3
```,connected:true)
#io("Output","book 2")
#v(10pt)
Design `low n` to report items with fewer than n units. Keep the old list behavior. Choose the method’s parameters, declare it, define it and call it from the command loop. Test equality and an empty store.

#top(39,"Quick reference","Syntax","Read the punctuation")
#for (token,why,p) in (
  ("std::vector<int> ids;","A name in a namespace, specialized for integers.",13),
  ("int n{};","A zero-initialized integer. Use = to assign a new value.",5),
  ("const auto& item","Deduce the type and borrow without writing.",12),
  ("T* p = &value;","Store the address. *p accesses the object.",22),
  ("p->name","Use a member through a pointer or pointer-like object.",22),
  ("bool ready() const;","Read-only member function declaration.",20),
  ("[limit](int n) { return n > limit; }","Capture now, call later.",17),
  ("a && b","Logical AND. Skip b if a is false.",8),
  ("T&& value","An rvalue reference for a fixed T. A deduced T in a function template can also accept lvalues.",25),
  ("condition ? yes : no","Evaluate just the selected expression.",8),
  (".size() / .empty()","Ask a container for its count or whether it has no elements.",14),
  ("return {};","Initialize the declared result type. Its meaning depends on that type.",23),
) {
  go(p,block(width:100%,above:0pt,below:0pt,stroke:(top:.55pt+hair),inset:(y:8pt),[
    #digits(token,col:teal,size:12.7pt)#h(1fr)#digits(pad(p),col:muted)
    #v(4pt)#text(size:12.7pt,why)]))
}

#top(40,"Read existing code","Then and now","Work backwards")
Start with the operation you recognize. Check whether the old spelling has the same ownership, lifetime and conversion rules before rewriting it.
#for (old,new,why,p) in (
  ("typedef std::string Name;","using Name = std::string;","Two ways to name the same type. Neither creates a distinct type.",16),
  ("Tab* p = NULL;","Tab* p = nullptr;","A typed null pointer literal avoids accidental integer overloads.",22),
  ("Job* p = new Job{7};","auto p = std::make_unique<Job>(7);","Look for the matching delete and all transfers before changing an ownership contract. A borrowed pointer needs no delete.",25),
  ("const int* data, std::size_t n","std::span<const int> data","Borrow a contiguous sequence. Check whether the old count measured bytes or elements.",24),
  ("std::sort(v.begin(), v.end());","std::ranges::sort(v);","The iterator pair describes a half-open range. The second form uses the whole container.",18),
  ("v.erase(std::remove_if(\n    v.begin(), v.end(), bad), v.end());","std::erase_if(v, bad);","Remove matching elements from a vector. The call to remove_if alone would leave the size unchanged.",27),
  ("Base* p = &derived;","Base& ref = derived;","Both can preserve virtual dispatch. Only the pointer can be null or reassigned to a different object.",26),
) {
  block(width:100%,above:14pt,below:0pt,{
    block(width:100%,above:0pt,below:0pt,fill:nightbg,inset:9pt,radius:6pt,{
      show raw.where(block:true): set text(size:12.4pt,font:mono,fill:ivory,ligatures:false)
      raw(old,block:true,lang:"cpp")
      v(6pt)
      text(size:12.4pt,font:mono,fill:mint,ligatures:false,new)
    })
    v(7pt)
    go(p,[#text(size:12.9pt,why) #digits("↗ "+pad(p),col:teal)])
  })
}
#v(15pt)
#tile(34,"Build Stockroom from memory","34",1)
#context assert(counter(page).final().first()==total)
