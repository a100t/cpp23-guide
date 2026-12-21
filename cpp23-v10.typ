// Standalone. Typst 0.15.1, Ubuntu Sans and Ubuntu Mono.
#set document(title:"C++23 · Field manual · Edition 10", date:none)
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
    solid(k,8,12,(mint,rgb("#2fb9a1"),rgb("#087d78")))
    solid(k,71,20,(rgb("#bbadff"),rgb("#9276e9"),rgb("#5539ac")))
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
#let total = 64
#let sections = ("Trace a call", "Follow ownership", "Work with data", "Read an interface", "Handle real input", "Build Timebox", "Mini labs")
#let target(p, name) = go(p,block(width:100%,above:0pt,below:0pt,inset:(y:9pt),align(center,text(fill:teal,size:11.7pt,weight:690,name))))
#let foot(p) = {
  rule()
  grid(columns:(38pt,34pt,60pt,44pt,1fr,auto),align:horizon,
    target(2,"Map"),target(50,"A–Z"),target(if p>=3 and p<=32 {45+calc.floor((p - 3)/6)} else if p>=53 and p<=58 {52} else {45},"Compare"),
    target(39,"Build"),target(if p==total {2} else {p+1},"Next →"),
    digits(pad(p)+" / "+str(total),size:11.4pt))
}
#let panel(p, name, tag, i) = go(p,block(width:100%,above:0pt,below:0pt,fill:soft.at(i),radius:5pt,inset:10pt,
  grid(columns:(1fr,auto),align:horizon,text(size:13.2pt,weight:720,fill:tones.at(i),name),digits(tag,col:tones.at(i)))))
#let cap(p, label, right, name) = {
  pagebreak(weak:true)
  context assert(here().page()==p, message:"Wrong page: "+name)
  let i = calc.rem(calc.floor((p - 3)/6),4)
  let col = tones.at(i)
  grid(columns:(1fr,auto),align:horizon,
    go(2,[#flag(col)#h(5pt)#caps(label,col:col)]), digits(right,col:muted,size:11.4pt))
  v(12pt)
  context {
    let k=calc.min(1,(cw - 2pt)/measure(title(name)).width)
    assert(k>.8,message:"Title: "+name)
    heading(level:1,title(name,size:k*26.5pt))
  }
  v(12pt)
}
#let walkthroughs = (
  (3, (("Construct", "cart.items = 2"), ("Copy", "preview.items = 2"), ("After add_item", "cart = 2, preview = 3")), "Trace the object on each side of the call. The function signature explains what happens to its argument; the declaration of preview explains whether that also affects cart. A reference parameter cannot undo a copy the caller already made."),
  (4, (("At entry", "clock = 30, start = 30"), ("Inside finish", "start = 30 + 12"), ("After return", "clock = 30, end = 42")), "Read a signature in both directions. The job comes in through a read-only alias; the start time comes in as an independent number. The result goes out by value, so it remains usable after the function’s local state disappears."),
  (5, (("Object", "inbox.unread = 4"), ("Call", "active = address of inbox"), ("Store", "inbox.unread = 0")), "Draw two arrows pointing to the same tab. The caller’s pointer and the parameter are different pointer objects. Changing the parameter’s address would be local, but following that address and assigning through it reaches the original field."),
  (6, (("Before the loop", "Ada = 4, Ben = 7"), ("First iteration", "Ada = 6, Ben = 7"), ("Second iteration", "Ada = 6, Ben = 9")), "The range gives the loop a pair on every iteration. With a reference binding, points designates the pair’s second member in the tree. Without it, even an apparently successful increment can vanish at the loop boundary. Inspect the collection afterward."),
  (7, (("Initial balance", "cents_ = 500"), ("Guard", "500 > 500 is false"), ("Commit", "500 - 500 = 0")), "Read the guard as a rejection policy. Its false branch includes equality. Checking before subtracting also protects unsigned arithmetic: testing whether an unsigned result is negative after subtraction could never detect the mistake."),
  (8, (("Argument", "array of 8 const char"), ("Standard route", "pointer then bool"), ("Selected call", "show(true)")), "Overload resolution ranks conversion sequences, not the meaning of the text. Array-to-pointer conversion followed by pointer-to-bool is still a standard sequence. Constructing a string view requires a user-defined conversion, even though the view is cheap to create."),
  (9, (("Take the slice", "name sees Ada"), ("Copy bytes", "saved owns Ada"), ("Replace byte", "name sees Ida")), "Separate lifetime from stability. Both objects are alive and the assignment to one existing character preserves the view. The difference is what each object remembers: a location in a mutable buffer or the characters present at copy time."),
  (10, (("Input", "4 8 6 2"), ("Borrow indices 1, 2", "8 6"), ("After both writes", "4 0 0 2")), "The span itself travels by value, while the elements stay in the vector. The reference in the inner loop is a separate decision. Iterating by value would silently change only local integers, even if the selected range were correct."),
  (11, (("Initial indices", "0 = 7, 1 = 9"), ("After reserve", "size = 2, saved = 1"), ("After append", "1 = 9, 2 = 12")), "Capacity answers how many elements can fit without another allocation. Size answers how many exist. A numeric index tolerates relocation here because no earlier record moved to a different position. An index is not a permanent identity."),
  (12, (("Before call", "draft owns job 7"), ("Parameter created", "job owns 7, draft is null"), ("Call completed", "job 7 has been destroyed")), "Find the operation that constructs a new owner. The cast only changes the value category of the expression. Initializing the parameter performs the transfer. Destruction of that parameter then releases the resource because no owner was moved out of the function."),
  (13, (("After window copy", "2 strong owners"), ("After user.reset()", "1 strong owner"), ("Inside if", "2 strong owners")), "Count strong handles only. A successful lock adds a temporary owner, protecting the object for the branch. If the last strong owner has already gone, lock gives an empty handle. It never revives a destroyed object."),
  (14, (("Enter load", "construct request"), ("Failure", "unwind and destroy request"), ("Enter handler", "print bad")), "Think of each successful construction as registering an obligation for scope exit. As the exception travels to the handler, completed local objects are destroyed in reverse construction order. The cleanup code belongs to the resource owner, not to every possible exit path."),
  (15, (("First tea", "tea = 1"), ("Coffee", "coffee = 1, tea = 1"), ("Second tea", "coffee = 1, tea = 2")), "The subscript has two jobs. It finds an existing entry or creates a new one with a value-initialized integer. Then it yields a reference to that integer. Incrementing through it combines insertion and counting without a separate membership search."),
  (16, (("Initial table", "tea = 0"), ("Search for milk", "item == stock.end()"), ("After branch", "stock.size() = 1")), "Read a lookup in two stages. First establish whether an entry exists. Only then inspect its mapped value. If you need the value, keep the iterator from find rather than repeating the search through a second lookup."),
  (17, (("30 days, unpinned", "keep: age equals 30"), ("60 days, pinned", "keep: protected"), ("60 days, unpinned", "remove: both tests pass")), "A removal predicate names the records that leave, not those that stay. Read each condition positively and make a tiny truth table. A test exactly at the cutoff distinguishes a strict limit from an inclusive one; the paired older files isolate the pin rule."),
  (18, (("Input order", "Ana 8, Bo 3, Cy 8"), ("Compare scores", "8 before 3, 8 tied with 8"), ("Output order", "Ana, Cy, Bo")), "Identify three independent choices: which field supplies the key, which way the comparison points and how ties are handled. Projection reads a score, but the algorithm moves the entire player, keeping names attached to scores."),
  (19, (("Search key", "id = 7"), ("Matching record", "price = 0"), ("Optional state", "engaged, value = 0")), "An optional integer has two layers. The outer layer says whether a value exists. The inner integer may be zero. A branch on the optional tests the outer layer; a branch on its dereferenced integer would answer a different question."),
  (20, (("Source", "0 5 8"), ("Collect paid costs", "saved = 5 8"), ("Mutate source", "costs = 0 7 8")), "Find the line where traversal happens. Creating the filter describes future work. Converting the view into a vector performs that work and stores a snapshot. The later assignment changes one input value, but cannot reach the newly allocated vector’s elements."),
  (21, (("Closure created", "captured tax = 5"), ("External write", "outside tax = 8"), ("Invoke", "100 + 5 = 105")), "Treat a capturing lambda as an object with stored members and a call operator. A value capture stores state when the object is built. A reference capture consults the original state when called, which also creates a lifetime obligation."),
  (22, (("Integer input", "ids.size() = 1"), ("After first call", "ids.size() = 3"), ("After second call", "names.size() = 2")), "The most important parameter is the small copy. The first call passes a reference to an element inside the very vector being grown. Constructing value before the first push keeps the second read valid even if growth replaces the vector’s storage."),
  (23, (("80 ms", "false, count = 0"), ("100 ms", "false, count = 0"), ("150 ms", "true, count = 1")), "Expand accept(ms) into a call to the supplied lambda with the current reading. In C++20 and later an auto parameter introduces a template parameter. The compiler can generate a version of the loop for that exact callable type without a type-erased wrapper."),
  (24, (("Construction", "terminal is a Console"), ("Bind parameter", "log refers to its Sink base"), ("Dispatch", "Console::write(\"ready\")")), "Separate the static interface from the dynamic implementation. The compiler checks the call using Sink. Runtime dispatch selects the final overrider in Console. The override specifier is a declaration check; it is not what makes dispatch virtual."),
  (25, (("Initialize", "state = failed"), ("Switch", "take failed case"), ("Return", "retry")), "Read the enum as the set of named inputs and the switch as the policy for those inputs. Returning a view is safe because the selected text is a string literal. Returning a view of a locally constructed status message would need a different lifetime argument."),
  (26, (("Stored alternative", "Rename with name Final"), ("Probe", "get_if returns a pointer"), ("Assignment", "title becomes Final")), "The variant owns the payload. The pointer returned by get_if borrows that payload and can stop being valid when the active alternative changes. Copying its name into the destination before returning separates the title from the event’s lifetime."),
  (27, (("First extraction", "print line 1"), ("Second extraction", "count 2, then skip"), ("Third extraction", "print line 3")), "There are two separate decisions: did the stream deliver a line, and should this line be processed? An empty line can be delivered successfully. A final line without a terminator is also delivered if characters were extracted before end of file."),
  (28, (("Find", "colon = 5"), ("Name slice", "offset 0, length 5"), ("Value slice", "offset 6, length 2")), "Name the three boundaries: start, delimiter and end. The left substring uses a count while the right uses a start position. These happen to be adjacent numbers in this example, but confusing the two is a common source of dropped or duplicated characters."),
  (29, (("First two characters", "minutes = 12"), ("Stop position", "next points to m"), ("Validation", "next differs from end")), "Treat the return as two independent facts. The error code answers whether a representable integer was read. The pointer identifies the first character not consumed. For a whole-token parser, successful conversion without complete consumption is still a failure."),
  (30, (("Domain", "60 and 60 are nonnegative"), ("Limit test", "60 > 60 is false"), ("Return", "success holding 0")), "The integer and the state tag have separate jobs. A successful zero means nothing remains; a failed result carries a reason instead of a number. Converting the expected object to bool inspects the tag, so zero never selects the error branch here."),
  (31, (("Before", "total = max - 2"), ("Available room", "2, request = 3"), ("Reject", "total remains max - 2")), "Translate the desired condition into arithmetic that is already safe. The mathematical sum must be at most the maximum, so the increment may be at most maximum minus total. That subtraction is safe for every value of this unsigned type."),
  (32, (("First possible order", "0 → 12 → 15"), ("Other possible order", "0 → 3 → 15"), ("After both joins", "read 15")), "Mutual exclusion and completion are different requirements. The lock prevents simultaneous read–modify–write operations on total. The nested scope makes the final read wait until both updates have finished. Using only one of those mechanisms would leave a gap."),
  (53, (("Argument", "valid = false"), ("Error stream", "invalid"), ("Exit status", "1")), "Messages and process status are independent channels. A script might capture the report from standard output, display diagnostics from standard error and decide whether to continue using only the exit status. Check all three when testing a command-line tool."),
  (54, (("Basic call", "charge(5, 2)"), ("Rush call", "charge(5, 3)"), ("Products", "10 and 15")), "Defaults belong to declarations visible where the call is compiled. The function body receives two integers either way. In a multi-file build, changing just a header default can require recompiling callers even when the implementation object file is unchanged."),
  (55, (("Search set", "colon or equals"), ("First match", "index 4"), ("Two views", "test and 7")), "The characters in the search argument form a set of alternatives. Their order does not give one delimiter priority over another. After the first match, splitting and validating the remainder are still separate operations."),
  (56, (("Before", "test maps to 3"), ("Attempt", "key already exists"), ("Return", "added = false, value = 3")), "First decide which value should win on a duplicate. A configuration loader that keeps the first setting can use try_emplace. A loader with last-setting-wins policy can use insert_or_assign. The boolean alone cannot tell these policies apart."),
  (57, (("Group build", "5 + 7 = 12"), ("Group test", "3 below cutoff"), ("Print", "build then 1")), "Filtering and grouping do not generally commute. Filtering the raw values would discard both pieces of build, even though their sum qualifies. Decide whether the cutoff describes individual observations or final groups before choosing where to apply it."),
  (58, (("Try integer", "failure at ?"), ("Clear then discard", "next input is space then 7"), ("Retry", "value = 7")), "Model an input stream as a position plus status flags. Clearing the failure flags leaves the position alone; discarding the known bad byte advances it. With unknown input, skip to a deliberate recovery boundary such as the next newline rather than assuming one byte is enough."),
  (33, (("Read", "test:3, build:5, build:7"), ("Summarize", "build = 12, test = 3"), ("Write", "two lines, exit 0")), "The orchestration layer is a good place to start reading an unfamiliar project. Identify the input, the operation that can fail and the first irreversible side effect. Here the first report byte is written only after the whole input has passed validation."),
  (34, (("parse", "one line → Entry or Error"), ("summarize", "stream → Report or Error"), ("write", "Report → output stream")), "Read this header as a map of dependencies. The parser only needs a borrowed line. Its result owns the task name. The aggregator owns the table. The writer borrows it. Changing the user interface need not change the parsing contract."),
  (35, (("Input", "build:7s"), ("Conversion", "7, stopped at s"), ("Return", "error: minutes")), "Try the same token without the last letter. Both conversions produce the number 7. Only the endpoint separates a valid count from a change of units. No owning task string is constructed on this error path."),
  (36, (("test", "3"), ("build", "5"), ("build", "12")), "The final two records update one key. If the third record instead overflows, the function returns an error. Its partially built map is local, so the caller has no half-completed report to clean up or undo."),
  (37, (("Threshold", "minimum = 12"), ("build", "12 qualifies"), ("test", "3 is skipped")), "The writer only sees final totals. Moving its condition into the read loop would discard the separate 5 and 7 before they could combine. The correct location of a condition depends on what its number measures."),
  (38, (("Good input", "build 12 plus newline"), ("Bad input", "line 3, invalid minutes"), ("Test status", "0 if both checks hold")), "The stream fixtures isolate two boundaries: the first ends without a newline and the second includes an empty line. Keep both when refactoring. A test with a single well-formed record would not detect either regression."),
)
#let show-trace(p,i) = {
  let (_,rows,insight) = walkthroughs.find(t=>t.first()==p)
  v(16pt)
  grid(columns:(1fr,auto),align:horizon,caps("Trace the values",col:tones.at(i)),
    if p>=33 and p<=38 {go(52,digits("Mini labs ↗",col:tones.at(i)))} else {
      go(if p>=53 {64} else {59+calc.floor((p - 3)/6)},digits("Pitfalls ↗",col:tones.at(i)))
    })
  v(8pt)
  for (k,pair) in rows.enumerate() {
    let (stage,state) = pair
    block(width:100%,above:0pt,below:0pt,inset:(x:8pt,y:8pt),
      fill:if k==2 {soft.at(i)} else {rgb("#eef2f3")},
      radius:if k==0 {(top:6pt)} else if k==2 {(bottom:6pt)} else {0pt},
      grid(columns:(17pt,93pt,1fr),column-gutter:5pt,align:horizon,
        digits(str(k+1),col:tones.at(i),size:12pt),
        text(size:12.3pt,weight:620,stage),
        text(font:mono,fill:ink,size:12.6pt,weight:550,ligatures:false,state)))
  }
  v(10pt)
  text(size:13.2pt,insight)
}

#let lesson(p,name,term,program,result,notes,edit,why,related,project:false) = {
  let chapter=if p>=53 {6} else {calc.floor((p - 3)/6)}
  let i=calc.rem(chapter,4)
  let col=tones.at(i)
  cap(p,pad(chapter+1)+"   "+sections.at(chapter),if project {term} else {pad(if p>=53 {p - 52} else {calc.rem(p - 3,6)+1})+" / 06"},name)
  metadata((p:p,name:name,term:term,result:result,edit:edit))
  source(program,connected:true)
  if project {
    block(width:100%,above:0pt,below:0pt,fill:rgb("#1b3249"),radius:(bottom:7pt),inset:(x:11pt,y:8pt),
      text(fill:ivory,size:12.1pt,weight:640,result))
  } else {output(result,i)}
  v(14pt)
  grid(columns:(1fr,auto),align:horizon,if project {caps("Follow the file",col:col)} else {digits(term,col:col,size:13pt)},go(p,digits("↑ Code",col:col)))
  for (s,why) in notes {
    v(10pt)
    excerpt(s,why,i)
  }
  show-trace(p,i)
  v(15pt)
  if project {caps(edit,col:col)} else {
    caps("Change one thing",col:col)
    v(7pt)
    let (old,new,answer) = edit
    block(width:100%,above:0pt,below:0pt,inset:10pt,fill:nightbg,radius:(top:7pt),{
      let line(s) = text(font:mono,fill:ivory,size:12.6pt,ligatures:false,s)
      grid(columns:(17pt,1fr),row-gutter:8pt,digits("−",col:honey),line(old),
        digits("+",col:mint),line(if new=="~" {"Remove that line."} else {new}))
    })
    output(answer,i)
  }
  v(8pt)
  why
  v(14pt)
  grid(columns:(1fr,auto),go(related,digits("Related · "+pad(related)+" ↗",col:col)),go(p,digits("↑ Code",col:col)))
}
#[
  #set page(fill:deep,margin:(x:edge,y:24pt))
  #set text(fill:ivory)
  #flag(mint)#h(6pt)#caps("Field manual",col:mint)#h(1fr)#digits("EDITION  10",col:mint)
  #v(24pt)
  #text(size:92pt,weight:820,tracking:-4pt)[C++#text(fill:mint)[23]]
  #v(8pt)
  #text(size:23pt,weight:660,tracking:-.6pt)[A working reference]
  #v(1fr)
  #artwork()
  #v(1fr)
  #text(size:16pt,weight:660)[One change. Two outcomes.]
  #v(9pt)
  #text(size:13.5pt,fill:rgb("#c5d4e3"))[36 programs · 42 execution traces\ 72 lookup terms · 36 common pitfalls]
  #v(16pt)
  #line(length:100%,stroke:.65pt+rgb("#466179"))
  #v(10pt)
  #grid(columns:(1fr,1fr,auto),..((2,"Map →"),(50,"A–Z →"),(45,"Compare →")).map(((n,t))=>go(n,text(fill:mint,weight:690,t))))
]
#set page(footer:context foot(here().page()),footer-descent:23%)
#flag(teal)#h(6pt)#caps("Start here",col:teal)#h(1fr)#digits("C++23  /  10",col:muted)
#v(14pt)
#heading(level:1,title("Find the rule"))
#v(12pt)
#grid(columns:(1fr,1fr),gutter:6pt,panel(50,"A–Z lookup","50",0), panel(45,"Compare","45",1))
#space
#for (j, section) in sections.slice(0,6).enumerate() {
  let p=3+6*j
  panel(p,section,pad(p)+" – "+pad(p+5),calc.rem(j,4))
  v(5pt)
}
#space
#caps("Working in a repository",col:teal)
#v(8pt)
#grid(columns:(1fr,1fr),gutter:6pt,
  panel(39,"Build & test","39",0),panel(40,"3 requests","40",1),
  panel(41,"Solutions","41",2),panel(42,"Read syntax","42",3))
#space
#grid(columns:(1fr,1fr),gutter:6pt,panel(43,"Index","43",0),panel(52,"Mini labs","52",1))
#space
#text(size:12.6pt)[Programs on pp. 3–32 and 53–58 stand alone. #jump(59,"Common pitfalls")  ↵ marks a new line.]
#set page(height:auto)


#lesson(3, "Who changed the order?", "value vs reference",
```cpp
#include <print>

struct Order { int items; };

void add_item(Order& order) {
    ++order.items;
}

int main() {
    Order cart{2};
    Order preview = cart;

    add_item(preview);

    std::println("cart {}  preview {}",
        cart.items, preview.items);
}
```, "cart 2  preview 3",
  (("Order cart{2};", [The braces initialize the only field. `cart.items` starts at 2.]),
    ("Order preview = cart;", [A second order starts with the same count. Its integer occupies different storage.]),
    ("void add_item(Order& order)", [The `&` makes `order` another name for the argument. Follow the call: the argument is `preview`.])),
  ("Order preview = cart;", "Order& preview = cart;", "cart 3  preview 3"), [Two names now reach one order. The function didn’t change; the caller changed what it passed.], 4, project:false)

#lesson(4, "Read the signature", "const &",
```cpp
#include <print>
#include <string>

struct Job {
    std::string name;
    int minutes;
};

int finish(const Job& job, int start) {
    start += job.minutes;
    return start;
}

int main() {
    Job build{"build", 12};
    int clock{30};
    int end = finish(build, clock);
    std::println("{} to {}", clock, end);
}
```, "30 to 42",
  (("const Job& job", [Read the caller’s job without copying its string. This access path forbids changing `minutes`.]),
    ("int start", [Copy the caller’s number. Mutating this parameter leaves `clock` alone.]),
    ("int end = finish(build, clock);", [The return type is `int`. The result belongs to the caller after both parameters go away.])),
  ("int start", "int& start", "42 to 42"), [The function now advances the caller’s clock. At a call site, inspect the declaration before assuming an argument stays unchanged.], 9, project:false)

#lesson(5, "Follow a pointer", "&  *  ->",
```cpp
#include <print>

struct Tab { int unread; };

void dismiss(Tab* active) {
    if (!active) return;
    active->unread = 0;
}

int main() {
    Tab inbox{4};
    Tab* selected = &inbox;
    dismiss(selected);
    std::println("{}", inbox.unread);
}
```, "0",
  (("Tab* selected = &inbox;", [`Tab*` holds an address. Here `&` takes the address of a live object.]),
    ("if (!active) return;", [The API permits no selection. The guard ensures this path never dereferences null.]),
    ("active->unread = 0;", [Read `active->unread` as `(*active).unread`. The pointer was copied; the tab wasn’t.])),
  ("selected = &inbox", "selected = nullptr", "4"), [No tab is selected. For a required, non-owning argument, `Tab&` usually expresses the contract better.], 12, project:false)

#lesson(6, "Read a range loop", "auto& [key, value]",
```cpp
#include <map>
#include <print>
#include <string>

int main() {
    std::map<std::string, int> scores{
        {"Ada", 4}, {"Ben", 7}};

    for (auto& [name, points] : scores)
        points += 2;

    for (const auto& [name, n] : scores)
        std::println("{} {}", name, n);
}
```, "Ada 6\\nBen 9",
  (("auto& [name, points]", [Each map entry is a pair. The two names expose its key and value through a reference.]),
    ("points += 2;", [The value is writable. The key stays const so a write can’t invalidate the tree’s ordering.]),
    ("const auto& [name, n]", [The second pass borrows the updated entries for reading. It copies no names.])),
  ("auto& [name, points]", "auto [name, points]", "Ada 4\\nBen 7"), [Without `&`, each iteration updates a temporary copy of the entry. Check the container after the loop, not just the local value.], 15, project:false)

#lesson(7, "Keep a class valid", "explicit / const",
```cpp
#include <print>

class Wallet {
    unsigned cents_;
public:
    explicit Wallet(unsigned cents)
        : cents_(cents) {}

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
    Wallet lunch{500};
    bool paid = lunch.pay(500);
    std::println("{} {}", paid,
                 lunch.left());
}
```, "true 0",
  (("explicit Wallet(unsigned cents)", [Direct construction works. An integer can’t silently stand in for a wallet at a call site.]),
    (": cents_(cents)", [Initialize the private member from the parameter before the constructor body starts.]),
    ("unsigned left() const", [The trailing `const` permits queries on const wallets. Only `pay` needs to mutate the balance.])),
  ("lunch.pay(500)", "lunch.pay(501)", "false 500"), [Checking before subtraction prevents unsigned wraparound. Test the last valid amount and the first invalid one.], 30, project:false)

#lesson(8, "Pick the right overload", "overload resolution",
```cpp
#include <print>
#include <string_view>

void show(bool enabled) {
    std::println("flag {}", enabled);
}
void show(std::string_view text) {
    std::println("text {}", text);
}

int main() {
    show("offline");
}
```, "flag true",
  (("show(\"offline\");", [The literal is an array. In this call it can become a non-null character pointer.]),
    ("void show(bool enabled)", [Pointer to `bool` is a standard conversion. Non-null becomes true, regardless of the letters.]),
    ("void show(std::string_view text)", [Constructing a view requires a user-defined conversion. It loses to the standard conversion.])),
  ("\"offline\"", "std::string_view{\"offline\"}", "text offline"), [Now the text overload has an exact match. For an API you own, separate names like `show_text` and `set_enabled` remove this trap.], 24, project:false)

#lesson(9, "Keep a name or borrow it", "string_view",
```cpp
#include <print>
#include <string>
#include <string_view>

int main() {
    std::string buffer{"Ada:12"};
    std::string_view line{buffer};
    auto name = line.substr(0, 3);
    std::string saved{name};

    buffer[0] = 'I';
    std::println("{} {}", name, saved);
}
```, "Ida Ada",
  (("std::string_view line{buffer};", [The string owns the bytes. The view remembers where they start and how many there are.]),
    ("auto name = line.substr(0, 3);", [A view’s `substr` borrows. The same call on `buffer` would produce a new string.]),
    ("std::string saved{name};", [Copy three characters now. Replacing an existing character keeps the view valid but changes what it reads.])),
  ("std::string saved{name};", "auto saved = name;", "Ida Ida"), [Both views observe the write. Returning either one after destroying `buffer` would leave a dangling view.], 28, project:false)

#lesson(10, "Pass part of a buffer", "span",
```cpp
#include <print>
#include <span>
#include <vector>

void silence(std::span<int> audio) {
    for (int& sample : audio)
        sample = 0;
}

int main() {
    std::vector samples{4, 8, 6, 2};
    std::span track{samples};
    silence(track.subspan(1, 2));
    for (int sample : samples)
        std::print("{} ", sample);
}
```, "4 0 0 2",
  (("std::span<int> audio", [Pass a contiguous sequence by address and length. `span<const int>` would forbid writes to its elements.]),
    ("track.subspan(1, 2)", [Start at index 1 and take two elements. The second argument is a count, not an end index.]),
    ("int& sample", [The span itself was copied. Each reference still names an element of the original vector.])),
  ("track.subspan(1, 2)", "track.first(3)", "0 0 0 2"), [Check an external count against `size()` first. In C++23 these slicing functions require valid bounds.], 11, project:false)

#lesson(11, "Grow a vector safely", "invalidation",
```cpp
#include <print>
#include <vector>

int main() {
    std::vector scores{7, 9};
    auto saved = scores.size() - 1;
    auto capacity = scores.capacity();

    scores.reserve(capacity + 1);
    scores.push_back(12);

    std::println("saved {}  last {}",
        scores.at(saved), scores.back());
}
```, "saved 9  last 12",
  (("scores.size() - 1", [Save the last index while the vector is nonempty. The index is an independent number.]),
    ("scores.reserve(capacity + 1);", [Successful growth beyond capacity reallocates. Old pointers, references, iterators and spans into the elements become invalid.]),
    ("scores.at(saved)", [Look up the position again after appending. `at` checks the bound; it cannot check identity.])),
  ("scores.push_back(12);", "scores.insert(scores.begin(), 12);", "saved 7  last 9"), [Inserting at the front shifts the records. The index is valid but names a different score. Use a stable id when positions change.], 10, project:false)

#lesson(12, "Hand off ownership", "unique_ptr / move",
```cpp
#include <memory>
#include <print>
#include <utility>

struct Job { int id; };
using Owner = std::unique_ptr<Job>;

void submit(Owner job) {
    std::println("ran {}", job->id);
}

int main() {
    auto draft =
        std::make_unique<Job>(7);
    submit(std::move(draft));
    std::println("empty {}", !draft);
}
```, "ran 7\\nempty true",
  (("using Owner = std::unique_ptr<Job>;", [An alias shortens a type. The handle still has one owner and cannot be copied.]),
    ("std::move(draft)", [The cast permits a move. It doesn’t transfer anything on its own.]),
    ("void submit(Owner job)", [Initializing the by-value parameter moves the handle. This example logs the job and destroys it by the end of the call statement.])),
  ("void submit(Owner job)", "void submit(Owner&& job)", "ran 7\\nempty false"), [The parameter now aliases the handle. Nothing moves from it in the body. For pure inspection, take `const Job&` instead.], 13, project:false)

#lesson(13, "Release the last owner", "shared_ptr / weak_ptr",
```cpp
#include <memory>
#include <print>

struct Session { int unread{3}; };

int main() {
    auto user =
        std::make_shared<Session>();
    std::weak_ptr<Session> badge = user;
    auto window = user;

    user.reset();
    if (auto live = badge.lock())
        std::println("{}", live->unread);
    else
        std::println("closed");
}
```, "3",
  (("auto window = user;", [Copying this handle adds an owner of the same session. The weak badge adds none.]),
    ("user.reset();", [Release one ownership claim. The window still keeps the session alive.]),
    ("if (auto live = badge.lock())", [Acquire ownership and check success in one step. `live` lasts through the selected branch.])),
  ("auto window = user;", "~", "closed"), [With no window, resetting `user` destroys the session. Weak back-links also break ownership cycles.], 21, project:false)

#lesson(14, "Clean up on every exit", "RAII / exceptions",
```cpp
#include <exception>
#include <print>
#include <stdexcept>

struct Trace {
    Trace() { std::println("open"); }
    ~Trace() { std::println("close"); }
};

void load(bool valid) {
    Trace request;
    if (!valid)
        throw std::runtime_error("bad");
    std::println("ready");
}

int main() {
    try {
        load(false);
    }
    catch (const std::exception& error) {
        std::println("{}", error.what());
    }
}
```, "open\\nclose\\nbad",
  (("Trace request;", [Construction begins the trace. Its local scope defines who must finish it.]),
    ("~Trace()", [The destructor runs on normal return and during unwinding to this handler. File streams and lock guards use the same rule.]),
    ("catch (const std::exception& error)", [Catch by reference to preserve the derived exception. The trace has already closed.])),
  ("load(false);", "load(true);", "open\\nready\\nclose"), [Only the successful path reaches `ready`. Both paths clean up without a separate call at each return.], 32, project:false)

#lesson(15, "Count by key", "map / operator[]",
```cpp
#include <map>
#include <print>
#include <string>

int main() {
    std::string votes[]{
        "tea", "coffee", "tea"};
    std::map<std::string, int> totals;

    for (const auto& drink : votes)
        ++totals[drink];

    for (const auto& [drink, n] : totals)
        std::println("{} {}", drink, n);
}
```, "coffee 1\\ntea 2",
  (("std::map<std::string, int> totals;", [The map owns its string keys. Its iteration order follows key comparison, regardless of arrival order.]),
    ("++totals[drink];", [A missing key gets a zero-initialized integer. The subscript returns a reference to that integer, then `++` writes 1.]),
    ("const auto& [drink, n]", [The reporting pass borrows one stored pair at a time. No extra lookups are needed.])),
  ("++totals[drink];", "totals[drink] = 1;", "coffee 1\\ntea 1"), [Assignment records presence. The second vote for tea is the smallest input that distinguishes counting from marking.], 16, project:false)

#lesson(16, "Look up without inserting", "find / end",
```cpp
#include <map>
#include <print>
#include <string>

int main() {
    std::map<std::string, int> stock{
        {"tea", 0}};

    if (auto item = stock.find("milk");
        item != stock.end())
        std::println("{}", item->second);
    else
        std::println("missing");

    std::println("keys {}", stock.size());
}
```, "missing\\nkeys 1",
  (("auto item = stock.find(\"milk\");", [The `if` initializer runs once. Its iterator is in scope for the condition and both branches.]),
    ("item != stock.end()", [The end iterator means no match. Check before dereferencing; end points to no entry.]),
    ("item->second", [`first` is the key, `second` the mapped value. Read through the iterator you already found.])),
  ("\"milk\"", "\"tea\"", "0\\nkeys 1"), [Zero stock and an unknown product mean different things. `stock["milk"]` would create a zero and erase that distinction.], 35, project:false)

#lesson(17, "Delete matching rows", "erase_if",
```cpp
#include <print>
#include <vector>

struct File {
    int age;
    bool pinned;
};

int main() {
    std::vector<File> files{
        {30, false}, {60, true},
        {60, false}};
    int limit{30};

    auto expired = [limit](File f) {
        return f.age > limit && !f.pinned;
    };
    auto removed =
        std::erase_if(files, expired);
    std::println("{} removed, {} left",
        removed, files.size());
}
```, "1 removed, 2 left",
  (("[limit]", [The predicate keeps its own threshold. Each test takes a copy of the small record.]),
    ("f.age > limit && !f.pinned", [Only old, unpinned files qualify. The two 60-day entries test both sides of the pin rule.]),
    ("std::erase_if(files, expired)", [Remove matches in a linear pass. The return value counts removals. Positions at and after the first removal can change.])),
  ("f.age > limit", "f.age >= limit", "2 removed, 1 left"), [The 30-day entry is now old enough. Boundary data makes the difference between `>` and `>=` observable.], 21, project:false)

#lesson(18, "Rank results with ties", "stable_sort",
```cpp
#include <algorithm>
#include <functional>
#include <print>
#include <string>
#include <vector>

struct Player {
    std::string name;
    int score;
};

int main() {
    std::vector<Player> team{
        {"Ana", 8}, {"Bo", 3}, {"Cy", 8}};

    std::ranges::stable_sort(team,
        std::greater{}, &Player::score);

    for (const auto& player : team)
        std::print("{} ", player.name);
}
```, "Ana Cy Bo",
  (("&Player::score", [A pointer to a member says which field to read from each player. This is the projection.]),
    ("std::greater{}", [Compare the projected scores in descending order. Equal scores must not beat each other.]),
    ("std::ranges::stable_sort", [Move whole records. Stability keeps Ana ahead of Cy because they tied and Ana arrived first.])),
  ("std::greater{}", "std::less{}", "Bo Ana Cy"), [The tie survives. Reversing the sorted vector instead would reverse the tie too. Prefer `sort` when that order doesn’t matter.], 19, project:false)

#lesson(19, "Return a search result", "optional",
```cpp
#include <algorithm>
#include <optional>
#include <print>
#include <span>

struct Part { int id, price; };

std::optional<int> price_of(
    std::span<const Part> parts, int id) {
    auto match = std::ranges::find(
        parts, id, &Part::id);
    if (match == parts.end())
        return std::nullopt;
    return match->price;
}

int main() {
    Part parts[]{{7, 0}, {8, 50}};
    auto price = price_of(parts, 7);
    if (price) std::println("{}", *price);
    else std::println("missing");
}
```, "0",
  (("parts, id, &Part::id", [Scan until a part’s `id` equals the requested number. On a miss the search returns end.]),
    ("return match->price;", [Copy the price into an optional. The caller can keep the result after the parts disappear.]),
    ("if (price)", [Test presence, not the integer inside. Only dereference an engaged optional.])),
  ("price_of(parts, 7)", "price_of(parts, 9)", "missing"), [Returning zero for a miss would make a free part indistinguishable from an unknown one.], 30, project:false)

#lesson(20, "Save a filtered result", "views / ranges::to",
```cpp
#include <print>
#include <ranges>
#include <vector>

int main() {
    std::vector costs{0, 5, 8};
    auto paid = [](int cost) {
        return cost > 0;
    };
    auto bills = costs |
        std::views::filter(paid);

    auto saved = std::ranges::to<
        std::vector<int>>(bills);
    costs[1] = 7;

    for (int bill : saved)
        std::print("{} ", bill);
}
```, "5 8",
  (("std::views::filter(paid)", [Build a lazy selection over the existing vector. The pipe passes `costs` into the adaptor.]),
    ("std::ranges::to<", [C++23 materializes the selected values into an owning container. This traversal copies 5 and 8.]),
    ("costs[1] = 7;", [The source changes in place. The replacement still passes the filter, and the saved integers stay independent.])),
  ("int bill : saved", "int bill : bills", "7 8"), [Iterating the view reads the source again. The two names differ by ownership, even though both support a range loop.], 9, project:false)

#lesson(21, "Save a callback", "lambda captures",
```cpp
#include <print>

int main() {
    int tax{5};
    auto total = [tax](int price) {
        return price + tax;
    };

    tax = 8;
    std::println("bill {}  tax now {}",
                 total(100), tax);
}
```, "bill 105  tax now 8",
  (("[tax]", [The lambda creates an object. Construction copies the current tax into that object.]),
    ("(int price)", [The caller supplies `price` later. Captured state and call arguments arrive at different times.]),
    ("total(100)", [Invoke the stored callable. Its copy still holds 5 after the outside variable changes.])),
  ("[tax]", "[&tax]", "bill 108  tax now 8"), [The closure now borrows `tax`. Safe here, unsafe if a deferred call outlives the local. Trace where the callback is stored.], 13, project:false)

#lesson(22, "Read a function template", "template<class T>",
```cpp
#include <print>
#include <string>
#include <vector>

template<class T>
void append_twice(std::vector<T>& out,
                  T value) {
    out.push_back(value);
    out.push_back(value);
}

int main() {
    std::vector<int> ids{7};
    append_twice(ids, ids.front());

    std::vector<std::string> names;
    std::string guest{"Mo"};
    append_twice(names, guest);
    std::println("{} {}", ids.size(),
                 names.size());
}
```, "3 2",
  (("template<class T>", [Each call selects a specialization. Substitute `int` for `T` in the first call and `std::string` in the second.]),
    ("std::vector<T>& out", [Borrow the caller’s vector. Both pushes update that same container.]),
    ("T value", [Copy the element before growing the vector. A reference to `ids.front()` could dangle before the second push.])),
  ("std::vector<T>& out", "std::vector<T> out", "1 0"), [The pushes now go into local copies. Both caller-owned vectors retain their original sizes.], 23, project:false)

#lesson(23, "Pass behavior into a loop", "callable / predicate",
```cpp
#include <print>
#include <span>

int count_if(std::span<const int> times,
             auto accept) {
    int matches{};
    for (int ms : times)
        if (accept(ms)) ++matches;
    return matches;
}

int main() {
    int times[]{80, 100, 150};
    auto slow = [](int ms) {
        return ms > 100;
    };
    int delayed = count_if(times, slow);
    std::println("{}", delayed);
}
```, "1",
  (("auto accept", [An `auto` parameter abbreviates a function template. The compiler deduces the lambda’s concrete type.]),
    ("accept(ms)", [The loop owns traversal. The caller supplies the decision for one element.]),
    ("count_if(times, slow)", [Pass the callable itself. Writing `slow(80)` instead passes a boolean that the loop cannot call.])),
  ("ms > 100", "ms >= 100", "2"), [The policy changes without touching traversal. For production code, `std::ranges::count_if` in `<algorithm>` already implements this pattern.], 17, project:false)

#lesson(24, "Follow a virtual call", "virtual / override",
```cpp
#include <print>
#include <string_view>

using Text = std::string_view;

struct Sink {
    virtual ~Sink() = default;
    virtual void write(Text line) = 0;
};

struct Console final : Sink {
    void write(Text line) override {
        std::println("log: {}", line);
    }
};

void start(Sink& log) {
    log.write("ready");
}

int main() {
    Console terminal;
    start(terminal);
}
```, "log: ready",
  (("virtual void write(Text line) = 0;", [The pure virtual operation defines a contract. `Sink` is abstract. Its virtual destructor supports deletion through the base.]),
    ("void write(Text line) override", [Ask the compiler to check the signature against the base. `final` on the class prevents further derivation.]),
    ("log.write(\"ready\");", [Trace the reference back to `terminal`. Its dynamic type selects `Console::write` even though `start` sees only `Sink&`.])),
  ("\"log: {}\"", "\"[{}]\"", "[ready]"), [Formatting lives in the implementation. To capture test output, supply another `Sink` that records lines in a vector.], 25, project:false)

#lesson(25, "Choose a state", "enum class / switch",
```cpp
#include <print>
#include <string_view>

enum class State { queued, sent, failed };

std::string_view action(State state) {
    switch (state) {
    case State::queued: return "send";
    case State::sent:   return "done";
    case State::failed: return "retry";
    }
    return "unknown";
}

int main() {
    auto state = State::failed;
    std::println("{}", action(state));
}
```, "retry",
  (("enum class State", [One state replaces combinations of possibly contradictory booleans. Scoped enumerators don’t implicitly convert to integers.]),
    ("case State::failed: return \"retry\";", [This branch exits the function, so it can’t fall through. The enum names describe states; this function defines policy.]),
    ("return \"unknown\";", [The fallback follows the switch. With warnings enabled, adding an unhandled enumerator can still trigger a missing-case warning.])),
  ("auto state = State::failed;", "auto state = State::sent;", "done"), [The caller supplies a different state. If each state also needs different data, make the alternatives distinct types.], 26, project:false)

#lesson(26, "Handle different messages", "variant / get_if",
```cpp
#include <print>
#include <string>
#include <variant>

struct Rename { std::string name; };
struct Reset {};
using Event = std::variant<Rename, Reset>;

void apply(std::string& title,
           const Event& event) {
    if (auto edit =
        std::get_if<Rename>(&event))
        title = edit->name;
    else if (std::get_if<Reset>(&event))
        title.clear();
}

int main() {
    std::string title{"Draft"};
    Event message = Rename{"Final"};
    apply(title, message);
    std::println("[{}]", title);
}
```, "[Final]",
  (("std::variant<Rename, Reset>", [The value normally stores one alternative. A reset needs no dummy name.]),
    ("std::get_if<Rename>(&event)", [Ask for a pointer to the stored `Rename`. The wrong alternative yields null, so the branch is skipped.]),
    ("title = edit->name;", [Copy the new text into the caller’s string. The pointer into the event never escapes.])),
  ("Rename{\"Final\"}", "Reset{}", "[]"), [The reset branch clears the title. For many message types, `std::visit` can enforce that every alternative has a handler.], 24, project:false)

#lesson(27, "Read the final line", "getline / streams",
```cpp
#include <iostream>
#include <sstream>
#include <string>

int main() {
    std::istringstream input{
        "build:12\n\ntest:3"};
    std::string line;
    int number{};
    while (std::getline(input, line)) {
        ++number;
        if (line.empty()) continue;
        std::cout << number << " ["
                  << line << "]\n";
    }
}
```, "1 [build:12]\\n3 [test:3]",
  (("std::istringstream input", [A string-backed stream makes input reproducible. A function accepting `std::istream&` can read a file, this fixture or `std::cin`.]),
    ("while (std::getline(input, line))", [Process only successful reads. The final line succeeds without a trailing newline. Checking `eof()` before reading gets the order wrong.]),
    ("if (line.empty()) continue;", [A blank line was still a successful read. Counting it preserves the original line number for diagnostics.])),
  ("if (line.empty()) continue;", "~", "1 [build:12]\\n2 []\\n3 [test:3]"), [Line two now prints empty brackets. The stream discarded the newline delimiter, not the line itself.], 28, project:false)

#lesson(28, "Split a record once", "find / substr",
```cpp
#include <print>
#include <string_view>

int main() {
    std::string_view row{"build:12"};
    auto colon = row.find(':');
    if (colon == row.npos) {
        std::println("missing colon");
        return 0;
    }
    auto name = row.substr(0, colon);
    auto value = row.substr(colon + 1);
    std::println("{} [{}]", name, value);
}
```, "build [12]",
  (("row.find(':')", [The position is 5. Zero would also be a successful search, with an empty name.]),
    ("if (colon == row.npos)", [Check the miss sentinel before adding one. Unsigned wraparound could turn a miss into position zero.]),
    ("row.substr(colon + 1)", [Start just after the delimiter. An omitted count means all remaining characters, including any later colons.])),
  ("\"build:12\"", "\"build:12:3\"", "build [12:3]"), [Splitting succeeded. Number validation must still reject the extra `:3`. Keep those two responsibilities separate.], 29, project:false)

#lesson(29, "Parse the whole number", "from_chars",
```cpp
#include <charconv>
#include <print>
#include <string_view>
#include <system_error>

int main() {
    std::string_view text{"12ms"};
    unsigned minutes{};
    auto end = text.data() + text.size();
    auto [next, error] = std::from_chars(
        text.data(), end, minutes);

    if (error == std::errc{}
        && next == end)
        std::println("{} min", minutes);
    else
        std::println("invalid");
}
```, "invalid",
  (("text.data(), end, minutes", [Supply a half-open character range and the destination. This overload expects unsigned decimal digits without initial whitespace.]),
    ("auto [next, error]", [The prefix `12` converts successfully. `next` points at `m`; a representable prefix needn’t occupy the entire token.]),
    ("&& next == end", [Require both successful conversion and complete consumption. Oversized integers fail the first check.])),
  ("\"12ms\"", "\"12\"", "12 min"), [The endpoint reaches the boundary. A bare `0` also succeeds; use a separate rule if zero minutes is forbidden.], 30, project:false)

#lesson(30, "Return the failure reason", "expected",
```cpp
#include <expected>
#include <print>
#include <string_view>

using Error = std::string_view;
using Result = std::expected<int, Error>;

Result remaining(int used, int limit) {
    if (used < 0 || limit < 0)
        return std::unexpected("sign");
    if (used > limit)
        return std::unexpected("over");
    return limit - used;
}

int main() {
    auto left = remaining(60, 60);
    if (left) std::println("{}", *left);
    else std::println("{}", left.error());
}
```, "0",
  (("std::expected<int, Error>", [A C++23 result holds either an integer or an error. Unlike `optional`, it explains failure.]),
    ("return std::unexpected(\"over\");", [Explicitly select the error state. This error view refers to a string literal with static storage duration.]),
    ("if (left)", [A successful zero enters this branch. Read `*left` only on success and `left.error()` only on failure.])),
  ("remaining(60, 60)", "remaining(61, 60)", "over"), [The caller can now handle a policy violation separately from invalid negative input. A single sentinel would lose that distinction.], 34, project:false)

#lesson(31, "Add without wrapping", "numeric_limits",
```cpp
#include <limits>
#include <print>

constexpr auto max =
    std::numeric_limits<unsigned>::max();

bool add(unsigned& total, unsigned n) {
    if (n > max - total) return false;
    total += n;
    return true;
}

int main() {
    unsigned total = max - 2;
    bool added = add(total, 3);
    std::println("{} {} left", added,
                 max - total);
}
```, "false 2 left",
  (("std::numeric_limits<unsigned>::max()", [Ask the implementation for the largest value instead of assuming a width.]),
    ("if (n > max - total) return false;", [Compute remaining room first. `total + n > max` would check an already wrapped unsigned result.]),
    ("total += n;", [This is the only write. A failed addition leaves the caller’s total unchanged.])),
  ("add(total, 3)", "add(total, 2)", "true 0 left"), [Exactly filling the remaining room is legal. Signed overflow is undefined, so checking after the operation is unsafe there too.], 35, project:false)

#lesson(32, "Protect a shared update", "jthread / mutex",
```cpp
#include <mutex>
#include <print>
#include <thread>

int main() {
    int total{};
    std::mutex guard;
    auto add = [&](int minutes) {
        std::lock_guard lock{guard};
        total += minutes;
    };

    {
        std::jthread build{add, 12};
        std::jthread test{add, 3};
    }
    std::println("{}", total);
}
```, "15",
  (("[&](int minutes)", [Each thread receives its own integer. Both closures borrow the same mutex and total, which outlive the workers.]),
    ("std::lock_guard lock{guard};", [Lock on construction, unlock on scope exit. Protect the entire read–modify–write, not just the assignment.]),
    ("std::jthread test{add, 3};", [The nested scope ends before the print. Both thread destructors join. The final read therefore needs no lock.])),
  ("test{add, 3}", "test{add, 8}", "20"), [The order can vary but the sum cannot. Joining alone would not prevent a data race between two unprotected writers.], 14, project:false)

#lesson(33, "Trace the entry point", "main.cpp",
```cpp
#include "timebox.hpp"
#include <iostream>

int main() {
    auto report =
        timebox::summarize(std::cin);

    if (!report) {
        std::cerr << report.error()
                  << '\n';
        return 1;
    }

    timebox::write(std::cout, *report);
    std::cout.flush();
    return std::cout ? 0 : 2;
}
```, "sample.txt → build 12 / test 3",
  (("timebox::summarize(std::cin)", [Start with the only input. `::` looks inside the namespace. Follow the declaration in the header, then the definition in `summarize.cpp`.]),
    ("if (!report)", [On failure, write the reason to stderr and exit 1. Nothing has reached stdout yet.]),
    ("timebox::write(std::cout, *report);", [Unwrap only after the guard. Flushing before the final check can expose a buffered write failure.])),
  "Trace", [Which branch can exit 2? Follow the last read of `std::cout`.], 30, project:true)

#lesson(34, "Read the public contract", "timebox.hpp",
```cpp
#pragma once
#include <expected>
#include <iosfwd>
#include <map>
#include <string>
#include <string_view>

namespace timebox {
struct Entry {
    std::string task;
    unsigned minutes;
};

using Report =
    std::map<std::string, unsigned>;
using Error = std::string;

std::expected<Entry, Error>
parse(std::string_view line);

std::expected<Report, Error>
summarize(std::istream& input);

void write(std::ostream& output,
           const Report& report,
           unsigned minimum = 0);
}
```, "input → Report or Error",
  (("std::string task;", [Unlike the borrowed input, a parsed entry owns its name. Reusing the input buffer won’t change earlier entries.]),
    ("std::expected<Report, Error>", [These are declarations. The header tells callers which types cross the boundary. It gives no parsing algorithm.]),
    ("unsigned minimum = 0", [A caller omitting this argument gets zero at the call site. Keep the default in the declaration visible to callers.])),
  "Locate", [Search for `summarize(`. The declaration ends in a semicolon. The definition has a body. A call supplies actual arguments.], 4, project:true)

#lesson(35, "Validate one line", "parse.cpp",
```cpp
#include "timebox.hpp"
#include <charconv>
#include <system_error>

namespace timebox {
std::expected<Entry, Error>
parse(std::string_view line) {
    auto split = line.find(':');
    if (split == line.npos || split == 0)
        return std::unexpected("task");

    auto name = line.substr(0, split);
    auto digits = line.substr(split + 1);
    auto end = digits.data() +
               digits.size();

    unsigned minutes{};
    auto [next, error] = std::from_chars(
        digits.data(), end, minutes);
    if (error != std::errc{} ||
        next != end)
        return std::unexpected("minutes");

    return Entry{std::string{name},
                 minutes};
}
}
```, "build:7 → Entry / build:7s → minutes",
  (("auto split = line.find(':');", [Find the format boundary. The next guard rejects missing delimiters and empty names before slicing.]),
    ("next != end", [The count must occupy the entire suffix. Check both the conversion status and endpoint.]),
    ("std::string{name}", [Copy only after validation succeeds. Neither view into the caller’s input escapes.])),
  "Boundary", [Should `build:0` fail? No. The parser accepts zero. Deciding whether to show it belongs to the report writer.], 29, project:true)

#lesson(36, "Own the running totals", "summarize.cpp",
```cpp
#include "timebox.hpp"
#include <istream>
#include <limits>

namespace timebox {
std::expected<Report, Error>
summarize(std::istream& input) {
    using Limit =
        std::numeric_limits<unsigned>;
    Report totals;
    std::string line;
    std::size_t number{};

    while (std::getline(input, line)) {
        ++number;
        if (line.ends_with('\r'))
            line.pop_back();
        if (line.empty()) continue;

        auto row = parse(line);
        auto problem = [&](Error what) {
            return std::unexpected(
                std::to_string(number)
                + ": " + what);
        };
        if (!row)
            return problem(row.error());

        auto& total = totals[row->task];
        if (row->minutes >
            Limit::max() - total)
            return problem("overflow");
        total += row->minutes;
    }
    if (input.bad() || !input.eof())
        return std::unexpected("input");
    return totals;
}
}
```, "build:5 + build:7 → build 12",
  (("auto row = parse(line);", [Reuse one line buffer. Increment the line number before skipping blanks so errors still locate the physical record.]),
    ("auto& total = totals[row->task];", [The map owns its keys. Missing tasks start at zero. The reference writes directly into the map.]),
    ("Limit::max() - total", [Check room before addition. An error returns a reason and discards the local map, so callers never receive half a report.])),
  "Trace", [Feed `test:3`, a blank line and `build:7s`. Follow `problem` to see how `minutes` becomes `3: minutes`.], 31, project:true)

#lesson(37, "Format without mutating", "write.cpp",
```cpp
#include "timebox.hpp"
#include <ostream>

namespace timebox {
void write(std::ostream& output,
           const Report& report,
           unsigned minimum) {
    for (const auto& [task, minutes]
         : report) {
        if (minutes < minimum) continue;
        output << task << ' '
               << minutes << '\n';
    }
}
}
```, "minimum 12 → build 12",
  (("const Report& report", [Borrow the completed totals. A const map prevents accidental insertion while formatting.]),
    ("if (minutes < minimum) continue;", [Filter after grouping. Two short entries can together clear the minimum. An exact match stays visible.]),
    ("output << task << ' '", [The destination is injected. Production passes stdout, while a test can capture the same bytes in a string.])),
  "Boundary", [Why isn’t the default repeated in this file? The header supplies it when compiling a caller. The definition receives an ordinary number.], 6, project:true)

#lesson(38, "Lock down the behavior", "tests.cpp",
```cpp
#include "timebox.hpp"
#include <sstream>

int main() {
    std::istringstream log{
        "test:3\nbuild:5\nbuild:7"};
    auto totals = timebox::summarize(log);
    if (!totals) return 1;

    std::ostringstream output;
    timebox::write(output, *totals, 12);
    if (output.str() != "build 12\n")
        return 2;

    std::istringstream bad{
        "test:3\n\nbuild:7s"};
    auto result = timebox::summarize(bad);
    if (result) return 3;
    if (result.error() != "3: minutes")
        return 4;
}
```, "CTest → report passed",
  (("std::istringstream log", [The fixture has no final newline. A broken read loop could drop the last seven minutes.]),
    ("timebox::write(output, *totals, 12);", [Only the combined build total reaches 12. This single check exercises grouping, filtering and exact formatting.]),
    ("result.error() != \"3: minutes\"", [The previous guard establishes failure. Check the line number and reason, not just that something failed.])),
  "Run", [A nonzero return fails CTest. Returning different codes identifies the failed check without relying on assertions enabled only in debug builds.], 27, project:true)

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
#caps("1   /   parse.cpp",col:teal)
#v(7pt)
#excerpt("line.find(':')", [Replace with:], 0)
#v(6pt)
#excerpt("line.find_first_of(\":=\")", [Find the first separator of either kind. A later separator still fails number validation on #ref(35).], 0)
#v(18pt)
#caps("2   /   summarize.cpp",col:teal)
#v(7pt)
#excerpt("if (line.empty()) continue;", [Replace with:], 1)
#v(6pt)
#excerpt("if (line.empty() || line[0] == '#')\n    continue;", [Short-circuiting protects the subscript. Count the physical line first, then skip it. #ref(36)], 1)
#v(18pt)
#caps("3   /   timebox.hpp",col:teal)
#v(7pt)
#excerpt("unsigned minimum = 0", [Replace with:], 2)
#v(6pt)
#excerpt("unsigned minimum = 1", [Change the default at the declaration. Existing calls with an explicit zero still pass zero. Recompile callers. #ref(34)], 2)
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
    assert(all.len()==42)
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
    ("address",5),
  ("aggregate",3),
  ("auto",6),
  ("auto parameter",23),
  ("capacity",11),
  ("capture",21),
  ("catch",14),
  ("class",7),
  ("const reference",4),
  ("constructor",7),
  ("conversion",8),
  ("copy",3),
  ("dereference",5),
  ("destructor",14),
  ("end iterator",16),
  ("enum class",25),
  ("erase_if",17),
  ("expected",30),
  ("explicit",7),
  ("filter",20),
  ("find",16),
  ("from_chars",29),
  ("get_if",26),
  ("getline",27),
  ("header",34),
  ("inheritance",24),
  ("invalidation",11),
  ("istream",27),
  ("jthread",32),
  ("lambda",21),
  ("lifetime",9),
  ("make_unique",12),
  ("map",15),
  ("move",12),
  ("mutex",32),
  ("npos",28),
  ("nullopt",19),
  ("nullptr",5),
  ("operator[]",15),
  ("optional",19),
  ("overflow",31),
  ("overload",8),
  ("override",24),
  ("parameter",4),
  ("pointer",5),
  ("predicate",17),
  ("private",7),
  ("projection",18),
  ("RAII",14),
  ("range-for",6),
  ("ranges::to",20),
  ("reference",3),
  ("reserve",11),
  ("shared_ptr",13),
  ("span",10),
  ("stable_sort",18),
  ("string_view",9),
  ("structured binding",6),
  ("subspan",10),
  ("substr",9),
  ("switch",25),
  ("template",22),
  ("tests",38),
  ("throw",14),
  ("typename",22),
  ("unexpected",30),
  ("unique_ptr",12),
  ("variant",26),
  ("vector",11),
  ("views",20),
  ("virtual",24),
  ("weak_ptr",13),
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
#cap(52,"Mini labs","Six standalone files","Test one boundary")
Run these programs separately. Each isolates a decision from the Timebox project. Tap the dark heading for the full example or the file name to see the same rule in the project.
#v(12pt)
#context {
  let all = query(metadata).map(m=>m.value)
  for (i,row) in all.slice(36).enumerate() {
    let file=all.at(30+i)
    let (old,new,answer)=row.edit
    go(row.p,block(width:100%,above:0pt,below:0pt,fill:nightbg,radius:(top:6pt),inset:9pt,[
      #text(fill:ivory,weight:700,size:13.3pt,row.name)#h(1fr)#digits(str(row.p)+" ↗",col:mint)]))
    for (code,value) in ((old,row.result),(new,answer)) {
      go(row.p,block(width:100%,above:0pt,below:0pt,inset:8pt,stroke:(bottom:.55pt+hair),
        grid(columns:(1fr,auto),column-gutter:6pt,digits(if code=="~" {"(removed)"} else {code},col:teal),inline-result(value))))
    }
    v(6pt)
    go(file.p,[#digits(file.term,col:muted)#h(1fr)#digits("Project · "+str(file.p)+" ↗",col:teal)])
    v(14pt)
  }
}

#lesson(53, "A process reports failure", "exit status",
```cpp
#include <iostream>

int finish(bool valid) {
    if (!valid) {
        std::cerr << "invalid\n";
        return 1;
    }
    std::cout << "saved\n";
    return 0;
}

int main() {
    return finish(false);
}
```, "invalid",
  (("if (!valid)", [A failure takes an early return, before the success message can be sent.]),
    ("std::cerr << \"invalid\\n\";", [The diagnostic goes to the error stream. Redirecting normal output to a file won’t put this line in the report.]),
    ("return finish(false);", [The caller passes the integer status back to the operating system. In this program 1 means failure.])),
  ("finish(false)", "finish(true)", "saved"), [The success branch writes to standard output and returns 0. A test that compares only the message can miss a wrong exit code.], 33, project:false)

#lesson(54, "Which default applies?", "default argument",
```cpp
#include <print>

int charge(int minutes, int rate = 2);

int main() {
    auto basic = charge(5);
    auto rush = charge(5, 3);
    std::println("{} {}", basic, rush);
}

int charge(int minutes, int rate) {
    return minutes * rate;
}
```, "10 15",
  (("int charge(int minutes, int rate = 2);", [The declaration visible here supplies the value of the missing argument. It declares one two-parameter function.]),
    ("auto basic = charge(5);", [Read the call as `charge(5, 2)`. The second call already provides a rate, so it needs no default.]),
    ("int charge(int minutes, int rate)", [The definition receives two ordinary integers. It cannot tell which argument spelling the caller used.])),
  ("rate = 2", "rate = 4", "20 15"), [Recompiling the callers changes only the first bill. A previously compiled caller may still supply the old default even when linked against a new library.], 34, project:false)

#lesson(55, "Accept either separator", "find_first_of",
```cpp
#include <print>
#include <string_view>

int main() {
    std::string_view row{"test=7"};
    auto pos = row.find_first_of(":=");
    if (pos == row.npos) {
        std::println("missing");
        return 0;
    }
    std::println("{} {}",
        row.substr(0, pos),
        row.substr(pos + 1));
}
```, "test 7",
  (("row.find_first_of(\":=\")", [Search for either character. The earliest occurrence in the input wins, regardless of order in the set.]),
    ("pos == row.npos", [A failed search produces a sentinel. Handle it before computing the position after the separator.]),
    ("row.substr(pos + 1)", [Skip exactly one character. A second separator would remain in the suffix for a number parser to reject.])),
  ("find_first_of", "find", "missing"), [`find(":=")` looks for the whole two-character sequence. A single equals sign is no longer enough.], 35, project:false)

#lesson(56, "Keep the first setting", "try_emplace",
```cpp
#include <map>
#include <print>
#include <string>

int main() {
    std::map<std::string, int> limits{
        {"test", 3}};
    auto [entry, added] =
        limits.try_emplace("test", 7);
    std::println("{} {}", added,
                 entry->second);
}
```, "false 3",
  (("limits.try_emplace(\"test\", 7)", [Create a new mapped integer only if the key is absent. Here the original value survives.]),
    ("auto [entry, added]", [Both outcomes give a useful iterator. The boolean records whether a new entry was created.]),
    ("entry->second", [The iterator reaches the actual stored pair. Read the second member to distinguish preservation from replacement.])),
  ("try_emplace", "insert_or_assign", "false 7"), [Both flags are false because the key already existed. The second operation replaces the value anyway. Test the value as well as the flag.], 36, project:false)

#lesson(57, "Filter after grouping", "aggregate then filter",
```cpp
#include <map>
#include <print>
#include <string>

int main() {
    std::map<std::string, int> totals;
    totals["build"] += 5;
    totals["build"] += 7;
    totals["test"] += 3;

    int minimum{12};
    int shown{};
    for (const auto& [name, n] : totals) {
        if (n < minimum) continue;
        std::print("{} ", name);
        ++shown;
    }
    std::println("{}", shown);
}
```, "build 1",
  (("totals[\"build\"] += 7;", [The first update already stored 5. This one reaches the same integer, giving 12 before any threshold is checked.]),
    ("if (n < minimum) continue;", [Skip totals below 12. The current iteration ends immediately; neither the print nor the increment runs.]),
    ("++shown;", [Count only the records actually printed. The final number makes a result with no matching records visible.])),
  ("n < minimum", "n <= minimum", "0"), [The boundary moved from inclusive to exclusive. The two input pieces still sum to 12, but that exact total is now skipped.], 37, project:false)

#lesson(58, "Reuse an input stream", "failbit / clear",
```cpp
#include <iostream>
#include <sstream>

int main() {
    std::istringstream input{"? 7"};
    int value{};
    if (!(input >> value)) {
        input.clear();
        input.ignore(1);
    }
    if (input >> value)
        std::cout << value << '\n';
    else
        std::cout << "failed\n";
}
```, "7",
  (("if (!(input >> value))", [An integer cannot start at `?`. Extraction fails, leaving the offending character available and setting a failure flag.]),
    ("input.clear();", [Restore the stream state so input operations can proceed. This neither deletes the bad character nor rewinds the input.]),
    ("input.ignore(1);", [Consume the one known bad character. The next formatted integer extraction skips whitespace and reads 7.])),
  ("input.clear();", "~", "failed"), [With the failure flag still set, neither the discard nor the next extraction makes progress. Recovery requires repairing both state and position.], 38, project:false)

#let pitfalls = (
  (3, "value vs reference", "Make preview an alias. Adding one item must change both counts.", "Order preview = cart;", "Order& preview = cart;", "cart 2  preview 3", "Omitting the marker creates an independent Order. Only preview reaches 3."),
  (4, "const &", "Add this job’s duration to the local start time.", "start += start;", "start += job.minutes;", "30 to 60", "Adding start to itself doubles 30. The result no longer depends on the job."),
  (5, "&  *  ->", "Represent no selection. Dismissing it should leave the inbox unchanged.", "Tab* selected = &inbox;", "Tab* selected = nullptr;", "0", "This points at a real tab. The guard passes and the assignment clears all four notifications."),
  (6, "auto& [key, value]", "Make the first loop update the scores in the map.", "for (auto [name, points] : scores)", "for (auto& [name, points] : scores)", "Ada 4 ↵ Ben 7", "A value binding copies each pair. The copies get the bonus and are then discarded."),
  (7, "explicit / const", "Refuse charges exceeding the balance but allow exact payment.", "if (cost >= cents_) return false;", "if (cost > cents_) return false;", "false 500", "This also rejects a bill equal to the balance, leaving the 500 cents untouched."),
  (8, "overload resolution", "Pass the letters offline to the text overload without creating an owning string.", "show(\"offline\");", "show(std::string_view{\"offline\"});", "flag true", "The literal can become a non-null pointer. Converting that pointer to bool wins over constructing a view."),
  (9, "string_view", "Keep a snapshot of the original name after the buffer is changed.", "std::string_view saved{name};", "std::string saved{name};", "Ida Ida", "Another view still points at the same three characters. It sees the capital I."),
  (10, "span", "Silence just the two middle samples. Choose the subspan arguments.", "silence(track.subspan(0, 2));", "silence(track.subspan(1, 2));", "0 0 6 2", "A zero offset starts at the first element. It silences 4 and 8, leaving 6 untouched."),
  (11, "invalidation", "Append one score of 12 without shifting old positions.", "scores.reserve(12);", "scores.push_back(12);", "saved 9  last 9", "This requests storage for at least 12 elements. It constructs no new score, so the last one stays 9."),
  (12, "unique_ptr / move", "Transfer the existing job into the by-value parameter.", "submit(draft);", "submit(std::move(draft));", "Compile error", "A named variable is an lvalue. Passing it directly would copy a unique owner, which is forbidden."),
  (13, "shared_ptr / weak_ptr", "Acquire a temporary strong owner if the session is still alive.", "if (auto live = badge.expired())", "if (auto live = badge.lock())", "Compile error", "This produces a boolean, not a handle. A boolean has no arrow operator, and checking first would not extend the lifetime."),
  (14, "RAII / exceptions", "Reach the handler in main on failure and close the trace first.", "std::runtime_error(\"bad\");", "throw std::runtime_error(\"bad\");", "open ↵ ready ↵ close", "Constructing an exception object by itself does not throw it. The temporary dies and execution continues to ready."),
  (15, "map / operator[]", "Count every vote, including repeated votes for tea.", "--totals[drink];", "++totals[drink];", "coffee -1 ↵ tea -2", "A missing key starts at zero. Decrementing makes both totals negative."),
  (16, "find / end", "Compare the search result with the position that denotes a miss.", "item != stock.size())", "item != stock.end())", "Compile error", "Size is an integer count. Comparing it with an iterator mixes two different representations."),
  (17, "erase_if", "Expire unpinned files on their thirtieth day and later.", "return f.age > limit && !f.pinned;", "return f.age >= limit && !f.pinned;", "1 removed, 2 left", "This spares the unpinned 30-day file. Only the older unpinned file is removed."),
  (18, "stable_sort", "Use the player’s score as the descending sort key. Preserve arrival order on ties.", "std::greater{}, &Player::name);", "std::greater{}, &Player::score);", "Cy Bo Ana", "This is a valid projection, but compares strings. Reverse alphabetical order puts Cy first."),
  (19, "optional", "Represent the missing part without inventing a price.", "return 0;", "return std::nullopt;", "0", "Zero is a real payload. The optional becomes engaged and reports a free part."),
  (20, "views / ranges::to", "Select every positive cost, wherever it occurs.", "std::views::take_while(paid);", "std::views::filter(paid);", "No output", "This consumes only a matching prefix. The first zero stops it immediately."),
  (21, "lambda captures", "Make the closure observe the current tax every time it runs.", "auto total = [tax](int price) {", "auto total = [&tax](int price) {", "bill 105  tax now 8", "The capture stores 5 at construction. Updating the outside variable to 8 cannot update that copy."),
  (22, "template<class T>", "Append to the caller’s vector and keep a safe snapshot of the element.", "void append_twice(std::vector<T> out,", "void append_twice(std::vector<T>& out,", "1 0", "Each call appends to a local copy. Both caller-owned vectors keep their original sizes."),
  (23, "callable / predicate", "Apply the caller’s policy to each actual reading rather than a constant.", "if (accept(100)) ++matches;", "if (accept(ms)) ++matches;", "0", "The predicate rejects 100 on every iteration, so no reading contributes."),
  (24, "virtual / override", "Require the compiler to diagnose this derived method if it stops overriding a base method.", "void write(Text line)  {", "void write(Text line) override {", "log: ready", "The method still overrides today. Removing the specifier loses the explicit check if the base later supplies a differently shaped non-pure operation."),
  (25, "enum class / switch", "Choose the state for which no work remains.", "auto state = State::queued;", "auto state = State::sent;", "send", "Queued means the first send is still pending. This branch returns send."),
  (26, "variant / get_if", "Select the operation that takes a variant pointer and returns a pointer or null.", "std::get<Rename>(&event))", "std::get_if<Rename>(&event))", "Compile error", "The reference-based get overloads do not accept this pointer. On a wrong active alternative, get on a reference would throw."),
  (27, "getline / streams", "Skip blank records but keep physical input line numbers.", "if (!line.empty()) continue;", "if (line.empty()) continue;", "2 []", "This skips all nonempty records. Only the blank line is printed."),
  (28, "find / substr", "Borrow just the characters following the delimiter.", "auto value = row.substr(colon);", "auto value = row.substr(colon + 1);", "build [:12]", "This starts at the delimiter itself, so the colon becomes part of the value."),
  (29, "from_chars", "Accept only a successful conversion that consumed the complete token.", "&& next != end)", "&& next == end)", "12 min", "This reverses the endpoint test. A suffix causes acceptance, while a complete number would be rejected."),
  (30, "expected", "Report an over-budget request as an error with the correct reason.", "return 0;", "return std::unexpected(\"over\");", "0", "This constructs a success with zero remaining. It hides the overspend."),
  (31, "numeric_limits", "Compare the increment with available room before doing any wrapping arithmetic.", "if (n > max) return false;", "if (n > max - total) return false;", "true 4294967295 left", "No unsigned increment can exceed the largest unsigned value. The check can never reject a request."),
  (32, "jthread / mutex", "Acquire the existing mutex for this entire scope, then release it automatically.", "std::mutex lock{guard};", "std::lock_guard lock{guard};", "Compile error", "This attempts to construct a mutex from another mutex. Mutexes cannot be copied."),
  (53, "exit status", "Exercise the error branch and propagate its failure status from main.", "return finish(true);", "return finish(false);", "saved", "This enters the success branch and sends saved to standard output."),
  (54, "default argument", "Use a default rate that charges 10 for five minutes. Leave the explicit rate alone.", "int charge(int minutes, int rate = 3);", "int charge(int minutes, int rate = 2);", "15 15", "The default now matches the rush rate. Both five-minute calls charge 15."),
  (55, "find_first_of", "Locate either separator, whichever occurs first.", "auto pos = row.find(\":=\");", "auto pos = row.find_first_of(\":=\");", "missing", "This searches for two consecutive characters. The row contains only an equals sign."),
  (56, "try_emplace", "Preserve the first configured limit and return the iterator and insertion flag.", "limits.insert_or_assign(\"test\", 7);", "limits.try_emplace(\"test\", 7);", "false 7", "A duplicate key is assigned the new value 7, even though the insertion flag remains false."),
  (57, "aggregate then filter", "Discard only totals strictly below the cutoff.", "if (n <= minimum) continue;", "if (n < minimum) continue;", "0", "This also hides the group whose total equals the cutoff. The report becomes empty."),
  (58, "failbit / clear", "Restore the stream’s ability to read before consuming the offending character.", "input.good();", "input.clear();", "failed", "This is a query. The failure flag stays set, so ignore and the following extraction make no progress."),
)
#for (i,group) in pitfalls.chunks(6).enumerate() {
  cap(59+i,"Common pitfalls",str(i+1)+" / 6",if i==5 {"Command-line tools"} else {sections.at(i)})
  text(size:12.6pt,fill:muted)[The dark block shows the misstep and its result. The green line meets the stated goal.]
  v(13pt)
  for (p,term,goal,line,wanted,effect,reason) in group {
    go(p,block(width:100%,above:0pt,below:15pt,{
      grid(columns:(1fr,auto),align:horizon,text(weight:710,size:13.7pt,term),digits(pad(p)+" ↗",col:teal))
      v(6pt)
      text(size:12.7pt,goal)
      v(7pt)
      block(width:100%,above:0pt,below:0pt,inset:9pt,fill:nightbg,radius:(top:6pt),{
        show raw.where(block:true): set text(font:mono,size:12.1pt,ligatures:false,fill:ivory)
        raw(line,lang:"cpp",block:true)
        v(6pt)
        digits("→ "+effect,col:honey,size:12.4pt)
      })
      block(width:100%,above:0pt,below:0pt,inset:9pt,fill:soft.at(0),radius:(bottom:6pt),
        text(font:mono,weight:600,size:12.4pt,ligatures:false,fill:teal,wanted))
      v(7pt)
      text(size:13pt,reason)
    }))
  }
  grid(columns:(1fr,)*6,gutter:4pt,..range(6).map(j=>panel(59+j,pad(j+1),"",calc.rem(j,4))))
}
#context assert(counter(page).final().first()==total)
