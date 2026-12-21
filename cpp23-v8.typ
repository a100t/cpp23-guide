// C++23 · How the language works • Eighth edition
// typst compile cpp23-v8.typ  (Typst 0.15.1, Ubuntu Sans, Ubuntu Mono)
// Standalone source. Each entry below is a complete program.
// Lesson: page, title, index term, related page, program, expected result, explanation;
// section title, introduction, three (excerpt, explanation) pairs and an observation;
// before, after (tilde for removal), result (! for rejection, !! for link error), reason, note title and note.
// Optional repair: index term, diagnostic extract, replace this text in the broken variant, replacement, output, explanation.
// Review: symptom, input to replace, control and its shared output, probe and its two outputs.
// In a result, \\n separates lines and a leading tilde marks a compile-time type check.
#set document(title: "C++23 · How the language works · Eighth edition",
  description: "195 runnable C++23 programs in 12 chapters and four workshops, 12 case studies, 12 code reviews and 32 diagnostic repairs.",
  keywords: ("C++23", "modern C++", "standard library", "field guide"))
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
#let count = 255
#let chapters = (
  "Reading a declaration", "Lifetimes & expressions", "Class mechanics",
  "Ownership & dispatch", "Containers & text", "Callables & composition",
  "Algorithms & ranges", "Errors & invariants", "Templates & constraints",
  "Inside a codebase", "Time & concurrency", "Interfaces & cost",
)
#let start(c) = 6 + 15 * (c - 1)
#let chapter(p) = calc.clamp(1 + calc.floor((p - 6) / 15), 1, 12)
#let topics(c) = 185 + c
#let tone(c) = calc.rem(c - 1, 4)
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
#let footer(p) = {
  let c = chapter(p)
  let toc = if p < 6 or p > 185 {186} else {topics(c)}
  set block(above: 0pt, below: 0pt)
  set text(size: 10.7pt, fill: muted, weight: 670)
  let target(n,s) = go(n,block(width:100%,height:30pt,align(horizon,s)))
  rule()
  grid(columns: (45pt,40pt,36pt,44pt,44pt,1fr,auto),align: horizon,
    target(2, [#flag(teal)#h(4pt)Map]),
    target(toc,[Index]), target(212,[A–Z]), target(201,[Syntax]), target(198,[Fixes]), target(210,[Build]),
    digits([#pad(p)#text(fill: muted, " / " + str(count))], size: 11.4pt))
}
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
#let flow(..nodes) = block(width: 100%, above: 0pt, below: 8pt, {
  let cells = nodes.pos()
  grid(columns: (1fr,) * cells.len(), column-gutter: 4pt,
    ..cells.enumerate().map(((j, s)) => block(width:100%,radius:4pt,fill:soft.at(calc.rem(j,4)),
      inset:(x:1pt,y:6pt),align(center,text(size:12.2pt,weight:650,s)))))
})
#let detail(tag, body, i, rel) = {
  go(rel, block(width: 100%, fill: soft.at(i), radius: 6pt, above: 0pt, below: 0pt, breakable: false,
    inset: (x: 10pt, y: 8pt), {
      let col = tones.at(i)
      set text(size: 12.9pt)
      set par(leading: 5.35pt)
      text(weight: 760, fill: col, tag + "  ")
      body
      h(1fr)
      box(digits("↗ " + pad(rel), col: col, size: 11.7pt))
    }))
}
#let topline(c, pos) = {
  let col = tones.at(tone(c))
  let progress = box(height: 9pt, baseline: 1pt, {
    for j in range(1,16) {
      if j > 1 {h(.9pt)}
      box(width: 2.05pt, height: if j == pos {9pt} else {5pt},
        radius: .8pt, fill: if j <= pos {col} else {hair})
    }
  })
  let name = if pos==15 {
    go(211,[#flag(col)#h(5pt)#caps(pad(c)+"   Code review",col:col)])
  } else if pos==13 {
    go(200,[#flag(col)#h(5pt)#caps(pad(c)+"   In context",col:col)])
  } else {
    go(topics(c), [#flag(col)#h(5pt)#caps(pad(c)+"   "+chapters.at(c - 1), col: col)])
  }
  grid(columns: (1fr, auto, auto), column-gutter: 7pt, align: horizon,
    if pos == 1 {heading(level: 1, name)} else {name},
    progress, digits(pad(pos)+" / 15", col: muted, size: 10.5pt))
}
// One continuous phone-width page per program. Each excerpt is followed by its explanation.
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
#let experiment(old,new,result,answer,i,fix) = {
  block(width:100%,above:0pt,below:0pt,fill:nightbg,radius:(top:7pt),inset:(x:11pt,y:11pt),{
    let code(s) = text(font:mono, size:13.1pt,weight:475,fill:ivory,ligatures:false,s)
    grid(columns:(17pt,1fr),row-gutter:8pt,align:horizon,
      digits("−",col:honey,size:14pt),code(old),
      digits("+",col:mint,size:14pt),if new=="~" {text(fill:mint,size:12pt,"Remove the marked text.")} else {code(new)})
  })
  if fix != none {
    let (index, clue, before, after, outcome, reason) = fix
    block(width:100%,above:0pt,below:0pt,fill:rgb("#322939"),radius:(bottom:7pt),inset:(x:11pt,y:10pt),{
      set par(leading:5.2pt)
      caps(if result=="!!" {"Linker error"} else {"Compile error"},col:honey)
      h(1fr)
      link(label("fix-"+index),caps("GCC 14.2  /  Finder ↗",col:ivory))
      v(7pt)
      text(font:mono,weight:490,fill:white,size:12.65pt,ligatures:false,clue)
    })
    v(10pt)
    answer
    v(14pt)
    caps("Repair the edited version",col:tones.at(i))
    v(8pt)
    for (sign,s,tint,colour) in (("−",before,rgb("#fff0e5"),tones.last()),("+",after,soft.first(),teal)) {
      let lines = s.split("\n")
      let longest = calc.max(..lines.map(t=>t.len()))
      let fs = calc.min(13pt,(cw - 31pt) / (.56 * longest))
      assert(not strict or fs >= 11.45pt, message:"Repair too wide: "+s)
      block(width:100%,above:0pt,below:0pt,inset:(x:7pt,y:9pt),fill:tint,
        radius:if sign=="−" {(top:7pt)} else {0pt}, {
          set par(leading:5pt)
          show raw.where(block:true): set text(font:mono, size:fs, weight:490, ligatures:false)
          set raw(theme:day)
          grid(columns:(16pt,1fr),digits(sign,col:colour,size:13pt),raw(s,lang:"cpp",block:true))
      })
    }
    output(outcome,i)
    v(10pt)
    reason
  } else {
    if result == "" {
      block(width:100%,above:0pt,below:0pt,fill:rgb("#1b3249"),radius:(bottom:7pt),inset:(x:11pt,y:8pt),caps("No output",col:bright.at(i)))
    } else {output(result,i)}
    v(10pt)
    answer
  }
}

// The first input is a control. The second distinguishes the two implementations.
#let check-pair(review, i) = {
  let (_, token, control, same, probe, before, after) = review
  let col = tones.at(i)
  v(17pt)
  grid(columns: (1fr,auto),align:horizon,
    text(weight:750,size:17pt,tracking:-.3pt,"Would your test catch it?"),
    go(211,digits("Reviews ↗",col:col,size:11.9pt)))
  v(10pt)
  [Replace #raw(token) in both versions. Compare the original with the fix.]
  v(10pt)
  let row(a,b,c,first:false,hit:false) = {
    let cell(x) = if first {caps(x,col:ivory)} else {digits(x,size:12.9pt,col:if hit {col} else {ink})}
    block(width:100%,above:0pt,below:0pt,inset:(x:11pt,y:10pt),
      radius:if first {(top:6pt)} else if hit {(bottom:6pt)} else {0pt},
      fill:if first {nightbg} else if hit {soft.at(i)} else {rgb("#eaf0f2")},
      grid(columns:(1.35fr,1fr,1fr),column-gutter:6pt,align:horizon,cell(a),cell(b),cell(c)))
  }
  row("Input", "Original", "Fixed", first:true)
  row(control, same, same)
  row(probe, before, after, hit:true)
}
#let routes = ("Sensor reports", "Event lifetimes", "Range pipelines", "Concurrent jobs")
#let projects = ("Decode one reading", "Keep only new keys", "Return the busiest sensor", "Retire an old callback", "Freeze one dispatch batch", "Clean a subscriber list", "Recover per-step changes", "Reject a short weight list", "Find the busiest window", "Claim a bounded slot", "Deliver one result safely", "Join two borrowed slices")
#let lesson-nav(p, c, reviewing) = {
  v(16pt)
  let button(n, s) = go(n,block(width:100%,inset:(y:9pt),radius:5pt,fill:rgb("#eaf0f2"),
    align(center,text(weight:680,fill:teal,size:11.7pt,s))))
  grid(columns:(1fr,1.2fr,1fr),column-gutter:5pt,
    button(p,"↑ Code"),
    if p>=244 {button(243,"Workshops")} else if reviewing or p < 6 {button(211,"All reviews")} else {button(start(c)+14,"Review "+pad(c))},
    if p==255 {button(2,"Map →")} else if p==185 {button(212,"A–Z →")} else {button(p+1,"Next →")})
}

#let drills = (
  (6, "Two loops", "Which updates reach the map? Predict both lines.", ("4 ↵ 5", "3 ↵ 4", "3 ↵ 3"), "B", "Only the reference binding reaches the stored pair. To check your reasoning, name the object behind each binding."),
  (20, "Refunds", "Does a negative bill earn points here? Predict the result, not the policy.", ("false", "compile error", "true"), "C", "The comparison sees an unsigned value. Ask where the original sign was lost before looking at the threshold."),
  (22, "Passing ownership", "Which call actually takes the handle? Predict all three lines.", ("read 8 ↵ took 8 ↵ empty true", "read 8 ↵ took 8 ↵ empty false", "compile error"), "A", "Binding a reference creates no second owner. The by-value parameter is the first object that needs a move constructor."),
  (35, "Buffer reuse", "What does each column say after the first character changes?", ("Ada Ida", "Ida Ida", "Ida Ada"), "B", "Neither descriptor owns characters. A valid address can still give the wrong historical value."),
  (37, "Object order", "Follow the base, both members and their destructors. Which trace is possible?", ("+X+Y+A-A-Y-X", "+X+A+B-B-A-X", "+X+A+Y-Y-A-X"), "C", "Declaration order decides when members start. The explicit initializer for the second member replaces its default."),
  (50, "Key identity", "Was a new entry created, and which tenant does the iterator identify?", ("false 1", "true 2", "false 2"), "A", "Equivalence depends on the fields used by the comparator. A rejected insertion returns an iterator to the earlier key."),
  (54, "Click twice", "Can the second click still reach the panel?", ("hit 1 ↵ hit 2", "hit 1 ↵ closed", "closed ↵ closed"), "B", "The first lock keeps the object alive only during the call. A weak handle does not rescue the panel after reset."),
  (65, "Preview settings", "Predict the live and draft values before any commit.", ("5 9", "5 5", "9 9"), "C", "Two handles point to one integer. Follow the dereference in the assignment before counting objects."),
  (73, "One packed bit", "Which local tracks subsequent writes to the bit? Include the final line.", ("false true ↵ true", "false false ↵ true", "true true ↵ false"), "A", "A proxy can still designate the bit even though its own type was deduced by value. The explicit boolean is a snapshot."),
  (80, "Prefix test", "What does this call return when the marker starts at the first character?", ("true", "false", "compile error"), "B", "A successful search at offset zero converts to false. A miss has a different, nonzero representation."),
  (91, "Bound arguments", "Reconstruct the two three-argument calls before choosing the printed pair.", ("120 42", "100 42", "100 30"), "C", "The second wrapper binds the value and lower bound. Its incoming argument is the upper limit, so 42 is clipped to 30."),
  (95, "Deferred work", "Which total is printed after all callbacks have been constructed?", ("9", "3", "6"), "A", "The loop counter is alive and ends at three. Each of the three callbacks reads it at invocation time."),
  (99, "Two reductions", "Both reductions start with the integer zero. Which totals reach the formatter?", ("3 3.0", "3 4.0", "4 4.0"), "B", "The first accumulator repeatedly converts back to int. The second uses the result type of adding a double to the seed."),
  (110, "Search in a gap", "Which boolean does the function return for the missing id?", ("false", "compile error", "true"), "C", "A lower bound can be a larger element. A position before the end proves that a candidate exists, not an exact match."),
  (111, "Three flags", "Which calls reach the else branch? Predict all three lines.", ("set: false ↵ set: true ↵ unset", "unset ↵ set: true ↵ unset", "set: false ↵ set: true ↵ set: false"), "A", "A stored false still engages the optional. Only the absent value takes the else branch."),
  (125, "Token boundary", "Is the suffix rejected, accepted or reported as an uncaught exception?", ("false", "true", "uncaught exception"), "B", "The parser returns a valid prefix and records the first unused position. Nothing compares that position with the input size."),
  (128, "Pointer patterns", "Which of the two const placements matches the partial specialization?", ("false true ↵ true", "false false ↵ true", "false true ↵ false"), "C", "The specialization permits a const pointee. The other spelling makes the pointer itself const, outside the pattern."),
  (140, "Concept check", "Which mode is selected for a floating-point argument?", ("1", "0", "compile error"), "A", "The type requirement asks whether the trait specialization exists. Its false member value is never consulted."),
  (144, "Constant evaluation", "Does the second call have to choose the same branch as the first?", ("9 9 5", "9 3 5", "9 3 4"), "B", "Only the first call is required to be a constant expression. Static initialization of the counter does not make it immutable."),
  (155, "Two required bits", "Predict the actual decision for a caller with just the low bit.", ("false", "compile error", "true"), "C", "Intersecting the masks leaves a nonzero result. The condition asks for any bit when the rule needs both."),
  (164, "Relaxed increments", "What is guaranteed by the time the final load runs?", ("200", "any count from 100 to 200", "a data race"), "A", "Each increment is a single atomic operation. Both workers have joined before the read, even with relaxed ordering."),
  (170, "Timer resolution", "How many whole milliseconds does the code request?", ("2", "1", "1.5"), "B", "The representation is integral. Converting a positive fractional count discards the fraction instead of rounding up."),
  (174, "A risky move", "Which constructors are called, and in what order?", ("move ↵ move", "copy ↵ copy", "copy ↵ move"), "C", "The first helper prefers the available copy because the move can throw. The plain cast in the second call still allows the move."),
  (185, "Copy budget", "What sum and copy count will the loop report?", ("21 3", "21 0", "21 1"), "A", "Every iteration initializes an independent row from a stored lvalue. Counting the copies exposes work that the sum alone hides."),
)
#let lesson(p, name, term, rel, program, value, body, why, intro, a, b, d, insight, old, new, result, answer, tag, note, repair: none, revisit: none, review: none) = {
  pagebreak(weak: true)
  let c = chapter(p)
  let i = if p>=244 {calc.floor((p - 244)/3)} else {tone(c)}
  let col = tones.at(i)
  if p>=244 {
    context assert(here().page()==p,message:"Workshop pagination: "+name)
    grid(columns:(1fr,auto),align:horizon,
      go(243,[#flag(col)#h(6pt)#caps(routes.at(i),col:col)]),
      digits("Step "+str(calc.rem(p - 244,3)+1)+" / 3",col:muted))
  } else if p < 6 {
    let name = go(2,[#flag(col)#h(5pt)#caps("The essentials",col:col)])
    grid(columns:(1fr,auto),if p==3 {heading(level:1,name)} else {name},digits(pad(p - 2)+" / 03",col:muted))
  } else {topline(c,p - start(c) + 1)}
  v(14pt)
  context {
    let scale = calc.min(1, (cw - 2pt) / measure(title(name)).width)
    assert(not strict or scale > .815, message: "Shorten title: " + name)
    heading(level: 2, title(name, size: 26.5pt * scale))
  }
  if p < 244 {metadata((page:p, name:name, term:term, rel:rel, fix:if repair!=none {repair.first()}, case:revisit, program:program, issue:if review!=none {review.first()}))}
  v(13pt)
  source(program, connected: true)
  output(value, i)
  let quiz = drills.position(d=>d.first()==p)
  if quiz!=none {
    let d = drills.at(quiz)
    v(12pt)
    grid(columns:(1fr,auto),caps("Answer "+d.at(4)+"   /   "+pad(quiz+1),col:col),
      go(219+quiz,digits("Back to question ↗",col:col)))
    v(7pt)
    text(size:12.9pt,weight:580,d.last())
    v(8pt)
    go(if quiz==23 {218} else {220+quiz}, digits(if quiz==23 {"All questions →"} else {"Next question →"},col:col))
  }
  v(13pt)
  body
  v(19pt)
  context {
    let subhead(sz) = text(size:sz,weight:775,tracking:-.32pt,why)
    let scale = calc.min(1,(cw - 52pt) / measure(subhead(18pt)).width)
    grid(columns:(1fr,auto),column-gutter:8pt,align:horizon,
      subhead(calc.max(16.1pt,scale * 18pt)),
      go(p,digits("↑ Code",col:col,size:11.9pt)))
  }
  v(9pt)
  intro
  for (s,explanation) in (a,b,d) {
    v(13pt)
    excerpt(s,explanation,i)
  }
  v(12pt)
  insight
  v(19pt)
  [#block(width:100%,above:0pt,below:0pt,grid(columns:(1fr,auto),align:horizon,
    text(size:17pt,weight:765,tracking:-.28pt,if review==none {"Change one thing"} else {"Fix one thing"}),
    go(p,digits("↑ Code",col:col,size:11.9pt))))#label("edit-"+str(p))]
  v(9pt)
  experiment(old,new,result,answer,i,repair)
  v(15pt)
  if review!=none {check-pair(review,i); v(15pt)}
  detail(tag,note,i,rel)
  if revisit != none {
    v(15pt)
    grid(columns:(1fr,auto),align:horizon,if p>=244 {caps("Rules in use",col:col)} else {caps("In context",col:col)},
      if p>=244 {go(243,digits("All workshops ↗",col:col,size:11.9pt))} else {go(200,digits("All cases ↗",col:col,size:11.9pt))})
    v(8pt)
    grid(columns:(1fr,1fr),column-gutter:7pt,..revisit.map(((p,t)) =>
      go(p,block(width:100%,radius:5pt,fill:nightbg,inset:(x:8pt,y:9pt),
        [#text(size:12pt,weight:650,fill:ivory,t)#h(1fr)#digits(pad(p),col:bright.at(i),size:11.6pt)]))))
  }
  lesson-nav(p,c,review!=none)
}

// A projected pair of milled, exploded plus signs. All artwork is vector.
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
    solid(k,-48,15,(lavender,rgb("#9076dd"),rgb("#64439a")))
    solid(k,8,12,(sky,rgb("#529ede"),rgb("#344f99")))
    solid(k,71,20,(rgb("#a5f5c2"),rgb("#47c298"),rgb("#187069")))
    for (u,v) in ((0,-34),(-34,0),(34,0),(0,34)) {
      let pt=xy(k+u,-k+v,71)
      place(left+top,dx:pt.first()-3.5pt,dy:pt.last()-1.8pt,
        ellipse(width:7pt,height:3.6pt,fill:rgb("#14665a"),stroke:.6pt+rgb("#d1f6ff")))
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
// Cover and chapter map
#[
  #set page(fill: deep, margin: (x: edge, y: 24pt))
  #set text(fill: ivory)
  #flag(mint)#h(6pt)#caps("Pocket field guide",col: mint)
  #h(1fr)#digits("EDITION  08",col: mint,size: 11.3pt)
  #v(25pt)
  #text(size: 94pt, weight: 825, tracking: -4.9pt)[C++#text(fill: mint)[23]]
  #v(4pt)
  #text(size: 21.5pt, weight: 585, tracking: -.42pt)[How the language works]
  #v(1fr)
  #artwork()
  #v(1fr)
  #grid(columns:(1fr,1fr,1fr,1fr),align:center, ..((3,"195","Listings"),(218,"24","Quizzes"),(243,"4","Routes"),(198,"32","Repairs")).map(((p,n,s)) =>
    go(p,block(width:100%,inset:5pt,[
      #digits(n,size:19pt,col:mint)
      #v(4pt)
      #caps(s,col:ivory)
    ]))))
  #v(13pt)
  #line(length: 100%, stroke: .65pt + rgb("#466179"))
  #v(8pt)
  #set text(size: 14pt, weight: 665)
  #go(3,[Read  #text(fill: mint)[→]])#h(1fr)
  #go(2,[Map  #text(fill: mint)[→]])#h(1fr)
  #go(211,[Reviews  #text(fill: mint)[→]])#h(1fr)
  #go(212,[A–Z lookup  #text(fill: mint)[→]])
]
#set page(footer: context footer(here().page()), footer-descent: 23%)
#let banner(s, side, name) = {
  grid(columns: (1fr,auto),align: horizon,[#flag(teal)#h(5pt)#caps(s,col:teal)],caps(side))
  v(14pt)
  heading(level: 1,title(name,size:25pt))
}
#banner("Contents", "195 programs", "The language map")
#v(10pt)
#jump(218,"Predict the output") #h(1fr) #jump(243,"Four workshops")
#v(8pt)
#go(3,block(width:100%,radius:5pt,inset:(x:8pt,y:7pt),fill:soft.first(),[#text(weight:735,fill:teal)[Start here · Three essentials]#h(1fr)#digits("03–05",col:teal)]))
#space
#for (j,ch) in chapters.enumerate() {
  let c = j + 1
  let n = start(c)
  let shade = tone(c)
  go(n,block(width: 100%, above: 0pt, below: 0pt, inset: (y: 3.15pt),
    stroke: (top: .58pt + hair),
    grid(columns: (25pt,1fr,auto), column-gutter: 9pt,align:horizon,
      block(width: 100%, inset: (y: 3.6pt),radius: 4pt,fill:soft.at(shade),
        align(center,digits(pad(c),col:tones.at(shade)))),
      text(weight: 650, size: 13.5pt,ch),
      digits(pad(n)+"–"+pad(n+14),col: muted,size:11.8pt))))
}
#space
#grid(columns: (1fr,1fr),column-gutter:7pt,row-gutter:6pt,
  ..((186,"Topic index"),(212,"A–Z lookup"),(200,"Case studies"),(211,"Code reviews"),(198,"Error finder"),(201,"Symbol decoder"),(205,"C++23 features"),(210,"Compile & run")).map(((p,s)) =>
    go(p,block(width: 100%, fill: nightbg, inset: (x:9pt,y:7pt),radius:5pt,
      [#text(size:12.45pt,weight:645,fill: ivory,s)#h(1fr)#digits(pad(p),col:mint,size:11.4pt)]))))
#space
#set text(size: 12.45pt)
↵ means a new line. *Types* marks a compile-time check. *Fixes* opens the error finder.
#set text(size: 13.35pt)


#set page(height:auto)
// Essential vocabulary

#lesson(3, "Three names, two strings", "object and reference", 9,
```cpp
#include <print>
#include <string>

int main() {
    std::string a{"red"};
    std::string b = a;
    std::string& r = a;

    r += "!";
    std::println("{} | {}", a, b);
    r = b;
    b += "?";
    std::println("{} | {} | {}", a, b, r);
}
```,
  "red! | red\\nred | red? | red",
  [An *object* is a particular instance with a lifetime. A *value* is what it holds. `a` and `b` start as distinct objects with equal values. `r` is a *reference*: another name for `a`. `r = b` assigns to `a`. It cannot redirect `r` to `b`.],
  "A reference is a second name",
  [Start with the declarations. The `=` inside `std::string b = a;` initializes a new string. In `std::string& r = a;` the same symbol supplies the object the reference will denote. There is no third string to initialize.],
  ("r += \"!\";", [This calls the string append operation on `a`. Only `a` now holds `red!`.]),
  ("r = b;", [This time `=` is assignment. Replace the contents of the existing `a` with a copy of `b`’s contents.]),
  ("b += \"?\";", [`b` now holds `red?`. Reading either `a` or `r` still gives `red`.]),
  [The distinction is observable even when the values agree. `a == b` compares the text. For these strings, `&a == &b` compares object addresses. The address of `r` is the address of `a`: the reference doesn’t add another level of indirection to that expression.],
  "std::string b = a;", "std::string& b = a;", "red! | red!\\nred!? | red!? | red!?",
  [Now all three names refer to one string. `r = b` is self-assignment. The final append is visible through every name.],
  "Reading the notation.", [`std::` selects the standard namespace. `<string>` declares the string type. `std::println` from `<print>` formats one argument per `{}` and adds a newline.])

#lesson(4, "Follow a function call", "parameters", 171,
```cpp
#include <print>
#include <string>

using Text = std::string;

void edit(Text& s) { s += "!"; }
void show(const Text& s) {
    std::println("{}", s);
}
Text marked(Text s) {
    edit(s);
    return s;
}

int main() {
    Text word{"ok"};
    auto result = marked(word);
    edit(word);  edit(result);
    show(word);  show(result);
}
```,
  "ok!\\nok!!",
  [`using` gives a type another name. `Text s` creates an object. `Text& s` aliases the argument. `const Text& s` gives read-only access. `auto` deduces `result`’s type from the call.],
  "Bind each parameter in turn",
  [The name `s` occurs in three function definitions. Each declaration has its own scope. For each call, substitute the actual argument and ask whether an object is constructed or a reference is bound.],
  ("auto result = marked(word);", [Create a parameter by copying `word`. Both strings currently contain `ok`.]),
  ("edit(s);", [The reference parameter in `edit` binds to the parameter of `marked`. Appending changes that copy to `ok!`.]),
  ("return s;", [Initialize the result from the parameter. The parameter can move into the result. The caller’s `word` is still `ok`.]),
  [The last two edits start with different values. `edit(word)` turns `ok` into `ok!`. `edit(result)` turns `ok!` into `ok!!`. `show` needs neither a copy nor permission to write. Its `const` constrains access through its own parameter; it doesn’t freeze the original forever.],
  "Text marked(Text s)", "Text marked(Text& s)", "ok!!\\nok!!",
  [The inner edit now reaches `word`. Returning by value copies that lvalue into a separate result. The two later edits produce equal strings, not aliases.],
  "Return by value.", [`marked` returns a string. A `Text&` to its parameter would dangle: the parameter dies before the caller can keep using it.])

#lesson(5, "A position and a boundary", "iterators", 96,
```cpp
#include <print>
#include <vector>

int main() {
    std::vector<int> v{4, 7, 9};
    auto pos = v.begin();
    auto stop = v.end();
    for (; pos != stop; ++pos)
        *pos += 1;

    for (int n : v)
        std::print("{} ", n);
}
```,
  "5 8 10",
  [The angle brackets supply a template argument: `std::vector<int>` is the vector type for integers. `begin()` points at the first element here. `end()` is one position past the last element. The half-open range `[begin, end)` includes the first position and excludes the boundary.],
  "What the iterator gives back",
  [`pos` and `stop` are values of an iterator type. A vector iterator behaves much like a pointer for traversal. You don’t need its implementation type: the vector’s interface specifies how to compare, increment and dereference it.],
  ("pos != stop", [Is there a current element? For an empty vector the two positions are equal immediately.]),
  ("*pos += 1;", [Dereferencing a mutable iterator here yields `int&`. The addition writes to the element, not a local snapshot.]),
  ("++pos", [Advance by one element. After the third increment the iterator equals `stop`. It can be compared, not dereferenced.]),
  [Writes to these existing integers don’t change the vector’s shape. An insertion might move storage or change the end position. An iterator can then become *invalid*: having the variable in scope doesn’t mean its old position is usable.],
  "auto pos = v.begin();", "auto pos = v.begin() + 1;", "4 8 10",
  [The first range now starts at 7. The second loop still visits the entire vector. This offset needs at least one element; here there are three.],
  "Two interfaces.", [`*pos` gives access to the current integer. The range-for below it does the traversal for you and copies each value into `n`. `print` writes without adding a newline.])

// Chapter 01
#lesson(6, "Which object changed?", "auto& [k, v]", 173,
```cpp
#include <map>
#include <print>
#include <string>

int main() {
    std::map<std::string, int> jobs{
        {"build", 3}
    };
    for (auto [name, n] : jobs)
        ++n;
    std::println("{}", jobs.at("build"));

    for (auto& [name, n] : jobs)
        ++n;
    std::println("{}", jobs.at("build"));
}
```,
  "3\\n4",
  [`std::map` stores key–value pairs. A *structured binding* gives their parts names. `auto` deduces the element type. The first loop names parts of a hidden copy. In the second, `auto&` aliases the stored pair. The key stays const; the count is writable.],
  "The pair behind the names",
  [The map stores one element of type `std::pair<const std::string, int>`. The first part is a key that determines where the element belongs in the ordered map. The second part is ordinary mutable data.],
  ("for (auto [name, n] : jobs)", [Think `auto entry = *it;`. The hidden `entry` is a new pair, initialized from the current element.]),
  ("++n;", [The name `n` designates the copy’s second member. It becomes 4, then the copy dies at the end of this iteration.]),
  ("for (auto& [name, n] : jobs)", [Think `auto& entry = *it;`. Now `n` designates the integer in the map. The update survives the loop.]),
  [There aren’t two separate deductions for `name` and `n`. The declaration first establishes a single object or reference, then binds names to its parts. That’s why moving the `&` inside the brackets isn’t a way to request just one reference.],
  "auto [name, n]", "auto& [name, n]", "4\\n5",
  [Both passes now write to the stored count. The second starts at 4 and leaves 5. The key is still read-only in both passes.],
  "For inspection.", [Use `const auto& [name, n]` to read both parts without copying the key. `at` looks up an existing key and throws if it’s missing. `[]` could insert one.])

#lesson(7, "Named initializers", "aggregate", 36,
```cpp
#include <print>
#include <string>

struct Endpoint {
    std::string host{"localhost"};
    int port{443};
    bool tls{true};

    auto scheme() const {
        return tls ? "https" : "http";
    }
};

int main() {
    Endpoint e{.port = 80, .tls = false};
    std::println("{}://{}:{}", e.scheme(),
                 e.host, e.port);
}
```,
  "http://localhost:80",
  [`Endpoint` is an *aggregate*. Its public fields can be initialized directly. The omitted `host` gets its default member initializer. `scheme() const` can be called on a const endpoint.],
  "Defaults fill the gaps",
  [The braces here specify the initial state of an aggregate. The language can match initializers to its members directly. No call to a constructor with parameters named `port` and `tls` is taking place.],
  ("std::string host{\"localhost\"};", [No designator supplies it. Its in-class initializer constructs a string containing `localhost`.]),
  (".port = 80", [The explicit 80 takes the place of the default 443. The object doesn’t start at 443 and then get assigned 80.]),
  ("return tls ? \"https\" : \"http\";", [In `tls ? "https" : "http"`, the condition is false. The expression after the colon supplies the result, `"http"`.]),
  [`scheme` is a member function, not stored configuration. Its `const` qualifies the object it can operate on. The two string literals live for the entire program. Here the function’s deduced return type is `const char*`; returning the selected pointer is safe.],
  ".port = 80, .tls = false", ".tls = false, .port = 80", "!",
  [The compiler rejects the reversal. Designated initializers must follow the declaration order, even when their names make the intended match obvious.],
  "Where this breaks.", [You can skip fields, but can’t reorder them or mix named and positional entries here. Declaring even a defaulted constructor would stop this being an aggregate in C++23.],
  repair: ("Designator order", "designator order for field 'Endpoint::port' does not match declaration order",
    ".tls = false, .port = 80", ".host = \"lab\", .port = 80, .tls = false", "http://lab:80",
    [Scan the members from top to bottom. Each designator can advance that cursor but can’t move it backward. Supplying all three in order is legal. If the host should stay at its default, omit the first entry.]))

#lesson(8, "Braces select overloads", "initializer_list", 66,
```cpp
#include <initializer_list>
#include <print>
#include <vector>

int main() {
    std::vector<int> a(3, 7);
    std::vector<int> b{3, 7};
    std::vector<int> c(3);
    std::vector<int> d{3};

    std::println("{} {}",
        a.size(), b.size());
    std::println("{} {}", c[0], d[0]);
    auto x{3};
    auto y = {3};
    std::println("{} {}", x, y.size());
}
```,
  "3 2\\n0 3\\n3 1",
  [`a` holds three sevens; `b` holds 3 and 7. For `c`, three integers are value-initialized to zero. `d` holds one 3. With nonempty braces, constructors taking `std::initializer_list` get first consideration. A narrowing conversion can then make the call ill-formed.],
  "Why a list wins first",
  [The vector has several constructors with the same name. Overload resolution chooses among them. Parentheses present ordinary arguments. For this class, nonempty braces first present the whole list to constructors accepting an initializer list.],
  ("std::vector<int> a(3, 7);", [The count-and-value constructor accepts a count of three and a value of seven. Think `[7, 7, 7]`.]),
  ("std::vector<int> b{3, 7};", [Two integers fit the element type. The list constructor wins the first round. Think `[3, 7]`.]),
  ("std::vector<int> d{3};", [This is a one-element list. The count constructor never gets a chance to reinterpret that 3 as a size.]),
  [`std::initializer_list<int>` is a small handle to an array of const integers. The vector creates its own elements from them. For a move-only type, a const element usually can’t supply the mutable rvalue reference its move constructor expects.],
  "b{3, 7}", "b{3, 7.5}", "!",
  [The list constructor still wins. Converting the double to `int` would narrow. The compiler rejects the program instead of retrying the count constructor.],
  "Deduction.", [`auto x{3}` is `int`; `auto y = {3}` is `std::initializer_list<int>`. Its elements are const. This is why a list of move-only elements often fails to initialize a vector.],
  repair: ("Narrowing an element", "narrowing conversion of '7.5e+0' from 'double' to 'int'",
    "std::vector<int> b{3, 7.5};", "std::vector<double> b{3, 7.5};", "3 2\\n0 3\\n3 1",
    [The digits `7.5e+0` are the compiler’s spelling of 7.5. Keep the fraction by changing the element type. The constant 3 is exactly representable as a double. The size still prints 2 because changing an element type doesn’t change the number of initializers.]))

#lesson(9, "What auto discards", "auto / auto&", 16,
```cpp
#include <concepts>
#include <string>

int main() {
    const std::string file{"a.txt"};
    auto a = file;
    auto& b = file;
    auto p = &file;

    using S = std::string;
    static_assert(std::same_as<
        decltype(a), S>);
    static_assert(std::same_as<
        decltype(b), const S&>);
    static_assert(std::same_as<
        decltype(p), const S*>);
}
```,
  "~S · const S& · const S*",
  [Here `decltype(name)` reads a declared type. `std::same_as<A, B>` checks exact type identity, and `static_assert` rejects a false result at compile time. Plain `auto` copies the string into a mutable object. `auto&` preserves the constness of the referred-to string.],
  "Peel off one layer",
  [`const` restricts a particular part of a type. To deduce `auto`, match the initializer against the pattern on the left. The important question is whether you are creating a value, binding an alias or copying an address.],
  ("auto a = file;", [A new string has independent state. The source being read-only doesn’t require the new string to be read-only.]),
  ("auto& b = file;", [The initializer is a const string. The deduced part must include `const` for this reference to bind.]),
  ("auto p = &file;", [`&file` produces a pointer value. Copying it doesn’t copy the target or remove restrictions on accessing it.]),
  [`using S = std::string;` is an alias, so `S` and `std::string` are interchangeable here. In each `static_assert`, `decltype` inspects a declaration and `same_as` compares types. A value that could *convert* to the desired type isn’t enough.],
  "auto a = file;", "const auto a = file;", "!",
  [The first check now compares `const S` with `S`. The copy is still independent, but the new declaration makes it read-only.],
  "Top level only.", [`p` is a new pointer. The pointed-to string is still const. `const auto p = &file;` would freeze the pointer as well.],
  repair: ("A const copy", "static assertion failed",
    "decltype(a), S>", "decltype(a), const S>", "~const S · const S& · const S*",
    [If the copy really should be read-only, the assertion is the stale part. Fix the expected type and keep the reference and pointer checks. An assertion that compares only the unqualified types would stop detecting this change.]))

#lesson(10, "Const stops at a layer", "const T*", 27,
```cpp
#include <print>

struct Handle {
    int* ptr;
    void increment() const {
        ++*ptr;
    }
};

int main() {
    int n{6};
    const Handle h{&n};
    h.increment();
    const int* reader = h.ptr;
    int* const writer = h.ptr;
    *writer += 2;
    std::println("{}", *reader);
}
```,
  "9",
  [Inside `increment`, `this` points to a const `Handle`. You can’t reassign `ptr` through it. The integer is a different object, and `ptr` still points to mutable `int`. `reader` reverses that choice: rebindable pointer, read-only access.],
  "Const is about an access path",
  [Draw two objects: a `Handle` and an integer. The first contains a pointer whose value is the address of the second. Making the handle const restricts its own members. The integer isn’t a subobject of the handle.],
  ("++*ptr;", [Read the pointer, follow it, then increment the integer. The pointer value itself never changes.]),
  ("const int* reader = h.ptr;", [`const int*` allows another address to be stored in the pointer. Writing an integer through it is forbidden.]),
  ("int* const writer = h.ptr;", [`int* const` fixes the address. The integer at that address is writable. It changes from 7 to 9.]),
  [The final read through `reader` sees 9. A read-only pointer is not a snapshot. Another permitted access path may have updated the same object. This also explains how a method marked `const` can still have externally observable effects.],
  "*writer += 2;", "*reader += 2;", "!",
  [The target is a mutable integer, but the expression on the left now has type `const int`. That path can’t be used to modify it.],
  "API consequence.", [A `const` handle needn’t give a read-only view of the resource. The same distinction matters for `const unique_ptr<T>` versus `unique_ptr<const T>`.],
  repair: ("Read-only destination", "assignment of read-only location '* reader'",
    "*reader += 2;", "*writer = *reader + 2;", "9",
    [Separate the read and the write. Reading through `reader` is fine. Assign through `writer`, which points to the very same integer but permits mutation. There’s no reason to remove constness with a cast.]))

#lesson(11, "Read a signature", "[[nodiscard]]", 111,
```cpp
#include <optional>
#include <print>
#include <span>

[[nodiscard]] auto first_bad(
    std::span<const int> values)
    -> std::optional<int> {
    for (int n : values)
        if (n < 0) return n;
    return std::nullopt;
}

int main() {
    int samples[]{0, 5, -4, -1};
    if (auto r = first_bad(samples); r)
        std::println("{}", *r);
}
```,
  "-4",
  [`auto` before the name goes with the explicit trailing return type after `->`. `[[nodiscard]]` encourages a diagnostic for a discarded result. The span is a view, passed by value. The optional owns an `int` when engaged.],
  "What the return type buys you",
  [`std::span<const int>` carries access to a sequence and its length. The array supplies both when the call constructs the span. The function needn’t know whether the elements originated in an array or another contiguous container.],
  ("for (int n : values)", [Each iteration copies a single integer. The first two are nonnegative. On the third iteration the test succeeds.]),
  ("if (n < 0) return n;", [The declared result is an optional. Its converting constructor builds an engaged result containing a copy of −4.]),
  ("if (auto r = first_bad(samples); r)", [Test engagement. Only the selected branch dereferences `r`. The local optional survives until the whole `if` ends.]),
  [The result answers “what was the first bad value?” It doesn’t identify the element. Changing `*r` would modify only the stored copy. To let a caller repair the sample, a function could return the position instead, with a contract about which sequence it indexes.],
  "n < 0", "n <= 0", "0",
  [Zero is now the first match. The test of `r` succeeds even though testing the contained integer itself would be false.],
  "Scope.", [In `if (init; condition)`, `r` lives through both branches. The condition tests presence. `*r` accesses the stored value and requires it to exist.])

#lesson(12, "The wrong overload wins", "conversions", 42,
```cpp
#include <print>
#include <string_view>

using Text = std::string_view;

Text route(bool) { return "flag"; }
Text route(Text) { return "text"; }

int main() {
    std::println("{}", route("ready"));
    std::println("{}",
        route(Text{"ready"}));
    std::println("{}", route(false));
}
```,
  "flag\\ntext\\nflag",
  [The literal is an array of const characters. Decaying to a pointer and converting that pointer to `bool` is a standard conversion sequence. Constructing a `string_view` needs a user-defined conversion. The standard sequence ranks higher. Passing an actual view gives the text overload an exact match.],
  "Follow both conversion paths",
  [Overloads form a set of candidates. For each one the compiler needs an acceptable conversion for every argument. It ranks those conversions by language rules, without looking at the functions’ bodies or their meanings.],
  ("route(\"ready\")", [The expression denotes an array of six const characters: five letters and a terminating zero.]),
  ("Text route(bool)", [Array-to-pointer conversion produces the address of the first character. That address is non-null, so the argument becomes true.]),
  ("Text route(Text)", [`Text` aliases a class. Its constructor from a character pointer supplies a user-defined conversion, even though it’s a standard library class.]),
  [The boolean path wins because it only needs standard conversions. With `Text{"ready"}`, construction happens before the overload contest. The resulting view is already the right type. Its characters are still in the literal; no owning string has been created.],
  "route(\"ready\")", "route(\"\")", "flag\\ntext\\nflag",
  [The first answer is still `flag`. An empty literal holds a terminator at a valid address. Converting the pointer to `bool` doesn’t inspect that character.],
  "Repair the API.", [Separate names such as `log_flag` and `log_text` avoid the ambiguity of intent. If the name is fixed, add an overload for `const char*` with a clear null policy.])

#lesson(13, "Scoped choices", "using enum", 145,
```cpp
#include <print>
#include <string_view>
#include <utility>

enum class Code : unsigned {
    ok = 200, missing = 404
};
std::string_view describe(Code s) {
    using enum Code;
    switch (s) {
    case ok:      return "ok";
    case missing: return "absent";
    }
    return "unknown";
}
int main() {
    auto s = Code::missing;
    auto code = std::to_underlying(s);
    std::println("{} {}",
        code, describe(s));
}
```,
  "404 absent",
  [`enum class` doesn’t implicitly convert to an integer. The colon fixes the type that C++23 `std::to_underlying` returns. `using enum` imports the enumerator names.],
  "A type and its named values",
  [The declaration does two jobs. It defines a type distinct from `unsigned` and gives two particular values names. The names are convenient for a switch; they do not describe every value representable by this fixed underlying type.],
  ("auto s = Code::missing;", [The initializer has type `Code`, so `s` does too. Its underlying value is 404.]),
  ("using enum Code;", [Makes `missing` and `ok` available inside `describe`. It neither changes `s` nor affects lookup in `main`.]),
  ("case missing: return \"absent\";", [Each matching case exits the function, so there is no fallthrough. With no match, execution resumes after the switch.]),
  [The integer conversion at the output boundary is explicit. If the underlying type changes, `to_underlying` follows that declaration. In the opposite direction, converting an integer to the enum doesn’t check whether a named enumerator exists.],
  "auto s = Code::missing;", "auto s = static_cast<Code>(500);", "500 unknown",
  [500 fits the underlying type but matches neither case. The numeric output preserves it and the final return supplies the description.],
  "Exhaustiveness.", [With no `default`, compilers can flag new enumerators. The final return handles `static_cast<Code>(500)`.])

#lesson(14, "Which name is visible?", ":: / using", 141,
```cpp
#include <print>

namespace api::v2 {
    using Id = unsigned;
    constexpr Id limit = 8;
    Id cap(Id x) {
        return x < limit ? x : limit;
    }
}
namespace current = api::v2;
constexpr int limit = 3;

int main() {
    using current::cap;
    int limit{5};
    std::println("{} {} {}",
        limit, ::limit, cap(12));
}
```,
  "5 3 8",
  [`api::v2` opens a nested namespace. `current` aliases it; `Id` aliases a type, without introducing a distinct one. The local `limit` hides the global name. `::limit` starts at global scope. `cap` looks up `limit` where its body is defined.],
  "Names have a search origin",
  [Scope is a property of the source. A namespace groups declarations. A function body introduces another scope inside its surrounding one. The compiler resolves each occurrence of `limit` at the place where it is written.],
  ("int limit{5};", [In `main` the nearest declaration is the local variable with value 5. The search needn’t continue outward.]),
  ("::limit", [The leading scope operator bypasses local scopes and selects the global constant with value 3.]),
  ("cap(12)", [The using-declaration brings in `cap`. Its body was defined in `api::v2`, where the nearest `limit` is 8.]),
  [`Id` is just another spelling of `unsigned`. The argument 12 converts to that type. `cap` evaluates `x < limit ? x : limit`: the condition is false, so the function returns its own namespace’s limit. A caller’s local names don’t become visible inside the callee.],
  "int limit{5};", "int limit{42};", "42 3 8",
  [Only the first result follows the edit. Even if the optimizer inlines `cap`, the lookup inside it stays the same.],
  "Two kinds of using.", [`using current::cap;` introduces one name. A `using namespace` directive makes a namespace participate in unqualified lookup. In a header its effects can reach every including file.])

#lesson(15, "The hidden loop state", "range-for", 67,
```cpp
#include <print>
#include <vector>

int main() {
    std::vector v{2, 3, 4};
    v.reserve(6);
    auto count = v.size();
    for (decltype(count) i{}; i < count;
         ++i) {
        int n = v[i];
        v.push_back(n * n);
    }
    for (int n : v)
        std::print("{} ", n);
}
```,
  "2 3 4 4 9 16",
  [A range-for binds the range once, roughly as `auto&& range = v`, then caches its begin and end. Even without reallocation, a vector append invalidates its old end iterator. A loop that compares against that saved end is broken.],
  "What the loop remembers",
  [An ordinary range-for evaluates the range expression once, obtains begin and end positions and compares the current position against that saved boundary. It doesn’t ask the vector for a new end after every iteration.],
  ("v.reserve(6);", [The vector holds three elements. `reserve(6)` makes room for at least six but creates no new elements.]),
  ("v.push_back(n * n);", [The fourth slot becomes a live integer. The old end is invalid, even if existing element addresses haven’t changed.]),
  ("int n = v[i];", [`count` is an independent number. The index visits 0, 1 and 2. Each `v[i]` uses the vector’s current storage.]),
  [Storing the original count does two jobs: it puts the append operations outside the set of inputs, and it removes any dependence on a saved iterator. The later range-for is safe because it traverses a vector that is no longer growing.],
  "v.reserve(6);", "~", "2 3 4 4 9 16",
  [The values printed are identical. Growth may move the buffer, but no address or iterator is carried across an append here.],
  "Why this works.", [`count` snapshots the original size. `decltype(count)` uses its type. Each pass indexes the vector anew and copies the input before appending. This loop works even without `reserve`; reserving avoids growth allocations.])

#lesson(16, "One pair of parentheses", "decltype", 24,
```cpp
#include <concepts>
#include <utility>

struct Row { int id; };

int main() {
    const Row r{7};
    using Field = decltype(r.id);
    using Access = decltype((r.id));
    using Moved = decltype(std::move(r));

    static_assert(
        std::same_as<Field, int>);
    static_assert(std::same_as<
        Access, const int&>);
    static_assert(std::same_as<
        Moved, const Row&&>);
}
```,
  "~int · const int& · const Row&&",
  [For an unparenthesized member access, the declared type of `id` wins. Parenthesizing asks about the expression instead. Access through `r` gives a const lvalue. `std::move(r)` is a const xvalue. No code in these `decltype` operands runs.],
  "A member versus an expression",
  [The special `decltype` rule is easiest to see by asking two questions. What type did the author write in the class? What could I actually do with this particular occurrence of the member?],
  ("using Field = decltype(r.id);", [The declaration inside `Row` says `int id;`. The unparenthesized member access selects the declaration rule.]),
  ("using Access = decltype((r.id));", [Now ask about the expression. It designates a particular integer, reached through a const object. The answer is `const int&`.]),
  ("using Moved = decltype(std::move(r));", [The cast changes the value category but keeps constness. The xvalue rule yields `const Row&&`.]),
  [Parentheses don’t change which integer the member access denotes at runtime. They change which compile-time question `decltype` answers. No move constructor is called here. An *unevaluated operand* is still checked for validity even though it isn’t executed.],
  "decltype((r.id))", "decltype(r.id)", "!",
  [`Access` is now `int`, like `Field`. The second check catches the lost reference and const qualification.],
  "Decode the result.", [For an ordinary expression of type `T`, an lvalue gives `T&`, an xvalue gives `T&&`, and a prvalue such as `Row{7}` gives `T`.],
  repair: ("Expression or declaration?", "_Tp = int; _Up = const int&",
    "Access, const int&>", "Access, int>", "~int · int · const Row&&",
    [Read the diagnostic’s two template arguments as actual and expected here. Without parentheses the test measures the declaration again. This revised check documents that result; restore the parentheses to check access through a const object.]))

#lesson(17, "What empty braces do", "value-init", 36,
```cpp
#include <print>

struct Stats {
    int hits;
    int misses{2};
    Stats() = default;
};

int main() {
    Stats a{};
    Stats b;
    b.hits = 9;
    std::println("{} {}", a.hits,
                 a.misses);
    std::println("{} {}", b.hits,
                 b.misses);
}
```,
  "0 2\\n9 2",
  [Why did only one member need an explicit write before the prints? `Stats` has a default constructor, but it gives `hits` no initializer. The two declarations take different paths to that same constructor.],
  "Find the zeroing step",
  [Distinguish *user-declared* from *user-provided*. The first asks whether the author declared a function. The second also considers how it was defined. This distinction matters even when the constructor body would be empty.],
  ("Stats() = default;", [This constructor is user-declared, so `Stats` is not an aggregate. It is defaulted on its first declaration, so it is not user-provided. Both facts matter to the next line.]),
  ("Stats a{};", [Empty braces here request value-initialization. The selected default constructor is not user-provided, so zero-initialization comes first. The constructor then applies the member initializer for `misses`. The result is 0 and 2.]),
  ("Stats b;", [Default-initialization calls the constructor without that preliminary zeroing. `misses` still gets 2. For this automatic object, `hits` has an indeterminate value until the assignment writes 9. Reading it as an integer before then would be undefined behavior.]),
  [Replacing `= default` with an empty body `{}` makes this constructor user-provided. In that version even `Stats a{};` wouldn’t initialize `hits`. Put the default on the member itself if every construction path needs it.],
  "int hits;", "int hits{5};", "5 2\\n9 2",
  [The constructor now initializes `hits` to 5 in both objects. The explicit write to `b` still replaces its 5 with 9. Nothing about braces prevents a default member initializer from supplying a nonzero value.],
  "Static storage.", [An object with static storage duration has additional initialization rules. Don’t infer the initial state of a local automatic variable from a similar global.])

#lesson(18, "Which counter gets the write?", "?: and auto&", 6,
```cpp
#include <print>

struct Counts {
    int ok{};
    int retry{};
};

int record(Counts& c, int status) {
    auto& slot = status < 500
        ? c.ok : c.retry;
    return ++slot;
}

int main() {
    Counts c;
    int codes[]{200, 503, 200};
    for (int n : codes)
        std::print("{} ", record(c, n));
    auto [good, late] = c;
    std::println("| {} {}", good, late);
}
```,
  "1 1 2 | 2 1",
  [The first two numbers are both 1, but they come from different counters. The conditional expression selects an *object* here. The reference declaration gives that object a temporary name for the rest of the call.],
  "Which side supplies an lvalue?",
  [Trace the third request. At entry the two fields already hold 1. Knowing only the selected number isn’t enough to predict the final print. We need to know whether the selected expression still designates a field.],
  ("status < 500\n    ? c.ok : c.retry", [Both alternatives are lvalues of the same type, `int`. The result is an lvalue too. Only the selected alternative is evaluated. For 200, that result denotes `c.ok`.]),
  ("return ++slot;", [The prefix increment writes the selected field and yields the updated integer as an lvalue. The function returns `int`, so the caller receives a value, not permission to modify that field again.]),
  ("auto [good, late] = c;", [After three calls the stored counts are 2 and 1. The structured binding takes a snapshot of the whole `Counts`. Later writes to `c` wouldn’t update these two names.]),
  [Changing just one alternative to `0` would make this conditional produce a value instead. The `auto&` declaration would stop compiling. That failure can be useful: it catches a change that would make the counter update ineffective.],
  "auto& slot", "auto slot", "1 1 1 | 0 0",
  [The function still returns a plausible positive number. Each call increments a fresh copy of zero, so the final snapshot exposes the bug. A test checking only the return value of the first call would miss it.],
  "Policy versus machinery.", [This simplified rule assumes the only inputs are successes and retryable server failures. The language determines *where* the increment lands; the application determines *which* codes belong together.],
  revisit: ((9, "Deduction"), (16, "Expressions")))

#lesson(19, "Zero or a null pointer?", "nullptr", 12,
```cpp
#include <print>

char pick(int) { return 'i'; }
char pick(const char*) { return 'p'; }

int main() {
    auto zero = 0;
    auto empty = nullptr;
    std::println("{} {} {}", pick(0),
        pick(zero), pick(empty));
}
```,
  "i i p",
  [The integer literal `0` can initialize a pointer. Why does the first call select the integer overload anyway? Separate the question “can this convert?” from “which conversion wins?”],
  "Rank the viable calls",
  [Both overloads are visible before `main`. The letters stand for the parameter types: `i` means an integer, `p` a pointer. None of the function bodies inspect their argument.],
  ("pick(0)", [The literal is an exact match for `int`. Getting a pointer instead needs a null pointer conversion. An exact match outranks that conversion.]),
  ("auto zero = 0;", [The variable has type `int`. Even if its value is zero, this expression naming a variable isn’t an integer literal. It can’t serve as a null pointer constant in `pick(zero)`.]),
  ("auto empty = nullptr;", [The deduced type is `std::nullptr_t`. It converts to the pointer parameter but not to `int`. No character storage is involved, and the function never dereferences the null pointer.]),
  [The old macro `NULL` can have an implementation-dependent spelling. Replacing it with `nullptr` states the pointer intent even when deduction or overload resolution intervenes.],
  "auto zero = 0;", "const char* zero = 0;", "i p p",
  [The conversion now happens in the declaration. By the time the function sees `zero`, the expression already has pointer type. Only the middle letter changes.],
  "Two pointer overloads.", [A null pointer constant can match several unrelated pointer types equally well. A typed variable can select one of them when `nullptr` alone would be ambiguous.])

#lesson(20, "A refund earns a discount", "signed / unsigned", 120,
```cpp
#include <print>
#include <utility>

bool earns(int cents) {
    return unsigned(cents) >= 500u;
}

int main() {
    int bill{-1};
    std::println("{}", earns(bill));
}
```,
  "true",
  [The policy awards points on a purchase of at least 500 cents. Refunds should never qualify. The explicit cast quiets a mixed-sign comparison warning by changing the value being compared.],
  "Follow the minus sign",
  [The parameter preserves the sign of the bill. Nothing in its declaration says the amount must be nonnegative. Trace what each conversion does to the specific input −1.],
  ("int bill{-1};", [The source value is representable. The braces perform no narrowing, so there is no reason for a diagnostic here.]),
  ("unsigned(cents)", [This functional cast converts to the congruent value modulo one more than the unsigned maximum. For −1 this is the largest `unsigned`, regardless of its width. The conversion is defined.]),
  (">= 500u", [Both operands are now unsigned. The largest unsigned value easily clears the threshold. The comparison has no way to recover the original sign.]),
  [Removing just the cast leaves an `int` compared with an `unsigned int`. The usual arithmetic conversions would still turn this particular signed operand into an unsigned one.],
  "unsigned(cents) >= 500u", "std::cmp_greater_equal(cents, 500u)", "false",
  [The comparison helper in `<utility>` preserves the mathematical order across signed and unsigned types. For a constant under your control, comparing `cents >= 500` would also keep both operands signed.],
  "Test the rejected side.", [An exact-threshold purchase proves that equality qualifies. It says nothing about refunds. Keep the negative input too.],
  review: ("A negative amount clears the minimum", "-1", "500", "true", "-500", "true", "false"))

// Chapter 02
#lesson(21, "Overload by value category", "T& / T&&", 133,
```cpp
#include <print>
#include <utility>

void pick(int&) { std::print("L"); }
void pick(const int&) { std::print("C"); }
void pick(int&&) { std::print("R"); }

int main() {
    int i{1};
    const int j{2};
    int&& r = 3;
    pick(i);
    pick(j);
    pick(4);
    pick(r);
    pick(std::move(r));
}
```,
  "LCRLR",
  [#flow([`i` → L],[`j` → C],[`4` → R],[`r` → L],[`move` → R]) `r` is an *lvalue*: it identifies an existing object, despite its `int&&` declaration. The literal is a *prvalue*: it supplies a value. The cast is an *xvalue*: it identifies an object treated as expiring. The last two categories are rvalues, so `int&&` wins for both here.],
  "Match the argument, not its name",
  [Imagine crossing out every overload whose reference cannot bind to the expression in this call. If several remain, the ranking rules break the tie. Here the parameter types all refer to the same underlying type, `int`.],
  ("pick(i); pick(j);", [Both are lvalues. For `i`, `int&` wins over adding const. For `j`, only `const int&` preserves the required constness.]),
  ("pick(4);", [A temporary int can bind to either `const int&` or `int&&`. For this rvalue the rvalue reference is preferred.]),
  ("int&& r = 3;", [Binding `r` to 3 keeps the temporary alive. Using its name gives an lvalue, so this call works like `pick(i)`.]),
  [`std::move(r)` denotes that same integer as an xvalue. The expression can now bind to `int&&`, just like 4. “Expiring” describes permission to reuse state; no countdown to destruction starts when you write the cast.],
  "pick(std::move(r));", "pick(std::move(j));", "LCRLC",
  [The last argument is now a const xvalue. An `int&&` would permit writing to a const integer. Only the read-only overload remains viable, giving `LCRLC`.],
  "Const survives.", [`pick(std::move(j))` prints C. The cast produces a const xvalue, which can’t bind to a mutable `int&&`.])

#lesson(22, "A cast doesn’t consume", "std::move", 31,
```cpp
#include <memory>
#include <print>
#include <utility>

using Job = std::unique_ptr<int>;

void inspect(Job&& p) {
    std::println("read {}", *p);
}
void take(Job p) {
    std::println("took {}", *p);
}

int main() {
    auto job = std::make_unique<int>(8);
    inspect(std::move(job));
    take(std::move(job));
    std::println("empty {}", !job);
}
```,
  "read 8\\ntook 8\\nempty true",
  [`inspect` binds a reference to the existing handle. Nothing in its body moves from it. `take` constructs its own parameter by moving, leaving `job` null. The two call sites look identical.],
  "Track the two lifetimes",
  [There is an integer and there is a handle responsible for deleting it. The handle lives in `main`. The integer survives as long as some handle owns it. `std::move` changes which operations may be selected on the handle.],
  ("inspect(std::move(job));", [`p` is an alias for `job`. The function dereferences it to read 8. Ending the reference’s lifetime destroys no handle.]),
  ("take(std::move(job));", [A new `Job` must be initialized. Its move constructor transfers responsibility for the same integer and clears the source.]),
  ("std::println(\"empty {}\", !job);", [The parameter is destroyed by the end of the call statement. Its destructor deletes the integer. The empty `job` still exists.]),
  [Why permit a reference like `Job&&` if nothing has to move? The callee could inspect the job and move from it only on acceptance. That decision belongs to its implementation. A by-value parameter has already taken the handle before the body starts.],
  "void take(Job p)", "void take(Job&& p)", "read 8\\ntook 8\\nempty false",
  [The body still prints `took 8`, but now it merely observes. The final line becomes `empty false`. The owner in `main` deletes the integer at scope exit.],
  "API choice.", [To inspect just the integer, take `int`. To request ownership, take the handle by value.])

#lesson(23, "A result with no move", "prvalue / NRVO", 40,
```cpp
#include <print>

struct Ticket {
    int id;
    explicit Ticket(int n) : id(n) {}
    Ticket(const Ticket&) = delete;
    Ticket(Ticket&&) = delete;
};

Ticket issue() {
    return Ticket{42};
}

int main() {
    auto t = issue();
    std::println("{}", t.id);
}
```,
  "42",
  [#flow([`Ticket{42}`],[result object],[`t`]) In this chain the three labels describe one object. A same-type prvalue initializes its destination directly. Since C++17 there’s no separate temporary that must have an accessible move constructor.],
  "Where is the object built?",
  [It’s tempting to draw three boxes: a temporary in the function, a return slot and a local in `main`. Then the deleted constructors appear to make the trip impossible. Instead, work backward from the destination.],
  ("auto t = issue();", [The call has type `Ticket`. Deduction makes `t` a `Ticket` too. Here `t` is the result object of the call.]),
  ("return Ticket{42};", [The operand is a prvalue of the exact result type. It specifies how to initialize that result object.]),
  ("explicit Ticket(int n) : id(n) {}", [Direct initialization can select the explicit constructor. Its member initializer sets `id` to 42 in the destination.]),
  [This is a language rule, even with optimizations off. A destructor must still be accessible and usable: somebody has to end the lifetime of the result. In this program that happens at the closing brace of `main`.],
  "return Ticket{42};", "Ticket x{42}; return x;", "!",
  [The named object makes elision optional. Without it, the return would select the deleted move constructor. The program must be well-formed even if the compiler could eliminate the move.],
  "One edit changes it.", [`Ticket x{42}; return x;` is ill-formed here. Named return value optimization (NRVO) is optional; the fallback must work. For an ordinary movable local, write `return x;` so NRVO stays possible.],
  repair: ("Returning a named local", "use of deleted function 'Ticket::Ticket(Ticket&&)'",
    "Ticket(Ticket&&) = delete;", "Ticket(Ticket&&) = default;", "42",
    [When the class may move, allow the generated memberwise move. Now a named return has a valid fallback, even if elision is disabled. If identity must be fixed at construction, keep the move deleted and return the original prvalue instead.]))

#lesson(24, "Return type by expression", "decltype(auto)", 29,
```cpp
#include <print>

struct Job { int id; };

decltype(auto) copy(Job& j) {
    return j.id;
}
decltype(auto) access(Job& j) {
    return (j.id);
}

int main() {
    Job j{3};
    auto old = copy(j);
    access(j) = 9;
    std::println("{} {}", old, j.id);
}
```,
  "3 9",
  [`decltype(auto)` applies the `decltype` rules to the returned expression. `j.id` yields its declared type `int`. `(j.id)` is an lvalue expression, giving `int&`. With plain `auto`, both functions would return by value.],
  "Derive both signatures",
  [For this program, replace `decltype(auto)` mentally with `decltype` applied to the exact tokens following `return`. Keep the parentheses. The compiler deduces a function signature before checking what the caller does with the result.],
  ("return j.id;", [`decltype(j.id)` asks for the declared type. Read this function as `int copy(Job&)`. The returned 3 has no link to the field.]),
  ("return (j.id);", [`decltype((j.id))` asks about the expression. Read this one as `int& access(Job&)`.]),
  ("access(j) = 9;", [A call returning `int&` is an lvalue expression. The assignment has the same target as `j.id = 9;`.]),
  [The parameter is a reference to the caller’s `Job`. When `access` returns, its parameter name disappears but the member still exists. Returning a reference through a by-value parameter would fail that lifetime test.],
  "return (j.id);", "return j.id;", "!",
  [Both calls now produce integers by value. The left side of the assignment no longer designates a writable integer. The failing line is in the caller; the cause is in the return statement.],
  "Local trap.", [In C++23 `return (x);` for a move-eligible local `x` can deduce `T&&` under `decltype(auto)`. That dangles. Return `T` or `auto` for a value.],
  repair: ("Assigning through a call", "lvalue required as left operand of assignment",
    "decltype(auto) access(Job& j)", "int& access(Job& j)", "3 9",
    [Make the writable alias part of the signature. With an explicit `int&`, the expression `j.id` binds directly to the return reference. Parentheses no longer choose the contract. The caller still has to keep `j` alive.]))

#lesson(25, "A reference through a call", "lifetime", 30,
```cpp
#include <algorithm>
#include <print>
#include <string>

using S = std::string;

int main() {
    const S& label = S{"debug"};
    auto first = std::min(
        S{"zebra"}, S{"alpha"});

    int a{3}, b{8};
    const auto& low = std::min(a, b);
    a = 10;
    std::println("{} {} {}",
        label, first, low);
}
```,
  "debug alpha 10",
  [`label` extends its temporary’s lifetime to the end of the scope. The two-argument `min` returns `const T&` to one input. `first` copies while both inputs still live. `low` aliases `a`, so it follows the value of `a`, even after it stops being the smaller one.],
  "What dies at the semicolon?",
  [A *full-expression* here is the entire initializer, including the function call and the work needed to initialize its destination. Ordinarily, temporary objects created along the way are destroyed as this full-expression ends.],
  ("const S& label = S{\"debug\"};", [Binding directly to the temporary string is a lifetime-extension case. The string survives through the final print.]),
  ("std::min(S{\"zebra\"}, S{\"alpha\"})", [Both argument strings survive while the returned reference is used to copy `alpha` into `first`. Then the arguments die.]),
  ("const auto& low = std::min(a, b);", [Both arguments are named integers. The function selects `a` once. The reference keeps denoting `a` when its value becomes 10.]),
  [The two-argument `min` is roughly `b < a ? b : a` returned by reference. There is no saved comparison to evaluate on a later read. On a tie this expression selects the first object, even when the two values are indistinguishable.],
  "const auto& low", "auto low", "debug alpha 3",
  [Deduction now makes `low` an integer initialized to 3. Changing `a` no longer affects it. This is the same copying step that made `first` safe.],
  "Dangerous “optimization”.", [Adding `const auto&` to the declaration of `first` would keep a dangling reference. A reference returned from a function doesn’t extend those arguments’ lifetimes again.])

#lesson(26, "Two kinds of substring", "string_view", 74,
```cpp
#include <print>
#include <string>
#include <string_view>

int main() {
    std::string file{"plan.txt"};
    std::string_view path = file;
    auto owned = file.substr(0, 4);
    auto view = path.substr(0, 4);
    file[0] = 'P';

    std::println("{} | {}", owned, view);
    std::println("{}", view.data());
}
```,
  "plan | Plan\\nPlan.txt",
  [`file.substr` constructs a string. `path.substr` returns another view. Replacing one character changes what that view sees. Here `data()` still points at the start of the full, terminated string. Formatting it as a pointer reads to the terminator, past the view’s logical end.],
  "One buffer, two boundaries",
  [Index the original string from zero. Positions 0 through 3 spell `plan`, position 4 is the dot, and position 8 holds the terminating zero. Slicing a view doesn’t insert a terminator at position 4.],
  ("auto owned = file.substr(0, 4);", [An independent string receives four characters. It has its own end and stays lowercase.]),
  ("auto view = path.substr(0, 4);", [Keep the original starting address and a length of four. Formatting this view reads exactly four characters, including the new `P`.]),
  ("std::println(\"{}\", view.data());", [Only the address travels into the formatter. The character-pointer overload reads until zero, so the extension reappears.]),
  [The two results differ even though the address is identical. Replacing one element preserves that address here. An append could instead allocate new storage and leave the view referring to an old buffer. Its stored length wouldn’t reveal the problem.],
  "view.data()", "std::string{view}.c_str()", "plan | Plan\\nPlan",
  [The temporary owns a terminated copy of just the slice. It lives through `println`, which now prints `Plan`. Saving this pointer for the next statement would be unsafe.],
  "Two distinct bugs.", [A `string_view` initialized from `file.substr(0, 4)` borrows a dying temporary. Separately, an arbitrary view’s `data()` needn’t be terminated at all. Pass the view itself to length-aware APIs.])

#lesson(27, "Const view, mutable data", "span", 28,
```cpp
#include <array>
#include <print>
#include <span>

void mute(std::span<int, 2> pair) {
    pair[0] = pair[1] = 0;
}

int main() {
    std::array a{4, 7, 8, 3};
    const auto samples = std::span{a};
    mute(samples.subspan<1, 2>());
    std::span<const int> read = a;
    for (int n : read)
        std::print("{} ", n);
}
```,
  "4 0 0 3",
  [#flow([4],[7 → 0],[8 → 0],[3]) `subspan<1, 2>()` encodes offset and length as template arguments. The result has static extent 2. A const span object can still hand out `int&`. `read` instead exposes `const int&` and has a runtime extent.],
  "A window with a fixed width",
  [`std::array` holds the four integers inside the array object. `std::span{a}` deduces both the element type and the bound from that array. Imagine a window over positions 0 through 3, with the width encoded in its type.],
  ("mute(samples.subspan<1, 2>());", [Skip one element, keep two. The resulting `span<int, 2>` starts at `a[1]`. Neither integer has been copied.]),
  ("pair[1] = 0", [Assign zero to the second element of that window. Its index in `a` is 1 + 1, so the 8 disappears.]),
  ("pair[0] = pair[1] = 0;", [Assignment associates to the right. The inner assignment yields its left operand, now zero. That zero replaces the 7.]),
  [The function accepts the small view by value. It could reassign its local span without redirecting the caller’s window. Writing through that local span is different: it reaches the original elements.],
  "subspan<1, 2>()", "subspan(1, 2)", "!",
  [The runtime overload returns a dynamic-extent span, even with literal arguments. Conversion to the fixed extent is explicit, so this implicit argument conversion fails.],
  "Preconditions.", [The selected subrange must fit. C++23 `span` indexing doesn’t guarantee a bounds check. Relocating the underlying buffer invalidates the view.],
  repair: ("Static and dynamic bounds", "could not convert",
    "mute(samples.subspan(1, 2));", "mute(std::span<int, 2>{\n    samples.subspan(1, 2)});", "4 0 0 3",
    [The explicit constructor accepts a dynamic span. It requires the actual size to be two; it isn’t a runtime validator. Here the selected slice has exactly that length. With external input, check the length first or keep the parameter dynamic.]))

#lesson(28, "Keep the array bound", "T (&)[N]", 127,
```cpp
#include <array>
#include <cstddef>
#include <print>

template<class T, std::size_t N>
constexpr auto extent(T (&)[N]) {
    return N;
}

int main() {
    char tag[] = "v23";
    auto p = tag;
    auto a = std::to_array(tag);
    tag[0] = 'V';
    std::println("{} {} {}", extent(tag),
                 p[0], a[0]);
}
```,
  "4 V v",
  [The bound includes the final zero. Parentheses in `T (&)[N]` make this a reference to an array, not an array of references. Deduction recovers `T = char` and `N = 4`. Plain `auto p` stores a pointer. `std::to_array` copies into a `std::array<char, 4>`.],
  "Read from the identifier",
  [Give the unnamed parameter a name: `T (&a)[N]`. Start at `a`. Move left inside the parentheses to find “reference”, then right to find “array of N”, then left to find the element type `T`.],
  ("char tag[] = \"v23\";", [Its type is `char[4]`. Deducing the bound from the literal includes the trailing zero, even though printing as text would stop there.]),
  ("auto p = tag;", [In this value deduction the array converts to a pointer to its first element. The pointer type alone can’t tell you how many follow.]),
  ("auto a = std::to_array(tag);", [`to_array` uses the original bound and copies all four elements, including the zero. The later write through `tag` misses this copy.]),
  [`N` is a template parameter representing a value, not a runtime argument. The compiler can make a distinct specialization for each bound. The function body needs no loop to discover it and works even if none of the elements are zero.],
  "extent(tag)", "extent(p)", "!",
  [The pointer may point at the very same first byte. Its type, `char*`, no longer has an array bound for deduction to match.],
  "In a declaration.", [A function parameter written `int a[16]` adjusts to `int*`. For a required 16-element buffer, use `std::span<int, 16>` or a reference to an array.],
  repair: ("Losing an array bound", "no matching function for call to 'extent(char*&)'",
    "auto p = tag;", "auto& p = tag;", "4 V v",
    [Fix the declaration where the information was lost. `p` now aliases the array, so `extent(p)` can recover the bound. In the diagnostic `char*&` described an lvalue pointer argument. It did not mean the pointed-to array still had a known length.]))

#lesson(29, "Borrow or take the field", "const & / &&", 136,
```cpp
#include <print>
#include <string>
#include <utility>

struct Entry {
    std::string text;
    const std::string& get() const & {
        return text;
    }
    std::string get() && {
        return std::move(text);
    }
};
int main() {
    Entry e{"kept"};
    const auto& a = e.get();
    auto b = Entry{"sent"}.get();
    std::println("{} {}", a, b);
}
```,
  "kept sent",
  [On `e` the first overload returns a reference. The temporary selects `&&`, which returns a new string by value. Inside that method `text` is still an lvalue expression, hence the explicit move.],
  "Read both sides of get",
  [The `&` before the function name belongs to its return type. The `&` or `&&` after the parameter list qualifies the object used to call the method. Treat that object like an additional argument when choosing the overload.],
  ("const auto& a = e.get();", [`e` is an lvalue. It can bind to the const lvalue-reference form. `a` then borrows the `text` subobject of `e`.]),
  ("auto b = Entry{\"sent\"}.get();", [The new `Entry` is an rvalue. The mutable rvalue overload is preferred. It promises a string value to the caller.]),
  ("return std::move(text);", [Access through `*this` still gives an lvalue. `std::move(text)` lets the result take the member’s state before the enclosing object dies.]),
  [The two calls encode different lifetime contracts. A reference to a field of the temporary would dangle after this declaration. Returning an owning value lets `b` outlive it. Taking a reference to the result of the lvalue call instead avoids copying `e.text`.],
  "return std::move(text);", "return text;", "kept sent",
  [The output stays `kept sent`. The named member is copied into the result. Implicit move on return for a local variable doesn’t apply to this member.],
  "Const rvalues.", [`const &` can bind to a const temporary too. Add `const std::string& get() const && = delete;` or return a copy for that case.])

#lesson(30, "Range-for and temporaries", "for (init; …)", 104,
```cpp
#include <print>
#include <string>
#include <string_view>

std::string line() { return "#abc"; }

std::string_view body(
    const std::string& s) {
    return std::string_view{s}.substr(1);
}

int main() {
    for (auto row = line();
         char c : body(row))
        std::print("{}", c);
}
```,
  "abc",
  [The `for` initializer runs once. `row` owns the characters until the loop ends. On a conforming C++23 implementation, `for (char c : body(line()))` also extends the temporary string here. Older implementations may not implement the new lifetime rule.],
  "Keep the owner in the loop",
  [The semicolon inside the parentheses separates the initializer from the range-for. Pretend there’s an enclosing block with a local `row`, followed by a loop over a view. The block ends just after the loop.],
  ("auto row = line();", [Construct a string containing four characters. `row` owns that string before the range expression runs.]),
  ("body(row)", [Bind `s` to the string, then take a view that skips the first character. The returned view refers to the last three.]),
  ("char c : body(row)", [Copy one character into `c`. The owner has neither died nor moved, so advancing through the view remains valid.]),
  [In C++23 the special range-initializer rule can extend temporaries that would otherwise die at its end. Don’t apply that to `auto v = body(line());` followed by a separate loop: the temporary string in that declaration dies at the semicolon.],
  "substr(1)", "substr(1, 1)", "a",
  [The first 1 is an offset and the second is a count. The new view starts at the same character but ends after `a`. The owner still contains all four characters.],
  "The limit.", [Changing `body` to take its string *by value* would make the returned view dangle even with the named `row`. A function parameter object isn’t kept alive by the caller’s loop.])

#lesson(31, "Moving an optional", "exchange", 111,
```cpp
#include <optional>
#include <print>
#include <string>
#include <utility>

int main() {
    std::optional<std::string> slot{
        "one"};
    auto a = std::move(slot);
    std::println("{} {}",
        *a, slot.has_value());

    slot = "two";
    auto b = std::exchange(
        slot, std::nullopt);
    std::println("{} {}",
        *b, slot.has_value());
}
```,
  "one true\\ntwo false",
  [Moving an engaged optional moves the contained object. The source stays engaged, holding a valid string with unspecified contents. `exchange` moves out the old value, assigns the replacement, then returns the old value.],
  "Draw the flag separately",
  [An optional has two levels of state. Is there a live payload? If so, what value does that payload hold? Think of a flag alongside space for a string. The string’s value can change independently of the flag.],
  ("auto a = std::move(slot);", [Construct the string in `a` from the string in `slot`. Both flags are true. Only `a` is guaranteed to contain `one`.]),
  ("slot = \"two\";", [There is still a live string inside `slot`, so it can be assigned `two`. Its previous contents don’t matter.]),
  ("std::exchange(slot, std::nullopt)", [Save the old optional by moving it out. Assign `nullopt` to destroy the remaining string in `slot`. Return the saved optional.]),
  [That middle step in `exchange` is the difference. Without it, a consumer testing the slot could mistake an already collected message for a new one. Testing whether its string is empty wouldn’t work either: an empty message might be valid.],
  "slot, std::nullopt", "slot, \"three\"", "one true\\ntwo true",
  [The saved message is still `two`. The replacement now leaves `slot` engaged with a new value, so the second flag prints `true`.],
  "Read the type’s contract.", [An ordinary moved-from `unique_ptr` is null. A moved-from string needn’t be empty. `std::move` itself makes neither promise. `std::exchange` doesn’t make an operation atomic.])

#lesson(32, "Bind to a temporary’s field", "subobject", 25,
```cpp
#include <print>
#include <string>

struct Tag {
    int id;
    std::string text;
    ~Tag() { std::print("-{} ", id); }
};

int main() {
    const auto& a = Tag{1, "A"}.text;
    auto b = Tag{2, "B"}.text;
    std::print("{} {} ", a, b);
}
```,
  "-2 A B -1",
  [The destructor reports the identity of the enclosing `Tag`, not the possibly moved-from contents of its string. Tag 2 dies before the print. Tag 1 survives until the closing brace, even though the reference names only its `text` member.],
  "Trace the source of the reference",
  [An expression like `temporary.member` can designate a subobject of the temporary. The language recognizes certain ways of reaching that subobject when deciding whether a local reference extends a lifetime.],
  ("const auto& a = Tag{1, \"A\"}.text;", [The temporary materializes so the member can be designated. The reference binds directly to that member. The lifetime of the *complete* temporary is extended to the lifetime of the local reference.]),
  ("auto b = Tag{2, \"B\"}.text;", [Plain `auto` makes `b` a string. The member of this temporary is an xvalue, so the string can move into `b`. No reference extends the enclosing `Tag` lifetime. The semicolon is followed by the first destructor trace.]),
  ("~Tag() { std::print(\"-{} \", id); }", [At the end of `main`, the independent string `b` is destroyed silently. The extended temporary is then destroyed and its body prints `-1`. Its members are destroyed after the body.]),
  [Replacing `.text` with `.get()` returning a reference would put a function call in this path. The caller would not get this lifetime extension just because the function returned the same member. That version needs a named owner or a value result.],
  "const auto& a", "auto a", "-1 -2 A B",
  [Both declarations now construct independent strings. The two `Tag` objects die at their respective semicolons. Their destruction order changes even though the last two letters remain the same.],
  "Two separate moves.", [The selected operation here is a move of a string *member*. The user-declared `Tag` destructor can suppress an implicit move of the entire `Tag` without preventing this operation.])

#lesson(33, "Copy a parsed header safely", "derived views", 39,
```cpp
#include <print>
#include <string>
#include <string_view>

struct Header {
    std::string line;

    std::string_view key() const & {
        auto end = line.find(':');
        return std::string_view{line}
            .substr(0, end);
    }
    std::string_view key() const &&
        = delete;
};

int main() {
    Header a{"host: api"};
    auto old = a.key();
    Header b = a;
    a.line[0] = 'H';
    std::println("{} {}", old, b.key());
}
```,
  "Host host",
  [The copy owns its own line. The earlier view still observes the original. This works because the class stores only the owning string and derives a view when asked. It has no pointer member that the generated copy constructor could accidentally leave aimed at the original.],
  "Draw the two character buffers",
  [After the copy there are two `host: api` strings. There is only one saved view. Put its arrow into the first string before following the write to `a.line[0]`.],
  ("std::string_view{line}\n    .substr(0, end)", [Find the delimiter in the owner, then take a view of the preceding characters. If the colon is absent, `npos` as a count means take all remaining characters. This function chooses to treat a bare line as a key.]),
  ("std::string_view key() const &&\n    = delete;", [The deleted overload is a better match for a temporary than the `const &` overload. It rejects an easy way to save a view into a dying header. A named header can still be destroyed while a view exists.]),
  ("Header b = a;", [Copy the string into `b`. The old view is unrelated to that copy. Replacing one character in `a` keeps the view valid, so `old` reads `Host`. Calling `b.key()` starts from `b.line` and reads `host`.]),
  [For expensive parsing, save an offset and a length instead of a pointer into your own string. Copies can then reconstruct the view relative to their own storage. Mutating the text may still require recomputing those offsets.],
  "auto old = a.key();", "std::string old{a.key()};", "host host",
  [The explicit string construction takes a snapshot at the call. Even if the original line later changed length or moved into another allocation, the saved text would still be usable.],
  "Check the receiver.", [Writing `line.substr(...)` here instead would create an owning temporary. Returning a view into that temporary would lose the characters on return.],
  revisit: ((26, "String slices"), (29, "Ref qualifiers")))

#lesson(34, "Choose the read path", "as_const", 29,
```cpp
#include <print>
#include <utility>

struct Cache {
    int value{4};
    int writes{};
    int& get() { ++writes; return value; }
    int get() const { return value; }
};

int main() {
    Cache c;
    const int a = c.get();
    int b = std::as_const(c).get();
    std::println("{} {} {}", a, b,
                 c.writes);
}
```,
  "4 4 1",
  [Both reads yield 4. One asks for writable access and increments a counter. Putting `const` on the destination doesn’t tell the compiler to choose a const member function.],
  "Look left of the dot",
  [The two `get` overloads differ in how they accept the object. The counter records requests for the writable path, even when the caller never writes through the returned reference.],
  ("int& get() { ++writes; return value; }", [The unqualified object `c` is a mutable lvalue. Both members are viable, but the nonconst one is a better match for this object.]),
  ("const int a = c.get();", [Select the overload first. Then read through the returned reference to initialize an independent integer. Its constness only restricts future writes to `a`.]),
  ("std::as_const(c).get()", [`as_const` returns a `const Cache&` to this very cache. Only the const member can be called through that expression. The object isn’t copied or permanently frozen.]),
  [For a container the same trick can select a const iterator or avoid a nonconst access path with side effects. The return type alone cannot distinguish overloads.],
  "const int a = c.get();", "int a = std::as_const(c).get();", "4 4 0",
  [Now both receivers are const lvalues. Neither call asks for a writable reference. Making the two destination integers mutable has no effect on the access count.],
  "Lifetime limit.", [The rvalue overload of `as_const` is deleted. Name the object before taking a const view of it. The view still needs a live object.])

#lesson(35, "A saved name changes", "snapshot", 33,
```cpp
#include <print>
#include <string>
#include <string_view>

int main() {
    std::string buffer{"Ada"};
    std::string_view field{buffer};
    auto saved = field;
    buffer[0] = 'I';
    std::println("{} {}", saved, field);
}
```,
  "Ida Ida",
  [The first column should preserve the name on arrival. The second should show the current spelling. Every address here stays valid. The log is still wrong.],
  "Count the character buffers",
  [Before the assignment there are three names in scope. Only `buffer` owns characters. Draw an arrow from each view to the same run of three characters.],
  ("std::string_view field{buffer};", [The view borrows three characters. It has no mechanism to remember which values occupied those positions at construction.]),
  ("auto saved = field;", [Plain `auto` copies the view. The two descriptors have separate lifetimes but point at the same storage. Copying a descriptor is cheap precisely because it skips the characters.]),
  ("buffer[0] = 'I';", [Writing an existing character through this subscript keeps the view valid. Both reads now see `Ida`. No reallocation or dangling pointer is needed to explain the result.]),
  [A lifetime check can answer whether a read is valid. A history log has a stronger requirement: later changes to the source must not affect the saved value.],
  "auto saved = field;", "std::string saved{field};", "Ada Ida",
  [The owning string copies the three characters before the write. Only the live view follows the mutation. Keep this copy at the boundary where the value becomes history.],
  "Choose distinct records.", [Reusing a buffer with the same leading character hides the defect. The smallest useful counterexample changes just one byte while keeping the length fixed.],
  review: ("A valid view shows the next record", "'I'", "'A'", "Ada Ada", "'E'", "Eda Eda", "Ada Eda"))

// Chapter 03
#lesson(36, "Construct a valid value", "explicit", 181,
```cpp
#include <algorithm>
#include <print>

class Level {
    unsigned n_;
public:
    Level() : Level(50) {}
    explicit Level(unsigned n)
        : n_(std::min(n, 100u)) {}
    unsigned get() const noexcept {
        return n_;
    }
};
int main() {
    Level a;
    Level b{130};
    std::println("{} {}",
        a.get(), b.get());
}
```,
  "50 100",
  [`Level()` delegates to the one-argument constructor. After the colon, `n_(…)` constructs the member directly. `explicit` allows `Level b{130}` but rejects `Level b = 130` and an implicit conversion at a function call.],
  "Follow the constructor call",
  [There are two entrances to `Level` but only one place that writes the initial value of `n_`. Read the part after the colon before reading the body. The braces at the end are empty because all the work is already done.],
  ("Level a;", [Default initialization selects the constructor with no arguments. It delegates to the other constructor on this very object.]),
  ("Level() : Level(50) {}", [The target takes an unsigned value. The literal `100u` is unsigned too, so `min` can deduce a single argument type.]),
  ("Level b{130};", [Direct list initialization admits the explicit constructor. 130 converts exactly. The member takes the smaller of 130 and 100.]),
  [`min` returns a reference to one of its arguments, which might be the temporary `100u`. That is safe here because `n_` is a value. It receives its integer before the initializer finishes. Storing the reference would be a different design.],
  "Level b{130};", "Level b = 130;", "!",
  [Copy initialization would need an implicit conversion from an integer. `explicit` excludes that route. The `=` here is part of a declaration, so no assignment operator is involved.],
  "Access.", [`class` defaults to private access; `struct` defaults to public. Both can define methods. An exception escaping `noexcept` terminates the program.],
  repair: ("Explicit construction", "conversion from 'int' to non-scalar type 'Level' requested",
    "Level b = 130;", "Level b = Level{130};", "50 100",
    [The right side is already a `Level`. Its direct initialization can select the explicit constructor; the same-type prvalue then initializes `b` directly. This explains why the `=` token alone doesn’t tell you whether a copy occurs.]))

#lesson(37, "The real construction order", "member init", 51,
```cpp
#include <print>

struct Part {
    char id;
    explicit Part(char c) : id(c) {
        std::print("+{}", id);
    }
    ~Part() { std::print("-{}", id); }
};
struct Unit : Part {
    Part first{'A'};
    Part next{'B'};
    Unit() : Part('X'), next('Y') {}
};

int main() {
    Unit u;
}
```,
  "+X+A+Y-Y-A-X",
  [#flow([base X],[first A],[next Y],[destroy ←]) The base comes first, then members in declaration order, then the constructor body. An explicit initializer for `next` replaces its default. Destruction reverses construction.],
  "Unpack the three subobjects",
  [`Unit : Part` means that a `Unit` contains a base subobject of type `Part`. It also has two named members of that same type. Track which constructor argument reaches each of the three objects.],
  ("Part('X')", [`Part('X')` initializes the inherited part. Its constructor first sets `id`, then prints `+X`.]),
  ("Part first{'A'};", [The constructor lists no replacement for this member’s initializer. `{'A'}` therefore supplies the argument. The trace gains `+A`.]),
  ("next('Y')", [`next('Y')` overrides `{'B'}`. Only one constructor runs for this member. There is no `+B` followed by an assignment.]),
  [On scope exit, the body of the implicitly provided `Unit` destructor has no work. Its automatic cleanup still runs. The last member goes first, then the first member, then the base. This makes it possible for later members to depend on earlier ones during teardown too.],
  ", next('Y')", "~", "+X+A+B-B-A-X",
  [The default member initializer now applies. Both the construction and destruction markers change, giving `+X+A+B-B-A-X`.],
  "Reordering the list won’t help.", [If `first` reads `next.id` during initialization, `next` isn’t ready. Declaration order controls the dependency. Virtual bases, if present, come before direct nonvirtual bases.])

#lesson(38, "A logically const query", "mutable", 159,
```cpp
#include <optional>
#include <print>
#include <string>

class Label {
    std::string text_{"ready"};
    mutable std::optional<char> first_;
public:
    char first() const {
        if (!first_)
            first_ = text_.at(0);
        return *first_;
    }
};

int main() {
    const Label label;
    std::println("{}", label.first());
}
```,
  "r",
  [`first() const` receives a pointer to a const object as its implicit `this`. Ordinary members are read-only through that path. `mutable` exempts one member. The optional starts empty and becomes engaged on the first call.],
  "Two meanings of constancy",
  [The public value of a `Label` is its text. Whether the first character has already been looked up is private bookkeeping. C++ doesn’t infer this distinction. The class author has to grant permission to update that particular member.],
  ("if (!first_)", [The default-constructed optional is empty. Its boolean test fails, so `!first_` is true.]),
  ("first_ = text_.at(0);", [`at(0)` checks the position and returns access to `r`. Assignment constructs a character inside the empty optional.]),
  ("return *first_;", [The optional now contains a character. Skip the lookup and return a copy of the cached character, even for a const `Label`.]),
  [If a setter later changed `text_`, it would also have to invalidate or update the cache. `mutable` grants write access but maintains no relationship between the members. Nor does it serialize two threads trying to fill the cache for the first time.],
  "mutable std::optional", "std::optional", "!",
  [The assignment inside `first() const` fails. Through this object the optional is now const, and its assignment operators need a mutable destination.],
  "Consequences.", [The cache illustrates the rule. A write to a mutable member is still a write. Concurrent const calls here need synchronization.],
  repair: ("Writing inside a const call", "no match for 'operator='",
    "    std::optional<char> first_;\npublic:\n    char first() const {\n        if (!first_)\n            first_ = text_.at(0);\n        return *first_;\n    }", "public:\n    char first() const {\n        return text_.at(0);\n    }", "r",
    [Replace the cache member and accessor together. For a single character the direct query already does constant work. It needs no writable cache and introduces no race between concurrent readers. For an expensive cache, plan synchronization before granting mutation.]))

#lesson(39, "What copying means", "rule of zero", 52,
```cpp
#include <memory>
#include <print>
#include <vector>

struct Snapshot {
    std::vector<int> rows;
    std::shared_ptr<int> epoch;
};
int main() {
    Snapshot a{{3},
               std::make_shared<int>(1)};
    Snapshot b = a;
    b.rows[0] = 7;
    *b.epoch = 2;
    std::println("{} {}",
        a.rows[0], *a.epoch);
    a = b;
    std::println("{}", a.rows[0]);
}
```,
  "3 2\\n7",
  [`Snapshot b = a` is initialization: it invokes a copy constructor. `a = b` is assignment to an existing object. The vectors own independent elements. The two smart pointers share one integer.],
  "What does each member copy?",
  [The compiler-generated copy constructor initializes each member of `b` from its counterpart in `a`. To predict what that means, follow each member’s own copy constructor. The outer class has no single “deep” or “shallow” setting.],
  ("b.rows[0] = 7;", [A second vector gets its own integer initialized to 3. Writing 7 through `b` leaves the first vector’s integer at 3.]),
  ("*b.epoch = 2;", [A second handle shares ownership of the same integer. Writing 2 through `b` is observable through `a`.]),
  ("a = b;", [The destination already exists. Member assignment replaces the contents of `a.rows` and assigns the shared handle.]),
  [The difference between `Snapshot b = a;` and `a = b;` matters for cost. The first builds a new vector. The second can reuse existing capacity. Both have to produce equal element values, regardless of how much storage they reuse.],
  "Snapshot b = a;", "Snapshot& b = a;", "7 2\\n7",
  [There is now just one snapshot. Both writes reach it, giving `7 2` on the first line. The final assignment is to itself.],
  "Rule of zero.", [Choose members whose copy, move and cleanup operations already express the class policy. Replace the shared handle with a `unique_ptr` and the implicit copy operations become deleted.])

#lesson(40, "The missing move", "special members", 174,
```cpp
#include <print>
#include <type_traits>
#include <utility>

struct F {
    F() = default;
    F(const F&) { std::println("copy"); }
    F(F&&) { std::println("move"); }
};
struct Row {
    F f;
    ~Row() = default;
};
int main() {
    using std::is_move_constructible_v;
    static_assert(
        is_move_constructible_v<Row>);
    Row a;
    [[maybe_unused]] Row b = std::move(a);
}
```,
  "copy",
  [Even a defaulted user-declared destructor suppresses `Row`’s implicit move constructor. The copy constructor accepts `const Row&`, which binds to an rvalue. The trait tests whether construction works, not which constructor wins.],
  "Why the trait says true",
  [Read `is_move_constructible_v<Row>` as a question about an expression: could a `Row` be initialized from a `Row` rvalue? It doesn’t count move constructors. An available copy constructor can make that expression legal.],
  ("~Row() = default;", [`~Row() = default` asks for the usual destructor implementation. The destructor is still user-declared, suppressing implicit move construction.]),
  ("Row b = std::move(a);", [An implicit copy constructor taking `const Row&` remains available. That reference can bind to the xvalue from `std::move(a)`.]),
  ("F(const F&)", [Copying `Row` copies its `F`. The source member is seen through a const lvalue. `F(const F&)` prints `copy`.]),
  [`[[maybe_unused]]` tells the compiler that `b` is intentionally unused. Its construction still runs. If `f` owned a noncopyable resource, there might be no usable fallback: a defaulted destructor can turn an apparently movable wrapper into an immovable one.],
  "~Row() = default;", "~", "move",
  [Without the declaration the compiler can generate the move constructor. It initializes `f` from an xvalue, and `F(F&&)` prints `move`.],
  "Change one line.", [Remove the destructor declaration and the generated move invokes `F(F&&)`. Relying on the implicit copy with a user-declared destructor is deprecated.])

#lesson(41, "Spell the ownership policy", "= delete", 61,
```cpp
#include <memory>
#include <print>
#include <utility>

struct Lease {
    std::unique_ptr<int> id;
    Lease() = default;
    ~Lease() = default;
    Lease(const Lease&) = delete;
    Lease& operator=(const Lease&)
        = delete;
    Lease(Lease&&) noexcept = default;
    Lease& operator=(Lease&&) noexcept
        = default;
};
int main() {
    Lease a, b;
    a.id = std::make_unique<int>(5);
    b = std::move(a);
    std::println("{} {}", !a.id, *b.id);
}
```,
  "true 5",
  [`= delete` forbids use of the selected overload. `= default` requests the generated operation. Moving into `b` uses assignment, releasing its prior resource if necessary.],
  "Assignment has a destination",
  [`Lease a, b;` creates two objects. Their default constructors initialize the pointer members as empty handles. After the next line `a` owns an integer. At the transfer point `b` has already been constructed.],
  ("b = std::move(a);", [The call is effectively `b.operator=(std::move(a))`. The return type `Lease&` lets the assignment expression denote its destination.]),
  ("operator=(Lease&&)", [Generate memberwise move assignment. The handle in `b` takes over the integer. Its old resource, if any, would be released.]),
  ("operator=(const Lease&) = delete;", [Keep a function declared but forbid using it. This makes the failed operation explicit when a caller attempts to duplicate a lease.]),
  [The “five” are construction and assignment for copy and move, plus destruction. The declared destructor suppresses implicit moves. With no special declarations, the member alone would give the desired policy.],
  "b = std::move(a);", "b = a;", "!",
  [The expression `a` is an lvalue. The move assignment parameter cannot bind to it. The best match is the deleted copy assignment operator, so the compiler rejects the line.],
  "Rule of five.", [Consider both copies, both moves and destruction together. Here removing all six special member declarations gives the same policy.],
  repair: ("Copying a unique owner", "use of deleted function 'Lease& Lease::operator=(const Lease&)'",
    "b = a;", "b.id.swap(a.id);", "true 5",
    [Here `b.id` is empty. Swapping transfers the live handle to `b` and leaves `a` empty. That detail matters: if `b` already owned something, `a` would receive it. Move assignment would instead release the old destination resource.]))

#lesson(42, "An explicit truth test", "operator bool", 12,
```cpp
#include <print>
#include <type_traits>

struct Handle {
    int id{-1};
    explicit operator bool() const
        noexcept {
        return id >= 0;
    }
};

int main() {
    Handle h{0};
    if (h) std::println("valid");
    bool ok{h};
    std::println("{}", ok);
    static_assert(!std::is_convertible_v<
        Handle, bool>);
}
```,
  "valid\\ntrue",
  [`operator bool` names the conversion target; there’s no separate return type. Conditions allow an explicit conversion to `bool`. So does direct initialization. Copy-initializing a boolean would require an implicit conversion.],
  "A conversion with no name",
  [`operator bool()` is a conversion function. The destination type after `operator` tells you what it returns. There’s no separate return type before the name and no explicit argument; it inspects the object on which it is invoked.],
  ("if (h)", [A condition performs a contextual conversion to bool. It considers the explicit operator. Zero is a valid id because the test is `>= 0`.]),
  ("bool ok{h};", [Direct initialization can also select the explicit conversion function. The new boolean stores the result.]),
  ("!std::is_convertible_v<Handle, bool>", [`is_convertible_v` asks about an implicit conversion. This operator is explicit, so the trait is false and the negated assertion passes.]),
  [Why restrict such a useful conversion? With an implicit conversion to bool, a handle could also participate in arithmetic via promotion of the resulting boolean to an integer. A truth test doesn’t mean that adding two handles makes sense.],
  "bool ok{h};", "bool ok = h;", "!",
  [This is ordinary copy initialization. The explicit conversion is unavailable here, although the preceding `if` still works. `static_cast<bool>(h)` would request it directly.],
  "Why it matters.", [A handle can work naturally in `if`, `!` and `&&` without silently becoming an integer in arithmetic. The meaning of “true” comes from the type: validity here, presence for `optional`, success for `expected`.],
  repair: ("An explicit conversion", "cannot convert 'Handle' to 'bool' in initialization",
    "bool ok = h;", "bool ok = static_cast<bool>(h);", "valid\\ntrue",
    [Request the conversion explicitly on the right. It produces an ordinary `bool`, so the following initialization needs no implicit conversion from `Handle`. Keep the operator explicit to restrict all other call sites.]))

#lesson(43, "Build + from +=", "operator+", 45,
```cpp
#include <print>

struct Vec {
    int x, y;
    Vec& operator+=(const Vec& b) {
        x += b.x;
        y += b.y;
        return *this;
    }
    friend Vec operator+(Vec a,
                         const Vec& b) {
        a += b;
        return a;
    }
};
int main() {
    Vec a{1, 2}, b{3, 4};
    auto c = a + b;
    std::println("{} {} {}",
        a.x, c.x, c.y);
}
```,
  "1 4 6",
  [`+=` mutates the left operand and returns a reference to it. The nonmember `+` works on its own copy of `a` and reads `b`. A reference result would escape a dying parameter.],
  "Expand the operator calls",
  [`a + b` finds a nonmember function declared as a friend inside `Vec`. Its first parameter happens to have the same name as the caller’s variable. Give that parameter a different name, `tmp`, while tracing the call.],
  ("operator+(Vec a, const Vec& b)", [Copy the left operand into `tmp`, initially `(1, 2)`. The right parameter is a const reference to `(3, 4)`.]),
  ("a += b;", [This calls `tmp.operator+=(b)`. Inside that member, `this` points to `tmp`; unqualified `x` and `y` refer to its coordinates.]),
  ("return *this;", [`*this` denotes the modified object. The reference result of `+=` is ignored here. The outer `+` returns the updated vector by value.]),
  [The two result types express two distinct contracts. Callers of `+=` already have a destination. Callers of `+` expect an independent sum. Taking the left operand by value also lets a temporary serve as working storage without first copying a named source.],
  "auto c = a + b;", "auto c = (a += b);", "4 4 6",
  [This time the destination really is the caller’s `a`. Plain `auto` then copies the returned lvalue into `c`. The first number changes from 1 to 4.],
  "Why two statements?", [`return a += b;` copies from an lvalue. `return a;` lets an owning type move instead. A parameter isn’t eligible for NRVO.])

#lesson(44, "Order follows the fields", "operator<=>", 97,
```cpp
#include <compare>
#include <map>
#include <print>

struct Version {
    int major, minor;
    auto operator<=>(const Version&)
        const = default;
};
int main() {
    std::map<Version, int> builds;
    builds[{2, 0}] = 8;
    builds[{1, 9}] = 4;
    auto v = builds.begin()->first;
    std::println("{}.{}",
        v.major, v.minor);
    std::println("{}",
        v == Version{1, 9});
}
```,
  "1.9\\ntrue",
  [A defaulted three-way comparison compares bases and members in order. The first unequal integer decides. Here the compiler also declares equality, and `<` can use the result of `<=>`. The map orders keys using `<` through its comparator.],
  "Stop at the first difference",
  [A defaulted three-way comparison compares corresponding subobjects in order. For integers its result describes less, equal or greater. The compiler can use a comparison against zero on that result to implement a requested `<` comparison.],
  ("int major, minor;", [Compare 1 with 2. Since 1 is less, version 1.9 comes before 2.0. The 9 never gets compared with 0 for this pair.]),
  ("auto v = builds.begin()->first;", [The map’s default comparison uses that ordering. `begin()` denotes the least key, regardless of insertion order.]),
  ("v == Version{1, 9}", [Defaulting `<=>` here also supplies `==`. Equality requires both fields to compare equal, so the last test succeeds.]),
  [An ordered map uses its comparator to decide whether two keys are equivalent: neither must precede the other. It doesn’t call `==` for this decision. If a custom comparator inspected only the major field, 1.2 and 1.9 would occupy one key position.],
  "int major, minor;", "int minor, major;", "9.1\\ntrue",
  [The least key still has first field 1, now `minor`, and second field 9, now `major`. It prints `9.1`. The same reordered aggregate initialization on both sides keeps equality true.],
  "Before defaulting.", [Should a cache affect identity? Defaulting includes it. NaN can also break the strict weak ordering an ordered container needs.])

#lesson(45, "Where swap came from", "ADL", 43,
```cpp
#include <print>
#include <utility>

namespace ui {
    struct Tab {
        int n;
        friend void swap(
            Tab& a, Tab& b) noexcept {
            std::swap(a.n, b.n);
        }
    };
}

int main() {
    ui::Tab a{1}, b{2};
    using std::swap;
    swap(a, b);
    std::println("{} {}", a.n, b.n);
}
```,
  "2 1",
  [The friend defines a nonmember. *Argument-dependent lookup* (ADL) finds it via `ui::Tab`. With equally good conversions, this non-template beats the standard template.],
  "Find the hidden friend",
  [There are two steps before any exchange happens. Lookup gathers possible functions named `swap`. Overload resolution then compares the ways of calling those functions with the given arguments.],
  ("using std::swap;", [`using std::swap;` puts the standard overloads in reach. The generic template can exchange movable `Tab` objects.]),
  ("friend void swap(Tab& a, Tab& b)", [Both arguments are `ui::Tab`. Argument-dependent lookup also finds the friend defined in `Tab`, even without a separate visible declaration.]),
  ("swap(a, b);", [Both can take the two references directly. With equally good conversions here, the nontemplate friend wins. It swaps the two integers.]),
  [The friend is a nonmember. Neither argument becomes `this`. Inside it, the qualified call `std::swap(a.n, b.n)` asks the standard library to handle the members. This is why old generic code often has a using-declaration immediately before an unqualified call.],
  "swap(a, b);", "std::swap(a, b);", "2 1",
  [Qualification bypasses the hidden friend. The generic template can move these simple objects, so the result is still `2 1`. Equal output doesn’t prove the same overload ran.],
  "Today.", [`std::ranges::swap(a, b)` also checks for an ADL customization. A direct `std::swap(a, b)` is qualified and skips ADL. Hidden friends explain many operators that seem to have no visible declaration.])

#lesson(46, "Nested types and factories", "static member", 181,
```cpp
#include <print>

class Pool {
public:
    struct Key { unsigned slot; };
    static Key root();
    int get(Key k) const {
        return values[k.slot];
    }
private:
    int values[2]{7, 9};
};

Pool::Key Pool::root() { return {0}; }
int main() {
    Pool p;
    auto k = Pool::root();
    std::println("{}", p.get(k));
}
```,
  "7",
  [`Key` lives in class scope. A nested object doesn’t carry a hidden reference to an enclosing `Pool`. The static factory has no `this`; `get` needs an instance.],
  "Two uses of Pool::",
  [Read the out-of-class definition in two pieces. `Pool::Key` identifies the result type. `Pool::root` identifies the function being defined. Both names belong to the class, but only one denotes something you can call.],
  ("static Key root();", [A static member function needs no `Pool` instance. Its declaration inside the class supplies the `static` specifier, which isn’t repeated outside.]),
  ("return {0};", [The declared result type supplies the context for the list. Construct a `Key` whose unsigned `slot` is zero.]),
  ("p.get(k)", [The nonstatic member has a particular pool. `values` means `this->values` and the key selects its first integer.]),
  [A nested class isn’t automatically attached to an instance of its enclosing class. This key carries a number, not a pointer back to `p`. Another pool would accept it too. Nor is the index validated: public aggregate initialization permits `Pool::Key{99}`.],
  "return {0};", "return {1};", "9",
  [`root` now selects the second slot, so `get` returns 9. A larger slot would require a checked interface before indexing this two-element array.],
  "Limits.", [`Key` prevents passing a plain integer, but can still hold an invalid slot. `get` requires a slot below two. Hide construction or check it for untrusted inputs.])

#lesson(47, "Two indices, one operation", "operator[]", 29,
```cpp
#include <print>

struct Grid {
    int cells[2][3]{};

    int& operator[](int r, int c) {
        return cells[r][c];
    }
    int operator[](int r, int c) const {
        return cells[r][c];
    }
};

int main() {
    Grid g;
    auto& cell = g[1, 2];
    cell = 8;
    const Grid& view = g;
    int old = view[1, 2];
    g[1, 2] += 3;
    std::println("{} {}", old, cell);
}
```,
  "8 11",
  [In C++23 an overloaded subscript may take several arguments. Here one pair of brackets supplies the row and column to a single member call. Inside that call, two ordinary subscripts index a built-in array of arrays.],
  "Expand the brackets first",
  [For this class, read `g[1, 2]` as `g.operator[](1, 2)`. The object to the left participates in overload resolution. The caller doesn’t select the overload by asking for a reference on the left of the declaration.],
  ("auto& cell = g[1, 2];", [A mutable object prefers the nonconst member here. That member returns `int&`. The local alias designates the last integer in the second row. Assigning 8 reaches the grid.]),
  ("int old = view[1, 2];", [The reference `view` exposes a const grid. Only the const overload is viable. This version returns a small value by copy, so `old` will not follow subsequent writes.]),
  ("g[1, 2] += 3;", [The result of the mutable subscript is an lvalue. The compound assignment reads and writes that element, and `cell` observes the new value 11.]),
  [The built-in storage still needs two valid indices. Neither the operator syntax nor the return type checks the coordinates. In older code, `grid[r][c]` usually means the first operation returned an intermediate row or a proxy with a subscript of its own.],
  "auto& cell", "auto cell", "0 8",
  [The first write now changes only a local integer. The grid still holds zero at the const read. The compound assignment eventually changes the grid to 3, but the print reads the local 8.],
  "Older syntax.", [In older language modes a comma inside a single subscript could be a comma expression, discarding the left value. Don’t read old `a[i, j]` as two-dimensional indexing without checking the language mode and type.])

#lesson(48, "Roll back an unfinished row", "scope guard", 51,
```cpp
#include <print>
#include <vector>

class Pending {
    std::vector<int>& rows;
    bool keep{};
public:
    Pending(std::vector<int>& r, int n)
        : rows(r) { rows.push_back(n); }
    Pending(const Pending&) = delete;
    void commit() { keep = true; }
    ~Pending() {
        if (!keep) rows.pop_back();
    }
};

void add(std::vector<int>& v, int n) {
    Pending row{v, n};
    if (n < 0) return;
    row.commit();
}

int main() {
    std::vector<int> v{5};
    add(v, -1);
    add(v, 7);
    std::println("{} {}", v.size(),
                 v.back());
}
```,
  "2 7",
  [The negative row is appended, then removed. The positive row survives. The local object represents a responsibility: unless this particular append is committed, undo it on scope exit. Follow the two exits from `add` separately.],
  "Who owns the rollback?",
  [The vector reference is a borrow. The guard owns the duty to remove the last row. Its invariant is narrow: the vector must outlive it and nobody may remove or reorder that last row while the guard is active.],
  ("Pending row{v, n};", [A successful constructor leaves the new value at the back. If `push_back` itself throws for this vector of integers, construction fails, the vector retains its old values and no `Pending` destructor runs.]),
  ("if (n < 0) return;", [On the first call the vector briefly holds `[5, -1]`. Leaving the function destroys `row` before returning to `main`. The flag is false, so `pop_back` restores the old sequence. A later exception before commit would take the same cleanup path.]),
  ("void commit() { keep = true; }", [The second call appends 7. Commit changes only a flag. The destructor still runs but skips the removal. The caller sees `[5, 7]`.]),
  [Deleting the copy constructor prevents two guards from assuming the same cleanup duty. The class also gets no implicit move constructor here. Rollback restores the *values*, not necessarily capacity or iterators invalidated by the append.],
  "row.commit();", "~", "1 5",
  [Both appends are now provisional. Scope exit undoes both, including the successful-looking call with 7. In this tiny example checking `n` before appending would be simpler; the guard becomes useful when later work can fail.],
  "Cleanup must be reliable.", [A destructor used during unwinding should not let another exception escape. Here the guard removes a live integer and performs no allocation in its destructor.],
  revisit: ((37, "Destruction"), (41, "Deleted copies")))

#lesson(49, "Conditional conversions", "explicit(bool)", 36,
```cpp
#include <print>
#include <type_traits>

template<bool Strict>
struct Port {
    int n;
    explicit(Strict) Port(int x) : n(x) {}
};

int main() {
    using A = Port<true>;
    using B = Port<false>;
    A a{80};
    B b{80};
    std::println("{} {}", a.n, b.n);
    std::println("{} {}",
        std::is_convertible_v<int, A>,
        std::is_convertible_v<int, B>);
}
```,
  "80 80\\nfalse true",
  [Both constructors accept an integer. Only one type lets an integer stand in for a port implicitly. The boolean in parentheses changes a rule about calls, not a field stored in the object.],
  "Substitute before reading",
  [Expand the class twice. Where `Strict` is true, read the constructor as if it simply said `explicit`. Where false, read it with that keyword removed.],
  ("explicit(Strict) Port(int x) : n(x) {}", [The expression inside `explicit` must yield a constant condition. The caller doesn’t pass this boolean at runtime. The sole constructor argument is `x`.]),
  ("A a{80};", [Direct list initialization can select an explicit constructor. This line works for the stricter specialization, so the identical values printed on the first line say little about implicit conversion.]),
  ("std::is_convertible_v<int, A>", [This trait asks whether the conversion can happen implicitly. For `A` the answer is false. For `B` an ordinary parameter of type `B` could receive the integer 80 directly.]),
  [Library wrappers often make the condition depend on whether their underlying element converts implicitly. An explicit conversion then stays explicit through the wrapper.],
  "using B = Port<false>;", "using B = Port<true>;", "80 80\\nfalse false",
  [The aliases now name the same specialization. Direct construction still succeeds twice, but both implicit conversions are forbidden.],
  "Which question?", [Use `is_constructible_v<A, int>` to ask about direct construction. A type can pass that test while failing `is_convertible_v<int, A>`.])

#lesson(50, "Two accounts collapse", "key equivalence", 44,
```cpp
#include <print>
#include <set>
#include <tuple>

struct Key {
    int tenant, id;
    auto parts() const {
        return std::tuple{id};
    }
    bool operator<(const Key& b) const {
        return parts() < b.parts();
    }
};

int main() {
    std::set<Key> keys{{1, 7}};
    Key other{2, 7};
    auto r = keys.insert(other);
    std::println("{} {}", r.second,
                 r.first->tenant);
}
```,
  "false 1",
  [Account 7 in tenant 2 should be distinct from account 7 in tenant 1. Instead the insertion fails and returns a position in tenant 1. The set is enforcing exactly the identity its ordering defines.],
  "Compare in both directions",
  [An ordered set uses its comparator to decide equivalence. Neither key comes before the other here. Adding `operator==` alone would leave the result unchanged.],
  ("return std::tuple{id};", [Both records produce the one-element tuple `(7)`. The tenant never reaches the comparison. This ordering is consistent, just too coarse for the application.]),
  ("return parts() < b.parts();", [For these two records both `a < b` and `b < a` are false. That makes them equivalent as far as the set is concerned.]),
  ("r.first->tenant", [On a duplicate the returned iterator points to the existing entry. Its tenant is 1. The false insertion flag distinguishes that path from a new entry.]),
  [An ordering is also a data model. If a key represents a pair, decide whether both fields belong to its identity before choosing how to sort it.],
  "std::tuple{id}", "std::tuple{tenant, id}", "true 2",
  [Tuple comparison now checks the tenant first. A difference there suffices for a new entry. Within a tenant, the id still distinguishes accounts.],
  "Keep a duplicate test.", [A repeated pair should still be rejected. A different tenant with the same id must succeed. Those tests exercise opposite sides of the identity rule.],
  review: ("A set loses a distinct account", "2, 7", "1, 7", "false 1", "9, 7", "false 1", "true 9"))

// Chapter 04
#lesson(51, "When construction fails", "RAII", 117,
```cpp
#include <print>
#include <stdexcept>

struct File {
    ~File() { std::println("close"); }
};
struct Reader {
    File file;
    Reader() {
        throw std::runtime_error("bad");
    }
    ~Reader() { std::println("reader"); }
};
int main() {
    try {
        Reader r;
    } catch (const std::runtime_error&) {
        std::println("caught");
    }
}
```,
  "close\\ncaught",
  [`Reader` never finishes construction, so its destructor doesn’t run. The already constructed `file` member is destroyed during unwinding. `File` traces the point where a real owner would close a handle.],
  "Unwind a partial object",
  [Inside the body of `Reader()` the `File` is already a fully constructed object. The enclosing `Reader` hasn’t finished construction. This difference decides which destructors the exception machinery must call.],
  ("Reader r;", [`Reader r;` starts initialization. The implicit default constructor of `File` runs before the first statement of the `Reader` constructor body.]),
  ("throw std::runtime_error(\"bad\");", [Create an exception object and look for a matching handler. Control cannot continue at the next statement in this constructor.]),
  ("~File() { std::println(\"close\"); }", [Clean up completed parts on the way out. `file` prints `close`. There’s no completed `Reader` to destroy. The handler prints `caught`.]),
  [This is the reason to give an acquired resource its own fully constructed owner immediately. If `Reader` kept only a raw file descriptor and put all cleanup in `~Reader`, a throw in this body could bypass that cleanup entirely.],
  "throw std::runtime_error(\"bad\");", "~", "reader\\nclose",
  [Construction now finishes. At the end of the `try` block the enclosing destructor body prints `reader`, then member destruction prints `close`. The handler is skipped.],
  "RAII.", [Resource acquisition is initialization. As soon as acquisition succeeds, put the resource in an owner such as `std::ifstream` or `std::unique_ptr`. Cleanup in the enclosing destructor alone misses this path.])

#lesson(52, "Transfer the handle", "unique_ptr", 22,
```cpp
#include <memory>
#include <print>
#include <vector>

struct Job { int id; };
using Owner = std::unique_ptr<Job>;

int main() {
    std::vector<Owner> jobs;
    jobs.push_back(
        std::make_unique<Job>(42));
    Job* watch = jobs.front().get();
    jobs.reserve(jobs.capacity() + 1);
    std::println("{}",
        watch == jobs[0].get());
    std::println("{}", watch->id);
}
```,
  "true\\n42",
  [#flow([vector slot],[`unique_ptr`],[`Job`]) The vector stores the handles. Relocation moves each handle without relocating its pointee. A pointer to the vector element would be invalidated; `watch` points one level farther.],
  "Which address did you save?",
  [Sketch two storage regions. The vector’s buffer contains a `unique_ptr<Job>`. Somewhere else there is a `Job` containing 42. The pointer value stored inside the vector element leads to that separate object.],
  ("jobs.front()", [Gives a reference to the first handle in the buffer. Saving its address would tie the observer to that buffer.]),
  ("Job* watch = jobs.front().get();", [Extracts a copy of the stored `Job*`. This is what `watch` keeps. Copying a raw pointer doesn’t add an owner.]),
  ("jobs.reserve(jobs.capacity() + 1);", [The request exceeds capacity. The vector allocates space, moves the handle there and destroys the emptied old handle. No `Job` has to move.]),
  [The final dereference is legal because the relocated handle still owns the job. Stability across vector growth isn’t stability across deletion: erasing the owning element would destroy this job even if the vector kept exactly the same capacity.],
  "watch->id", "(*jobs.front()).id", "true\\n42",
  [Dereference the current owner instead of the observer. Both paths reach the very same job, so the second answer is still 42.],
  "Lifetime.", [`get()` borrows. Erasing the sole owner destroys the job. `release()` instead gives up ownership without destroying it; don’t use it to satisfy an observing API.])

#lesson(53, "A deleter is part of the type", "deleter", 51,
```cpp
#include <memory>
#include <print>

struct Slot { bool busy{}; };
struct Return {
    void operator()(Slot* s) const
        noexcept {
        s->busy = false;
    }
};
using Lease =
    std::unique_ptr<Slot, Return>;

int main() {
    Slot slot{true};
    {
        Lease hold{&slot};
        std::println("{}", hold->busy);
    }
    std::println("{}", slot.busy);
}
```,
  "true\\nfalse",
  [`Lease` owns the obligation to return a slot. Destruction invokes the stored deleter’s `operator()` with `&slot`. The deleter must not throw.],
  "Ownership of a responsibility",
  [`Slot` is a local variable. Nobody should call `delete` on its address. The operation paired with acquiring this resource is returning it to the available state. The second template argument tells `unique_ptr` how to do that.],
  ("void operator()(Slot* s) const noexcept", [This class defines `operator()`. An expression such as `Return{}(&slot)` constructs a function object and immediately calls it.]),
  ("Lease hold{&slot};", [Store the address along with a default-constructed deleter. The arrow operator exposes the slot, whose flag starts true.]),
  ("s->busy = false;", [The nonempty handle calls its deleter with the stored address. The deleter writes false. The slot itself is still alive in the outer scope.]),
  [The order of the declarations is part of the safety argument. If a lease escaped this scope, sharing the address would not extend the slot’s lifetime. Its eventual cleanup could attempt to write into an object that no longer exists.],
  "hold->busy", "hold.release()->busy", "true\\ntrue",
  [`release()` hands back the pointer and empties the handle without calling the deleter. Both lines now print `true`. The caller has taken responsibility for returning the slot.],
  "Lifetime.", [The pool must outlive the lease. A plain `unique_ptr<Slot>` would wrongly call `delete` on this slot.])

#lesson(54, "Watch without retaining", "weak_ptr", 82,
```cpp
#include <memory>
#include <print>

struct Panel { int hits{}; };

int main() {
    auto p = std::make_shared<Panel>();
    auto click = [w = std::weak_ptr{p}] {
        if (auto live = w.lock())
            std::println("hit {}",
                ++live->hits);
        else
            std::println("closed");
    };
    click();
    p.reset();
    click();
}
```,
  "hit 1\\nclosed",
  [The capture constructs a weak observer. `lock()` atomically attempts to acquire a strong owner. If it succeeds, `live` keeps the panel alive through the branch. `reset()` drops the last strong owner after the first call.],
  "The callback’s two outcomes",
  [`make_shared` establishes shared ownership. Imagine a control block recording whether any strong owners remain. The closure holds a weak observer of that group. It can outlive the `Panel` without keeping the panel itself alive.],
  ("if (auto live = w.lock())", [`lock()` obtains a strong owner while `p` still exists. `live` keeps the panel alive through the increment and print.]),
  ("p.reset();", [The local `live` is gone. Resetting `p` now releases the last strong owner and destroys the panel. The weak observer remains usable.]),
  ("std::println(\"closed\");", [The expired group cannot supply another owner. `lock()` returns an empty handle. The condition fails and prints `closed`.]),
  [Checking `expired()` first wouldn’t reserve a lifetime for the next operation. The attempt to acquire ownership is a single atomic decision in `lock()`. That protects the object’s lifetime; two simultaneous increments of `hits` would still need synchronization.],
  "p.reset();", "~", "hit 1\\nhit 2",
  [`p` now survives both calls. Both attempts acquire the same panel, and the second increment changes its stored count from 1 to 2.],
  "Why it matters.", [A callback stored by a panel that captures its own `shared_ptr` creates an ownership cycle. Use a weak capture for a non-owning edge. Lifetime control doesn’t synchronize field access.])

#lesson(55, "One owner, two addresses", "aliasing pointer", 54,
```cpp
#include <memory>
#include <print>

struct Data { int id; int count; };

int main() {
    auto d = std::make_shared<Data>(7, 9);
    std::shared_ptr<int> id{d, &d->id};
    std::shared_ptr<int> n{d, &d->count};
    d.reset();
    std::println("{} {}", *id, *n);
    std::println("{}", id == n);
    std::println("{}", id.use_count());
}
```,
  "7 9\\nfalse\\n2",
  [#flow([`id` → 7],[one control block],[`n` → 9]) An aliasing constructor stores the supplied pointer but shares the owner’s control block. The two remaining handles keep the enclosing `Data` alive. Equality compares stored pointers.],
  "A handle answers two questions",
  [A useful model of `shared_ptr` has two entries: which ownership group do I belong to, and which address should `get()` return? The aliasing constructor lets you specify these separately.],
  ("std::shared_ptr<int> id{d, &d->id};", [Copy the ownership group from `d`, but store the address of the integer `id`. Dereferencing the new handle reads 7.]),
  ("std::shared_ptr<int> n{d, &d->count};", [Join the same group with the address of `count`. There are now three owners, two of which expose integers.]),
  ("d.reset();", [Drop one owner. Two still keep the entire `Data` alive. Equality compares their stored pointers, so the result is false.]),
  [When the last owner goes away, cleanup destroys the complete `Data`, not one of its fields. This works because the fields live as long as the object. Aliasing a vector element would require an extra guarantee that the element stays at its address.],
  "&d->count", "&d->id", "7 7\\ntrue\\n2",
  [Now both handles expose the first field, so equality becomes true. The owner count stays at two because no handle was added or removed.],
  "Not a pin.", [Aliasing a vector element can keep the vector alive without preventing it from reallocating its buffer. The stored address can still expire.])

#lesson(56, "Virtual dispatch", "override", 57,
```cpp
#include <memory>
#include <print>

struct Sink {
    virtual void write(int) = 0;
    virtual ~Sink() = default;
};
struct Log final : Sink {
    void write(int n) override {
        std::println("log {}", n);
    }
    ~Log() override {
        std::println("closed");
    }
};
int main() {
    std::unique_ptr<Sink> s =
        std::make_unique<Log>();
    s->write(7);
}
```,
  "log 7\\nclosed",
  [`= 0` declares a pure virtual function. `Sink` is abstract. `Log` publicly derives from it; `final` forbids further derivation. `override` checks the signature against a base virtual. The call reaches `Log` through `Sink*`.],
  "Which destructor is selected?",
  [`make_unique<Log>()` makes a concrete `Log`. Converting its owner to `unique_ptr<Sink>` transfers the pointer. The object itself is still a `Log`. Its base interface and its runtime behavior come from different declarations.],
  ("virtual void write(int) = 0;", [The pure virtual declaration makes `Sink` abstract. You can use a pointer to it but cannot instantiate a bare `Sink`.]),
  ("s->write(7);", [The static type makes `write(int)` available. Virtual dispatch selects the final overrider for this object: `Log::write`.]),
  ("virtual ~Sink() = default;", [The default deleter uses a `Sink*`. Virtual destruction enters `~Log()` first, printing `closed`, then completes the base cleanup.]),
  [`override` asks the compiler to check a relationship, not merely a spelling. A difference in the parameter types or the method’s const qualification can introduce another function instead of supplying the required implementation.],
  "void write(int n) override", "void write(long n) override", "!",
  [The signature no longer matches. `override` diagnoses the mistake at the declaration. `Log` also lacks the required implementation and remains abstract.],
  "Deletion.", [The default deleter here deletes through `Sink*`. A public virtual destructor ensures derived cleanup. A base that forbids such deletion can instead have a protected nonvirtual destructor.],
  repair: ("An override that misses", "marked 'override', but does not override",
    "virtual void write(int) = 0;", "virtual void write(long) = 0;", "log 7\\nclosed",
    [Now the base and derived signatures agree on `long`. The call can convert the integer argument 7 to `long`; matching an override could not use that conversion. This changes the base contract for every implementation. For a fixed interface, correct the derived method instead.]))

#lesson(57, "Where slicing happens", "slicing", 56,
```cpp
#include <print>

struct Event {
    virtual int code() const {
        return 1;
    }
    virtual ~Event() = default;
};
struct Click : Event {
    int code() const override {
        return 2;
    }
};
int main() {
    Click c;
    Event copy = c;
    const Event& ref = c;
    std::println("{} {}",
        copy.code(), ref.code());
}
```,
  "1 2",
  [`copy` is a new `Event` built from the base subobject of `c`. The derived portion is *sliced off*. The reference instead binds to that subobject inside the original `Click`, preserving virtual dispatch.],
  "Locate the base subobject",
  [The `Click` object includes an `Event` base. A conversion to a base reference finds that subobject inside the existing `Click`. Initializing a base object by value does something extra: it constructs a separate, complete `Event`.],
  ("Event copy = c;", [The `Event` copy constructor uses the base part of `c`. There’s no destination for any derived part, even if the derived class had data.]),
  ("const Event& ref = c;", [Bind directly to the base subobject. The enclosing object is still the original `Click`.]),
  ("copy.code(), ref.code()", [Both calls use a virtual function. The complete object reached through `copy` is an `Event`; the one reached through `ref` is a `Click`.]),
  [Slicing can change behavior even when the derived class adds no fields. A common hidden site is a function declared `void log(Event e)`: the slice happens when the parameter is initialized, before the first line of logging code.],
  "Event copy = c;", "auto copy = c;", "2 2",
  [Deduction gives the copy type `Click`. There are still two separate objects, but both now dispatch to `Click::code` and report 2.],
  "Look for hidden copies.", [`void send(Event)` slices too. Use `const Event&` for a synchronous borrow. For a collection of independently owned derived objects, `vector<unique_ptr<Event>>` is one option.])

#lesson(58, "Hiding a whole overload set", "using Base::f", 59,
```cpp
#include <print>
#include <string_view>

using Text = std::string_view;
struct Base {
    Text put(int) { return "int"; }
};
struct A : Base {
    Text put(double) { return "real"; }
};
struct B : Base {
    using Base::put;
    Text put(double) { return "real"; }
};

int main() {
    std::println("{} {}",
        A{}.put(1), B{}.put(1));
}
```,
  "real int",
  [Lookup precedes overload resolution. For `A`, the base overload isn’t a candidate; the integer converts to `double`. For `B`, `using` restores it and the exact match wins. No virtual calls are involved.],
  "Lookup happens before ranking",
  [For `obj.put(1)` the compiler must first decide which declarations named `put` are visible through the object’s type. Only then can it compare the conversion costs for the integer argument.],
  ("A{}.put(1)", [Lookup finds a declaration in `A` and stops. The only candidate takes `double`. Converting the integer to double is legal.]),
  ("using Base::put;", [`using Base::put;` makes the inherited overload participate alongside the newly declared one. Both are viable.]),
  ("B{}.put(1)", [Passing 1 to an `int` parameter is an exact match. Passing it to `double` needs a conversion. `Base::put` wins here.]),
  [No virtual dispatch is involved. Hiding is about finding a name, while overriding is about implementing a virtual function. A derived overload can accidentally hide a useful base overload even when their parameter lists look completely unrelated.],
  "B{}.put(1)", "B{}.put(1.0)", "real real",
  [The two candidates in `B` are unchanged. The new argument has type `double`, making the derived function the exact match. Both calls now return `real`.],
  "Overriding.", [`override` checks a virtual signature. It won’t restore overloads. Missing `const` can prevent overriding.])

#lesson(59, "Defaults bind statically", "protected", 58,
```cpp
#include <print>

struct Base {
    virtual ~Base() = default;
    int run() const { return step(); }
protected:
    virtual int step(int n = 2) const {
        return n;
    }
};
struct Task : Base {
    int step(int n = 4) const override {
        return n * 3;
    }
};
int main() {
    Task t;
    std::println("{} {}",
        t.run(), t.step());
}
```,
  "6 12",
  [`run` calls through `Base` with its default 2. Virtual dispatch selects `Task::step`. Calling `t.step()` directly sees the derived default 4. `protected` lets a derived class use the base hook; the override here is public.],
  "Expand the missing arguments",
  [Virtual dispatch selects an implementation at runtime. Default arguments are supplied according to the declaration visible at the call site. Write out the missing arguments before following any virtual calls.],
  ("int run() const { return step(); }", [This inherited function runs the body of `Base::run`. Inside it, `this` has type `const Base*`. The visible default makes the call `step(2)`.]),
  ("return n * 3;", [The object is a `Task`. Its override receives the already supplied 2 and multiplies it by 3. The result is 6.]),
  ("t.step()", [Here the call is written through a `Task`. Its declaration supplies 4. The very same override computes 12.]),
  [`protected` lets code in the base call its own hook. The override happens to be public, so `main` can call it directly through `t`. Access is checked using the declaration at the call site, too.],
  "return step();", "return step(4);", "12 12",
  [Both routes now pass 4. A common interface puts the default in one public wrapper and requires an explicit argument on the virtual hook.],
  "Stable interface.", [Put the default on one public, nonvirtual wrapper. Pass an explicit value from the wrapper to a virtual hook without defaults.])

#lesson(60, "Checked downcasts", "dynamic_cast", 88,
```cpp
#include <print>

struct Source {
    virtual ~Source() = default;
};
struct Seekable : Source {
    int offset{42};
};

int position(const Source& src) {
    using S = const Seekable;
    if (auto p = dynamic_cast<S*>(&src))
        return p->offset;
    return -1;
}
int main() {
    std::println("{} {}",
        position(Source{}),
        position(Seekable{}));
}
```,
  "-1 42",
  [The virtual destructor makes `Source` polymorphic. The pointer form checks the runtime relationship and returns null on failure. `dynamic_cast<const Seekable&>(src)` would throw `std::bad_cast` instead.],
  "Ask about the complete object",
  [`position` has permission to read a `Source`. It needs stronger evidence before it can read a `Seekable` member. The virtual destructor makes the base polymorphic, enabling the runtime check used by this downcast.],
  ("using S = const Seekable;", [Expand the alias: this is `const Seekable*`. The cast must keep the read-only qualification of the input path.]),
  ("position(Source{})", [The argument is a complete base object. No enclosing `Seekable` exists. The cast returns null and execution reaches `return -1`.]),
  ("position(Seekable{})", [The reference denotes a base within a `Seekable`. The cast finds the derived object and supplies the correct pointer. Its offset is 42.]),
  [The two temporaries survive their calls, and `position` returns an integer rather than keeping a pointer. Using a reference as the cast target instead would change the failure channel: `dynamic_cast<const Seekable&>(src)` throws `std::bad_cast` on failure.],
  "position(Source{})", "position(Seekable{})", "42 42",
  [Both arguments now contain the required derived object. The static parameter type of `position` is identical in both calls, yet the first result changes.],
  "Static downcast.", [`static_cast` skips that check. You must know the object really is of the derived type. For a fixed set, consider `std::variant`.])

#lesson(61, "Decode Pimpl", "incomplete type", 41,
```cpp
#include <memory>
#include <print>

class Meter {
    struct Impl;
    std::unique_ptr<Impl> p_;
public:
    Meter();
    ~Meter();
    int read() const;
};
struct Meter::Impl { int n{7}; };
Meter::Meter()
    : p_(std::make_unique<Impl>()) {}
Meter::~Meter() = default;
int Meter::read() const { return p_->n; }
int main() {
    Meter m;
    std::println("{}", m.read());
}
```,
  "7",
  [`struct Impl;` is a forward declaration. Pimpl stores a pointer to the implementation. `Meter` has a known layout even while `Impl` is incomplete. The out-of-class definitions typically live in the implementation file.],
  "A name before a definition",
  [At `struct Impl;` the compiler learns that `Meter::Impl` names a class, but not its members or size. This is an *incomplete type*. You can declare pointers to one before you could put one directly inside `Meter`.],
  ("std::unique_ptr<Impl> p_;", [The handle member has a known layout. Clients can reserve space for `Meter` and generate calls to its declared functions.]),
  ("struct Meter::Impl { int n{7}; };", [Define `Meter::Impl`. Now `make_unique` knows how much space is needed and `read` knows where to find `n`.]),
  ("Meter::~Meter() = default;", [Default it here, where the implementation is complete. Generating member cleanup can now instantiate the default deleter correctly.]),
  [This boundary can reduce recompilation: a change to private fields in the source file needn’t change the header. The example pays for an allocation and a pointer traversal. A user-declared destructor also affects move generation; revisit #ref(40).],
  "std::unique_ptr<Impl> p_;", "Impl p_;", "!",
  [The compiler must lay out an embedded object immediately. The forward declaration doesn’t supply enough information, so the member declaration fails.],
  "Why the destructor is here.", [The default deleter needs a complete `Impl` when invoked. Define `~Meter` after `Impl`. That user-declared destructor also suppresses implicit moves; declare them if needed.],
  repair: ("An incomplete field", "field 'p_' has incomplete type 'Meter::Impl'",
    "Impl p_;", "std::shared_ptr<Impl> p_;", "7",
    [The handle has a known size. Here the existing `make_unique` result can transfer ownership into a shared handle. This is a design change: copying a `Meter` can now share its state. Keep the original unique owner when sharing would be wrong.]))

#lesson(62, "Dispatch during construction", "virtual calls", 56,
```cpp
#include <print>

struct Device {
    Device() { report(); }
    virtual ~Device() { report(); }
    virtual void report() {
        std::print("base ");
    }
};

struct Disk : Device {
    int id{7};
    void report() override {
        std::print("{} ", id);
    }
};

int main() {
    Disk disk;
    Device& d = disk;
    d.report();
}
```,
  "base 7 base",
  [All three calls are virtual calls on the same complete object or its base part. The first and last occur while the base class is running its own construction or destruction. At those times the derived implementation is not the one selected.],
  "Trace which part is ready",
  [Start at `Disk disk;`. Before the integer member of `Disk` is initialized, its `Device` base must be constructed. At the other end of the scope the order reverses.],
  ("Device() { report(); }", [During the base constructor, virtual calls on this object dispatch within the class currently under construction. The call selects `Device::report`. It cannot rely on the disk’s still-uninitialized `id`.]),
  ("d.report();", [Construction has completed. The reference exposes the base interface, but the complete object is a `Disk`. Its override reads the initialized member and prints 7.]),
  ("virtual ~Device() { report(); }", [The implicit `Disk` destructor has already finished its derived work by the time this body runs. Virtual dispatch from the base destructor again selects the base implementation.]),
  [This is why a base constructor is a poor place for a “configure the subclass” hook. A factory can construct the complete object first and only then call a virtual operation. A pure virtual call on the object under construction or destruction is not a usable fallback.],
  "d.report();", "d.Device::report();", "base base base",
  [The explicit class qualification suppresses virtual dispatch at that call. This time even the fully constructed disk runs the base implementation. The other two calls follow the same construction and destruction rules as before.],
  "Separate questions.", [A virtual destructor allows destruction through a base pointer to reach the derived destructor. It does not make virtual calls *inside* the base destructor dispatch back into the destroyed derived part.])

#lesson(63, "Keep a request alive", "shared_from_this", 82,
```cpp
#include <memory>
#include <print>

struct Request :
  std::enable_shared_from_this<Request> {
    int id{7};

    auto later() {
        return [me = shared_from_this()] {
            std::println("{} {}",
                me->id, me.use_count());
        };
    }
    ~Request() { std::println("done"); }
};

int main() {
    auto p = std::make_shared<Request>();
    auto run = p->later();
    p.reset();
    run();
}
```,
  "7 1\\ndone",
  [The callback runs after the caller drops its handle. Its capture shares ownership of the original request. The object survives the reset and dies only when the callback itself is destroyed.],
  "Where does the second owner come from?",
  [`this` is a pointer to the object, not a pointer to its ownership bookkeeping. The public `enable_shared_from_this` base lets the first suitable shared owner establish a connection to its ownership group. In this program `make_shared` has completed before that connection is used.],
  ("me = shared_from_this()", [Obtain another `shared_ptr` in the existing group and store it in the closure. The callback now owns a handle rather than just borrowing `this`. The local `p` and the closure both keep the request alive.]),
  ("p.reset();", [Drop the caller’s ownership. The closure is still in scope, so the object is not destroyed. Constructing an independent `shared_ptr<Request>(this)` would have created a second group trying to delete the same object.]),
  ("run();", [The callback reads id 7 and sees one strong owner in this single-threaded trace. Calling the closure doesn’t release its capture. On scope exit the closure’s destruction drops that last owner, causing `done` to print.]),
  [Calling `shared_from_this()` too early, for example in this object’s constructor, would find no established owner and throw `std::bad_weak_ptr`. An automatic `Request` with no shared owner would have the same problem.],
  "p.reset();", "~", "7 2\\ndone",
  [The caller now retains its handle through the call. The closure is destroyed before `p`, so the count is two during the call and cleanup occurs when `p` dies. The last line alone would not reveal which owner released the request.],
  "Where is the callback stored?", [If the request itself kept this closure, the strong capture could keep the request alive indefinitely. A weak capture lets a queued operation observe cancellation instead.],
  revisit: ((55, "Shared owners"), (54, "Weak captures")))

#lesson(64, "Copy a dynamic type", "clone", 57,
```cpp
#include <memory>
#include <print>

struct Shape {
    virtual ~Shape() = default;
    virtual std::unique_ptr<Shape>
        clone() const = 0;
    virtual int area() const = 0;
};
struct Square final : Shape {
    int side{3};
    std::unique_ptr<Shape>
    clone() const override {
        return std::make_unique<Square>(
            *this);
    }
    int area() const override {
        return side * side;
    }
};
int main() {
    Square s;
    const Shape& view = s;
    auto copy = view.clone();
    s.side = 4;
    std::println("{} {}", view.area(),
                 copy->area());
}
```,
  "16 9",
  [The caller knows only the `Shape` interface. Copying through it should preserve the concrete kind of shape and give the caller a separate object. A virtual constructor doesn’t exist. A virtual member can choose which constructor to call.],
  "Who knows what to copy?",
  [The object knows its dynamic type through virtual dispatch. The caller knows how to keep and destroy the returned owner. Follow the handoff at `return`.],
  ("auto copy = view.clone();", [The const reference still refers to a `Square`. The override runs on that object. The declared return type makes `copy` a `unique_ptr<Shape>`.]),
  ("std::make_unique<Square>(\n    *this)", [Inside the override, `*this` is a const `Square` lvalue. It supplies the source for the square’s copy constructor. The new square starts with its own side of 3.]),
  ("s.side = 4;", [The reference still sees the original, so its area becomes 16. The separately allocated copy still computes 9. The base’s virtual destructor permits deletion through the returned base pointer.]),
  [The override returns the same smart pointer type as the base declaration. Covariant returns for certain raw pointers and references do not extend to `unique_ptr`. The conversion of the owner happens inside the function.],
  "s.side = 4;", "s.side = 2;", "4 9",
  [Only the first area changes. Sharing the original instead would have made both reads follow the new side.],
  "Depth of copying.", [The clone is as independent as the derived copy constructor makes it. A shared pointer member would still share its pointee unless that constructor chose a deeper copy.])

#lesson(65, "Editing the live settings", "shared_ptr", 39,
```cpp
#include <memory>
#include <print>

int main() {
    auto live = std::make_shared<int>(5);
    auto draft = live;
    int proposed{9};
    *draft = proposed;
    std::println("{} {}", *live, *draft);
}
```,
  "9 9",
  [A preview must allow edits without changing the active setting. Both integers print as 9 before any commit. The owners are distinct objects. The integers they reach are not.],
  "Count allocations, then handles",
  [Start with one allocation containing the managed integer. Follow the copy of the smart pointer separately from the write through it.],
  ("auto draft = live;", [The new handle joins the same ownership group and stores the same pointer. Copying a `shared_ptr` does not call the managed object’s copy constructor.]),
  ("*draft = proposed;", [Dereference first, then assign an integer. This changes the shared object. Reassigning `draft` itself would instead change which object that handle owns.]),
  ("*live, *draft", [Both expressions read that object after the write. Neither the count of owners nor the fact that the original handle was left untouched makes this a snapshot.]),
  [Sharing solves a lifetime problem. A preview needs a separate value. If the real configuration contains nested shared objects, decide which of those may legitimately remain shared.],
  "= live;", "= std::make_shared<int>(*live);", "5 9",
  [Initialize another integer from the current value. Now `draft` owns a separate object before any proposal is applied. For such a small setting an ordinary local integer would be simpler.],
  "Test isolation.", [Proposing the existing value cannot distinguish sharing from copying. Verify the live setting after a different proposal, even if the preview is then discarded.],
  review: ("An uncommitted update leaks through", "{9}", "{5}", "5 5", "{0}", "0 0", "5 0"))

// Chapter 05
#lesson(66, "Capacity isn’t size", "reserve / resize", 15,
```cpp
#include <print>
#include <vector>

int main() {
    std::vector<int> v;
    v.reserve(8);
    std::println("{} {}", v.size(),
                 v.capacity() >= 8);
    v.resize(3, 4);
    v.push_back(7);
    v.resize(2);
    std::println("{} {}",
        v.size(), v.back());
}
```,
  "0 true\\n2 4",
  [#flow([`reserve` \ 0 live],[`resize` \ 4 4 4],[append \ 4 4 4 7],[shrink \ 4 4]) `capacity()` is the element count the vector can reach before it needs more storage. Only `size()` elements exist. Growing with `resize` constructs elements. Shrinking destroys a suffix without reducing capacity.],
  "Count live elements only",
  [Let the vector keep two numbers in your mental model: how many elements it manages and how many it could hold before another allocation is needed. An index is valid only when it is less than the first number.],
  ("v.reserve(8);", [Capacity becomes at least 8. Size stays zero. Even if a buffer exists, the vector offers no element at index zero.]),
  ("v.resize(3, 4); v.push_back(7);", [`resize(3, 4)` appends three copies of 4. `push_back(7)` constructs one more integer. The sequence is now `[4, 4, 4, 7]`.]),
  ("v.resize(2);", [`resize(2)` removes a suffix, leaving just the two leading fours as the live sequence. `back()` now refers to the second 4.]),
  [Reducing the size doesn’t give the capacity back. This is useful for buffers that are cleared and reused. It also explains why reading an old index can appear to work in a debugger: memory can still be present even though the vector contract forbids the access.],
  "v.resize(2);", "v.resize(6);", "0 true\\n6 0",
  [This overload grows the sequence by two default-inserted elements. With this allocator the new integers are zero. The last line becomes `6 0`.],
  "Filling a buffer.", [If a function writes through `data()`, give it live writable elements first. Resize to the maximum count, call it, validate the reported count, then resize to the amount written.])

#lesson(67, "Erase while traversing", "erase / erase_if", 100,
```cpp
#include <print>
#include <vector>

int main() {
    std::vector v{3, 0, 0, 7, -1};
    for (auto it = v.begin();
         it != v.end(); ) {
        if (*it == 0)
            it = v.erase(it);
        else
            ++it;
    }
    auto count = std::erase_if(v,
        [](int n) { return n < 0; });
    std::println("{}: {} {}",
        count, v[0], v[1]);
}
```,
  "1: 3 7",
  [Vector erasure invalidates positions at and after the removed element, including the old `end()`. `erase` returns the next survivor’s position or the new end. Advancing again would skip the second zero.],
  "Don’t skip the replacement",
  [Start with `[3, 0, 0, 7, -1]`. Erasing from the middle closes a gap by shifting the following elements left. The iterator passed to `erase` is invalidated. The function supplies a fresh one for the next decision.],
  ("else ++it;", [Keep 3. This path advances the iterator explicitly. The loop header has no automatic increment.]),
  ("it = v.erase(it);", [Erase the first zero. The vector now contains `[3, 0, 7, -1]`. The returned iterator points at the second zero, now at index 1.]),
  ("if (*it == 0)", [Erase that zero too. The returned iterator now points at 7. Keep 7 and −1, reaching the current end.]),
  [Repeated middle erasures can move the same survivors many times. `std::erase_if` on a vector instead compacts the survivors and erases the leftover tail. Its return value counts only its own removals, hence 1 for the negative element.],
  "if (*it == 0)", "if (*it <= 0)", "0: 3 7",
  [The manual loop now removes −1 as well. Erasing the last element returns the new end. The second pass removes nothing and reports zero.],
  "Prefer the direct operation.", [For this entire filter, `std::erase_if(v, [](int n) { return n <= 0; });` avoids repeatedly shifting the same suffix. It returns the number removed.])

#lesson(68, "A lookup that writes", "map::find", 71,
```cpp
#include <map>
#include <print>
#include <string>

int main() {
    std::map<std::string, int> m{
        {"red", 4}
    };
    if (auto it = m.find("red");
        it != m.end())
        ++it->second;
    std::println("{}",
        m.contains("blue"));
    int n = m["blue"];
    std::println("{} {} {}",
        m.at("red"), n, m.size());
}
```,
  "false\\n5 0 2",
  [`find` returns an iterator to a pair or `end()`. `first` is the const key and `second` is the mapped value. `contains` reports membership. On a miss, `[]` inserts; here its integer is value-initialized to zero.],
  "The price of a missing key",
  [The element type in this map is a pair. `first` holds the const key. `second` holds the writable count. Different access functions make different promises about what happens when a key has no pair.],
  ("++it->second;", [The iterator names the pair for `red`. `it->second` means `(*it).second`. Incrementing changes the stored 4 to 5.]),
  ("m.contains(\"blue\")", [Ask only whether `blue` exists. No pair is created, so this prints false and the map still contains one element.]),
  ("int n = m[\"blue\"];", [Missing `blue` causes insertion. The new integer is value-initialized to zero. The operator returns `int&`, from which `n` takes a copy.]),
  [Even a right-hand use of `[]` can allocate and change the container. That’s why a const map has no such overload. If absence is an error, `at` expresses that requirement and throws `std::out_of_range` instead of inventing a value.],
  "int n = m[\"blue\"];", "int n = m[\"red\"];", "false\\n5 5 1",
  [The key is already present, so no new element is constructed. `n` receives the updated count 5 and the map keeps its size of one.],
  "Pick the failure contract.", [`at` throws `std::out_of_range` on a miss. A const map has `at` and `find`, but no subscripting operator. If you need the value, one `find` avoids searching twice.])

#lesson(69, "What try_emplace saves", "try_emplace", 115,
```cpp
#include <map>
#include <print>

int load() {
    std::print("load ");
    return 9;
}
struct Item {
    int n;
    explicit Item(int x) : n(x) {
        std::print("build ");
    }
};
int main() {
    std::map<int, Item> m;
    m.try_emplace(3, 7);
    auto [it, added] =
        m.try_emplace(3, load());
    std::println("{} {}",
        added, it->second.n);
}
```,
  "build load false 7",
  [The first call constructs `Item` directly from 7. The second call still evaluates `load()` before entering `try_emplace`. The key exists, so there is no second construction and `added` is false.],
  "Separate argument evaluation",
  [There are two places work can occur: preparing arguments in the caller and constructing an element inside the map. `try_emplace` can avoid the second. It has no chance to cancel work already done by the caller.],
  ("m.try_emplace(3, 7);", [Key 3 is absent. Construct `Item` in the new entry from 7. Its constructor prints `build`.]),
  ("load()", [Evaluate `load()` to form the second argument. This prints `load` and supplies the integer 9 to the call.]),
  ("m.try_emplace(3, load())", [Key 3 exists. Return an iterator to its entry and `false`. No new `Item` is built, and the old integer remains 7.]),
  [Passing `std::move(x)` as a constructor argument differs from calling an expensive factory. The cast itself doesn’t consume `x`. If the key already exists, this operation needn’t move from that argument. A factory, in contrast, has already run.],
  "try_emplace(3, load())", "try_emplace(4, load())", "build load build true 9",
  [A fresh key requires construction. The trace is `build load build true 9`: the second constructor runs after `load`, using its result.],
  "Ownership.", [`try_emplace(k, std::move(p))` won’t move from `p` on a hit. `emplace` may construct and discard a candidate. To overwrite on a hit, use `insert_or_assign`.])

#lesson(70, "Hash or order?", "unordered_set", 72,
```cpp
#include <print>
#include <set>
#include <unordered_set>

int main() {
    std::set<int> sorted{8, 3, 3, 12};
    auto p = sorted.lower_bound(5);
    if (p != sorted.end())
        std::println("{}", *p);

    std::unordered_set<int> seen;
    seen.reserve(64);
    for (int n : sorted)
        seen.insert(n);
    std::println("{} {}", seen.size(),
                 seen.contains(3));
}
```,
  "8\\n3 true",
  [`set` and `map` identify equivalent keys by the comparator: neither precedes the other. The unordered families use equality and a hash. Equal keys must hash equally; colliding keys needn’t be equal.],
  "Two definitions of a search",
  [One container answers an ordering question: where could 5 go? The other tests membership: is 3 present? Their structures support different operations.],
  ("std::set<int> sorted{8, 3, 3, 12};", [Insertion leaves one instance of each key. Traversal gives 3, 8, 12. The member `lower_bound` searches for the first key not less than 5.]),
  ("auto p = sorted.lower_bound(5);", [The result is 8. The search succeeded in finding a boundary even though the requested value wasn’t present.]),
  ("seen.contains(3)", [A hash selects a bucket. Equality distinguishes candidate keys there. Equivalent keys must have equal hashes; unequal keys may collide.]),
  [`reserve(64)` requests enough buckets for that many elements at the current maximum load factor. It inserts nothing. A hash lookup is constant time on average and linear in the worst case. The ordered set’s member search is logarithmic.],
  "lower_bound(5)", "lower_bound(13)", "3 true",
  [Every key is less than 13. The search returns `end()` and the guard suppresses the first print. Only `3 true` remains.],
  "Iterator stability.", [A rehash invalidates iterators, but keeps pointers and references to elements valid. Reserve before capturing iterators. Iteration order in a hash table is unspecified.])

#lesson(71, "Rename a map key", "extract", 68,
```cpp
#include <map>
#include <print>
#include <utility>

int main() {
    std::map<int, int> m{{1, 9}, {2, 4}};
    auto node = m.extract(1);
    if (node.empty()) return 1;
    node.key() = 2;
    auto r = m.insert(std::move(node));
    if (!r.inserted) {
        std::println("busy {}",
            r.position->second);
        r.node.key() = 3;
        m.insert(std::move(r.node));
    }
    std::println("saved {}", m.at(3));
}
```,
  "busy 4\\nsaved 9",
  [#flow([`1` → 9],[`2` busy],[`3` → 9]) Extraction transfers the node out of the container. On failed insertion into this unique-key map, `r.position` points to the conflict and `r.node` still owns the detached element.],
  "Ownership on a collision",
  [Keys in the map are const because their values determine their positions in the ordering. A node handle temporarily owns an element outside that ordering. The detached key is safe to edit.],
  ("auto node = m.extract(1);", [Remove `(1, 9)` from the map. The handle now owns it. The map still contains `(2, 4)`.]),
  ("auto r = m.insert(std::move(node));", [Insertion fails. `position` points at the existing `(2, 4)`. The rejected `(2, 9)` travels back in `r.node`.]),
  ("r.node.key() = 3;", [Edit the returned handle and move it into the map. The new entry has key 3 and retains the original mapped value 9.]),
  [Why save the whole result? If a collision occurs and you discard the result, its node handle is destroyed at the end of the statement. The rejected element is destroyed with it. Passing a handle with `std::move` doesn’t give automatic rollback.],
  "node.key() = 2;", "node.key() = 3;", "saved 9",
  [The first insertion succeeds. The collision branch is skipped and only `saved 9` is printed. The map still contains its original key 2.],
  "Failure path.", [Discarding the returned object on collision would destroy that extracted element. When transferring between containers, their allocators must compare equal for a nonempty node.])

#lesson(72, "Search by a different type", "lower_bound", 97,
```cpp
#include <algorithm>
#include <iterator>
#include <print>

struct Job { int id; char tag; };

int main() {
    Job jobs[]{{2, 'a'}, {4, 'b'},
               {4, 'c'}, {8, 'd'}};
    auto p = std::ranges::lower_bound(
        jobs, 4, {}, &Job::id);
    if (p != std::end(jobs) && p->id == 4)
        std::println("{}", p->tag);

    auto run = std::ranges::equal_range(
        jobs, 4, {}, &Job::id);
    std::println("{}", run.size());
}
```,
  "b\\n2",
  [`{}` selects the default comparator. `&Job::id` projects each record to its key. `lower_bound` returns the first position not less than 4. It can point at a larger value or the end. `equal_range` gives the half-open run of equivalent keys.],
  "Search a column of records",
  [Read `&Job::id` as a rule for turning a record into a search key. The algorithm applies this *projection* to elements as needed. No temporary array of keys needs to be allocated.],
  ("jobs, 4, {}, &Job::id", [Viewed through the projection the array reads `[2, 4, 4, 8]`. The `{}` argument requests the default less-than comparison.]),
  ("std::ranges::lower_bound", [The first key that isn’t less than 4 is at index 1. The iterator still points at a whole `Job`, so its tag is available.]),
  ("std::ranges::equal_range", [Stop at the first key greater than 4, index 3. The half-open interval from index 1 up to 3 contains two records.]),
  [Binary search relies on the elements being partitioned appropriately for the comparison. Sorting by the projected key establishes that property for all search keys. Sorting by tag alone would not generally do so. Check the end before dereferencing a boundary.],
  "{4, 'c'}", "{5, 'c'}", "b\\n1",
  [The order is still valid and the first match is still `b`. The upper boundary moves left by one because 5 is already greater than 4. The matching range now has size 1.],
  "Precondition.", [Sorting by the same projection and comparator suffices. For `std::map`, prefer its member `lower_bound`; the generic algorithm may advance tree iterators linearly.])

#lesson(73, "The object inside auto", "vector<bool>", 102,
```cpp
#include <print>
#include <vector>

int main() {
    std::vector<bool> flags{true, false};
    auto bit = flags[0];
    bool value = flags[0];
    bit = false;
    std::println("{} {}",
        bool(flags[0]), value);
    for (auto&& b : flags)
        b = true;
    std::println("{}", bool(flags[1]));
}
```,
  "false true\\ntrue",
  [#flow([`bit` \ proxy],[`flags[0]` \ changes],[`value` \ snapshot]) `vector<bool>` can pack several bits into a word. Mutable indexing produces a proxy whose assignment writes a bit. `auto&&` in the loop accommodates both ordinary references and temporary proxies.],
  "A value that behaves like a bit",
  [A machine address usually selects at least a byte. A packed bit may share that byte with several neighbors. To expose assignment syntax, the container can return a proxy holding enough information to find and update one bit.],
  ("auto bit = flags[0];", [Deduction preserves the proxy class. Think of a word address plus a mask. The object is a value, yet still knows where to write.]),
  ("bool value = flags[0];", [The requested type forces conversion. The proxy reads its bit and produces an ordinary independent true value.]),
  ("bit = false;", [The proxy’s assignment operator clears the selected bit. It isn’t just storing a boolean inside a local variable.]),
  [The range-for can bind `auto&&` to each temporary proxy. Using `auto&` would demand an lvalue, while using `bool` would update only a copy. Packing also means writes to neighboring logical elements can touch the same physical word.],
  "bool value = flags[0];", "auto value = bool(flags[0]);", "false true\\ntrue",
  [The explicit conversion happens before deduction. `value` is still a snapshot, so the first two results remain `false true`.],
  "Lifetimes.", [A saved proxy can dangle after reallocation. Convert to `bool` before storing a snapshot. In generic code, an iterator’s reference type needn’t be `value_type&`.])

#lesson(74, "Parse by moving a view", "string_view::find", 113,
```cpp
#include <optional>
#include <print>
#include <string_view>
#include <utility>

using S = std::string_view;
using Fields = std::pair<S, S>;

std::optional<Fields> split(S s) {
    if (s.starts_with("--"))
        s.remove_prefix(2);
    auto i = s.find('=');
    if (i == S::npos) return {};
    return Fields{s.substr(0, i),
                  s.substr(i + 1)};
}
int main() {
    if (auto r = split("--user="); r)
        std::println("{} [{}]",
            r->first, r->second);
}
```,
  "user []",
  [`remove_prefix` changes a local view. `substr(pos, count)` takes a length, not an end index. A position equal to the size yields an empty suffix. Testing `npos` first avoids computing `npos + 1`.],
  "Track the start and length",
  [Treat each view as a starting position plus a count. The input literal has seven visible characters. `split` receives a copy of that description, so changing its start doesn’t change the caller’s text.],
  ("s.remove_prefix(2);", [Confirm the prefix before removing two characters. The local window now covers `user=` and has length five.]),
  ("auto i = s.find('=');", [Search inside the adjusted window. The equals sign is at relative position 4. The first slice takes four characters from position zero.]),
  ("s.substr(i + 1)", [The other slice starts at 4 + 1, exactly the end. This is legal and yields a present field containing zero characters.]),
  [`return {};` on the failure path initializes an empty optional. That differs from returning a pair of empty views, which would be a successful parse of `=`. The caller tests presence before using `->` to reach the pair.],
  "split(\"--user=\")", "split(\"--user\")", "",
  [The delimiter is absent. `find` returns `npos`, the optional stays empty and the program prints nothing. No invalid suffix position is computed.],
  "Borrowed result.", [A literal lives for the program’s duration. Views of a temporary string would dangle after the call statement. Return owning strings if necessary.])

#lesson(75, "Read a format string", "format / println", 176,
```cpp
#include <format>
#include <print>

int main() {
    auto key = std::format(
        "{0}/{1:04}/{0}", "A", 7);
    std::println("{}", key);
    std::println("{{{:#x}}}", 42);
    std::println("[{:>7.{}f}]", 3.5, 2);
}
```,
  "A/0007/A\\n{0x2a}\\n[   3.50]",
  [`0` selects the first argument. `1:04` selects the second and zero-pads it to width four. Doubled braces emit literal braces; `#x` requests a hexadecimal prefix. The last field aligns right in seven columns, with precision 2 taken from the next argument.],
  "Parse the braces in layers",
  [For each replacement field, first decide which argument it consumes. Then read the part after the colon as instructions for formatting that argument. Punctuation outside a field normally goes straight to the result.],
  ("{1:04}", [Choose argument 1, the second argument after the pattern. Pad its decimal digits with zeros to a minimum width of four.]),
  ("{{{:#x}}}", [The outer pairs `{{` and `}}` each supply one literal brace. The middle field formats 42 in lowercase hexadecimal with the `0x` prefix.]),
  ("{:>7.{}f}", [Format the first value as fixed-point. The nested field takes 2 from the next argument as precision. Right-align the four characters `3.50` in seven columns.]),
  [`std::format` gives you a string to keep. `println` sends formatted text to the output and adds a newline. Width is a minimum: a long value isn’t silently cut off to make it fit.],
  "{1:04}", "{1:02}", "A/07/A\\n{0x2a}\\n[   3.50]",
  [The integer now needs just one leading zero. The first line becomes `A/07/A`. The indexed field `{0}` still selects the same string twice.],
  "Dynamic patterns.", [Literals are checked at compile time. In C++23, use `std::vformat(pattern, std::make_format_args(x))` for runtime text with a live lvalue `x`. Bad syntax can throw `std::format_error`.])

#lesson(76, "The stream kept a newline", "getline / ws", 105,
```cpp
#include <iostream>
#include <sstream>
#include <string>

int main() {
    std::istringstream in{
        "2\n  red fox\nblue\n"};
    int count{};
    if (!(in >> count)) return 1;
    std::string s;
    std::getline(in, s);
    std::cout << '[' << s << "]\n";
    while (std::getline(in, s))
        std::cout << '[' << s << "]\n";
}
```,
  "[]\\n[  red fox]\\n[blue]",
  [`>>` parses the number but leaves the newline. The first `getline` consumes that delimiter. Later calls preserve leading spaces. Testing extraction handles a final line without a newline. Each `<<` writes to `cout` and returns the stream for the next insertion.],
  "Follow the input cursor",
  [Extraction and line reading implement different grammars. `>>` for an integer normally skips leading whitespace, then consumes a number. `getline` reads from the current position until a delimiter, including any leading spaces as data.],
  ("in >> count", [The integer is 2. The next character is the newline terminating its line. The stream is still usable.]),
  ("std::getline(in, s);", [`getline` finds its delimiter immediately. It consumes the newline and stores no characters. The read counts as a success.]),
  ("while (std::getline(in, s))", [The next call stores two spaces and `red fox`. The following call stores `blue`. A final attempt finds no characters and stops the loop.]),
  [`while (std::getline(in, s))` tests the stream after the attempted read. A last line can be delivered even when reading it discovers end-of-file. Testing `eof()` in advance cannot tell you whether the next extraction will succeed.],
  "std::getline(in, s);", "std::getline(in >> std::ws, s);", "[red fox]\\n[blue]",
  [`std::ws` consumes the newline and both leading spaces before the first line read. There are now two outputs, `[red fox]` and `[blue]`.],
  "Choose deliberately.", [`std::getline(in >> std::ws, s)` also consumes indentation and blank lines. If only the rest of the header line is disposable, use `ignore` through the next newline instead.])

#lesson(77, "Count bytes, not glyphs", "sv / char8_t", 26,
```cpp
#include <print>
#include <string_view>

using namespace std::string_view_literals;

int main() {
    auto raw = "A\0B"sv;
    std::string_view prefix{raw.data()};
    auto accent = u8"\u00e9"sv;

    std::println("{} {}", raw.size(),
                 prefix.size());
    std::println("{}", accent.size());
}
```,
  "3 1\\n2",
  [The literal for `raw` has four array elements: `A`, a zero byte, `B`, and the terminating zero. One view keeps the three data bytes. A second view of that same storage reports only one. The third view measures a UTF-8 encoding.],
  "Who supplied the length?",
  [The suffix `sv` calls a standard literal operator. The using-directive brings that suffix into scope. The operator gets a pointer and a length directly from the literal, including any embedded zero and excluding the final terminator.],
  ("auto raw = \"A\\0B\"sv;", [This deduces `std::string_view`. It stores the length 3. Reading `raw[2]` would give `B`, despite the zero immediately before it. No scan for a terminator was necessary.]),
  ("std::string_view prefix{raw.data()};", [This constructor gets only a character pointer. It must discover the length, so the first zero ends its search. The pointer still points at the original `A`. It was the size information that got lost.]),
  ("auto accent = u8\"\\u00e9\"sv;", [The `u8` prefix requests UTF-8 and gives the literal elements type `char8_t`. This suffix therefore returns `std::u8string_view`. The code point U+00E9, é, needs two UTF-8 code units.]),
  [`size()` measures elements of the view’s character type. A UTF-8 character can need multiple elements, and a single displayed symbol can combine several code points. Cutting a byte range at an arbitrary index can split an encoding sequence.],
  "u8\"\\u00e9\"sv", "u8\"e\\u0301\"sv", "3 1\\n3",
  [Here the accent is a separate combining code point after an ordinary `e`. One byte plus two gives three. A reader may see the same letter, but these sequences have different lengths and different bytes.],
  "Passing a slice.", [`data()` alone is appropriate only when the consumer’s termination contract is satisfied. To preserve embedded zeros, use an interface accepting a count too.])

#lesson(78, "Pick the next queued job", "priority_queue", 90,
```cpp
#include <print>
#include <queue>
#include <tuple>
#include <vector>

struct Job { int time, id; };
struct Later {
    bool operator()(Job a, Job b) const {
        return std::tie(a.time, a.id)
             > std::tie(b.time, b.id);
    }
};

int main() {
    using Bag = std::vector<Job>;
    std::priority_queue<
        Job, Bag, Later> q;
    q.push({8, 2});
    q.push({4, 9});
    q.push({4, 3});

    while (!q.empty()) {
        auto j = q.top();
        q.pop();
        std::print("{}:{} ",
                   j.time, j.id);
    }
}
```,
  "4:3 4:9 8:2",
  [The queue should serve the earliest time first, with the smaller id breaking a tie. The comparison uses `>`, which can look backward. Start from the contract of `top()` rather than the spelling of a sorting predicate.],
  "Which job loses a comparison?",
  [For this adaptor, if `comp(a, b)` is true, `a` ranks below `b` for removal. With ordinary `less` the largest key rises to the top. Here we deliberately give the later job lower priority.],
  ("std::tie(a.time, a.id)\n    > std::tie(b.time, b.id)", [Compare `(8,2)` with `(4,9)`. The result is true, so the job at time 8 loses. Between `(4,9)` and `(4,3)` the time ties and id 9 loses. The first winner is `(4,3)`.]),
  ("auto j = q.top();", [`top()` returns a const reference into the underlying container. Plain `auto` makes a small independent copy before the next operation can rearrange or erase the stored element.]),
  ("q.pop();", [Remove the current winner and restore the heap property. The adaptor returns no value from `pop`. The earlier copy lets the print safely describe the removed job. The next winner is `(4,9)`.]),
  [The heap maintains enough order to find one winner, not a sorted array. Looking at the top takes constant time. Restoring heap order after a push or pop takes logarithmically many comparisons; a vector growth allocation can add a separate cost.],
  "> std::tie(b.time, b.id)", "< std::tie(b.time, b.id)", "8:2 4:9 4:3",
  [The largest tuple now wins. Both the primary ordering and the tie-break reverse. To reverse only one field, compare times first and use a separate rule on equal times.],
  "Why these references are safe.", [The tuple references here borrow the comparator’s local parameters only until the boolean result is computed. Returning those tuples themselves would let the references escape.],
  revisit: ((44, "Field ordering"), (9, "Copy or alias")))

#lesson(79, "Replace a mapped value", "insert_or_assign", 69,
```cpp
#include <map>
#include <print>
#include <string>

int main() {
    std::map<std::string, int> stock;
    auto update = [&](int n) {
        auto [it, added] =
            stock.insert_or_assign(
                "A", n);
        std::println("{} {}", added,
                     it->second);
    };
    update(3);
    update(8);
}
```,
  "true 3\\nfalse 8",
  [Did the second update fail? Both calls succeeded. The boolean tells you whether a new key was inserted. The iterator tells you what the key maps to now.],
  "Read the pair separately",
  [The map starts empty. The lambda borrows that map, so both calls operate on the same entry. Each call creates a fresh pair of local names.],
  ("stock.insert_or_assign(\"A\", n)", [On a miss, construct a new entry for `A`. On a hit, assign `n` to the mapped integer. The existing key itself stays in place.]),
  ("auto [it, added]", [The structured binding unpacks an iterator and a flag. The first flag is true because a new entry was created. The second is false even though an assignment took place.]),
  ("it->second", [Dereferencing the iterator gives access to the stored key–value pair. Its second member is the integer. Reading it immediately after the update distinguishes replacement from a rejected insertion.]),
  [`stock[key] = value` can default-construct a mapped object on a miss and then assign to it. `insert_or_assign` can construct directly from the supplied value, so a default constructor is unnecessary.],
  "insert_or_assign", "try_emplace", "true 3\\nfalse 3",
  [The existing entry now wins. The flags are identical, but a second observation of the stored number exposes the policy change.],
  "What is expensive?", [Neither spelling postpones evaluation of a function call passed as an argument. `try_emplace` can avoid constructing the mapped object from those arguments on a hit.])

#lesson(80, "A match at offset zero", "contains", 74,
```cpp
#include <print>
#include <string_view>

bool tagged(std::string_view s) {
    return s.find("id=");
}

int main() {
    std::println("{}", tagged("id=4"));
}
```,
  "false",
  [The test should accept any text containing `id=`. The complete marker is present at the start, yet the function returns false. A position is being interpreted as a truth value.],
  "What represents a miss?",
  [Track the type at the return statement. The search produces an unsigned position. The function promises `bool`, so the return converts that number.],
  ("s.find(\"id=\")", [A successful match reports the index of its first character. Here it begins at zero. The result is a perfectly good position.]),
  ("return s.find(\"id=\");", [Zero converts to false. Every other position converts to true. So does `string_view::npos`, the sentinel returned when no match exists.]),
  ("tagged(\"id=4\")", [Moving the same marker one byte to the right makes the broken function appear correct. Removing the marker entirely also makes it return true.]),
  [If you need the position, store it and compare with `std::string_view::npos` before doing arithmetic. If all you need is membership, ask for that directly.],
  "s.find(\"id=\")", "s.contains(\"id=\")", "true",
  [C++23 `contains` returns a boolean. A match at position zero now counts exactly as much as one in the middle.],
  "Substring or field?", [This policy still accepts `grid=4`. To recognize a particular field, check its boundaries as well. The examples test substring membership only.],
  review: ("A prefix fails a search but a miss passes", "\"id=4\"", "\"?id=4\"", "true", "\"none\"", "true", "false"))

// Chapter 06
#lesson(81, "A lambda owns state", "captures", 86,
```cpp
#include <print>

int main() {
    int limit{5};
    auto frozen = [limit](int x) {
        return x > limit;
    };
    auto live = [&limit](int x) {
        return x > limit;
    };
    auto next = [n = limit]() mutable {
        return ++n;
    };
    limit = 9;
    std::println("{} {}",
        frozen(7), live(7));
    std::println("{} {}", next(), limit);
}
```,
  "true false\\n6 9",
  [A lambda creates a callable object, a *closure*. `[limit]` stores a copy; `[&limit]` borrows. `[n = limit]` initializes a new member once. `mutable` lets the call operator change the copy.],
  "The hidden class in a lambda",
  [Imagine each lambda producing an instance of a different unnamed class. Its capture list explains how to initialize its state. Its parameter list and body describe a member function named `operator()`.],
  ("[limit](int x)", [Copy the current 5 into the closure. Calling it later compares 7 with that saved 5. The result is true.]),
  ("[&limit](int x)", [Borrow the outer variable. The assignment in `main` happens before the call, so this comparison is 7 against 9, giving false.]),
  ("[n = limit]() mutable", [Create a member named `n` initialized to 5. The first call increments that member to 6. The outer variable remains 9.]),
  [The usual call operator is const. `mutable` here removes that restriction on the closure’s own state. A reference capture can already modify a mutable outside object: constness of the closure doesn’t make the borrowed object const.],
  "[n = limit]", "[&n = limit]", "true false\\n10 10",
  [`n` is now an alias for `limit`. The call increments 9 to 10. The other argument is a reference to the same variable, so formatting observes the updated value too.],
  "Defaults.", [`[]` captures nothing. `[=]` and `[&]` give defaults for captured locals. Capturing a view by value copies the view, not its backing storage.])

#lesson(82, "A callback outlives its maker", "this / *this", 54,
```cpp
#include <print>
#include <string>

struct Notice {
    std::string text;
    int priority;

    auto later() const {
        return [message = text] {
            std::println("{}", message);
        };
    }
};

int main() {
    auto f = Notice{"saved", 3}.later();
    f();
}
```,
  "saved",
  [The temporary `Notice` dies at the first semicolon in `main`. The capture creates an independent string. Replacing it with `[this]` and reading `text` in the body would follow a dangling pointer. Using `[=]` for implicit `this` capture is deprecated.],
  "Capture before returning",
  [Separate the moment the closure is made from the moment it runs. `later()` is called on a temporary `Notice`. The temporary survives the call and the initialization of `f`, but is destroyed before the next statement.],
  ("Notice{\"saved\", 3}.later()", [The `text` member contains `saved`. Inside `later`, unqualified `text` means `this->text` on this particular notice.]),
  ("[message = text]", [`message = text` initializes a new string in the closure now. It doesn’t store an instruction to fetch `text` later.]),
  ("f();", [`f()` reads the closure’s own `message`. The original notice and its priority field no longer need to exist.]),
  [`[this]` would retain a pointer, so using the original members later would require the original object to remain alive. `[*this]` instead copies the enclosing object. Capturing just the needed string avoids tying the callback to the rest of its state.],
  "message = text", "message = priority", "3",
  [The initializer now deduces an integer member. The body still formats its stored `message`, which prints 3. The capture name and the member being copied need not match.],
  "Snapshot or live state?", [`[*this]` copies the whole enclosing object. Members that borrow still borrow after the copy. To observe current state asynchronously, a weak capture can express expiration.])

#lesson(83, "Recursive generic lambdas", "this auto", 136,
```cpp
#include <print>
#include <string_view>

int main() {
    auto trim = [](this auto const& self,
                   std::string_view s)
        -> std::string_view {
        if (!s.starts_with('/')) return s;
        return self(s.substr(1));
    };
    std::println("{}", trim("///logs"));
}
```,
  "logs",
  [C++23’s explicit object parameter names the closure object. `self` is deduced as a reference to the closure; callers supply only the string argument. The trailing return type avoids a dependency on recursive return-type deduction.],
  "What self is bound to",
  [The `this` inside the parameter list introduces a C++23 *explicit object parameter*. Here it names the closure on which the call is made. In `trim("///logs")` the object `trim` itself supplies that first parameter.],
  ("this auto const& self", [`auto const&` deduces a reference to the closure without spelling its unnamed type. The caller writes only the text argument.]),
  ("return self(s.substr(1));", [`self(...)` calls that same closure with a shorter view. The successive inputs are `//logs`, `/logs` and `logs`.]),
  ("if (!s.starts_with('/')) return s;", [The last view doesn’t start with a slash. Return it unchanged through all waiting calls. Its characters still belong to the literal.]),
  [Why not use `trim` inside its own initializer? Its placeholder type hasn’t been deduced yet. `self` supplies a name that is already usable. The trailing return type also makes the result of a recursive call known while checking the body.],
  "s.starts_with('/')", "s.starts_with(\"//\")", "/logs",
  [Each recursive step still removes one slash. This time the base case is reached as soon as fewer than two leading slashes remain. The result is `/logs`.],
  "Older spelling.", [`[](auto&& self, int n) { … }` called as `f(f, n)` passes the closure explicitly. Neither idiom needs `std::function`. For unbounded input, a loop avoids deep recursion.])

#lesson(84, "A function pointer table", "int (*)(int)", 87,
```cpp
#include <print>

int scale(int n) { return 2 * n; }
double scale(double n) { return n / 2; }

using Op = int (*)(int);

int main() {
    Op ops[]{
        scale,
        [](int n) { return n + 1; }
    };
    int value{4};
    for (auto f : ops)
        value = f(value);
    std::println("{}", value);
}
```,
  "9",
  [#flow([4],[`scale` → 8],[lambda → 9]) Read `int (*f)(int)` outward from `f`: pointer to a function taking and returning `int`. `Op` selects the integer `scale`. A captureless lambda here converts to the same pointer type. Capturing state would prevent that conversion.],
  "Give the overload a target",
  [Read `int (*)(int)` from the parentheses outward: pointer to a function taking one integer and returning an integer. The alias `Op` lets you declare an array of these without nesting the array syntax inside that declarator.],
  ("using Op = int (*)(int);", [The first array initializer, `scale`, needs to match `Op`. That target type selects the integer overload without a call. Its address becomes the first entry.]),
  ("[](int n) { return n + 1; }", [A captureless lambda here can convert to a matching function pointer. The second entry records how to add one.]),
  ("value = f(value);", [Copy one pointer at a time into `f` and call through it. Doubling 4 gives 8. The next call turns 8 into 9.]),
  [An ordinary function pointer has no place for per-instance state. Calling the same piece of code with different captured limits requires passing that state separately or using a callable object that carries it. See #ref(87).],
  "[](int n) { return n + 1; }", "[k = 1](int n) { return n + k; }", "!",
  [The arithmetic is identical, but the closure now needs its captured `k`. It lacks the conversion to the table’s ordinary function-pointer type.],
  "Other spellings.", [`typedef int (*Op)(int);` is the older alias. `int* f(int)` instead declares a function returning a pointer. `auto f = scale;` alone can’t pick an overload here.],
  repair: ("A capture in a pointer table", "cannot convert 'main()::<lambda(int)>' to 'Op'",
    "[k = 1](int n) { return n + k; }", "[](int n) {\n    constexpr int k = 1;\n    return n + k;\n}", "9",
    [If the increment is always one, it can be a local constant. The lambda now needs no captured state and can convert to the required pointer. For a different runtime increment in each entry, change the table’s element type to a callable wrapper.]))

#lesson(85, "A selector needs an object", "invoke / .*", 97,
```cpp
#include <functional>
#include <print>

struct Row {
    int rank;
    int plus(int n) const {
        return rank + n;
    }
};
int main() {
    Row r{4};
    Row* p = &r;
    int Row::*key = &Row::rank;
    auto fn = &Row::plus;
    r.*key = 7;
    std::println("{} {}",
        p->*key, (r.*fn)(2));
    std::println("{}",
        std::invoke(fn, r, 2));
}
```,
  "7 9\\n9",
  [`.*` takes an object and `->*` takes a pointer. Parentheses bind the member function to its object before the call. The full type of `fn` is `int (Row::*)(int) const`.],
  "Apply a member selector",
  [`int Row::*` means pointer to an integer member of `Row`. It identifies which member to use, not a particular integer at a fixed address. You still need an object to finish the selection.],
  ("r.*key = 7;", [Apply the selector to the object `r`. The result designates `r.rank`. Assignment changes that field from 4 to 7.]),
  ("p->*key", [Apply the selector through a pointer. This is `(*p).*key`. Since `p` points to `r`, the read produces 7.]),
  ("(r.*fn)(2)", [Select a member function on `r`, then call it. The parentheses group the selection before the call. It adds 2 to the current rank.]),
  [`std::invoke` provides one calling convention for generic code. With a member pointer its first argument after the selector supplies the object. With an ordinary callable the remaining arguments go straight to the call.],
  "std::invoke(fn, r, 2)", "std::invoke(key, r)", "7 9\\n7",
  [The data-member selector needs no additional number. `invoke` now yields access to `r.rank` itself, so the last line is 7.],
  "Generic invocation.", [`std::invoke(key, r)` selects the field and preserves the reference. `std::invoke(fn, r, 2)` calls the method. Ranges projections use the same invocation rules.])

#lesson(86, "Copy the callable or alias it?", "std::ref", 81,
```cpp
#include <functional>
#include <print>

int once(auto f) { return f(); }

int main() {
    auto next = [n = 0]() mutable {
        return ++n;
    };
    int a = once(next);
    int b = once(next);
    int c = once(std::ref(next));
    int d = next();
    std::println("{} {} {} {}",
        a, b, c, d);
}
```,
  "1 1 1 2",
  [#flow([copy A \ 1],[copy B \ 1],[original \ 1],[original \ 2]) The first two calls each start from a copy of the unchanged closure. `std::ref` creates a copyable `reference_wrapper`. Invoking that wrapper forwards to the original callable.],
  "Who owns the counter?",
  [The closure is a stateful object. Its captured `n` starts at zero. The parameter of `once` is written `auto f`, which abbreviates a function template with a by-value parameter. Trace what that value contains in each call.],
  ("int a = once(next);", [Copy the original closure. The copy increments its own counter to 1 and dies. The original still holds zero.]),
  ("int b = once(next);", [Make another copy from the original, not from the first copy. Its starting point is again zero. It returns 1.]),
  ("int c = once(std::ref(next));", [`std::ref` creates a copyable reference wrapper. Calling the copied wrapper invokes the original closure, advancing it to 1. The direct call advances it to 2.]),
  [Taking a callable by value doesn’t guarantee that its state is independent. Here the wrapper aliases an existing object. A copied closure with reference captures would also keep using the same outside variables. Neither arrangement extends their lifetimes.],
  "int once(auto f)", "int once(auto&& f)", "1 2 3 4",
  [The first two calls now bind directly to `next`. The wrapper call and final direct call continue that same sequence, producing `1 2 3 4`.],
  "Why four statements?", [Writing all four calls as arguments to `println` would leave their relative evaluation order unspecified. Separate statements make the changes to the original closure observable in this order.])

#lesson(87, "Store a move-only target", "move_only_function", 22,
```cpp
#include <functional>
#include <memory>
#include <print>

using Task =
    std::move_only_function<int()>;

Task make_task(int n) {
    return [p = std::make_unique<int>(n)]
    {
        return *p;
    };
}

int main() {
    auto task = make_task(42);
    if (task) std::println("{}", task());
}
```,
  "42",
  [`int()` is the erased signature: no arguments, integer result. The initializer capture constructs a unique owner. `std::function<int()>` requires a copyable target. C++23 `move_only_function` accepts this lambda and hides its concrete type.],
  "Erase the concrete type",
  [Every lambda expression has its own closure type. `Task` hides that type behind a fixed call signature, `int()`: no arguments, integer result. Different closure types can share this interface without inheriting from a common base.],
  ("[p = std::make_unique<int>(n)]", [Construct a unique owner of the integer inside the closure. The closure cannot be copied because its pointer member cannot be copied.]),
  ("std::move_only_function<int()>", [The wrapper stores the callable and knows how to invoke and destroy that specific type. It can take a movable closure without requiring a copy.]),
  ("if (task)", [`if (task)` checks for a stored target. The target reads the owned integer. Calling doesn’t itself move the pointer out.]),
  [Type erasure trades knowledge of the exact target at the call site for a stable wrapper type. It can involve an indirect call and, depending on the target and implementation, a separate allocation. The integer allocation here is independent of that choice.],
  "std::move_only_function", "std::function", "!",
  [The copyable wrapper requires a copyable target, even if this particular caller never copies the wrapper. The unique owner prevents that.],
  "Empty calls differ.", [An empty `std::function` throws `std::bad_function_call`. Calling an empty `move_only_function` is undefined. If you only call an argument immediately, a template parameter can avoid the wrapper.],
  repair: ("A noncopyable target", "std::function target must be copy-constructible",
    "return [p = std::make_unique<int>(n)]\n    {\n        return *p;\n    };", "return [n] { return n; };", "42",
    [If the job only needs an integer snapshot, capture the integer itself. Copying the closure now copies that value and no separate allocation is needed for it. For a genuine exclusive resource, retain the move-only wrapper.]))

#lesson(88, "Inspect a tagged value", "variant / get_if", 89,
```cpp
#include <print>
#include <string>
#include <variant>

using Cell =
    std::variant<int, std::string>;

int main() {
    Cell v{7};
    if (auto p = std::get_if<int>(&v))
        ++*p;
    std::println("{}", std::get<int>(v));

    v.emplace<std::string>(3, 'x');
    if (!std::get_if<int>(&v))
        std::println("{}",
            std::get<1>(v));
}
```,
  "8\\nxxx",
  [`get_if` returns a pointer or null. `emplace` replaces the integer with a string, invalidating old pointers. `get<1>` selects by zero-based index; `get<int>` needs exactly one `int` alternative.],
  "Follow the active alternative",
  [Think of a `variant` as storage for one alternative plus a tag identifying which type is alive. Unlike a tuple, it doesn’t contain a live instance of every listed type at once.],
  ("if (auto p = std::get_if<int>(&v))", [The integer initializer selects `int`. `get_if<int>` checks the tag and returns a pointer into the variant. Incrementing through it changes 7 to 8.]),
  ("v.emplace<std::string>(3, 'x');", [`emplace<std::string>` ends the integer’s lifetime and constructs a string with count 3 and character `x` in the variant.]),
  ("std::get<1>(v)", [The integer pointer query now returns null. `get<1>` names the second alternative by position, so the read yields `xxx`.]),
  [Any pointer obtained to the previous alternative is unusable after replacement. A throwing type change can also leave a variant with no active value. `valueless_by_exception()` distinguishes that exceptional state from an explicitly modeled empty alternative.],
  "std::get<1>(v)", "std::get<std::string>(v)", "8\\nxxx",
  [The same string is selected. Type-based access requires exactly one occurrence of that type in the alternative list. Index-based access can distinguish repeated types.],
  "Failure.", [A mismatched `get` throws `std::bad_variant_access`. A throwing type change can leave no value. Test with `valueless_by_exception()`.])

#lesson(89, "Unpack an overload visitor", "visit", 134,
```cpp
#include <print>
#include <string_view>
#include <variant>

template<class... F>
struct Cases : F... {
    using F::operator()...;
};
using S = std::string_view;
using std::println;

int main() {
    auto show = Cases{
        [](int n) { println("#{}", n); },
        [](S s) { println("[{}]", s); }
    };
    std::variant<int, S> v{7};
    std::visit(show, v);
    v = S{"idle"};
    std::visit(show, v);
}
```,
  "#7\\n[idle]",
  [`F...` expands the deduced closure types into public bases. `using` imports every call operator into `Cases`. `visit` calls the overload for the active value.],
  "Expand both ellipses",
  [Give the two closure types temporary names `A` and `B`. Class template argument deduction turns the braced list of lambdas into a `Cases<A, B>` object. The parameter pack `F` is now the sequence of those two types.],
  ("struct Cases : F...", [In the base list this expands to `A, B`. The object contains a base subobject for each callable, initialized by the corresponding lambda.]),
  ("using F::operator()...;", [Expand into `using A::operator();` and the same for `B`. Both call operators now form one overload set.]),
  ("std::visit(show, v);", [Inspect the active alternative, then call the visitor with that value. The integer chooses the first overload. The text view chooses the second.]),
  [The tag is a runtime choice, but the compiler checks calls for every possible alternative. For this overload of `visit`, the results must also agree in type and value category. Both handlers here return `void`.],
  "std::variant<int, S>", "std::variant<int, S, void*>", "!",
  [No handler accepts a `void*`. The new variant doesn’t need to hold a pointer at runtime for compilation to fail. The visitor must already cover that possibility.],
  "Coverage.", [This `visit` needs the same result type and value category for all cases. Here both return `void`.],
  repair: ("An unhandled alternative", "no type named 'type' in 'struct std::invoke_result",
    "[](S s) { println(\"[{}]\", s); }", "[](S s) { println(\"[{}]\", s); },\n        [](void*) { println(\"pointer\"); }", "#7\\n[idle]",
    [`invoke_result` asks for the result of a call. The missing call was the visitor applied to a pointer. A third overload makes it valid and returns `void` like its neighbors. The two visits still select the first two handlers, so the printed output stays the same.]))

#lesson(90, "Expand a tuple into a call", "apply / tie", 134,
```cpp
#include <print>
#include <tuple>

int pack(int major, int minor) {
    return major * 100 + minor;
}

int main() {
    int x{2}, y{7};
    auto copy = std::tuple{x, y};
    auto refs = std::tie(x, y);
    x = 3;
    std::println("{}",
        std::apply(pack, copy));
    std::println("{}",
        std::apply(pack, refs));
    std::tie(x, std::ignore) = copy;
    std::println("{}", x);
}
```,
  "207\\n307\\n2",
  [`tuple{x, y}` stores values here. `tie` creates a tuple of lvalue references. `apply(pack, refs)` effectively invokes `pack(x, y)`. Assignment through `tie` updates existing variables; `ignore` discards a position.],
  "Two ways to store a pair",
  [`std::tuple{x, y}` deduces two integer elements. `std::tie(x, y)` produces a tuple of two integer references. Both tuple objects are stored by value. Their element types explain why only one observes a later assignment.],
  ("x = 3;", [The copied tuple still holds `(2, 7)`. Reading the two references now yields `(3, 7)`.]),
  ("std::apply(pack, refs)", [For a tuple `t` with two elements, think `pack(get<0>(t), get<1>(t))`. The calls compute 207 and 307 respectively.]),
  ("std::tie(x, std::ignore) = copy;", [Tuple assignment works element by element. Assign 2 through the first reference into `x`. The second destination, `ignore`, discards the 7.]),
  [The temporary tuple on the left doesn’t need to survive. Its job is to direct assignments into variables that already exist. A structured binding declaration would introduce names instead of assigning to these two existing variables.],
  "std::tie(x, std::ignore)", "std::tie(std::ignore, x)", "207\\n307\\n7",
  [The assignment now discards the first element and puts the second into `x`. The earlier computations are unchanged. The final line becomes 7.],
  "Borrowing trap.", [`forward_as_tuple` preserves reference categories, including rvalue references. It doesn’t extend the lifetime of a temporary argument. Use it for immediate forwarding.])

#lesson(91, "Bind an argument once", "bind_back", 81,
```cpp
#include <algorithm>
#include <functional>
#include <print>

int clamp(int x, int lo, int hi) {
    return std::clamp(x, lo, hi);
}

int main() {
    auto percent =
        std::bind_back(clamp, 0, 100);
    auto upper = std::bind_front(
        clamp, 42, 0);
    std::println("{} {}",
        percent(120), upper(30));
}
```,
  "100 30",
  [`bind_back` is new in C++23. `percent(x)` calls `clamp(x, 0, 100)`. The front-bound callable keeps the first two arguments, so `upper(h)` calls `clamp(42, 0, h)`. Here `h` must be nonnegative. Both adaptors store decayed values by default.],
  "Reconstruct the argument list",
  [Both binding functions create new callable objects. They save a callable and some arguments now. The remaining arguments arrive when you invoke the result. To read a call, expand it back to the original parameter order.],
  ("std::bind_back(clamp, 0, 100)", [Save 0 and 100 at the end. `percent(120)` becomes `clamp(120, 0, 100)`. The upper limit wins.]),
  ("std::bind_front(clamp, 42, 0)", [Save 42 and 0 at the beginning. `upper(30)` becomes `clamp(42, 0, 30)`. The changing input is the upper bound.]),
  ("return std::clamp(x, lo, hi);", [The library `std::clamp` returns a reference to a selected argument. This wrapper returns an `int`, copying the selected value while its parameters live.]),
  [The stored arguments normally have decayed value types. Binding a variable saves its value for later. To make subsequent changes visible you can bind `std::ref(variable)` when the called function accepts that argument and the lifetime is sufficient.],
  "upper(30)", "upper(80)", "100 42",
  [The stored 42 now lies between 0 and 80. It passes through, giving `100 42`. An upper bound below zero would violate the ordering requirement on the bounds.],
  "Reading std::bind.", [A placeholder such as `std::placeholders::_1` marks where the first call argument goes. For reordering, a lambda with named parameters is often clearer. Use `std::ref` to bind a live reference.])

#lesson(92, "Decode std::bind", "placeholders", 91,
```cpp
#include <functional>
#include <print>

int advance_by(int& n, int step) {
    n += step;
    return n;
}

int main() {
    using std::placeholders::_1;
    int n{2};
    auto a = std::bind(advance_by, n, _1);
    auto b = std::bind(
        advance_by, std::ref(n), _1);

    int x = a(3);
    int y = b(4);
    int z = a(1);
    std::println("{} {} {} {}",
                 x, y, z, n);
}
```,
  "5 6 6 6",
  [Both callables invoke a function that requires `int&`. That parameter type guarantees a writable argument, but it doesn’t say *which* integer the binder supplies. Trace the values stored when each binder is created.],
  "Fill in the placeholder",
  [The `_1` refers to the first argument of the *later call*. Its position in the binding expression tells the wrapper where to put that argument. Here the first argument of the later call becomes the second parameter of `advance_by`.],
  ("std::bind(advance_by, n, _1)", [The ordinary bound argument is stored by value after decay. Calling the nonconst wrapper supplies its own stored integer as an lvalue. The first call advances that copy from 2 to 5.]),
  ("advance_by, std::ref(n), _1", [A reference wrapper has special treatment. The binder unwraps it to the original integer. `b(4)` therefore advances the `n` in `main` from 2 to 6, independently of `a`.]),
  ("int z = a(1);", [The first binder is reused, not reconstructed. Its internal integer was left at 5. Adding one brings it to 6. The two integers now agree even though they occupy different storage.]),
  [The lambda equivalent of `a` is `[n](int k) mutable { return advance_by(n, k); }`. For `b`, use `[&n](int k) { return advance_by(n, k); }`. The capture syntax exposes the lifetime and copy decisions at the beginning of the expression.],
  "advance_by, n, _1", "advance_by, std::ref(n), _1", "5 9 10 10",
  [Both wrappers now update the same variable. The additions occur in separate statements, so their order is fixed: 2 becomes 5, then 9, then 10.],
  "More than one placeholder.", [`std::bind(f, _2, _1)` sends the second incoming argument to the first parameter. For fixing only a prefix or suffix, `bind_front` or `bind_back` avoids the placeholder mapping.])

#lesson(93, "Replay a stream of edits", "visit / state", 89,
```cpp
#include <print>
#include <variant>

struct Add { int amount; };
struct Reset {};
using Edit = std::variant<Add, Reset>;

struct Apply {
    int total{};
    void operator()(Add x) {
        total += x.amount;
    }
    void operator()(Reset) { total = 0; }
};

int main() {
    Edit log[]{Add{3}, Reset{}, Add{7}};
    Apply state;
    for (const auto& e : log) {
        std::visit(state, e);
        std::print("{} ", state.total);
    }
}
```,
  "3 0 7",
  [The variant chooses which operation to run. The visitor remembers the running total. These roles belong to separate objects: each iteration reads a different edit but invokes the same mutable `Apply`.],
  "Translate one visit into a call",
  [`state(x)` is another spelling for invoking `state.operator()(x)` here. Once the active alternative is known, the regular overload rules select the handler that accepts its type.],
  ("using Edit = std::variant<Add, Reset>;", [Each element stores one command. `Reset` carries no number; its type alone conveys the operation. The active alternative can vary at runtime while the set of possible types is fixed at compilation.]),
  ("std::visit(state, e);", [The first call behaves like `state(Add{3})`. The visitor is supplied as an lvalue and forwarded as one, so the handler modifies the existing `state`. Const access to `e` doesn’t make the visitor const.]),
  ("void operator()(Reset) { total = 0; }", [The second element selects this overload, whose unnamed parameter needs no inspection. It replaces 3 with 0. The third element then adds 7 to that same member.]),
  [Both handlers return `void`. The observable result is in the visitor, not in the return value of `visit`. When a library accepts a function object, check whether it forwards it, copies it, or returns a modified instance. That decision changes where accumulated state is visible.],
  "std::visit(state, e);", "std::visit(Apply{state}, e);", "0 0 0",
  [Each call now uses a temporary copy initialized from the persistent visitor. The handler updates that copy. It is destroyed at the semicolon and the following print reads the untouched original.],
  "Adding a command.", [A new alternative also needs a viable visitor call. A catch-all overload can make the program compile but can hide a missing operation. An explicit handler keeps each new command visible.],
  revisit: ((86, "Callable copies"), (88, "Variant state")))

#lesson(94, "Fix a callback’s result", "invoke_r", 85,
```cpp
#include <functional>
#include <print>

struct Meter {
    int n{};
    int tick() { return ++n; }
};

int main() {
    Meter m;
    auto step = &Meter::tick;
    std::invoke_r<void>(step, m);
    auto a = std::invoke_r<bool>(step, m);
    std::println("{} {}", a, m.n);
}
```,
  "true 2",
  [Two calls update one meter. Neither exposes the integer result directly. The first discards it and the second converts it to `bool`. The member function itself hasn’t changed.],
  "Separate the call from its result",
  [Read `invoke_r<R>` as an invocation with a requested result type. C++23 supplies the adapter. Its argument rules are those of `std::invoke`.],
  ("auto step = &Meter::tick;", [This pointer selects a member function. Calling it requires an object. The later argument `m` supplies the same live meter twice.]),
  ("std::invoke_r<void>(step, m);", [Run the equivalent of `m.tick()` and discard the returned 1. Discarding the answer does not skip the increment.]),
  ("std::invoke_r<bool>(step, m)", [The second call produces 2. Its implicit conversion to `bool` yields true. Plain `auto` therefore makes `a` a boolean, which the formatter prints as a word.]),
  [The requested result cannot make an otherwise invalid call viable. Apart from discarding for `void`, the invocation result must support the requested implicit conversion.],
  "invoke_r<bool>", "invoke_r<int>", "2 2",
  [The second result now stays an integer. Both calls still happen in the same order. Only the type of the value presented to the formatter changes.],
  "Know the convention.", [An API that returns zero for success would turn success into false. A lambda spelling out `status == 0` can encode that policy explicitly.])

#lesson(95, "Every callback sees the end", "captures", 81,
```cpp
#include <functional>
#include <print>
#include <vector>

int main() {
    int count{3};
    int i{};
    std::vector<std::function<int()>> f;
    for (; i < count; ++i)
        f.emplace_back(
            [&i] { return i; });
    int total{};
    for (auto& read : f) total += read();
    std::println("{}", total);
}
```,
  "9",
  [Each callback should remember its slot. The sum should be `0 + 1 + 2`. All three functions instead return 3. The integer they read is still alive, so this is a logic error without a dangling reference.],
  "Draw the captures",
  [Separate the loop that constructs the functions from the loop that invokes them. No callback body runs during the first loop.],
  ("int i{};", [A single integer lives in the scope of `main`, outside both loops. The first loop increments it until it reaches `count`.]),
  ("[&i] { return i; }", [Each closure refers to the same object. Storing the closure inside `std::function` preserves that choice. Copying such a closure would not take a snapshot of `i` either.]),
  ("total += read();", [The second loop starts with `i` already equal to 3. Three reads of that final value add up to 9.]),
  [If `i` were declared in the first loop’s initializer, its lifetime would end at the loop boundary. Invoking the borrowed callbacks afterward would then be undefined. Here keeping it alive isolates the timing error.],
  "[&i]", "[i]", "3",
  [Each construction now copies the current index. The stored values are 0, 1 and 2 even though the original variable finishes at 3.],
  "Smallest revealing input.", [An empty queue runs no callbacks. A single callback is enough to distinguish the initial index from the final count.],
  review: ("Deferred callbacks all choose the same slot", "{3}", "{0}", "0", "{1}", "1", "0"))

// Chapter 07
#lesson(96, "When end is a sentinel", "counted_iterator", 105,
```cpp
#include <algorithm>
#include <iterator>
#include <print>
#include <ranges>

int main() {
    int data[]{9, 5, 6, 2};
    auto begin = std::counted_iterator{
        data, 3};
    auto end = std::default_sentinel;
    auto part =
        std::ranges::subrange(begin, end);
    auto it = std::ranges::find(part, 2);
    std::println("{}", it == end);
    std::println("{}",
        *std::ranges::find(part, 5));
}
```,
  "true\\n5",
  [#flow([9 \ 3 left],[5 \ 2 left],[6 \ 1 left],[stop \ 0 left]) `counted_iterator` tracks the remaining count. Comparing it with `default_sentinel` tests for zero. The subrange exposes only the first three elements, so 2 is absent. The second dereference is safe because 5 is known to occur.],
  "An end without an address",
  [The counted iterator holds an underlying position and a remaining count. The default sentinel needn’t hold anything. Their comparison checks whether that count has reached zero. This gives a boundary independent of the source array’s physical end.],
  ("std::counted_iterator{data, 3}", [The position points at 9. There are three readable positions in this range, even though the array has four elements.]),
  ("std::ranges::find(part, 2)", [After 9 the count is two; after 5 it is one. After 6 the count is zero. The search stops before reading the 2.]),
  ("it == end", [`find` returns an iterator. It can compare equal to the sentinel even though the two types differ. The second search starts afresh and finds 5.]),
  [The underlying pointer can reach a real integer at precisely the position where the counted range says “stop”. Dereferencing a finished counted iterator would still violate its precondition. A count greater than the available storage would be an equally serious error.],
  "data, 3", "data, 4", "false\\n5",
  [The fourth element now belongs to the search space. When 2 is found there’s one position remaining, so the comparison with the sentinel becomes false.],
  "Reading old calls.", [`std::find(first, last, x)` requires matching iterator types. `std::ranges::find` accepts an iterator and a compatible sentinel or an entire range.])

#lesson(97, "Project before comparing", "stable_sort", 72,
```cpp
#include <algorithm>
#include <functional>
#include <print>

struct Job { char id; int rank; };

int main() {
    Job v[]{{'a', 2}, {'b', 3},
            {'c', 2}, {'d', 1}};
    std::ranges::stable_sort(
        v, std::greater{}, &Job::rank);
    for (const auto& job : v)
        std::print("{}", job.id);
}
```,
  "bacd",
  [#flow([b \ 3],[a \ 2],[c \ 2],[d \ 1]) The projection selects `rank`; `greater` compares the resulting integers in descending order. Stability preserves `a` before `c`. `sort` has no such guarantee. Use `{}` for the default ascending comparator.],
  "Keep equal keys in order",
  [The algorithm rearranges `Job` objects, but the comparison only needs integers. Think of the projection as a member selection applied separately to each side of a comparison. The comparison result decides which record should precede the other.],
  ("&Job::rank", [The four key–id pairs are `(2,a)`, `(3,b)`, `(2,c)` and `(1,d)`. Moving a record moves its id with its key.]),
  ("std::greater{}", [`greater` says the larger key comes first. The highest rank belongs to `b`; the lowest belongs to `d`.]),
  ("std::ranges::stable_sort", [Neither 2 is greater than the other. Stability preserves the input order of these equivalent records, placing `a` before `c`.]),
  [Equivalence is defined by the comparison in both directions, not by equality of entire jobs. A comparison such as `>=` would say a key should precede itself. That violates the strict ordering required by the sorting algorithm.],
  "std::greater{}", "std::less{}", "dacb",
  [The distinct ranks now run upward, yet the tie still favors `a` before `c`. The printed order becomes `dacb`, rather than a simple reversal of the earlier result.],
  "Strict weak order.", [Never use `>=` as the comparator. Nothing may precede itself. The ordering and the equivalence it induces must both be transitive. Equivalent means neither argument precedes the other.])

#lesson(98, "Output is an iterator", "back_inserter", 66,
```cpp
#include <algorithm>
#include <iterator>
#include <print>
#include <vector>

int main() {
    std::vector src{4, 7, 9};
    std::vector<int> dst;
    dst.reserve(src.size());
    auto [in, out] =
        std::ranges::transform(
            src, std::back_inserter(dst),
            [](int n) { return 2 * n; });
    *out = 0;
    std::println("{} {} {}",
        in == src.end(), dst[2],
        dst.back());
}
```,
  "true 18 0",
  [`transform` returns final input and output positions. Assigning through this output iterator calls `push_back`. Even the last assignment appends. An ordinary iterator into a pre-sized destination would overwrite elements instead.],
  "What does writing mean?",
  [`transform` doesn’t know how to grow a vector. It needs an output position supporting a write and an increment. `back_inserter` adapts those operations to a container’s append interface.],
  ("[](int n) { return 2 * n; }", [The first input is 4. The lambda returns 8. No element of `dst` exists yet, even though capacity was reserved.]),
  ("std::back_inserter(dst)", [In an expression like `*out = 8`, the adaptor’s assignment calls `push_back`. Incrementing this adaptor needs no index; the next write always appends.]),
  ("*out = 0;", [The result holds the final input and output positions. The input has reached the end. The output can still append, so `*out = 0` grows the vector again.]),
  [The three transformed values are now followed by zero. Passing `dst.begin()` instead would require existing destination elements to assign into. Capacity alone doesn’t satisfy that requirement. The output iterator type determines which contract applies.],
  "dst.reserve(src.size());", "dst.resize(src.size());", "true 0 0",
  [The destination begins with three zeros. The back inserter appends after them, so `dst[2]` is now 0. The output is `true 0 0`.],
  "Substitution that breaks it.", [`dst.begin()` right after `reserve` is the end of an empty vector. For an overwriting transform, resize first. Don’t dereference a returned ordinary iterator if it is already at the end.])

#lesson(99, "The seed chooses a type", "fold_left", 121,
```cpp
#include <algorithm>
#include <functional>
#include <iterator>
#include <numeric>
#include <print>

int main() {
    double xs[]{0.5, 1.5, 2.0};
    auto a = std::accumulate(
        std::begin(xs), std::end(xs), 0);
    auto b = std::ranges::fold_left(
        xs, 0, std::plus{});
    std::println("{} {:.1f}", a, b);
}
```,
  "3 4.0",
  [#flow([`a` \ 0 → 1 → 3],[`b` \ 0.5 → 2 → 4]) `accumulate` stores each partial result in the seed’s type. Fractional parts disappear at each assignment to `int`. C++23 `fold_left` uses an accumulator type derived from the operation’s result, here `double`. `std::plus{}` applies `+`.],
  "Locate the lost fraction",
  [The addition itself is floating-point in both calculations. The difference appears when saving a partial answer for the next iteration. In `accumulate`, the type of the initial value fixes the type of this storage.],
  ("std::begin(xs), std::end(xs), 0", [For `a`, zero plus 0.5 produces 0.5, then conversion to `int` truncates it to 0. For `b`, the first sum establishes a `double` result.]),
  ("xs, 0, std::plus{}", [The integer accumulator saves 1 from `0 + 1.5`. The floating accumulator saves 2.0 from `0.5 + 1.5`.]),
  ("std::println(\"{} {:.1f}\", a, b);", [Adding 2.0 leaves the two totals at 3 and 4.0. Assigning the first result to a double afterward couldn’t restore the lost fractions.]),
  [For this `fold_left`, `std::plus{}` accepts the initial integer and the first double together. The type deduced from their sum can also hold the later sums. The initial value still matters: a nonzero seed contributes to both totals.],
  "std::end(xs), 0", "std::end(xs), 0.0", "4 4.0",
  [Both accumulators now keep the fractions. The first format field uses the default representation `4`, while the second explicitly requests one decimal place, `4.0`.],
  "Keep the order.", [`0.0` fixes this `accumulate` call. Both algorithms fold from the left. `std::reduce` may regroup and reorder terms even with no parallel policy, changing floating-point results.])

#lesson(100, "What remove leaves behind", "erase–remove", 67,
```cpp
#include <algorithm>
#include <print>
#include <vector>

int main() {
    std::vector v{4, 0, 1, 4, 2, 2};
    auto last = std::remove(
        v.begin(), v.end(), 0);
    std::println("{}", v.size());
    v.erase(last, v.end());

    std::ranges::sort(v);
    auto tail = std::ranges::unique(v);
    v.erase(tail.begin(), tail.end());
    for (int n : v) std::print("{} ", n);
}
```,
  "6\\n1 2 4",
  [#flow([compact \ 4 1 4 2 2],[sort \ 1 2 2 4 4],[unique \ 1 2 4]) Classic `remove` returns the new logical end. The ranges version of `unique` returns the unused tail as a subrange. Don’t interpret the leftover values before erasing them.],
  "Two ends for one vector",
  [An algorithm accepting iterators has access to a range, not necessarily to a resizable container. It can move survivors toward the front and say where they end. Only the vector itself can change how many elements it owns.],
  ("std::remove(v.begin(), v.end(), 0)", [The useful prefix becomes `[4, 1, 4, 2, 2]`. There is still a sixth, live element. Its value is not part of the answer.]),
  ("v.erase(last, v.end());", [Remove the suffix starting at the returned iterator. Size is now five. Sorting puts equal values together as `[1, 2, 2, 4, 4]`.]),
  ("auto tail = std::ranges::unique(v);", [Keep one representative of each adjacent run. The useful prefix is `[1, 2, 4]`. Erasing the returned tail makes that prefix the whole vector.]),
  [The legacy `remove` returns just the new logical end. The ranges `unique` gives both ends of the discarded suffix. Neither return value describes a sequence of the original rejected values: some positions may have been moved from or overwritten.],
  "std::ranges::sort(v);", "~", "6\\n4 1 4 2",
  [Only the neighboring twos form a repeated run. The two fours remain separated by 1, so the final traversal prints `4 1 4 2`.],
  "Modern spelling.", [Replace the first remove–erase pair with `std::erase(v, 0)`. `unique` collapses only adjacent duplicates. Sorting first groups equal elements but loses the original order.])

#lesson(101, "What a view computes", "filter / transform", 106,
```cpp
#include <print>
#include <ranges>

namespace v = std::views;

int main() {
    auto even = [](int n) {
        return n % 2 == 0;
    };
    auto square = [](int n) {
        return n * n;
    };
    auto values = v::iota(1, 10)
        | v::filter(even)
        | v::transform(square)
        | v::take(2);
    for (int x : values)
        std::print("{} ", x);
}
```,
  "4 16",
  [`iota(1, 10)` generates 1 through 9. Finding the first accepted position tests 1 and 2. Dereferencing applies `square`. Advancing searches for the next accepted position. `take` limits the number of results exposed.],
  "Pull two answers through",
  [The pipe operator constructs nested range adaptors. `source | filter(test)` means apply the filter adaptor to the source. The result still behaves like a range, so it can be the input to the next adaptor.],
  ("v::filter(even)", [The consumer needs a first position. The filter skips 1 and stops at 2. Merely locating an even position doesn’t require its square.]),
  ("v::transform(square)", [Dereferencing the transform iterator applies `square` to 2. The value delivered to the loop variable is 4.]),
  ("v::take(2)", [Move to the next accepted position by skipping 3 and finding 4. Dereferencing this position yields 16, the second output.]),
  [The range-for still increments after the second body execution. Advancing an underlying filter iterator can seek through 5 to 6 before the outer count stops traversal. Don’t infer the number of predicate calls from the number of printed values.],
  "v::take(2)", "v::take(3)", "4 16 36",
  [The third accepted source value is 6. Its square is requested now, so the loop prints `4 16 36`. The source still ends before 10.],
  "Cost detail.", [`take(2)` doesn’t guarantee searching stops at 4. The final increment can seek another match. There are no intermediate vectors here.])

#lesson(102, "Tuples that write through", "zip / enumerate", 73,
```cpp
#include <print>
#include <ranges>
#include <vector>

namespace v = std::views;

int main() {
    int a[]{4, 6, 8};
    int b[]{1, 3};
    for (auto [x, y] : v::zip(a, b))
        x += y;
    auto saved = a | v::take(2)
        | std::ranges::to<std::vector>();
    a[0] = 0;
    for (auto [i, n] :
         v::enumerate(saved))
        std::print("{}:{} ", i, n);
    std::print("last:{}", a[2]);
}
```,
  "0:5 1:9 last:8",
  [`zip` stops at the shorter range. Its iterator here yields a tuple of references. Copying the tuple preserves those references, so `x += y` updates `a`. C++23 `enumerate` pairs an index starting at zero with each element.],
  "A tuple of references",
  [On #ref(6) a by-value structured binding copies an ordinary map element. Here dereferencing a zip iterator produces a tuple whose components are already references. Keeping the tuple by value preserves those references.],
  ("auto [x, y] : v::zip(a, b)", [Think `tuple<int&, int&>` referring to `a[0]` and `b[0]`. The expression `x += y` changes the first 4 to 5.]),
  ("x += y;", [The aliases now designate 6 and 3. The write produces 9. The shorter range ends here, leaving the last 8 unpaired.]),
  ("std::ranges::to<std::vector>()", [`take(2)` exposes the leading pair of values from `a`. `to` constructs an owning vector of integers containing 5 and 9.]),
  [When `a[0]` becomes zero, no saved integer changes. `enumerate` supplies a running position and access to the corresponding saved element. That position starts at zero, so the first printed pair is `0:5`.],
  "a[0] = 0;", "saved[0] = 0;", "0:0 1:9 last:8",
  [Now the change targets the materialized copy. The first printed pair becomes `0:0`. The original first element stays 5 after the zip loop.],
  "Ownership.", [`ranges::to<std::vector>()` materializes independent integers. A vector of views would still borrow backing storage.])

#lesson(103, "Join at the boundaries", "join_with", 176,
```cpp
#include <print>
#include <ranges>
#include <string>
#include <string_view>

int main() {
    std::string_view fields[]{
        "", "tea", "", "rice", ""
    };
    auto chars = fields
        | std::views::join_with(',');
    auto line = chars
        | std::ranges::to<std::string>();
    std::println("{}", line);
}
```,
  ",tea,,rice,",
  [#flow([5 fields],[4 boundaries],[4 commas]) C++23 `join_with` flattens the nested ranges and inserts the delimiter between adjacent ones. The view borrows `fields`. The final conversion builds an independent string. `views::join` would omit separators.],
  "Separators belong to gaps",
  [There are five fields, so there are four boundaries. An empty field contributes zero characters, but it still occupies a position in the outer sequence. Joining does not implicitly discard that position.],
  ("\"\", \"tea\"", [The first field is empty. Cross the first boundary to get a comma, then copy `tea` from the second field.]),
  ("\"tea\", \"\", \"rice\"", [Cross a boundary, visit an empty field, then cross another boundary. Those two consecutive commas preserve an empty middle value.]),
  ("\"rice\", \"\"", [Read `rice`, cross the last boundary and visit the final empty field. The last character delivered is therefore a comma.]),
  [`join_with` presents one range of characters. The conversion to a string is where those characters are collected into an owning result. This is simple concatenation: a comma inside a field would be indistinguishable from a separator without additional quoting rules.],
  "std::views::join_with(',')", "std::views::join", "tearice",
  [Plain `join` flattens the nested ranges without adding anything at boundaries. Only the two nonempty fields contribute characters, giving `tearice`.],
  "Subtle replacement.", [A manual loop that appends a comma only if the output string isn’t empty loses the leading separator. Joining also doesn’t quote or escape delimiters that occur inside a field.])

#lesson(104, "Why find says dangling", "borrowed_range", 30,
```cpp
#include <algorithm>
#include <concepts>
#include <print>
#include <ranges>
#include <span>
#include <vector>

namespace r = std::ranges;

int main() {
    int a[]{4, 7};
    auto p = r::find(std::span{a}, 7);
    using Bad = decltype(
        r::find(std::vector{4, 7}, 7));
    static_assert(
        std::same_as<Bad, r::dangling>);
    std::println("{}", *p);
}
```,
  "7",
  [An iterator into this span doesn’t need the span object to survive. The array still owns the integers. An iterator into the temporary vector would depend on the vector’s lifetime. The algorithm therefore uses `ranges::dangling` as its result type.],
  "Which lifetime matters?",
  [An algorithm can inspect a temporary during the call. To return an iterator, the range overload looks for an lvalue argument or a type whose iterators can outlive the range object.],
  ("auto p = r::find(std::span{a}, 7);", [The small descriptor is temporary. The integers belong to `a`, which survives the call. Discarding the descriptor doesn’t invalidate their positions.]),
  ("r::find(std::vector{4, 7}, 7)", [The temporary vector owns its integers. They would die at the end of the full-expression. The range overload returns a marker type instead of an iterator.]),
  ("std::same_as<Bad, r::dangling>", [Only the type of the expression is inspected. There is no second search at runtime. The assertion verifies the marker is `dangling`.]),
  [`borrowed_range` covers one lifetime boundary: destroying the range object needn’t invalidate its iterators. A span can still borrow dead storage. A named vector can invalidate an iterator on its next mutation.],
  "std::vector{4, 7}", "std::span{a}", "!",
  [The type query now repeats the safe span case. The result is an iterator rather than the marker, so the assertion rejects the change.],
  "Ownership.", [`std::vector{1, 2} | std::views::take(1)` owns the moved vector. The same pipeline over a named vector normally borrows it.],
  repair: ("Expecting a dangling marker", "_Up = std::ranges::dangling",
    "std::same_as<Bad, r::dangling>", "std::same_as<Bad, decltype(p)>", "7",
    [Use the type of the earlier successful search as the expectation. Both spans have the same type and both borrow the live array. In real code also rename `Bad`: the type now describes a usable iterator, not a discarded position.]))

#lesson(105, "Which passes are legal?", "input_range", 96,
```cpp
#include <print>
#include <ranges>
#include <sstream>
#include <vector>

namespace r = std::ranges;

int main() {
    std::istringstream in{"3 5 7"};
    auto xs = r::istream_view<int>{in};
    using X = decltype(xs);
    static_assert(r::input_range<X>);
    static_assert(!r::forward_range<X>);
    auto v = r::to<std::vector>(xs);
    std::println("{} {}", v[2], in.eof());
}
```,
  "7 true",
  [`istream_view` repeatedly extracts integers. Materializing consumes the input. A forward range supports multiple passes. A bidirectional iterator adds backward steps; random access adds constant-time jumps. `ranges::sort` needs random access and sortable elements.],
  "One cursor, one pass",
  [An input range promises that you can consume a sequence. A forward range adds the ability to repeat traversal from saved positions. Formatted stream extraction is a useful counterexample to assuming every iterator acts like a vector iterator.],
  ("auto xs = r::istream_view<int>{in};", [Construct a view referring to `in`. This doesn’t read three integers into the view. Obtaining the first position begins extraction.]),
  ("static_assert(!r::forward_range<X>);", [Each successful extraction makes the latest integer available. Advancing uses the same stream and replaces the current value.]),
  ("auto v = r::to<std::vector>(xs);", [`to` collects independent integers until extraction fails. The stream has encountered end-of-file. The vector can now be traversed repeatedly.]),
  [An input stream can stop for a reason other than reaching its end. If the next token cannot be parsed as an integer, the view ends there as well. Collecting a vector alone is therefore insufficient evidence that the entire input was valid.],
  "\"3 5 7\"", "\"3 5 7 bad\"", "7 false",
  [All three integers are still read. The next attempt fails on `bad` before reaching end-of-file, so `in.eof()` is false. The stream’s failure flag is set.],
  "Contiguous is stronger.", [A deque has random access but isn’t contiguous. A `vector<int>` can also back a `span<int>`. Don’t call `ranges::distance` on one-pass input and then expect to read the same values again.])

#lesson(106, "A view can repeat work", "lazy evaluation", 101,
```cpp
#include <print>
#include <string>
#include <string_view>
#include <vector>

int main() {
    std::string_view names[]{
        "lib", "", "app"
    };
    std::vector<std::string> labels;
    for (auto s : names) {
        if (s.empty()) continue;
        labels.emplace_back(s);
    }
    std::println("{} {}",
        labels[0], labels[1]);
}
```,
  "lib app",
  [In `transform(f) | filter(pred)`, the filter dereferences the transform iterator to test a value. Dereferencing the accepted position can run `f` again. Here emptiness can be decided on the borrowed input, before constructing an owning string.],
  "Why a transform may run twice",
  [Follow the first two inputs through the loop. Compare the cost of this order with transforming views to strings first, then filtering the transformed values.],
  ("for (auto s : names)", [Copy the view of `lib` into `s`. No characters have been copied yet. The next iteration obtains a view of the empty literal in exactly the same way.]),
  ("if (s.empty()) continue;", [Inspect the view’s stored length. `lib` passes. The empty view skips the rest of the body, so there is no string construction for it.]),
  ("labels.emplace_back(s);", [Construct a string directly inside the vector from the accepted view. The second accepted value is `app`. The vector now owns both strings.]),
  [With a transform before the filter, testing `lib` dereferences a transform iterator. That can build a string just for the test. The filter remembers a position, so reading it to save the value may construct the string a second time.],
  "labels.emplace_back(s);", "labels.push_back(s);", "!",
  [The string constructor from a view is explicit. `push_back` needs an existing string or an implicit conversion. Direct construction by `emplace_back` can use the explicit constructor.],
  "When the test needs the result.", [Compute `auto y = f(x);` once per iteration. Test `pred(y)` and move accepted results into the destination. A view describes iteration; it needn’t cache results.],
  repair: ("Pushing a view into strings", "push_back(std::basic_string_view<char>&)",
    "labels.push_back(s);", "labels.push_back(std::string{s});", "lib app",
    [Construct a string explicitly so `push_back` receives its element type. This builds an owning temporary and allows the vector to move from it. `emplace_back(s)` avoids that intermediate string by constructing the element in place.]))

#lesson(107, "Split without copying text", "views::split", 74,
```cpp
#include <print>
#include <ranges>
#include <string_view>

int main() {
    std::string_view row{"red,,blue,"};
    for (auto part :
         row | std::views::split(',')) {
        std::string_view field{part};
        std::print("[{}]", field);
    }
}
```,
  "[red][][blue][]",
  [The delimiter characters disappear but the empty fields remain. The outer view produces ranges of characters, one range per field. No owning string is needed for a field because the original characters outlive every iteration.],
  "Trace the gaps, including the last",
  [Number the characters from zero. The commas occupy positions 3, 4 and 9. A field runs from the previous boundary up to the next delimiter, excluding the delimiter itself.],
  ("row | std::views::split(',')", [This constructs a view of subranges. Traversal searches for the next comma. The first field covers positions 0 through 2. After skipping the comma at 3, the next comma is already at position 4, giving an empty range.]),
  ("std::string_view field{part};", [Here each part is a contiguous, sized range of characters. C++23’s explicit range constructor can take it directly. The resulting string view uses the range’s length. It needs no zero at the field boundary.]),
  ("std::print(\"[{}]\", field);", [The brackets make absence of characters observable. The next four letters spell `blue`. The delimiter at the very end produces one more empty field before traversal finishes.]),
  [`auto part` copies a description of the character interval, not the characters. This technique depends on properties of the underlying range. A filtered sequence of individual characters, for example, need not have contiguous storage.],
  "\"red,,blue,\"", "\"red,,blue\"", "[red][][blue]",
  [Remove the final delimiter and the final empty range disappears. The two adjacent delimiters are still present, so the empty middle field survives.],
  "Lifetime check.", [A vector of these views could outlive the loop. Its elements would still need the backing text. The literal here is safe; a local string returned through borrowed fields would require a different owner.])

#lesson(108, "Find missing deliveries", "set_difference", 100,
```cpp
#include <algorithm>
#include <iterator>
#include <print>
#include <vector>

int main() {
    std::vector need{7, 2, 7, 9, 4};
    std::vector got{7, 4, 4, 2};
    std::ranges::sort(need);
    std::ranges::sort(got);

    std::vector<int> missing;
    std::ranges::set_difference(
        need, got,
        std::back_inserter(missing));

    for (int id : missing)
        std::print("{} ", id);
}
```,
  "7 9",
  [Two items with id 7 were requested but only one arrived. A membership test would miss the shortage. The sorted-range algorithm matches one occurrence at a time and emits unmatched entries from the *first* input.],
  "Walk two sorted sequences",
  [After sorting, the requests are `[2, 4, 7, 7, 9]` and the deliveries are `[2, 4, 4, 7]`. Picture a finger on the first unprocessed entry in each sequence.],
  ("std::ranges::sort(got);", [Both ranges must be ordered by the same comparison used for the difference. Once sorted, an item behind a cursor can’t be needed to match a smaller item later. The 2s and the first pair of 4s cancel.]),
  ("need, got", [The next delivery is a surplus 4. It precedes the current request 7, so advance only the delivery cursor. The next two 7s match. There are no more deliveries to cover the remaining 7 and 9.]),
  ("std::back_inserter(missing)", [The output adaptor appends those two unmatched requests. The destination starts empty and is separate from both input ranges. It need not be pre-sized.]),
  [For each key the output count is the first count minus the second, floored at zero. The merge pass is linear in the two input sizes. If data is not already sorted, the two sorts may dominate the work. Removing duplicates first would change the question.],
  "need, got", "got, need", "4",
  [The direction now asks which deliveries were surplus. One copy of 4 has no matching request. The two missing requests from the first run are irrelevant in this direction.],
  "What counts as a match?", [The ordering determines equivalence: neither key precedes the other. For records, the ranges overload can project a different key field from each input before comparing.],
  revisit: ((72, "Key comparison"), (98, "Output iterators")))

#lesson(109, "Batch a range lazily", "views::chunk", 101,
```cpp
#include <print>
#include <ranges>

int main() {
    int jobs[]{1, 2, 3, 4, 5};
    auto groups = jobs
        | std::views::chunk(2);
    for (auto batch : groups) {
        int sum{};
        for (int n : batch) sum += n;
        std::print("[{}]", sum);
    }
}
```,
  "[3][7][5]",
  [The five jobs form three batches. No padding job appears and no tail is dropped. The two loops visit different kinds of elements: a range on the outside and an integer on the inside.],
  "Trace the boundaries",
  [C++23 `chunk` breaks traversal into consecutive, nonoverlapping groups. The argument is a maximum batch size and must be positive.],
  ("std::views::chunk(2)", [The first group covers positions 0 and 1. The second starts at position 2, not position 1. The last group starts at position 4 with a single element remaining.]),
  ("for (auto batch : groups)", [For this array, the loop variable describes an interval of the original sequence. It is not a vector containing copies of the two jobs.]),
  ("for (int n : batch) sum += n;", [Sum the elements that are actually present. Resetting `sum` in the outer loop gives 3, then 7, then 5. Assuming every group had a second element would break on the tail.]),
  [An input-only source can share traversal state between the outer range and its current chunk. Consume each group before advancing instead of saving it for later.],
  "chunk(2)", "chunk(3)", "[6][9]",
  [The boundary moves. The first group now contains 1, 2 and 3. The second contains 4 and 5, so the total across both groups remains 15.],
  "Overlapping windows.", [`views::slide(2)` would visit adjacent pairs including `(2, 3)` and would produce only full windows. It requires a forward range.])

#lesson(110, "A missing key looks present", "lower_bound", 72,
```cpp
#include <algorithm>
#include <iterator>
#include <print>

bool has(int k) {
    int ids[]{2, 5, 9};
    auto p = std::ranges::lower_bound(
        ids, k);
    return p != std::end(ids);
}

int main() {
    std::println("{}", has(4));
}
```,
  "true",
  [The table contains no 4. The search still finds a valid position. The function mistakes an insertion point for evidence that the key exists.],
  "What did the search promise?",
  [The ids are sorted in ascending order. The algorithm returns the first position whose element is not less than the target. For integers that means greater than or equal to it.],
  ("int ids[]{2, 5, 9};", [The 2 is too small. The 5 is already large enough and is the first such element. Inserting 4 just before 5 would preserve the order.]),
  ("std::ranges::lower_bound(\n    ids, k)", [The result points to 5. The search has done exactly what was requested. No second search is needed to inspect the candidate.]),
  ("return p != std::end(ids);", [This test proves that the position is dereferenceable. A target above 9 would fail it. Every target in the gap between 2 and 5 passes it.]),
  [For an ordinary sorted integer table, `ranges::binary_search` directly answers the membership question. Keeping the position is useful if the caller also needs to retrieve or insert a record.],
  "p != std::end(ids)", "p != std::end(ids) && *p == k", "false",
  [Short-circuit evaluation protects the dereference. For 4, the first test passes and the second compares 5 with 4. For a target above the table, the second expression is skipped.],
  "Custom ordering.", [When the order ignores fields, test equivalence under that order rather than equality of whole records. The lower bound has already established one direction of the comparison.],
  review: ("A gap in a sorted table counts as a hit", "has(4)", "has(5)", "true", "has(1)", "true", "false"))

// Chapter 08
#lesson(111, "An engaged false", "optional", 31,
```cpp
#include <optional>
#include <print>

void show(std::optional<bool> flag) {
    if (flag)
        std::println("set: {}", *flag);
    else
        std::println("unset");
}

int main() {
    show(false);
    show(true);
    show(std::nullopt);
}
```,
  "set: false\\nset: true\\nunset",
  [`optional<T>` owns a `T` or is disengaged. Its explicit boolean conversion means `has_value()`. To test for a present false, use `flag == false`. An empty optional compares unequal to both boolean values. Dereference requires engagement.],
  "Three states, two questions",
  [`show(false)` first constructs an optional containing a boolean. Only afterward does the body ask a second question, this time of the optional itself. There are two distinct conversions involved; read them in order.],
  ("show(false);", [`false` is a perfectly good payload. The converting constructor stores it and marks the optional engaged. Nothing here requests an empty optional.]),
  ("if (flag)", [Contextual conversion to `bool` invokes the optional’s explicit operator. It checks whether a payload exists. Both calls with a boolean enter this branch.]),
  ("std::println(\"set: {}\", *flag);", [Dereference only inside the successful branch. The formatter now receives the actual boolean. For `nullopt` this expression is skipped entirely.]),
  [When an interface distinguishes an inherited setting from an explicit “off”, replacing the optional with a plain boolean destroys information. Collapse the states only when computing the effective choice, for example with `flag.value_or(parent)`.],
  "if (flag)", "if (flag.value_or(false))", "unset\\nset: true\\nunset",
  [Both an absent setting and an explicit false now take the `else` path. The printed word `unset` is therefore misleading for the first call, even though the dereference stays safe.],
  "Choose the operation.", [`value()` throws `std::bad_optional_access` when empty. `value_or(false)` deliberately merges unset and disabled. `reset()` destroys the contained object. Use `expected` if absence needs an explanation.])

#lesson(112, "Return the failure type", "expected", 114,
```cpp
#include <expected>
#include <print>
#include <string_view>

using Port = std::expected<
    unsigned, std::string_view>;

[[nodiscard]] Port port(unsigned n) {
    if (!n || n > 65535)
        return std::unexpected("range");
    return n;
}

int main() {
    if (auto x = port(70000); !x)
        std::println("{}", x.error());
    std::println("{}", port(443).value());
}
```,
  "range\\n443",
  [C++23 `expected<T,E>` holds either `T` or `E`. `unexpected` selects the error. Use `*x` only on success and `x.error()` only on failure. Here `value()` throws `bad_expected_access<E>` on failure. The error views refer to literals.],
  "Read the result as a choice",
  [`Port` here is an alias for an entire result type. The first template argument describes a successful result. The second describes a failure. The object contains one of those alternatives, with a tag to distinguish them.],
  ("return std::unexpected(\"range\");", [For 70000 the upper-bound check succeeds. `unexpected` marks its argument as the error. The result stores a view of the string literal `range`.]),
  ("if (auto x = port(70000); !x)", [The boolean conversion asks whether there’s a successful value. The negation selects the error branch, where `error()` is valid.]),
  ("port(443).value()", [443 is in range. `return n` initializes the unsigned alternative. `value()` gives access to that integer while the result temporary still lives.]),
  [Calling `value()` on failure throws `std::bad_expected_access` carrying the error. Dereferencing with `*` instead requires success in advance. Neither operation turns an error into a number. Returning an error explicitly lets the caller choose how to handle it.],
  "port(70000)", "port(65535)", "443",
  [The boundary is inclusive. The first result now contains 65535, so the guarded print is skipped. Only the separate successful call prints 443.],
  "No payload?", [For `expected<void, E>`, `return {};` means success. `[[nodiscard]]` discourages ignoring the result.])

#lesson(113, "Parse the whole token", "from_chars", 121,
```cpp
#include <charconv>
#include <expected>
#include <print>
#include <string_view>
#include <system_error>

using S = std::string_view;
std::expected<int, S> parse(S s) {
    if (s.empty())
        return std::unexpected("empty");
    int n{};
    auto end = s.data() + s.size();
    auto [p, ec] = std::from_chars(
        s.data(), end, n);
    if (ec != std::errc{})
        return std::unexpected("number");
    if (p != end)
        return std::unexpected("tail");
    return n;
}
int main() {
    auto x = parse("42ms");
    if (!x) std::println("{}", x.error());
}
```,
  "tail",
  [`from_chars` parses the half-open range. Here `ec` signals success but `p` points at `m`. The integer overload skips no whitespace and accepts no leading plus sign.],
  "The parse has two results",
  [`from_chars` works on a pair of pointers. The second pointer marks the first byte outside the input. There’s no need for a terminator. The parser can recognize a valid number even when the entire token is not a number.],
  ("auto end = s.data() + s.size();", [For `42ms`, the end pointer is four characters past the start. The earlier empty check avoids forming this range for an empty view.]),
  ("std::from_chars(s.data(), end, n)", [The two digits form 42. Parsing stops at `m`. The returned error code indicates success, and `p` points at that unconsumed character.]),
  ("if (p != end)", [The caller requires the entire token. The pointer is two characters short of the end, so the function reports `tail` despite having read a valid prefix.]),
  [An invalid starting character and a number outside the destination type’s range give different error codes. This wrapper intentionally merges those into `number`. To accept a unit suffix, inspect the remainder starting at `p` instead of discarding it.],
  "parse(\"42ms\")", "parse(\" 42\")", "number",
  [The integer overload doesn’t skip leading whitespace. It can’t start a number at the first character, so the error-code branch runs before the tail check.],
  "Distinguish errors.", [`invalid_argument` means no matching prefix. `result_out_of_range` means it wouldn’t fit. Neither assigns `n`.])

#lesson(114, "Chain success paths", "and_then", 115,
```cpp
#include <expected>
#include <print>
#include <string>

using R = std::expected<int, int>;
R half(int n) {
    if (n % 2) return std::unexpected(n);
    return n / 2;
}
auto label(int n) {
    return half(n).and_then(half)
        .transform([](int x) {
            return std::to_string(x);
        });
}
int main() {
    auto a = label(12);
    auto b = label(10);
    std::println("{} / error {}",
        *a, b.error());
}
```,
  "3 / error 5",
  [`and_then` calls a function returning another `expected` with the same error type. `transform` wraps a plain string. The first chain reaches 3; the second fails at 5 and skips the conversion.],
  "The error skips later calls",
  [Both alternatives in `R` are integers. The result’s tag, not the sign or magnitude of the integer, distinguishes success from failure. `std::unexpected(n)` deliberately chooses the error alternative.],
  ("half(n)", [`half(12)` holds success 6. `half(10)` holds success 5. The next operation is attempted in both cases.]),
  (".and_then(half)", [`and_then` calls `half` again on a success. It returns that new result directly. The outcomes are success 3 and failure 5.]),
  (".transform([](int x)", [`transform` calls the lambda only on success. It wraps the returned string as a success. The error 5 passes through without string conversion.]),
  [Read the final type as `expected<string, int>` in namespace `std`. A callback that already returns an expected result belongs in `and_then`; using `transform` with such a callback would nest that result inside another success alternative.],
  "label(10)", "label(11)", "3 / error 11",
  [Eleven fails the first division. Neither the second division nor the text conversion runs for it. The error is now the original 11.],
  "Parallel vocabulary.", [C++23 `optional` also has `and_then` and `transform`. The failure path there carries no diagnostic.])

#lesson(115, "Lazy recovery", "or_else", 69,
```cpp
#include <optional>
#include <print>

int main() {
    int calls{};
    auto load = [&] {
        ++calls;
        return 7;
    };
    std::optional<int> cache{0};
    int a = cache.value_or(load());
    auto b = cache.or_else([&] {
        return std::optional{load()};
    });
    std::println("{} {} {}",
        a, *b, calls);
}
```,
  "0 0 1",
  [`load()` runs once, in the first call, even though 0 is present. C++23 `or_else` receives a callable, invoked only on absence. It returns an optional of the same type. For a plain value, `cache ? *cache : load()` is also lazy.],
  "When is the fallback run?",
  [`cache` already holds zero, which counts as a hit. The surprising part is that `load` still runs once. Both member calls need an argument, but they are passed quite different things.],
  ("int a = cache.value_or(load());", [Before `value_or` can be entered, the expression `load()` runs. It increments `calls` and supplies 7. The engaged optional selects zero instead.]),
  ("cache.or_else([&]", [The argument to `or_else` is an object with a call operator. Constructing this closure doesn’t run its body. The engaged optional bypasses the call.]),
  ("a, *b, calls", [`a` is an integer. `b` is still an optional. `*b` reads its contained zero and the final counter shows the one discarded load.]),
  [The empty capture-default spelling `[&]` permits implicit reference captures of needed locals. Here the outer loader refers to `calls`, and the recovery closure refers to `load`. Both objects live long enough for these synchronous calls.],
  "std::optional<int> cache{0};", "std::optional<int> cache;", "7 7 2",
  [Both lookups now miss. Neither assigns a value back into the original optional, so the second request also has to recover. The trace becomes `7 7 2`.],
  "With expected.", [`or_else` receives the error and returns an `expected` with the same value type. `transform_error` maps the error itself, for example from a parser diagnostic to an API diagnostic.])

#lesson(116, "Rethrow the same exception", "throw;", 51,
```cpp
#include <exception>
#include <print>
#include <stdexcept>

using Invalid = std::invalid_argument;
void read() {
    try {
        throw Invalid("bad id");
    } catch (const std::exception& e) {
        std::println("{}", e.what());
        throw;
    }
}
int main() {
    try {
        read();
    } catch (const Invalid&) {
        std::println("invalid");
    }
}
```,
  "bad id\\ninvalid",
  [Catch by const reference to inspect the dynamic object. `throw;` rethrows the active exception. In contrast, `throw e;` here creates a new exception from the static base type, slicing away the `invalid_argument` part.],
  "Preserve the exception type",
  [`Invalid` is an alias for `std::invalid_argument`, a class derived indirectly from `std::exception`. A handler can refer to a base part of the thrown object without changing what type was originally thrown.],
  ("throw Invalid(\"bad id\");", [The exception object carries the message `bad id`. The nearest matching handler accepts a const reference to its base.]),
  ("std::println(\"{}\", e.what());", [Virtual dispatch on `e.what()` uses the exception’s implementation to retrieve the message. No copy of the base is needed.]),
  ("throw;", [A bare `throw;` reactivates the currently handled exception. Search continues outside this handler. The handler in `main` still matches `Invalid`.]),
  [`throw e;` has an operand. It would initialize a new exception object using the static type of `e`, slicing to the base. The more specific outer handler would then miss it. With no other matching handler this program would terminate.],
  "throw;", "return;", "bad id",
  [The inner handler now treats the problem as resolved and returns from `read`. The caller’s handler is never entered, so only `bad id` appears.],
  "At the boundary.", [Put specific handlers before general ones. An exception escaping a `noexcept` function calls `std::terminate`. A destructor that throws out during stack unwinding also terminates the program.])

#lesson(117, "Commit after validation", "strong guarantee", 118,
```cpp
#include <print>
#include <stdexcept>
#include <vector>

using Rows = std::vector<int>;
using Error = std::invalid_argument;
void replace(Rows& dst, Rows next) {
    for (int n : next)
        if (n < 0)
            throw Error("negative");
    dst.swap(next);
}
int main() {
    Rows v{7};
    try {
        replace(v, {1, -1});
    } catch (const Error&) {
        std::println("kept {}", v[0]);
    }
    replace(v, {2});
    std::println("now {}", v[0]);
}
```,
  "kept 7\\nnow 2",
  [The replacement is built and checked separately. With these allocators `swap` exchanges storage without throwing. That’s the commit point. The parameter then destroys the old contents.],
  "Find the first visible write",
  [The strong exception guarantee here means that if replacement fails, the caller’s vector keeps its previous contents. To verify it, locate the first operation that could alter those contents and inspect every potential failure before it.],
  ("void replace(Rows& dst, Rows next)", [`dst` aliases the existing vector. `next` is a separate vector, built before the function body starts. Failure to allocate it cannot change `dst` here.]),
  ("if (n < 0) throw Error(\"negative\");", [Inspect 1 and then −1. Throw on the second element. Unwinding destroys the candidate vector. The caller still owns its original 7.]),
  ("dst.swap(next);", [The next call passes validation. With these allocators `swap` exchanges the vectors’ storage without moving individual integers. `next` now owns the old contents.]),
  [The order matters more than the presence of a catch block. A catch can report a failure, but it can’t infer how to undo an arbitrary sequence of writes. Here destruction of the by-value parameter also disposes of the replaced storage on success.],
  "replace(v, {1, -1});", "replace(v, {1, 0});", "now 2",
  [The first replacement now succeeds, so the handler doesn’t print. The second call replaces the intermediate vector and the only output is `now 2`.],
  "Guarantees.", [The strong guarantee preserves the original state on failure. The basic guarantee preserves validity and prevents leaks, but allows changed contents.])

#lesson(118, "What assert is for", "<cassert>", 112,
```cpp
#include <cassert>
#include <print>

class Window {
    unsigned used_{};
    static constexpr unsigned cap = 8;
public:
    bool take(unsigned n) {
        if (n > cap - used_)
            return false;
        used_ += n;
        assert(used_ <= cap);
        return true;
    }
};
int main() {
    Window w;
    bool ok = w.take(6);
    std::println("{} {}", ok, w.take(3));
}
```,
  "true false",
  [`<cassert>` is standard C++23. Use `assert` for internal assumptions. An enabled assertion that fails reports the condition and aborts; it doesn’t throw.],
  "Prove the update is bounded",
  [The private counter starts at zero. Assume it lies between zero and eight on entry. The subtraction in the guard is then safe. If the guard allows an update, the new count is guaranteed to remain in that same interval.],
  ("if (n > cap - used_)", [With six requested and eight free, `6 > 8` is false. The function continues. Later, with two free, `3 > 2` causes an ordinary failure return.]),
  ("used_ += n;", [Only the first call reaches this statement. It changes the counter to six. This operation must take place in every build.]),
  ("assert(used_ <= cap);", [The comparison verifies the invariant after the change. Removing the check removes no update and no input validation.]),
  [Why compare with the remaining space? Computing `used_ + n` first could wrap in unsigned arithmetic for a sufficiently large request. Starting from a valid state, `cap - used_` is representable, and the guard proves the eventual sum cannot overflow.],
  "w.take(3)", "w.take(2)", "true true",
  [The second request now exactly fills the window. The guard uses `>` rather than `>=`, so equality is accepted. The assertion permits eight and both calls return true.],
  "Build mode.", [Defining `NDEBUG` before including the header disables evaluation. Never hide work in `assert(w.take(6))`. `static_assert` checks at compile time.])

#lesson(119, "A filesystem error", "error_code", 76,
```cpp
#include <filesystem>
#include <print>
#include <system_error>

namespace fs = std::filesystem;

int main() {
    fs::path file{"data"};
    file /= "items.txt";
    std::println("{}",
        file.extension().string());

    std::error_code ec;
    auto n = fs::file_size("", ec);
    if (ec)
        std::println("no size");
    else
        std::println("{} bytes", n);
}
```,
  ".txt\\nno size",
  [`/=` joins path components. Extracting an extension doesn’t query the filesystem. The size query uses an empty path so it fails here on Linux. `if (ec)` means failure, the opposite of `if (result)` for `expected`.],
  "Two kinds of path operation",
  [The code uses two independent inputs. `file` is a path assembled from components. The later size query deliberately receives an empty path, not the path in `file`. No sample file is required to reproduce the result.],
  ("file /= \"items.txt\";", [`operator/=` appends the filename component using path rules. Nothing is opened, created or checked on disk.]),
  ("file.extension().string()", [`extension()` examines the last component. The returned path contains `.txt`, including the leading dot. `string()` supplies text for formatting.]),
  ("auto n = fs::file_size(\"\", ec);", [The overload taking `ec` asks the filesystem for metadata. Failure sets `ec`. The returned size must not be treated as a measurement on this path.]),
  [`error_code` carries a numeric code and its category. Its boolean conversion tests for a nonzero error. Two calls separated by an `exists` check could still see different files; the result of the operation you actually need is the one to inspect.],
  "\"items.txt\"", "\"items.tar.gz\"", ".gz\\nno size",
  [Only the final extension is returned, so the first line becomes `.gz`. The size query still uses the empty path and still fails here.],
  "Overload choice.", [Without `ec`, a filesystem error here throws `filesystem_error`. With it, check `ec` before using the size. A prior `exists` check can’t guarantee success.])

#lesson(120, "Mixed integer domains", "cmp_less", 121,
```cpp
#include <print>
#include <utility>
#include <vector>

int main() {
    std::vector v{8, 9};
    int i = -1;
    using Size = decltype(v.size());
    std::println("{}",
        std::cmp_less(i, v.size()));
    std::println("{}",
        std::in_range<Size>(i));
    if (std::in_range<Size>(i)) {
        auto k = static_cast<Size>(i);
        if (k < v.size())
            std::println("{}", v[k]);
    }
}
```,
  "true\\nfalse",
  [`cmp_less` compares the integer values without letting a negative signed operand become a large unsigned value. `in_range` instead tests representability in the destination type. Neither alone proves an index valid.],
  "Three tests for an index",
  [The integer −1 is mathematically less than the number of elements. That fact alone is insufficient for indexing. The program separates numerical comparison, representability in a destination type and membership in a particular range.],
  ("std::cmp_less(i, v.size())", [`cmp_less` accounts for the different signedness of the operands. It can answer true without first turning −1 into a huge unsigned value.]),
  ("std::in_range<Size>(i)", [The vector’s size type is unsigned. `in_range` asks whether conversion would preserve the number. For −1 it returns false.]),
  ("if (k < v.size())", [Only a representable value reaches the cast. The separate comparison then checks this vector’s current size. Equality with the size would still be out of bounds.]),
  [`static_cast` spells out a conversion; it does not certify that a value is in range. Converting −1 to an unsigned type gives its largest value. A later comparison could then answer a different question from the one the author intended.],
  "int i = -1;", "int i = 2;", "false\\ntrue",
  [Two is representable but equals this vector’s size. The two tests print `false` and `true`. The last guard blocks the read, so there is no third line.],
  "Signed count.", [Use `std::ssize(v)` from `<iterator>` when it fits. For elements in reverse, use `v | std::views::reverse`.])

#lesson(121, "Choose the arithmetic type", "numeric_limits", 120,
```cpp
#include <cstdint>
#include <limits>
#include <optional>
#include <print>

using U = std::uint32_t;
std::optional<U> bytes(U n, U width) {
    constexpr auto max =
        std::numeric_limits<U>::max();
    if (width && n > max / width)
        return std::nullopt;
    return n * width;
}
int main() {
    auto n = bytes(1'000'000, 8);
    auto x = bytes(1'000'000, 8'000);
    std::println("{} {}",
        *n, x.has_value());
}
```,
  "8000000 false",
  [`max / width` bounds `n` before multiplication. Zero width skips division. Apostrophes separate digits. `uint32_t`, where available, is exactly 32 unsigned bits.],
  "Prove the product fits first",
  [`U` can represent integers up to 4,294,967,295. For a positive width, the largest valid count is that limit divided by the width, rounded down. The comparison can therefore reject an oversized request without ever forming its product.],
  ("bytes(1'000'000, 8)", [The safe count limit is 536,870,911. One million fits, so the function returns an engaged optional holding 8,000,000.]),
  ("bytes(1'000'000, 8'000)", [The safe count limit is only 536,870. One million exceeds it. The function returns an empty optional before multiplying.]),
  ("if (width && n > max / width)", [Built-in `&&` short-circuits. The division is skipped when width is zero. The multiplication then gives zero, a valid result.]),
  [Storing a product into a wider destination afterward doesn’t widen the multiplication. The operand types and their promotions determine how the arithmetic is performed. Either select an adequate type before multiplying or check the bound first as here.],
  "8'000", "0", "8000000 true",
  [The second request now has a valid zero-byte result. `has_value()` reports true even though its contained number is zero.],
  "Promotion.", [`long long z = i * j;` multiplies two `int`s as `int`. Widen an operand first. Signed integer overflow is undefined. Unsigned arithmetic wraps.])

#lesson(122, "Success without a payload", "expected<void>", 114,
```cpp
#include <expected>
#include <print>

using Status = std::expected<void, int>;

Status check(bool online) {
    if (!online)
        return std::unexpected(503);
    return {};
}

int main() {
    int writes{};
    auto send = [&]() -> Status {
        ++writes;
        return {};
    };
    auto a = check(false).and_then(send);
    auto b = check(true).and_then(send);
    std::println("{} {} {}", a.error(),
                 b.has_value(), writes);
}
```,
  "503 true 1",
  [There is no successful value to return from `check`, but there is a useful failure code. `std::expected<void, int>` models exactly those states. A successful operation supplies no argument to its continuation.],
  "What does an empty list mean?",
  [First look at the declared return type. The braces in `return {};` initialize an object of that type. The same tokens mean different things in a function returning an optional, a vector or this status type.],
  ("return std::unexpected(503);", [Construct a failure. `and_then` sees the error, skips the callback and produces another failed status with code 503. It is valid to inspect `a.error()` because this input is known to take that path.]),
  ("auto send = [&]() -> Status", [The callback accepts no parameters. It increments the outside integer and returns another status. Its explicit trailing return type gives `return {};` a concrete type to initialize.]),
  ("auto b = check(true).and_then(send);", [This call starts with a successful status. The continuation is invoked once, with no payload to unpack. Its returned status becomes `b`, which reports success. The write counter confirms only one invocation.]),
  [`std::optional<int>{}` represents absence. A default-constructed `std::expected<void, int>` represents success. A default-constructed `std::expected<int, int>` even has a successful integer value, initialized to zero. The empty list is not a universal failure signal.],
  "check(true).and_then(send)", "check(false).and_then(send)", "503 false 0",
  [The second continuation is skipped as well. Testing `b.has_value()` is safe in either state and now reports false. No write happened.],
  "Choosing the return type.", [Use `and_then` for another fallible operation. `transform` wraps an ordinary callback result as a success instead. Even a callback returning `void` can be used that way.])

#lesson(123, "Validate a timeout option", "parse / chain", 122,
```cpp
#include <charconv>
#include <expected>
#include <print>
#include <string_view>
#include <system_error>

using S = std::string_view;
using R = std::expected<unsigned, S>;

R number(S s) {
    if (s.empty())
        return std::unexpected("empty");
    unsigned n{};
    auto end = s.data() + s.size();
    auto [p, ec] = std::from_chars(
        s.data(), end, n);
    if (ec != std::errc{} || p != end)
        return std::unexpected("syntax");
    return n;
}
R timeout(unsigned n) {
    if (n > 60)
        return std::unexpected("limit");
    return n * 1000u;
}
int main() {
    S args[]{"5", "5s", "61", ""};
    for (S s : args) {
        auto r = number(s)
            .and_then(timeout);
        if (r) std::print("{} ", *r);
        else std::print("{} ", r.error());
    }
}
```,
  "5000 syntax limit empty",
  [The input is seconds written as unsigned decimal digits. The output is milliseconds. Before multiplying, the parser must establish that all the text belongs to a representable number, then the application must accept the number of seconds.],
  "Which stage rejected the input?",
  [Both stages return the same result type. The success value changes units at the second stage. The error is a view of a literal, so it doesn’t rely on the input view surviving.],
  ("if (ec != std::errc{} || p != end)", [For `5s`, the number parser obtains 5 successfully but stops at `s`. The second test rejects the leftover character. An input too large for `unsigned` takes the first test. This wrapper groups both as `syntax`.]),
  ("if (n > 60)", [The input `61` is a perfectly valid number. The application rejects it here. A successful value is at most 60, so even the minimum standard range of `unsigned` can represent the product 60000.]),
  (".and_then(timeout)", [Only `5` and `61` reach this stage. It returns success 5000 for the first and error `limit` for the second. The other errors pass through, including the empty input detected before any pointer arithmetic.]),
  [If different units are a recurring source of mistakes, make the second stage return a duration type. `and_then` can change the success type while keeping the same error type. That lets a caller see the unit without inspecting the implementation.],
  "\"5\", \"5s\", \"61\", \"\"", "\"0\", \"05\", \"60\", \"-1\"", "0 5000 60000 syntax",
  [Zero is an engaged result. The leading zero in `05` does not imply octal here. Sixty is accepted at the boundary. The unsigned overload doesn’t recognize the minus sign as part of its number.],
  "Error policy.", [To distinguish an out-of-range integer from malformed digits, inspect `std::errc::result_out_of_range` separately. This program deliberately has a different word for a representable number rejected by the application.],
  revisit: ((113, "Token parsing"), (114, "Error chains")))

#lesson(124, "Translate only the error", "transform_error", 114,
```cpp
#include <expected>
#include <print>
#include <string_view>

using Result = std::expected<int, int>;
using Text = std::string_view;

Text explain(int code) {
    return code == 2 ? "missing" : "io";
}

int main() {
    Result a{2};
    Result b = std::unexpected(2);
    auto x = a.transform_error(explain);
    auto y = b.transform_error(explain);
    std::println("{} {}", *x, y.error());
}
```,
  "2 missing",
  [The integer 2 appears twice. It is data in one result and an error code in the other. A library boundary needs to change the vocabulary for failures while preserving successful values.],
  "Read the two type slots",
  [Each input is `expected<int, int>`. The success and failure types happen to be identical. The active state, not the number or its type, determines which branch runs.],
  ("Result b = std::unexpected(2);", [The wrapper selects the error state explicitly. Without it, constructing this result from the integer 2 would produce a success like `a`.]),
  ("a.transform_error(explain)", [This input is successful. C++23 `transform_error` preserves the 2 without invoking `explain`. The new error type still comes from the callback’s return type.]),
  ("b.transform_error(explain)", [The failed input invokes the translator with code 2. Its result becomes the new error. Both output objects have type `expected<int, Text>`.]),
  [The known states justify `*x` and `y.error()` here. For unknown inputs branch on engagement before either access. The error views refer to string literals and survive the translator call.],
  "std::unexpected(2)", "std::unexpected(9)", "2 io",
  [Only the failed input changes. Code 9 selects the general I/O message. The successful number 2 is still data, despite also being a known error code.],
  "Recovery is different.", [`or_else` can turn failure into success by returning a new result. `transform_error` replaces the payload of a failure while preserving its state.])

#lesson(125, "Trailing junk is accepted", "stoi / pos", 113,
```cpp
#include <cstddef>
#include <print>
#include <stdexcept>
#include <string>

using Bad = std::invalid_argument;

bool valid(const std::string& s) {
    std::size_t end{};
    try {
        int n = std::stoi(s, &end);
        return n > 0;
    } catch (const Bad&) {
        return false;
    } catch (const std::out_of_range&) {
        return false;
    }
}

int main() {
    std::println("{}", valid("12s"));
}
```,
  "true",
  [This setting accepts a positive decimal integer using `stoi` syntax, with no trailing characters. Invalid and oversized inputs already have handlers. A leftover suffix takes neither exception path.],
  "Locate the first unused byte",
  [`stoi` accepts a numeric prefix. The second parameter lets a caller recover where that prefix ended. A successful return alone does not certify the entire input.],
  ("std::size_t end{};", [This variable receives a character position on success. It is an output parameter, not a bound on how much input the function can examine.]),
  ("int n = std::stoi(s, &end);", [For `12s` the converted integer is 12 and the unused suffix begins at offset 2. The string has size 3. Neither the syntax of the prefix nor its magnitude is a problem.]),
  ("return n > 0;", [The value check passes and discards the other half of the parse result. Catching additional exceptions wouldn’t catch this case.]),
  [`stoi` also accepts leading whitespace and an optional sign. If your grammar forbids them, enforce that separately or use a narrower parser such as `from_chars` with an explicit end check.],
  "return n > 0;", "return n > 0 && end == s.size();", "false",
  [The positive prefix is no longer sufficient. Its endpoint must coincide with the end of the whole string, including any trailing spaces.],
  "Useful failures.", [A token with no digits exercises the exception handler. A fractional suffix exercises successful conversion followed by rejection. Test both paths.],
  review: ("A numeric prefix passes validation", "\"12s\"", "\"12\"", "true", "\"7.5\"", "true", "false"))

// Chapter 09
#lesson(126, "Where T comes from", "deduction", 127,
```cpp
#include <print>
#include <type_traits>

template<class T>
T larger(T a, T b) {
    return a < b ? b : a;
}
template<class T>
T floor_at(T x,
           std::type_identity_t<T> n) {
    return larger(x, n);
}

int main() {
    auto a = larger<double>(3.5, 4);
    auto b = floor_at(3.5, 4);
    std::println("{:.1f} {:.1f}", a, b);
}
```,
  "4.0 4.0",
  [`larger(3.5, 4)` fails deduction: one parameter suggests `double`, the other `int`. Supplying `<double>` fixes `T` first, so 4 can convert. `type_identity_t<T>` is just `T` in a *non-deduced context*. Only `x` determines `T` for `floor_at`.],
  "Deduction comes before conversion",
  [Treat each occurrence of `T` in a parameter type as a possible source of evidence. Deducing a function template argument is a pattern-matching step. It doesn’t normally search for a common arithmetic type that could hold both inputs.],
  ("T larger(T a, T b)", [If both parameters participate, `3.5` suggests `double` and `4` suggests `int`. There is no single deduction that agrees with both.]),
  ("larger<double>(3.5, 4)", [Writing `<double>` fixes the template argument. The parameter types are now both `double`. Ordinary argument conversion can turn 4 into 4.0.]),
  ("std::type_identity_t<T> n", [`type_identity_t<T>` expands to the same type as `T`, but through a nested type that blocks deduction here. Only the first argument chooses `T`.]),
  [The alias controls where information flows. It is useful for a fallback, a limit or another argument meant to adapt to a primary value. That conversion can still lose information if, for example, the first parameter fixes an integer type.],
  "larger<double>(3.5, 4)", "larger(3.5, 4)", "!",
  [Deduction now gets incompatible answers. The error occurs before the body is instantiated. Changing the comparison in the body cannot fix it.],
  "What about auto?", [`void f(auto a, auto b)` abbreviates a function template with two independent type parameters. To require one deduced type, give both parameters the same named `T`.],
  repair: ("Conflicting deductions", "deduced conflicting types for parameter 'T' ('double' and 'int')",
    "larger(3.5, 4)", "larger(3.5, 4.0)", "4.0 4.0",
    [Give deduction the same answer twice. A floating literal changes the argument type before matching begins. Explicit `<double>` instead fixes the specialization first and permits a conversion. Both approaches yield 4.0 here.]))

#lesson(127, "Deduce a class template", "CTAD", 28,
```cpp
#include <array>
#include <concepts>
#include <cstddef>
#include <print>

template<class T, std::size_t N>
auto head(const std::array<T, N>& a) {
    static_assert(N > 0);
    return a.front();
}

int main() {
    std::array a{1, 2};
    std::array b{1, 2, 3};
    static_assert(!std::same_as<
        decltype(a), decltype(b)>);
    std::println("{} {}",
        head(a), head(b));
}
```,
  "1 1",
  [Class template argument deduction (CTAD) uses deduction guides. For `array`, element types must agree. The count determines the bound. `a` is `std::array<int, 2>`. `N` is a value parameter, part of the type.],
  "A number inside a type",
  [Class template argument deduction lets an initializer determine a specialization. For `std::array`, a deduction guide takes the first argument’s type, requires the other arguments to deduce the same type, and counts the positions. Both the type and count become template arguments.],
  ("std::array a{1, 2};", [Two integers give `std::array<int, 2>`. There’s no runtime size argument to a constructor here. The two integers initialize the array’s elements.]),
  ("std::array b{1, 2, 3};", [Three integers give `std::array<int, 3>`. The type check succeeds because the bounds differ, even though the elements have the same type.]),
  ("auto head(const std::array<T, N>& a)", [Match the parameter against each array. One specialization of `head` gets `N = 2` and the other gets `N = 3`. Both pass the assertion.]),
  [The parameter borrows the whole array. `front()` gives access to its first element, but plain `auto` return deduction produces an integer value here. If the bound were zero, the compile-time assertion would reject this use before any read could occur.],
  "std::array a{1, 2};", "std::array a{1, 2u};", "!",
  [`unsigned int` and `int` are different types. This deduction guide doesn’t choose between them. Spelling `std::array<unsigned, 2>` explicitly would give both initializers a destination type.],
  "Instantiations.", [`head<int, 2>` and `head<int, 3>` are different functions. `head` returns a copy. `const auto&` would return a reference into the argument.],
  repair: ("Array deduction fails", "no matching function for call to 'array(int, unsigned int)'",
    "std::array a{1, 2u};", "std::array<unsigned, 2> a{1, 2u};", "1 1",
    [With the specialization supplied, the arguments initialize unsigned elements. The integer constant 1 fits, so the list is valid. A negative constant would still be rejected for narrowing. The second array in the program keeps its original type.]))

#lesson(128, "Choose a specialization", "traits / _v", 148,
```cpp
#include <print>
#include <type_traits>

template<class T>
struct IsPtr : std::false_type {};

template<class U>
struct IsPtr<U*> : std::true_type {};

template<class T>
inline constexpr bool pointer_v =
    IsPtr<T>::value;

int main() {
    std::println("{} {}", pointer_v<int>,
                 pointer_v<const int*>);
    std::println("{}",
        pointer_v<int* const>);
}
```,
  "false true\\nfalse",
  [The primary template inherits a false `value`. The partial specialization matches a pointer pattern. `const int*` fits with `U = const int`. Top-level const on the pointer itself doesn’t fit `U*`, so this deliberately incomplete trait rejects it.],
  "Match a pattern in a type",
  [`IsPtr` is a class template, not a function. Requesting `IsPtr<T>` selects a class definition. Its base supplies a static constant named `value`, which the variable template `pointer_v` exposes as a boolean.],
  ("struct IsPtr : std::false_type {};", [The primary definition accepts any type and inherits `false`. For `int` there’s no more specific matching definition.]),
  ("struct IsPtr<U*> : std::true_type {};", [The partial specialization asks whether some `U` makes `U*` match. For a pointer to const int, choose `U = const int`. This definition inherits `true`.]),
  ("pointer_v<int* const>", [In `int* const` the const applies to the pointer itself. There’s no `U` you can put before `*` that adds that outer qualification.]),
  [Read `::value` as an ordinary qualified lookup into the selected class. The angle brackets on `pointer_v` select an instance of a variable template. There’s no `()` because reading a compile-time boolean doesn’t require a call.],
  "IsPtr<T>::value", "IsPtr<std::remove_cv_t<T>>::value", "false true\\ntrue",
  [Strip top-level const or volatile before matching. The last argument becomes `int*`, so the pointer pattern now matches it. The const on the pointee in the earlier test survives.],
  "In real code.", [Use `std::is_pointer_v<T>`, which handles both forms. In the library, `_v` typically names a trait value and `_t` a nested type, as in `std::remove_cv_t<T>`. `template<>` starts an explicit specialization.])

#lesson(129, "Discard a branch", "if constexpr", 130,
```cpp
#include <print>
#include <string>

template<class T>
auto count(const T& x) {
    if constexpr (requires { x.size(); })
        return x.size();
    else
        return 1;
}

int main() {
    auto a = count(std::string{"abc"});
    auto b = count(27);
    std::println("{} {}", a, b);
}
```,
  "3 1",
  [The `requires` expression tests well-formedness without calling `size`. During instantiation, `if constexpr` discards the other branch. Only surviving returns affect `auto` deduction: `string::size_type` in one specialization, `int` in the other.],
  "Two bodies from one definition",
  [Imagine generating a body for each call. The question inside `requires` is whether `x.size()` is well-formed for this particular parameter. The name `x` has a type by then, even though there’s no runtime value to examine.],
  ("requires { x.size(); }", [The expression is valid for a const string. For an integer it would try to select a member of a nonclass type, so the requirement is false.]),
  ("return x.size();", [Only the first return participates. Its type is the string’s size type. When called, the function reads the length of `abc`, giving 3.]),
  ("return 1;", [Only the fallback participates. The valid body simply returns the integer 1. There is no compiled call to `27.size()`.]),
  [This is stronger than optimizing a branch whose condition happens to be constant. The discarded dependent statement needn’t be instantiated. The two specializations can even deduce different return types because deduction happens separately for each.],
  "if constexpr", "if", "!",
  [An ordinary `if` makes both returns participate. The integer specialization now tries to call `size`, and the string specialization also has incompatible deduced return types.],
  "Not preprocessing.", [Both branches must parse. A misspelled nondependent name can still fail at definition time. In a non-template function, even a discarded branch is checked. Use a constraint if the whole overload should disappear.],
  repair: ("Two return types", "inconsistent deduction for auto return type",
    "template<class T>\nauto count(const T& x) {\n    if (requires { x.size(); })\n        return x.size();\n    else\n        return 1;\n}", "template<class T>\nint count(const T&) { return 1; }\n\ntemplate<class T>\n    requires requires(const T& t) {\n        t.size();\n    }\nauto count(const T& x) {\n    return x.size();\n}", "3 1",
    [Move the decision to overload resolution. Both candidates match the string, but the constrained one wins. Only the fallback matches the integer. There’s no longer a single body with inconsistent returns. Each overload decides its own result type.]))

#lesson(130, "Why requires appears twice", "requires", 131,
```cpp
#include <concepts>
#include <print>
#include <string>

template<class T>
    requires requires(const T& t) {
        typename T::value_type;
        { t.empty() } noexcept
            -> std::same_as<bool>;
    }
bool blank(const T& x) {
    return x.empty();
}

int main() {
    std::println("{}",
        blank(std::string{}));
}
```,
  "true",
  [`typename` requires a nested type. The compound requirement asks for a valid nonthrowing call whose result is exactly `bool`. The arrow constrains `decltype((t.empty()))`; it doesn’t request conversion to `bool`. No `t` is constructed.],
  "Separate the clause and the test",
  [Read the outer `requires` as “make this function available only if the following condition holds.” The inner `requires` builds that condition. Its braces contain a list of checks, not a function body to execute.],
  ("requires requires(const T& t)", [Introduce a hypothetical `const T&` named `t` for the checks. This probes the same access path the real function will have through `x`.]),
  ("typename T::value_type;", [Require that the qualified name denotes a type. A string provides `value_type`, its character type. No value of that type has to be constructed.]),
  ("{ t.empty() } noexcept\n    -> std::same_as<bool>;", [Check that `t.empty()` exists and cannot throw according to its declaration. Then apply `same_as<bool>` to its expression type, including reference information.]),
  [The arrow acts like an extra template argument inserted at the front: for a result of type `R`, read `std::same_as<R, bool>`. A proxy convertible to `bool` wouldn’t pass. Only after these checks succeed does the actual function call evaluate `x.empty()`.],
  "std::same_as<bool>", "std::same_as<int>", "!",
  [The method still exists and can be called without throwing. Its `bool` result fails the new exact type requirement. That eliminates the candidate before its body is needed.],
  "Substitute int.", [The requirements fail, so `blank(3)` has no viable overload. Give a reusable requirement a name with `template<class T> concept Check = requires …;`. The next page shows how that affects overload ordering.],
  repair: ("Exact type versus conversion", "'t.empty()' does not satisfy return-type-requirement",
    "std::same_as<int>", "std::convertible_to<bool>", "true",
    [If the interface needs a boolean answer rather than an exact return type, ask for conversion to `bool`. This also admits suitable proxy results. The separate `noexcept` check still tests the call itself; it doesn’t require that subsequent conversion to be nonthrowing.]))

#lesson(131, "Which constraint wins?", "concept", 148,
```cpp
#include <concepts>
#include <print>

template<class T>
concept Number = std::integral<T>;

template<class T>
concept Natural = Number<T>
    && std::unsigned_integral<T>;

int kind(Number auto) { return 1; }
int kind(Natural auto) { return 2; }

int main() {
    std::println("{} {} {}",
        kind(-1), kind(1u), kind(true));
}
```,
  "1 2 2",
  [Each constrained `auto` introduces a template parameter. `Natural` refines `Number` by reusing it and adding a requirement. The stronger constraint *subsumes* the weaker one. For equally good matches here, that selects the second overload.],
  "How constraints break a tie",
  [`Number auto` is shorthand for a deduced parameter constrained by `Number`. Both functions use the same ordinary argument pattern. If both are viable there’s no conversion advantage. The compiler must compare their constraints.],
  ("concept Number = std::integral<T>;", [`Number` includes integral types. `kind(-1)` deduces `int`. The signed type fails the extra unsigned test, so the only viable function returns 1.]),
  ("concept Natural = Number<T>", [`Natural` explicitly includes `Number<T>` and another condition. For `1u` both pass, and the shared requirement lets the compiler recognize the refinement.]),
  ("kind(true)", [The classification is about the type, not the mathematical value. `bool` is integral and is not signed. It satisfies the unsigned concept, so `kind(true)` returns 2.]),
  [Constraint ordering uses shared atomic requirements and rules for their combination. It isn’t a general theorem prover. Reusing a named concept preserves the identity of the underlying requirement. Two independently written but logically equivalent tests needn’t do that.],
  "kind(1u)", "kind(1)", "1 1 2",
  [The positive value is identical. Removing the suffix gives it signed type `int`. Only `Number` now accepts it, so the middle answer changes to 1.],
  "Two surprises.", [Repeating a trait expression at two source locations instead of reusing a concept can cause ambiguity. `bool` satisfies `std::unsigned_integral`.])

#lesson(132, "Tell the parser what T hides", "typename", 147,
```cpp
#include <print>

struct Box {
    using value_type = int;
    template<class U>
    U read() const { return U{7}; }
};

template<class B>
auto get(const B& b) {
    typename B::value_type x =
        b.template read<int>();
    return x;
}

int main() {
    std::println("{}", get(Box{}));
}
```,
  "7",
  [`B::value_type` depends on a template parameter. In this declaration `typename` tells the parser it names a type. After `b.`, `template` tells it to parse `<int>` as template arguments rather than a less-than expression. Substitution later checks the claims.],
  "Parse now, check again later",
  [The compiler must parse the definition of `get` before it knows what class `B` represents. Some names depend on the specialization. The author supplies just enough information to decide which grammar to use.],
  ("typename B::value_type x", [`typename` announces that `B::value_type` starts a declaration. `x` is the variable being declared. For `Box` its type becomes `int`.]),
  ("b.template read<int>();", [After an expression of dependent type, `template` tells the parser that the next name can be followed by a template argument list. The argument here is `int`.]),
  ("get(Box{})", [At `get(Box{})`, check both claims. `Box` provides the alias and a const member template. `read<int>` initializes an integer from 7.]),
  [The two uses of `template` serve different purposes. `template<class U>` introduces a parameter for a declaration. `b.template` introduces no parameter at all. It tells the parser how to interpret a use of an existing member.],
  "b.template read<int>()", "b.read<int>()", "!",
  [Without the hint the parser can take `<` as a comparison. The resulting error may point at `int` or `>`, a few tokens after the missing keyword.],
  "Other spellings.", [Watch for `p->template f<U>()` and `T::template rebind<U>`. `typename` can be omitted in contexts already requiring a type, including the right side of a type alias declaration.],
  repair: ("A missing parser hint", "expected 'template' keyword before dependent template name",
    "b.read<int>()", "b.template read<decltype(x)>()", "7",
    [Restore the parser hint and use the destination’s declared type as the template argument. `x` is already in scope in its initializer. `decltype(x)` inspects its type without reading its uninitialized value. Here that type is `int`.]))

#lesson(133, "Forward the call site", "forward<T>", 21,
```cpp
#include <print>
#include <utility>

char route(int&) { return 'L'; }
char route(int&&) { return 'R'; }

template<class T>
void relay(T&& x) {
    std::println("{} {}", route(x),
        route(std::forward<T>(x)));
}

int main() {
    int n{};
    relay(n);
    relay(2);
}
```,
  "L L\\nL R",
  [#flow([`n` → `T = int&`],[`2` → `T = int`]) `T&&` is a forwarding reference here. For the lvalue, `int& &&` collapses to `int&`. For the literal, the parameter is `int&&`. `forward<T>` casts back to the corresponding category.],
  "Derive forward one call at a time",
  [Here `T&&` can bind to either kind of argument because `T` is deduced for this call. The crucial extra information is stored in `T` itself. Conceptually, `forward<T>(x)` requests a cast to `T&&` after reference collapsing.],
  ("relay(n);", [`relay(n)` deduces `T = int&`. Substituting gives an lvalue reference combined with an rvalue reference. It collapses to `int&`. Both calls see lvalues.]),
  ("relay(2);", [`relay(2)` deduces `T = int`. The parameter type is `int&&`. The expression naming `x` is still an lvalue, so the first call prints L.]),
  ("route(std::forward<T>(x))", [Cast the second occurrence back to `int&&` for the literal call. That expression is an xvalue. It selects the overload returning R.]),
  [`forward` can recover the lvalue versus rvalue distinction without preserving every detail. The original literal was a prvalue; the forwarded expression identifies the now materialized integer. Both can bind to the same rvalue-reference overload here.],
  "std::forward<T>(x)", "std::move(x)", "L R\\nL R",
  [`move` unconditionally requests an xvalue. The first call now also reports `L R`, giving a downstream operation permission to consume the caller’s named integer.],
  "Spot the exception.", [`const T&&` isn’t a forwarding reference. Neither is `T&&` in a non-template member when `T` was already fixed by the class. `move(x)` would treat both arguments as expiring.])

#lesson(134, "Expand and fold", "Args...", 89,
```cpp
#include <print>
#include <string_view>

template<class... T>
void report(const T&... xs) {
    std::println("count {}",
        sizeof...(T));
    auto emit = [](const auto& x) {
        std::print("[{}]", x);
    };
    (emit(xs), ...);
}

int main() {
    auto word = std::string_view{"ok"};
    report(7, word, true);
}
```,
  "count 3\\n[7][ok][true]",
  [`class... T` declares a type pack. `const T&... xs` creates one parameter per type. `sizeof...(T)` counts types. The comma fold expands to `emit(x1), (emit(x2), emit(x3))`. Built-in comma sequences the calls left to right.],
  "Read the pattern beside the dots",
  [The three arguments do not need one common type. A parameter pack names a sequence of template arguments, and a related function parameter pack supplies one local parameter for each. Here the types are `int`, `std::string_view` and `bool`.],
  ("void report(const T&... xs)", [Repeat the pattern `const T&` for each type. Think of three read-only parameters, each with its own type. No homogeneous array is formed.]),
  ("sizeof...(T)", [`sizeof...(T)` counts entries in the type pack. It returns three regardless of the number of bytes occupied by any argument.]),
  ("(emit(xs), ...);", [Apply the pattern `emit(xs)` to each parameter. The comma operator sequences the resulting calls, so the brackets appear in argument order.]),
  [The lambda is generic: its `auto` parameter is itself deduced anew for each call. The comma here is an operator joining expressions, not just punctuation separating arguments. That’s why this fold can impose a definite execution order on the calls.],
  "report(7, word, true);", "report(word, 7);", "count 2\\n[ok][7]",
  [There are now two template arguments in the new order. The same body produces `count 2` and `[ok][7]` without a hand-written overload for that combination.],
  "Expansion versus fold.", [`f(xs...)` makes one call with many arguments. `(f(xs), ...)` makes one call per argument. An empty comma fold does nothing. `(0 + ... + xs)` uses 0 as the initial value.])

#lesson(135, "A constructor hijacks copy", "remove_cvref_t", 40,
```cpp
#include <concepts>
#include <print>
#include <type_traits>

struct Tag {
    Tag() = default;
    Tag(const Tag&) {
        std::println("copy");
    }
    template<class T>
        requires (!std::same_as<
            std::remove_cvref_t<T>, Tag>)
    explicit Tag(T&&) {
        std::println("other");
    }
};
int main() {
    Tag a;
    Tag b{a};
    Tag c{42};
}
```,
  "copy\\nother",
  [Without the constraint, `T` deduces as `Tag&`. That binds to `a` without adding const, a better match than `const Tag&`. Stripping references and top-level qualifiers lets the constraint reject all forms of `Tag`.],
  "Why a template can beat copy",
  [Direct initialization with braces considers explicit constructors. With `a` as the input, there are two interesting candidates before applying the constraint: a conventional copy and a specialization of the forwarding constructor.],
  ("Tag(const Tag&)", [The copy parameter is `const Tag&`. It can bind to `a`, but adds a read-only qualification to the access path.]),
  ("explicit Tag(T&&)", [For a mutable lvalue the template deduces `T = Tag&`. Reference collapsing gives a `Tag&` parameter. This binding would win before a nontemplate tie-breaker.]),
  ("std::remove_cvref_t<T>, Tag", [Remove reference and top-level qualifiers from the deduced type before comparing with `Tag`. It matches, so the negated constraint disables this candidate.]),
  [For `Tag c{42}` the normalized type is `int`, so the forwarding constructor remains available. Excluding the class itself avoids this hijack. A real wrapper can also constrain the constructor to types that can initialize its actual stored member.],
  "std::remove_cvref_t<T>", "T", "other\\nother",
  [Now `Tag&` compares unequal to `Tag`. The constraint mistakenly allows the forwarding constructor for `a`. Both constructions print `other`.],
  "Why explicit fails.", [Direct initialization with braces considers explicit constructors. Restrict the accepted inputs.])

#lesson(136, "One accessor, four forms", "forward_like", 29,
```cpp
#include <concepts>
#include <print>
#include <utility>

struct Box {
    int n;
    template<class Self>
    decltype(auto) get(this Self&& self) {
        return std::forward_like<Self>(
            self.n);
    }
};
int main() {
    Box b{3};
    b.get() = 7;
    using R = decltype(Box{}.get());
    static_assert(std::same_as<R, int&&>);
    std::println("{}", b.n);
}
```,
  "7",
  [`Self` is deduced from the object before the dot. C++23 `forward_like<Self>` applies its reference category and adds const when needed. `decltype(auto)` preserves the reference.],
  "Forward the containing object",
  [`this Self&& self` is a deduced object parameter. The call before the dot supplies the object. The name `self` inside the body is an lvalue expression even when the original object was a temporary.],
  ("b.get() = 7;", [For `b.get()`, `Self` is `Box&`. Giving the field the same access category yields `int&`. The caller can assign through it and change `b.n` to 7.]),
  ("std::forward_like<Self>(self.n)", [`forward_like<Self>` applies the model type’s constness and reference category to the field here. A const lvalue box therefore yields `const int&`.]),
  ("using R = decltype(Box{}.get());", [The unevaluated call on `Box{}` deduces `Self = Box` and returns `int&&`. A const rvalue would give `const int&&`, completing the four cases.]),
  [`decltype(auto)` preserves that reference type at the return boundary. It does not keep the enclosing object alive. `auto n = Box{}.get();` copies while the box lives. Saving the returned reference instead would leave it dangling after the declaration.],
  "decltype(auto) get", "auto get", "!",
  [Plain `auto` strips the reference. Assignment to the resulting integer value is ill-formed, and the assertion expecting `int&&` fails too.],
  "Lifetime.", [`auto x = Box{4}.get();` copies in time. Saving `auto&&` instead leaves a dangling reference after the semicolon.],
  repair: ("Lost reference on return", "lvalue required as left operand of assignment",
    "auto get(this Self&& self)", "auto&& get(this Self&& self)", "7",
    [Here `forward_like` always produces a reference to a member. `auto&&` deduces an lvalue reference for the lvalue call and an rvalue reference for the temporary. Don’t generalize this repair to a body returning a fresh value: a reference to that temporary would dangle.]))

#lesson(137, "One counter per tag", "template<auto>", 142,
```cpp
#include <print>

template<auto Tag>
int next() {
    static int id{};
    return ++id;
}

int main() {
    int a = next<1>();
    int b = next<1u>();
    int c = next<1 + 0>();
    std::println("{} {} {}", a, b, c);
}
```,
  "1 1 2",
  [The function body contains one declaration of `id`, yet two counters come into existence. The spelling `1u` selects a different function from `1`. The longer expression `1 + 0` selects the original function again.],
  "Which calls share storage?",
  [The angle brackets supply a compile-time value. The empty parentheses then call a function with no runtime arguments. To identify the specialization here, write down both the type and the value of that template argument.],
  ("template<auto Tag>", [This declares a non-type template parameter. Unlike `class T`, `Tag` stands for a value. Unlike `int Tag`, `auto Tag` lets each argument determine its own type. The body needn’t mention the name for it to matter.]),
  ("static int id{};", [Each function specialization has its own local static. The first call selects the specialization for `int` value 1. Its counter starts at zero and becomes 1. Returning from the function leaves that counter alive.]),
  ("int b = next<1u>();", [The suffix makes this one an `unsigned int`. It compares equal to the earlier 1, but the different type selects another specialization. That function increments its own zero to 1.]),
  [The last argument, `1 + 0`, is a constant expression of type `int` with value 1. Its spelling is irrelevant. The first counter advances to 2. Separate statements make the order of the increments explicit.],
  "template<auto Tag>", "template<int Tag>", "1 2 3",
  [Now every argument must supply an `int` constant. The unsigned value 1 fits and converts to `int`. All three calls reach a single specialization and increment the same object.],
  "One counter per thread?", [No. These counters are shared across threads calling the same specialization. Safe initialization of a local static doesn’t make `++id` atomic. Concurrent updates would need synchronization.])

#lesson(138, "Find the first job to retry", "predicate", 172,
```cpp
#include <concepts>
#include <functional>
#include <optional>
#include <print>
#include <span>

struct Job {
    int id, retries;
    bool urgent;
    bool stuck() const {
        return retries >= 3;
    }
};

template<class P>
requires std::predicate<P&, const Job&>
auto first(std::span<const Job> jobs,
           P test) -> std::optional<int> {
    for (const auto& j : jobs)
        if (std::invoke(test, j))
            return j.id;
    return std::nullopt;
}

int main() {
    Job q[]{{7, 1, true}, {8, 3, false}};
    auto a = first(q, &Job::urgent);
    auto b = first(q, &Job::stuck);
    std::println("{} {}", a.value_or(-1),
                 b.value_or(-1));
}
```,
  "7 8",
  [One search reads a flag. The other calls a function. The loop accepts both because its constraint and its implementation use the same rules for invoking a callable. Neither search copies a job.],
  "Expand the two invocations",
  [Both calls convert the array to a read-only span. The second argument determines `P` separately for each call. It describes a member of `Job` without picking a particular job yet.],
  ("requires std::predicate<P&, const Job&>", [The named parameter `test` is an lvalue, and the loop supplies a const job. The concept asks for a boolean-testable invocation with those argument forms. It also carries semantic requirements, such as giving equal results for equal inputs, that compilation alone can’t verify.]),
  ("std::invoke(test, j)", [With `&Job::urgent`, read this as `j.urgent`. The result is a reference to a const boolean, which works in the condition. The first record matches, so the search returns 7 immediately.]),
  ("auto b = first(q, &Job::stuck);", [Here the invocation means `j.stuck()`. The first job has one retry and fails the test. Job 8 has three and passes. The member function’s trailing `const` matters because the loop has read-only access.]),
  [Writing `test(j)` directly would fail for both member pointers. Conversely, an ordinary lambda works with `invoke` too. Returning an optional *id* separates absence from any valid number and leaves no reference into the queue.],
  "retries >= 3", "retries > 3", "7 -1",
  [Exactly three retries no longer qualify. The second loop reaches `nullopt`. Only the printing code chooses `-1` for that state; callers of `first` can still distinguish an absent id from an actual id of −1.],
  "How much work?", [Each search stops at the first match and tests every job on a miss. For repeated queries, storing an index can save scans, but every change to a flag or retry count can make the index stale.],
  revisit: ((130, "Requirements"), (85, "Member calls")))

#lesson(139, "Turn positions into a pack", "index_sequence", 90,
```cpp
#include <cstddef>
#include <print>
#include <tuple>
#include <utility>

template<class T, std::size_t... I>
void show(const T& row,
          std::index_sequence<I...>) {
    (std::print("{} ", std::get<I>(row)),
     ...);
}

int main() {
    auto row = std::tuple{7, 'x', true};
    show(row,
         std::make_index_sequence<3>{});
}
```,
  "7 x true",
  [Each tuple position can have a different type. A runtime loop index cannot be the template argument of `get`. Instead, generate a separate expression for every position you want to read.],
  "Expand the comma fold",
  [Read the second argument as a list of positions encoded in a type. The parameter has no name because the function needs the positions deduced from its type, not data from the object.],
  ("std::make_index_sequence<3>{}", [This constructs an object of type `std::index_sequence<0, 1, 2>`. The bound 3 itself is excluded, just like the end of a half-open interval.]),
  ("std::index_sequence<I...>", [Matching the parameter against the argument deduces the pack `I` as 0, 1, 2. Each is a constant of type `std::size_t`.]),
  ("std::get<I>(row)", [The larger print expression expands once per index. The first call formats an integer, the next a character, the last a boolean. The built-in comma operator sequences those calls from left to right.]),
  [The fold’s comma joins the expanded calls. The comma between the format string and its argument belongs to the argument list. Only the outer one controls evaluation order.],
  "std::make_index_sequence<3>{}", "std::index_sequence<2, 0, 2>{}", "true 7 true",
  [The explicit pack specifies an order and repeats a position. No tuple elements are rearranged. Every listed index still has to be in range at compile time.],
  "Which tool?", [Use `std::apply` to pass every field to one call. An index pack is useful when you need selected positions or a different call per element.])

#lesson(140, "A constraint admits floats", "requirements", 130,
```cpp
#include <print>
#include <type_traits>

template<class T>
concept Integer = requires {
    typename std::is_integral<T>;
};

template<class T>
int mode(T) { return 0; }

template<Integer T>
int mode(T) { return 1; }

int main() {
    std::println("{}", mode(2.5));
}
```,
  "1",
  [Mode 1 is reserved for integral types. A double still selects it. The requirement tests whether a trait type can be named, not whether the trait reports true.],
  "Translate the requirement",
  [Substitute `double` for `T`. The distinction is between a well-formed class specialization and the boolean value that specialization exposes.],
  ("typename std::is_integral<T>;", [This is a type requirement. `std::is_integral<double>` is a perfectly good type representing a false answer. Merely naming the type succeeds.]),
  ("template<Integer T>", [The constrained overload participates because `Integer<double>` is satisfied. The unconstrained overload is also viable. Both parameter types match equally well.]),
  ("int mode(T) { return 1; }", [With otherwise equivalent templates, the more constrained overload wins here. Its body returns 1 without checking the argument again.]),
  [Removing `typename` and writing only `std::is_integral_v<T>;` would test that an expression can be formed. A false expression can still be formed. The requirement must test its value.],
  "typename std::is_integral<T>;", "requires std::is_integral_v<T>;", "0",
  [The inner `requires` introduces a nested requirement. Its constraint must be satisfied. The double now selects the fallback. With just this one condition, the concept could simply equal `std::is_integral_v<T>`.],
  "Test outside the domain.", [Positive examples alone can make a constraint that accepts everything look correct. Include an unrelated type whose trait is well-formed and false.],
  review: ("An integral-only overload accepts doubles", "mode(2.5)", "mode(7)", "1", "mode(nullptr)", "1", "0"))

// Chapter 10
#lesson(141, "Which file defines it?", "extern / inline", 142,
```cpp
#include <print>

// api.hpp
namespace api {
    inline constexpr int limit = 4;
    extern int used;
    int remaining();
}

// api.cpp
int api::used = 1;
int api::remaining() {
    return limit - used;
}

int main() {
    ++api::used;
    std::println("{}", api::remaining());
}
```,
  "2",
  [A source file after preprocessing forms a translation unit. `extern int used;` declares the object. The qualified definition supplies storage. The ordinary function and variable here each need one program-wide definition.],
  "A declaration is enough to compile",
  [The comments label a possible file split. In this runnable version the whole block is one translation unit. To imagine the split, put the `namespace api` block in a guarded header and include that header from the implementation and from a separate caller.],
  ("extern int used;", [This promises that a variable named `api::used` of type `int` exists. A caller can generate the increment without seeing its initial value or storage.]),
  ("int api::used = 1;", [This is where the variable is defined, initially 1. The `api::` qualification connects it to the earlier declaration instead of defining a global `used`.]),
  ("return limit - used;", [`main` changes the shared integer to 2. In the function body the names resolve in `api`, giving `4 - 2`. A separate caller would link to this definition.]),
  [Including a header copies declarations into each translation unit. A guard prevents duplicate inclusion within one unit. It cannot turn multiple external definitions of an ordinary variable in different units into one legal definition. That’s a separate job for the language’s `inline` rules.],
  "int api::used = 1;", "int used = 1;", "!!",
  [Unqualified `used` now defines a different object. The caller and function still use `api::used`. Each can compile, but the linker cannot find the promised definition.],
  "One-definition rule.", [An `inline` variable with external linkage can be defined identically in several translation units under the ODR rules. They refer to one object. `inline` on a function doesn’t force call-site substitution.],
  repair: ("The definition is missing", "undefined reference to `api::used'",
    "int used = 1;", "namespace api { int used = 1; }", "2",
    [Reopen the namespace to define the object declared in the header. The linker searches for the qualified entity `api::used`, not any variable whose last name is `used`. This definition replaces the misplaced global one.]))

#lesson(142, "Three meanings of static", "linkage", 158,
```cpp
#include <print>

namespace {
    int serial() {
        static int next{};
        return ++next;
    }
}
struct Task {
    inline static int made{};
    int id{serial()};
    Task() { ++made; }
};

int main() {
    Task a, b;
    std::println("{} {} {}",
        a.id, b.id, Task::made);
}
```,
  "1 2 2",
  [`id` lives in each object. `made` is a single static data member. `next` has block scope but static storage duration. A namespace-scope `static` function has internal linkage, like `serial` in the unnamed namespace here.],
  "Separate scope from lifetime",
  [Scope tells you where source code can use a name. Storage duration tells you how long the corresponding storage exists. Linkage determines whether declarations in different places can refer to the same entity. The counters illustrate why these questions differ.],
  ("static int next{};", [The name `next` is visible only in `serial`. The object has static storage duration. Returning from `serial` doesn’t reset the count, so the next call continues from 1.]),
  ("int id{serial()};", [Each new task runs this member initializer before its constructor body. The two returned serial numbers go into two different `id` members.]),
  ("inline static int made{};", [There is one `Task::made`, independent of the number of task objects. Both default constructor bodies increment that same integer.]),
  [Why an unnamed namespace around `serial`? Its name has internal linkage. If this definition were placed in a header, different translation units could get different functions and separate local counters. That would be a poor source of program-wide identifiers.],
  "static int next{};", "int next{};", "1 1 2",
  [Now each call starts a fresh zero-valued counter. Both tasks receive id 1. The separate class counter still counts the two constructor calls.],
  "Initialization versus use.", [Dynamic initialization of a block static runs once on first passage, with concurrent callers waiting. If it throws, a later call retries. That protection doesn’t extend to later increments.])

#lesson(143, "Expand the macro first", "# / __VA_OPT__", 118,
```cpp
#include <print>
#include <version>

#define SHOW(x) \
    std::println("{}: {}", #x, (x))
#define LOG(fmt, ...) \
    std::println(fmt __VA_OPT__(,) \
                 __VA_ARGS__)

int main() {
    int n{6};
    SHOW(++n);
    LOG("done");
    LOG("count {}", n);
}
```,
  "++n: 7\\ndone\\ncount 7",
  [`#x` stringizes the argument’s tokens. Only `(x)` executes. The backslash continues a directive. `__VA_OPT__(,)` inserts a comma only for nonempty variadic input. `##` in other macros pastes two tokens into one.],
  "Read the expanded tokens",
  [Before type checking, the preprocessor replaces a macro invocation with tokens from its definition. Trace the tokens first, then ask what the resulting ordinary C++ expression does. Two appearances of the same argument needn’t mean two evaluations.],
  ("#x", [The `#` uses the spelling of the argument. For `SHOW(++n)` it produces the string literal `"++n"`. Creating that literal doesn’t increment anything.]),
  ("(x)", [The other occurrence produces the expression `(++n)`. This increments 6 to 7 and supplies the value printed next to the spelling.]),
  ("__VA_OPT__(,)", [With `LOG("done")` there are no trailing tokens, so the optional comma vanishes. With `n` supplied, it expands to a comma separating the format from the argument.]),
  [Parentheses around a substituted expression can preserve grouping. They can’t guarantee single evaluation. A replacement containing `(x)` twice would insert the argument twice. An ordinary function parameter usually gives a clearer guarantee about where evaluation happens.],
  "SHOW(++n);", "SHOW(n++);", "n++: 6\\ndone\\ncount 7",
  [The first label becomes `n++`. Post-increment supplies the old value 6 to the print. The next statement observes the completed increment, so the last line still ends in 7.],
  "Feature checks.", [Include `<version>` and test `#if __cpp_lib_print >= 202207L` for the original print facility. `#if` can hide syntax before the compiler parses it.])

#lesson(144, "When must it be constant?", "if consteval", 142,
```cpp
#include <print>

consteval int square(int n) {
    return n * n;
}
constexpr int mode(int n) {
    if consteval {
        return square(n);
    } else {
        return n;
    }
}
constinit int hits = square(2);

int main() {
    constexpr int a = mode(3);
    int b = mode(3);
    std::println("{} {} {}",
        a, b, ++hits);
}
```,
  "9 3 5",
  [`constexpr` permits a constant call. Declaring `a` requires one. C++23 `if consteval` selects the first branch in that context. For `b`, it selects the other branch, even if optimized.],
  "The context selects a branch",
  [The key distinction is between an evaluation that the language requires to be constant and a calculation an optimizer happens to do early. `if consteval` tests the former. Two calls with the same numerical inputs can therefore have different specified results.],
  ("constexpr int a = mode(3);", [The initializer of the `constexpr` variable must be a constant expression. The first branch runs. In this immediate context it can pass its parameter to `square`.]),
  ("int b = mode(3);", [The initializer of the automatic `int` here is an ordinary evaluation. The second branch returns 3. Folding this result into a machine instruction must preserve that answer.]),
  ("constinit int hits = square(2);", [`hits` must be statically initialized. `square(2)` supplies 4. Later `++hits` is legal because `constinit` doesn’t make the variable read-only.]),
  [`square` is an immediate function. An ordinary call to it with a value only known at runtime would be ill-formed. Putting that call in the constant-evaluated branch makes `mode` usable in both contexts.],
  "int b = mode(3);", "constexpr int b = mode(3);", "9 9 5",
  [The second call now also has to be evaluated as a constant expression. Both calls select the squaring branch, so the program prints `9 9 5`.],
  "Other contracts.", [`consteval` requires constant evaluation of ordinary calls. `constinit` requires static initialization; `hits` is still mutable.])

#lesson(145, "Flags with a scoped enum", "bit mask", 13,
```cpp
#include <bit>
#include <print>
#include <utility>

enum class Access : unsigned {
    read  = 1u << 0,
    write = 1u << 1,
    exec  = 1u << 2
};
constexpr auto bit(Access a) {
    return std::to_underlying(a);
}
int main() {
    using enum Access;
    auto m = bit(read) | bit(write);
    m &= ~bit(write);
    bool ok = (m & bit(read)) != 0;
    std::println("{} {:03b} {}", ok, m,
                 std::popcount(m));
}
```,
  "true 001 1",
  [`1u` makes the shift unsigned. OR combines flags. AND with a complemented mask clears selected bits. `popcount` counts set bits. The format field requests at least three binary digits with zero padding.],
  "Follow three bits of the mask",
  [Read just the lowest three bits, with the execute bit on the left and read on the right. The helper function converts each scoped enumerator to its underlying unsigned integer before combining it with others.],
  ("auto m = bit(read) | bit(write);", [Read is `001` and write is `010`. Bitwise OR sets each position that was set in either input. The combined mask ends in `011`.]),
  ("m &= ~bit(write);", [Complementing `010` gives a mask ending in `101`, with all higher bits set too. AND keeps the other positions but forces the write bit to zero.]),
  ("bool ok = (m & bit(read)) != 0;", [The remaining mask is `001`. AND with the read bit gives 1, which compares unequal to zero. The boolean test is true and the set-bit count is one.]),
  [The same spelling `&` has several roles in C++. Here it sits between two unsigned expressions, so it computes a bitwise intersection. In a declaration such as `Access& a` it would instead be part of a reference type.],
  "m &= ~bit(write);", "m ^= bit(exec);", "true 111 3",
  [Exclusive OR toggles just the execute bit. It was clear, so the new mask contains all three flags. Applying the same toggle a second time would restore the previous mask.],
  "Precedence.", [`m & mask != 0` means `m & (mask != 0)`. Store `auto bits = m & mask;`. Then `bits != 0` tests for any selected bit, `bits == mask` for all.])

#lesson(146, "Bytes aren’t an integer", "bit_cast / byteswap", 149,
```cpp
#include <array>
#include <bit>
#include <cstdint>
#include <print>

using U = std::uint16_t;
using Bytes = std::array<std::uint8_t, 2>;

int main() {
    Bytes raw{0x12, 0x34};
    auto n = std::bit_cast<U>(raw);
    using E = std::endian;
    static_assert(E::native == E::little
               || E::native == E::big);
    if constexpr (E::native == E::little)
        n = std::byteswap(n);
    std::println("{:#06x}", n);
}
```,
  "0x1234",
  [`bit_cast` creates a value with the corresponding representation. It requires equally sized, trivially copyable types. Here every source pattern is a valid `U`. C++23 `byteswap` reverses byte order on the little-endian path.],
  "Bytes first, number second",
  [The input convention here is big-endian: the most significant byte appears first. Its intended numerical value is `0x12` times 256 plus `0x34`. That convention belongs to the data format. It may differ from the machine’s convention.],
  ("Bytes raw{0x12, 0x34};", [The first byte in memory is `0x12`, followed by `0x34`. At this point the array has an order, but the program hasn’t assigned weights to those positions.]),
  ("auto n = std::bit_cast<U>(raw);", [`bit_cast` produces an unsigned integer with the corresponding representation. A little-endian host reads the first byte as least significant, yielding `0x3412`.]),
  ("n = std::byteswap(n);", [On that host `byteswap` reverses the two byte positions to get `0x1234`. On a big-endian host the original interpretation was already correct.]),
  [The cast requires equally sized, trivially copyable types. It creates a value rather than turning the array’s address into an integer pointer. For these exact-width unsigned types all bit patterns represent values. Don’t generalize that property to arbitrary class layouts.],
  "0x12, 0x34", "0x00, 0x2a", "0x002a",
  [The first byte contributes zero and the second contributes 42. The format width includes the prefix, giving two leading zero digits in `0x002a`.],
  "Why the checks?", [We assume exact-width types and equally sized objects. The assertion excludes mixed endianness. Structs can have padding and invalid representations; copying their bytes isn’t a portable encoding.])

#lesson(147, "A derived type as an input", "CRTP", 136,
```cpp
#include <print>

template<class D>
struct Twice {
    void twice() {
        D& self = static_cast<D&>(*this);
        self.step();
        self.step();
    }
};
struct Counter : Twice<Counter> {
    int n{};
    void step() { ++n; }
};
int main() {
    Counter c;
    c.twice();
    std::println("{}", c.n);
}
```,
  "2",
  [The curiously recurring template pattern (CRTP) supplies `Counter` as `D`. Inside `Twice<Counter>`, the cast recovers the enclosing `Counter` from its base subobject. Lookup then finds `Counter::step`.],
  "Expand the base specialization",
  [`Counter` names itself as an argument while its definition is still being written. This is the curiously recurring template pattern, often called CRTP. It works because the base can be formed before the body of `twice` needs the complete derived type.],
  ("struct Counter : Twice<Counter>", [Substitute `Counter` for `D`. Each `Counter` now has a `Twice<Counter>` base supplying the inherited `twice` member.]),
  ("D& self = static_cast<D&>(*this);", [Inside that base member, `*this` denotes the base subobject. The cast asks for the enclosing `Counter` by reference. No new counter is constructed.]),
  ("self.step(); self.step();", [The type of `self` is now known. Each ordinary call to `Counter::step` increments the same `n`. The initial zero becomes two.]),
  [The cast doesn’t perform a runtime check. Its validity relies on a construction rule: this base subobject really must be part of the stated derived object when the member is used. A standalone base object would break that assumption.],
  "D& self = static_cast<D&>(*this);", "D self = static_cast<D&>(*this);", "0",
  [Dropping the reference copies the complete counter into a local. Both increments succeed on that copy. The caller prints its own unchanged zero.],
  "Hidden precondition.", [Calling `twice()` on a standalone `Twice<Counter>` would break that downcast. Restrict base construction when necessary. C++23 `void twice(this auto& self)` can express this operation without the cast.])

#lesson(148, "Find the missing overload", "enable_if / SFINAE", 130,
```cpp
#include <concepts>
#include <print>
#include <type_traits>

template<class T>
std::enable_if_t<std::is_integral_v<T>,
                 int>
rank(T) { return 1; }

int rank(...) { return 0; }

int score(std::integral auto) {
    return 1;
}
int score(...) { return 0; }
int main() {
    std::println("{} {}",
        rank(3.5), score(3.5));
    std::println("{} {}",
        rank(3), score(3));
}
```,
  "0 0\\n1 1",
  [For `double`, `enable_if_t<false, int>` names no type. Substitution failure is not an error (SFINAE) in this immediate context. The candidate drops out and the ellipsis fallback wins. `score` expresses the same restriction with a concept.],
  "Reconstruct the candidate set",
  [The older function template hides a condition in its return type. The newer one puts the condition on a parameter. Both examples also supply a fallback taking an ellipsis, which accepts these arguments but ranks below a typed match.],
  ("std::is_integral_v<T>", [Substitute `double` for `T`. The trait is false. There’s no nested result type for `enable_if_t` to name. The template candidate drops out.]),
  ("rank(T) { return 1; }", [The trait is true. The alias supplies `int`, giving the ordinary signature `int rank(int)`. Its exact match beats the ellipsis.]),
  ("int score(std::integral auto)", [For `score` the integral concept controls viability directly. The typed candidate is absent for 3.5 and preferred for 3, reproducing the two results.]),
  [SFINAE means “substitution failure is not an error”. It applies here because the failure is in the immediate context of substituting the function type. Moving a broken declaration into the body would generally produce an error after selection, too late to try the fallback.],
  "std::is_integral_v<T>", "std::is_floating_point_v<T>", "1 0\\n0 1",
  [Only `rank` changes its admission rule. The first pair now disagrees as `1 0`, and the second as `0 1`. The ellipsis overloads still provide both fallback results.],
  "Limit.", [A failure inside an instantiated function body is usually a hard error. The bare `...` here is a variadic fallback, not a template parameter pack.])

#lesson(149, "What the cast promises", "const_cast", 60,
```cpp
#include <print>
#include <span>

int main() {
    int n{3};
    const int& view = n;
    int& ref = const_cast<int&>(view);
    ref = 7;
    auto bytes = std::as_bytes(
        std::span{&n, 1});
    bool full = bytes.size() == sizeof(n);
    std::println("{} {}", n, full);
}
```,
  "7 true",
  [The object `n` was created mutable, so the write is permitted. If `n` had been defined `const`, writing through the cast would be undefined. `as_bytes` exposes a read-only `span` of bytes covering the object representation.],
  "Recover a path, not a new object",
  [There is a single integer throughout this program. Read the original declaration before judging the cast. A const reference can refer either to a truly const object or to a mutable object exposed through a read-only interface.],
  ("const int& view = n;", [`n` was defined as `int`. Binding `view` to it prevents writes through the name `view`. It does not create a separate const integer.]),
  ("int& ref = const_cast<int&>(view);", [`ref` is another alias for the same object. The cast removes the access restriction. Writing 7 is valid here because the original object is mutable.]),
  ("std::as_bytes(std::span{&n, 1})", [The span covers one integer. Its byte view covers the full object representation. Its size is measured in bytes rather than in integers, hence the comparison with `sizeof`.]),
  [If the original declaration were `const int n{3};`, forming the nonconst reference by a cast would still be possible. Writing through it would have undefined behavior. The compiler’s acceptance of a cast isn’t evidence that every later operation is permitted.],
  "ref = 7;", "ref += 7;", "10 true",
  [The compound assignment first reads the original 3, then writes 10. The byte count describes the type’s storage, so the second result stays true.],
  "Read the other casts.", [`static_cast` requests a conversion known to the type system. `dynamic_cast` can check a downcast. `reinterpret_cast` can change how a pointer is typed, but it doesn’t establish alignment, start an object’s lifetime or grant permission to access it as an unrelated type.])

#lesson(150, "Adapt an output pointer", "out_ptr", 53,
```cpp
#include <memory>
#include <print>

void create(int** dst) {
    *dst = new int{42};
}

int main() {
    std::unique_ptr<int> p;
    create(std::out_ptr(p));
    std::println("{}", *p);
    p.reset();
    std::println("{}", !p);
}
```,
  "42\\ntrue",
  [#flow([`create`],[adapter],[`p` owns 42]) C++23 `std::out_ptr` provides an adapter convertible to `int**`. At the end of the statement the adapter hands the written pointer to the smart pointer. Its default deleter matches this allocation.],
  "Follow the extra asterisk",
  [The parameter type `int**` means pointer to a slot holding an `int*`. That slot is what the callee will change. A smart pointer object has a different type and may contain other state, so its own address is not that slot.],
  ("create(std::out_ptr(p));", [`out_ptr` creates a temporary adapter. Conversion for the call lets `create` write to a raw pointer slot managed by that adapter.]),
  ("*dst = new int{42};", [`new int{42}` creates an integer and returns its address. Dereferencing `dst` once reaches the pointer slot. Assignment puts the address there.]),
  ("std::println(\"{}\", *p);", [At the end of the call statement, the adapter finishes transferring ownership into `p`. The following statement can now dereference it to read 42.]),
  [`reset` later deletes the integer and makes the owner empty. This choice of deleter follows from the allocation expression. A library returning a handle that requires `close_handle` instead would need that operation in the owner’s deleter.],
  "create(std::out_ptr(p));", "create(&p);", "!",
  [The expression `&p` has type `std::unique_ptr<int>*`. It doesn’t supply an `int**`. The failure is at the call boundary, before any attempt to allocate an integer.],
  "Boundary only.", [Use a matching custom deleter if needed. For a new API return a value directly, or use `std::make_unique<int>(42)` for separate ownership.],
  repair: ("The wrong pointer level", "cannot convert 'std::unique_ptr<int>*' to 'int**'",
    "create(&p);", "int* raw{};\n    create(&raw);\n    p.reset(raw);", "42\\ntrue",
    [The manual spelling shows the missing slot. `raw` holds an address and `&raw` has precisely the type the function requires. `reset` adopts the result. An exception between acquisition and adoption could leak it, which is why the single-statement adapter is preferable here.]))

#lesson(151, "Suspend at a yield", "generator", 105,
```cpp
#include <generator>
#include <print>

std::generator<int> ids(int n) {
    std::print("start ");
    for (int i = 0; i < n; ++i)
        co_yield i;
    std::print("end");
}

int main() {
    auto seq = ids(3);
    std::print("made ");
    for (int n : seq) {
        std::print("{} ", n);
        if (n == 1) break;
    }
}
```,
  "made start 0 1",
  [`std::generator` is a C++23 single-pass coroutine range. `begin()` starts the body. Each `co_yield` exposes a result and suspends; increment resumes. After `break`, destruction frees the frame without executing the final print.],
  "A function with a pause point",
  [The generator owns the state of a suspended coroutine. Picture a frame containing the parameter, any locals that must survive suspension and the place to resume. Calling `ids` prepares this state. The consumer controls how far the body runs.],
  ("auto seq = ids(3);", [Store 3 as the bound and receive the generator. The coroutine is initially suspended, so the caller prints `made` before the body prints `start`.]),
  ("co_yield i;", [Beginning iteration resumes the body. It prints `start` and yields 0. Incrementing the iterator resumes after the yield, advances `i` and yields 1.]),
  ("if (n == 1) break;", [The caller prints 1 and leaves the loop without another increment. The coroutine stays suspended. Destroying the generator releases the frame and destroys live locals.]),
  [Frame cleanup is different from completing every remaining statement. If an open resource must be released on early cancellation, a local owner with a destructor works even when a cleanup call written after the last yield would be skipped.],
  "if (n == 1) break;", "~", "made start 0 1 2 end",
  [The consumer requests the last value and then advances once more. Execution reaches the end of the producer’s loop and finally prints `end`.],
  "Other coroutines.", [`co_await` can suspend; `co_return` completes the body. Neither creates a thread by itself. Borrowed objects must still be alive on resumption.])

#lesson(152, "Report the caller’s line", "source_location", 143,
```cpp
#include <print>
#include <source_location>

using Site = std::source_location;

void trace(Site s = Site::current()) {
    std::println("{}:{}", s.file_name(),
                 s.line());
}

#line 40 "cache.cpp"
void load(Site from = Site::current()) {
    trace(from);
    trace();
}

#line 80 "app.cpp"
int main() { load(); }
```,
  "app.cpp:80\\ncache.cpp:42",
  [Both messages come from inside `load`, yet only one points there. A default argument can record the place that called the function. A wrapper can either pass that information along or start a new record.],
  "Where was the argument omitted?",
  [The `#line` directives set the presumed line number and filename for the following source. They make this single file behave like excerpts from two files, even if you paste extra lines above them. The output shown is GCC’s.],
  ("void load(Site from = Site::current())", [The call in `main` supplies no argument. In this default argument, `current()` captures the call site, line 80 of `app.cpp`. The declaration at line 40 is not the location being reported.]),
  ("trace(from);", [An explicit argument carries that captured location through the wrapper. The default argument of `trace` is unused. `file_name()` and `line()` read the stored information; neither inspects the runtime call stack.]),
  ("trace();", [This call omits the argument again. Count from the directive: the definition of `load` begins at 40, the first call occupies 41, and this call occupies 42. The location now describes `cache.cpp`.]),
  [Older logging macros often insert `__FILE__` and `__LINE__` at the expansion site. A function using `source_location` can keep that useful caller information without making the whole logging interface a macro.],
  "trace();", "trace(from);", "app.cpp:80\\napp.cpp:80",
  [Both calls now forward the same record. In a stack of wrappers, a single layer that forgets to forward it can replace the location you wanted with an internal implementation line.],
  "What belongs in a test?", [A toolchain can choose how to spell paths and function names. Avoid parsing `function_name()` as a portable signature. Here the directives give the two files predictable names.])

#lesson(153, "Read a length-prefixed frame", "span / length", 112,
```cpp
#include <cstdint>
#include <expected>
#include <print>
#include <span>
#include <string_view>

using Byte = std::uint8_t;
using Bytes = std::span<const Byte>;
using Frame = std::expected<
    Bytes, std::string_view>;

Frame payload(Bytes b) {
    if (b.size() < 2)
        return std::unexpected("header");
    unsigned n = (unsigned{b[0]} << 8)
               | b[1];
    auto rest = b.subspan(2);
    if (n > rest.size())
        return std::unexpected("body");
    return rest.first(n);
}

int main() {
    Byte data[]{0, 2, 65, 66, 67};
    auto r = payload(data);
    if (r) std::println("{}", r->size());
    else std::println("{}", r.error());
}
```,
  "2",
  [The first two bytes give the length of the following payload, high byte first. The input has room for three more bytes, but the frame claims only two. The result views bytes 65 and 66. Byte 67 stays outside it.],
  "Prove each bound before use",
  [There are two separate questions: can we read the length, and can we trust it as a count? The first check protects the decoder itself. The second protects callers using the returned slice.],
  ("if (b.size() < 2)", [A zero- or one-byte input produces the error `header`. Past this point both indexed reads and the offset in `subspan(2)` are valid. A span carries a size, but its C++23 subscript doesn’t enforce it for you.]),
  ("(unsigned{b[0]} << 8)\n    | b[1]", [The shift gives the first octet a weight of 256. OR supplies the low eight bits. This computes `0 × 256 + 2` on either host byte order. No aligned integer load or pointer cast is needed.]),
  ("return rest.first(n);", [`rest` excludes the header. Comparing `n` with its size avoids computing a possibly overflowing end position in more general decoders. Only a count that fits reaches `first`, which returns another view without copying the bytes.]),
  [A length of zero succeeds with an empty span. A missing header fails. Checking `r` asks which state the `expected` holds; checking `r->empty()` would ask a different question and requires success first.],
  "0, 2, 65, 66, 67", "1, 2, 65, 66, 67", "body",
  [The new high byte changes the requested length to 258. Three bytes remain, so the decoder returns the error `body` before attempting to form an oversized view.],
  "Who owns the packet?", [`data` in `main` outlives `r`. Wrapping a view in `expected` doesn’t extend the buffer’s lifetime. Copy the payload or retain its owner before handing it to deferred work.],
  revisit: ((27, "Span bounds"), (146, "Byte order")))

#lesson(154, "Write into a fixed buffer", "ospanstream", 176,
```cpp
#include <array>
#include <print>
#include <spanstream>
#include <string_view>

int main() {
    std::array<char, 6> buf{};
    std::ospanstream out{buf};
    out << "id=" << 42;
    if (!out) {
        std::println("full");
        return 0;
    }
    auto used = out.span();
    std::string_view text{used};
    std::println("{} {}", text,
                 used.size());
}
```,
  "id=42 5",
  [Existing code writes to a stream, but the caller already owns a fixed array. C++23 lets the stream write into that storage and report the part it used. The result is five characters in six slots.],
  "Capacity versus extent",
  [Track the buffer size, stream state and written prefix separately. None of these is a request to search for a terminating zero.],
  ("std::ospanstream out{buf};", [The output stream borrows the writable array. Its backing character area cannot grow to accommodate more digits. The array must remain alive while the stream uses it.]),
  ("out << \"id=\" << 42;", [Stream insertion writes three literal characters and two decimal digits. The normal stream formatting rules still apply. A failed insertion can leave a prefix in the array.]),
  ("auto used = out.span();", [For this sequential output, the span covers the written prefix. Its size excludes unused capacity. The string view borrows that prefix using its length, without a scan or a copy.]),
  [The zero-initialized array happens to have space left. The stream does not promise a trailing zero. A successful write that fills the buffer exactly leaves no room for one.],
  "std::array<char, 6>", "std::array<char, 4>", "full",
  [Four slots can’t hold five characters. The stream records failure and the program takes the error branch instead of presenting a partial identifier as complete.],
  "When to use it.", [This adapts code already written for streams. A dedicated number conversion can use `to_chars` directly and report its endpoint without a stream object.])

#lesson(155, "One bit grants too much", "flag masks", 145,
```cpp
#include <print>

bool allowed(unsigned flags) {
    constexpr unsigned need = 0b011;
    auto have = flags & need;
    return have != 0;
}

int main() {
    std::println("{}", allowed(0b001));
}
```,
  "true",
  [Export requires both the read and share flags. An unrelated third bit is permitted but should not decide access. The current test grants export with read alone.],
  "Read the mask as a set",
  [The low bit represents read. The next represents share. Compute the intersection with the required flags before asking which condition the result satisfies.],
  ("constexpr unsigned need = 0b011;", [The prefix `0b` introduces a binary literal. This mask selects the two low bits. The leading zero illustrates a third bit outside the policy.]),
  ("auto have = flags & need;", [Bitwise AND keeps only requested bits that are present. For the current input the result is `001`, so the share bit is absent.]),
  ("return have != 0;", [This is the test for any overlap. A single required bit suffices. The policy asks for every required bit instead.]),
  [Comparing `flags` itself with `need` would reject callers with additional permissions. Compare the masked result so unrelated bits have already been discarded.],
  "have != 0", "have == need", "false",
  [The intersection must reproduce the entire requirement. A caller with `111` passes because its intersection is `011`, while `001` fails.],
  "Symmetric inputs.", [Checking only the read-only failure could let a test of just the share bit slip through. Try each single permission as well as the complete pair.],
  review: ("A partial permission passes a full check", "allowed(0b001)", "allowed(0b111)", "true", "allowed(0b010)", "true", "false"))

// Chapter 11
#lesson(156, "What does 1500 mean?", "duration_cast", 157,
```cpp
#include <chrono>
#include <print>

using namespace std::chrono_literals;
namespace ch = std::chrono;

int main() {
    auto t = 1s + 500ms;
    using S = ch::seconds;
    using F = ch::duration<double>;
    auto a = ch::duration_cast<S>(t);
    F b = t;
    std::println("{} {}",
        t.count(), a.count());
    std::println("{:.1f}", b.count());
    std::println("{}",
        ch::floor<S>(-t).count());
}
```,
  "1500 1\\n1.5\\n-2",
  [`duration<Rep, Period>` counts ticks. The suffixes `s` and `ms` give seconds and milliseconds. Addition picks a common unit, here milliseconds. `count()` drops the unit. `duration<double>` defaults to seconds.],
  "Count ticks with their units",
  [`std::chrono::duration` has a representation type and a period expressing seconds per tick. The literal suffix determines a duration type. One tick of `1s` means a whole second, while one tick of `500ms` means one thousandth of a second.],
  ("auto t = 1s + 500ms;", [Use a common tick small enough to express both periods exactly. Here 1 second becomes 1000 milliseconds. Adding 500 gives 1500 ticks, still with a millisecond unit.]),
  ("auto a = ch::duration_cast<S>(t);", [Converting to integral seconds divides by 1000 and truncates. The result holds one whole second. The floating duration `b` instead expresses the same original time as 1.5 seconds.]),
  ("ch::floor<S>(-t).count()", [For −1.5 seconds the greatest whole second no greater than the input is −2. That’s the meaning of `floor`, regardless of the sign.]),
  [Calling `count()` removes unit information from the type. The bare numbers 1500 and 1.5 don’t say that they measure the same duration. Keep the duration type through the calculation and extract a count only after choosing the unit needed at the boundary.],
  "ch::floor<S>(-t)", "ch::duration_cast<S>(-t)", "1500 1\\n1.5\\n-1",
  [Truncation heads toward zero. For this negative input that changes the last line from −2 to −1. For the positive input both rules would give 1.],
  "Negative values.", [`duration_cast` to whole seconds truncates toward zero: `-1500ms` becomes −1 second. `floor` gives −2. Even `2000ms` needs an explicit conversion to integral seconds.])

#lesson(157, "Keep one deadline", "steady_clock", 161,
```cpp
#include <chrono>
#include <print>

using namespace std::chrono_literals;
using Clock = std::chrono::steady_clock;
template<class Time>
auto left(Time end, Time now) {
    using D = typename Time::duration;
    if (now >= end) return D::zero();
    return end - now;
}
int main() {
    auto t = Clock::now();
    auto end = t + 200ms;
    std::println("{}",
        left(end, t + 80ms) == 120ms);
    std::println("{}",
        left(end, t + 210ms) == 0ms);
}
```,
  "true\\ntrue",
  [Subtract two time points to get a duration. Add a duration to a time point to get a time point. Both observations use the same `t`, so scheduling delays don’t change the result.],
  "A point is not a duration",
  [`Clock::now()` reads a position on a particular clock’s timeline. A `time_point` encodes the clock as part of its type and stores a duration from that clock’s epoch. You can measure a gap without knowing the calendar date of the epoch.],
  ("auto end = t + 200ms;", [Add 200 milliseconds to the starting point. The result is a point on the same clock, not a request to sleep for that duration.]),
  ("left(end, t + 80ms)", [The supplied observation is 80 milliseconds after the start. Subtract it from the deadline. The common starting point cancels, leaving 120 milliseconds.]),
  ("if (now >= end) return D::zero();", [The second observation is 10 milliseconds late. The guard returns the additive zero of the time point’s duration type instead of a negative remaining budget.]),
  [`Time::duration` is a nested type. `typename` tells the template parser how to read that dependent name. A real retry loop would pass a fresh observation on each attempt while keeping `end` fixed. Recomputing `end` each time would restart the budget.],
  "t + 80ms", "t + 90ms", "false\\ntrue",
  [The first remainder is now 110 milliseconds. The comparison still expects 120, so it prints false. The already expired observation still returns zero.],
  "Clock choice.", [`steady_clock` is monotonic. Wall time from `system_clock` can jump. Reuse the deadline with `wait_until`.])

#lesson(158, "Who waits for the worker?", "jthread", 162,
```cpp
#include <print>
#include <thread>

int main() {
    int result{};
    {
        std::jthread worker{[&result] {
            result = 6 * 7;
        }};
    }
    std::println("{}", result);
}
```,
  "42",
  [#flow([start],[write 42],[join ends],[read 42]) At the inner `}`, the joinable `jthread` requests stop and joins. The worker ignores the request. Thread completion synchronizes with a successful join, so the write happens before the read. Reading inside that scope without ordering could cause a data race, which is undefined behavior.],
  "Put the join on the timeline",
  [The program must establish two things: the integer has to survive the write, and the print must observe the completed write. The first is a lifetime question. The second requires ordering between threads. Here the nested scope supplies both.],
  ("std::jthread worker{[&result]", [The closure captures `result` by reference. Its copy in the worker still reaches the integer in `main`. The worker can begin before the creating thread reaches the next statement.]),
  ("result = 6 * 7;", [The worker stores 42. This is its only access to the integer. The creator has no competing read inside the inner block.]),
  ("std::println(\"{}\", result);", [The inner block has ended. Destruction of the joinable worker waited for thread completion. Only after that synchronization does the creator read the integer.]),
  [The phrase *happens before* describes an ordering guaranteed by program sequencing and synchronization. Simply expecting one thread to be faster than another supplies no such ordering. A different schedule must still give a safe result.],
  "[&result]", "[result]", "!",
  [The closure now owns a copy. Its default call operator cannot modify that copy. Adding `mutable` would permit writing the copy, but even a successful join wouldn’t copy that result back into `main`.],
  "Destruction order.", [Objects captured by reference must survive the last use. If a class owns state and a worker, declaring the worker last makes it join first during member destruction. Destroying a joinable `std::thread` instead calls `terminate`.],
  repair: ("A read-only capture", "assignment of read-only variable 'result'",
    "[result]", "[&]", "42",
    [The default now borrows the local used in the body. `result` is the only such variable here, so the write reaches the original and the join orders the read. Adding `mutable` to the value capture would let the code write a private copy instead.]))

#lesson(159, "Return a locked snapshot", "lock_guard", 160,
```cpp
#include <mutex>
#include <print>
#include <string>

class Status {
    mutable std::mutex m_;
    std::string text_{"idle"};
public:
    void finish() {
        std::lock_guard guard{m_};
        text_ = "done";
    }
    std::string read() const {
        std::lock_guard guard{m_};
        return text_;
    }
};
int main() {
    Status s;
    s.finish();
    std::println("{}", s.read());
}
```,
  "done",
  [Both methods lock the same mutex. The returned string is initialized while the guard is still alive. Guard destruction then unlocks. A return type of `const std::string&` could let the caller race with the next update.],
  "The return happens under lock",
  [The sample calls the two methods sequentially, so you can predict the value exactly. Now consider the boundary a second thread would see. The lock protects access to the stored string. The result must remain usable after that protection ends.],
  ("text_ = \"done\";", [Constructing the named guard acquires `m_`. The assignment runs while the guard exists. Leaving `finish` destroys the guard and releases the mutex.]),
  ("std::lock_guard guard{m_};", [Locking the same mutex excludes the writer. The const method can lock because the mutex member is `mutable`. The text itself is still accessed as const.]),
  ("return text_;", [Construct the returned string from `text_` before destroying function locals. A later writer may change `text_` without affecting the caller’s independent result.]),
  [Returning a view or reference would only protect the act of finding the text. The caller could later read its characters while a writer replaced them. If the copy itself throws, unwinding still destroys the guard, so the mutex isn’t left locked.],
  "s.finish();", "~", "idle",
  [The reader still locks and returns a snapshot. With no update before the read, it copies the initial contents `idle`. Mutual exclusion doesn’t imply an update has happened.],
  "Guard lifetime.", [Name the guard. An unnamed temporary unlocks at the semicolon. `mutable` permits locking in a const method.])

#lesson(160, "Lock two objects together", "scoped_lock", 159,
```cpp
#include <mutex>
#include <print>

struct Bin {
    std::mutex m;
    int count{};
};
bool take(Bin& from, Bin& to) {
    if (&from == &to) return false;
    std::scoped_lock lock{from.m, to.m};
    if (!from.count) return false;
    --from.count;
    ++to.count;
    return true;
}
int main() {
    Bin a, b;
    a.count = 1;
    take(a, b);
    std::println("{} {}",
        a.count, b.count);
}
```,
  "0 1",
  [For multiple mutexes `scoped_lock` uses a deadlock-avoidance algorithm. It releases both locks on every return path. The identity check avoids passing the same nonrecursive mutex twice. Counts here are small and nonnegative.],
  "Account for both locks",
  [One logical transfer consists of a test and two writes. If the initial total is one, a reader using the same locking protocol should be able to see `(1, 0)` or `(0, 1)`, never the intermediate `(0, 0)`.],
  ("if (&from == &to) return false;", [Two references can designate the same bin. Compare addresses before locking, so a self-transfer never tries to acquire one nonrecursive mutex twice.]),
  ("std::scoped_lock lock{from.m, to.m};", [The named guard obtains both locks using a deadlock-avoidance algorithm. Only after construction completes does the code inspect `from.count`.]),
  ("--from.count; ++to.count;", [A zero count takes an early return. Otherwise subtract one, then add one. The guard still exists between the two updates and releases both locks on either return path.]),
  [If callers locked the source first and then the destination separately, opposite transfers could each hold a lock the other needs. Constructing a single guard with both mutexes avoids relying on which bin happens to be the source.],
  "take(a, b);", "take(a, a);", "1 0",
  [Both parameters bind to `a`. The identity guard rejects the call before locking. Neither count changes and the print shows `1 0`.],
  "Reader side.", [There are no concurrent writers in `main`. A concurrent reader of both counts must lock both too.])

#lesson(161, "A wake-up isn’t a value", "condition_variable", 162,
```cpp
#include <condition_variable>
#include <mutex>
#include <print>
#include <thread>

int main() {
    std::mutex m;
    std::condition_variable cv;
    int value{};
    std::jthread send{[&] {
        {
            std::lock_guard guard{m};
            value = 7;
        }
        cv.notify_one();
    }};
    std::unique_lock lock{m};
    cv.wait(lock, [&] { return value; });
    int copy = value;
    lock.unlock();
    std::println("{}", copy);
}
```,
  "7",
  [The predicate tests for nonzero under the mutex. If true there’s no wait. Otherwise `wait` atomically unlocks and blocks. It relocks before testing again, even after a spurious wake-up.],
  "A notification can arrive early",
  [The mutex protects `value`. The condition variable is a place to wait for another opportunity to inspect it. A notification needn’t be saved for a future waiter because the state change itself persists.],
  ("value = 7;", [The writer stores 7 while holding the mutex. If it finishes before the reader even starts waiting, the reader later locks and sees a nonzero value.]),
  ("cv.wait(lock, [&] { return value; });", [The reader finds zero. Waiting releases the lock and enters the wait atomically with respect to notification. Now the writer can acquire the mutex, change the state and notify.]),
  ("int copy = value;", [The reader reacquires the lock and tests again. An early or spurious wake-up with zero just leads back to waiting. On success, copy the integer before unlocking.]),
  [This protocol uses zero to mean “no message”. Publishing a legitimate zero would leave the predicate false and could make the program wait forever. To carry every integer, keep readiness separately, for example in an optional’s engagement flag.],
  "return value;", "return value == 7;", "7",
  [The predicate now asks for this particular message instead of any nonzero one. The producer stores 7 in both schedules, so either route still reaches the print.],
  "Why unique_lock?", [`lock_guard` doesn’t allow explicit unlocking and relocking. A notification by itself doesn’t store a message.])

#lesson(162, "Cancel a blocked wait", "stop_token", 158,
```cpp
#include <condition_variable>
#include <mutex>
#include <print>
#include <stop_token>
#include <thread>

int main() {
    std::mutex m;
    std::condition_variable_any cv;
    bool ready{};
    auto work = [&](std::stop_token st) {
        std::unique_lock lock{m};
        bool ok = cv.wait(lock, st, [&] {
            return ready;
        });
        lock.unlock();
        if (!ok) std::println("stopped");
    };
    std::jthread worker{work};
    worker.request_stop();
}
```,
  "stopped",
  [`jthread` supplies a token if the callable accepts it. Here `ready` stays false. The wait notices a stop request even if issued before waiting. It returns the final predicate value.],
  "What a stop request changes",
  [The thread handle can request cancellation through a shared stop state. The token given to `work` lets the worker observe that state. The important part is that the blocking operation understands the token too.],
  ("std::jthread worker{work};", [`jthread` detects a callable that can take a token and supplies one when starting it. The lambda’s reference captures provide access to the mutex, condition variable and flag.]),
  ("cv.wait(lock, st, [&] {\n    return ready;\n})", [`condition_variable_any` has an overload accepting the token. This wait can finish when `ready` becomes true or when cancellation is requested. It returns with the lock held.]),
  ("worker.request_stop();", [The request can precede the wait or arrive during it. In both cases the final predicate is false. `ok` is false, so the worker unlocks and prints `stopped`.]),
  [An ordinary wait with no stop-aware protocol wouldn’t be forced to return by a stop request. The subsequent join could then wait forever. Passing the token to the blocking operation is what connects the cancellation request to this waiting worker.],
  "bool ready{};", "bool ready{true};", "",
  [The predicate is already satisfied. Even if stop has been requested, the final test returns true. The worker takes no error branch and nothing is printed.],
  "Cooperative stop.", [A true predicate can win even on a stop request. `join()` alone doesn’t request stop.])

#lesson(163, "Exceptions cross a future", "async / get", 116,
```cpp
#include <future>
#include <print>
#include <stdexcept>

using Bad = std::invalid_argument;
int load(int id) {
    if (id < 0) throw Bad("id");
    return id;
}
int main() {
    auto result = std::async(
        std::launch::async, load, -1);
    try {
        int n = result.get();
        std::println("{}", n);
    } catch (const Bad& e) {
        std::println("rejected {}",
            e.what());
    }
}
```,
  "rejected id",
  [`launch::async` requests asynchronous execution. The shared state holds a value or exception. `future::get()` waits if necessary, consumes the state and returns or rethrows. `wait()` alone doesn’t rethrow.],
  "Two separate call stacks",
  [A `try` block in one thread can’t directly catch an exception unwinding through a different thread’s stack. Here `async` and the future cooperate: one records the outcome in shared state and the other retrieves it.],
  ("std::launch::async, load, -1", [The asynchronous operation calls `load` with −1. `main` receives a future representing the eventual integer result, even if the task has already finished.]),
  ("if (id < 0) throw Bad(\"id\");", [The worker constructs `Bad` with the message `id`. The asynchronous facility captures the exception and makes the shared result ready with that exception instead of an integer.]),
  ("int n = result.get();", [`get()` waits for readiness if necessary. It rethrows on the calling thread, so initialization of `n` fails inside the local `try` and its matching handler runs.]),
  [An ordinary `future` has a single retrieval. Calling `get()` consumes the shared-state association even when retrieval rethrows. For repeated observers use a shared future, whose interface and result lifetimes differ.],
  "std::launch::async", "std::launch::deferred", "rejected id",
  [`get()` now starts the deferred call on the waiting thread. The exception reaches the same handler. Identical output doesn’t imply concurrent execution.],
  "Surprise waits.", [With no policy, `async` may defer work to a waiting thread. Destroying the last future for an unfinished `launch::async` task can block.])

#lesson(164, "One atomic operation", "fetch_add", 165,
```cpp
#include <atomic>
#include <print>
#include <thread>

int main() {
    std::atomic<int> hits{};
    auto record = [&] {
        using std::memory_order_relaxed;
        for (int i = 0; i < 100; ++i)
            hits.fetch_add(
                1, memory_order_relaxed);
    };
    {
        std::jthread a{record};
        std::jthread b{record};
    }
    std::println("{}", hits.load());
}
```,
  "200",
  [`fetch_add` is a single read–modify–write operation. It returns the old value. With `hits = hits + 1`, two workers could read the same old value, then store the same new value. Each access would be atomic; the update wouldn’t be.],
  "Follow two competing increments",
  [Imagine the counter is 17 and both workers are about to update it. Separate loads could both return 17. Both workers could then store 18. There would be no data race on the atomic itself, yet one increment would be lost.],
  ("std::atomic<int> hits{};", [Each copy of `record` refers to the same atomic. Neither thread is incrementing a private counter. The counter starts at zero.]),
  ("hits.fetch_add(1, memory_order_relaxed)", [A read–modify–write takes the immediately preceding value in this atomic’s modification order. If one addition takes 17 to 18, the next takes 18 to 19.]),
  ("hits.load()", [Both loops finish and the two handles join before this load. All 200 additions have taken effect. The order in which the workers contributed them doesn’t matter.]),
  [Relaxed ordering still gives atomicity and a modification order for this object. It doesn’t make another object’s contents ready just because the count changed. If the consumer must read a separate payload, an ordering argument such as the one on #ref(165) is needed.],
  "i < 100", "i < 50", "100",
  [There’s one loop definition shared by two workers. Halving its iteration bound removes 50 additions from each worker, leaving a final count of 100.],
  "Why relaxed?", [Only the counter needs atomicity. Both joins precede the final read. Relaxed operations alone don’t publish unrelated writes. `volatile` provides no thread synchronization.])

#lesson(165, "Publish a completed value", "release / acquire", 164,
```cpp
#include <atomic>
#include <print>
#include <thread>

int main() {
    int payload{};
    std::atomic<bool> ready{false};
    std::jthread producer{[&] {
        payload = 42;
        ready.store(true,
            std::memory_order_release);
        ready.notify_one();
    }};
    ready.wait(false,
        std::memory_order_acquire);
    std::println("{}", payload);
}
```,
  "42",
  [#flow([write],[release],[acquire],[read]) `wait(false, …)` returns once a load sees a different value. Here that load reads the release store of `true`. The acquire synchronizes with it, so the earlier write to `payload` happens before the read.],
  "Prove the payload read is safe",
  [The worker is joined only after the print, so joining cannot justify this earlier read. The proof needs a different path from the ordinary write to the ordinary read. The atomic flag supplies that path.],
  ("payload = 42;", [Write the integer before publishing the flag. Program order places the payload write before the release store in this thread.]),
  ("ready.store(true,\n    std::memory_order_release);", [The release store is the only operation that writes true. A waiting load that observes this true with acquire ordering synchronizes with that store.]),
  ("ready.wait(false,\n    std::memory_order_acquire);", [`wait` returns after observing a value different from false. The following print is sequenced after that observation. Combining the three steps orders the payload write before its read.]),
  [Why notify as well? A blocked waiter may need waking to check the flag again. If the producer ran first, the initial check already sees true and no saved notification is needed. Waking and publishing the data solve different problems.],
  "ready.notify_one();", "ready.notify_all();", "42",
  [There is only one consumer. Waking all eligible waiters gives the same answer. The proof still depends on the store and the observing load, not on how many threads are woken.],
  "One shot.", [Notification wakes a waiter; the memory ordering publishes the data. Replacing both orders with relaxed would permit a data race. A brief change back to `false` could go unnoticed in a reusable protocol.])

#lesson(166, "Which argument changes?", "CAS", 164,
```cpp
#include <atomic>
#include <print>

int main() {
    std::atomic<int> top{7};
    int seen{4};
    auto ok = top.compare_exchange_strong(
        seen, 9);
    std::println("{} {}", ok, seen);

    while (seen < 9 &&
           !top.compare_exchange_weak(
               seen, 9)) {
        // Retry with the observed value.
    }
    std::println("{}", top.load());
}
```,
  "false 7\\n9",
  [The strong attempt expects 4 but reads 7. It writes 7 into `seen` and returns false. The loop retries only while the observed value is smaller than 9. On success the atomic changes to 9 in the same operation that checked the old value.],
  "Two outputs from one attempt",
  [Read the call as “I expect `top` to equal `seen`. If that is still true, replace it with 9. Otherwise tell me what you observed.” The expected argument is an input and, on failure, an output.],
  ("top.compare_exchange_strong(seen, 9)", [The atomic holds 7 but the expected value is 4. The strong comparison fails. It leaves `top` at 7, writes 7 into `seen` and returns false.]),
  ("seen < 9", [The newly observed 7 is less than 9. The left side of `&&` is true, so the program tries an update using that same 7 as its expectation.]),
  ("!top.compare_exchange_weak(seen, 9)", [A successful attempt stores 9 and returns true. The negation ends the loop. On a weak failure the body can repeat, using the observation supplied by the failed call.]),
  [This pattern is useful for raising a maximum without lowering it. If another thread had already raised the value past 9, the comparison could fail and update `seen` to that larger number. The next guard would stop the loop rather than overwrite it.],
  "int seen{4};", "int seen{7};", "true 7\\n9",
  [The strong operation now succeeds immediately. Success leaves `seen` at 7. The next attempted change therefore compares against stale 7, observes 9, and exits on the next guard.],
  "Reading retry loops.", [The weak form may fail spuriously, so it fits a loop. Recompute any desired value that depends on `seen` after failure. These calls use the default sequentially consistent order.])

#lesson(167, "What counts as “once”?", "call_once", 142,
```cpp
#include <mutex>
#include <print>

int main() {
    std::once_flag flag;
    int attempts{};
    int port{};
    auto init = [&](int n) {
        ++attempts;
        if (n == 0) return false;
        port = n;
        return true;
    };

    std::call_once(flag, init, 0);
    std::call_once(flag, init, 443);
    std::println("{} {}", attempts, port);
}
```,
  "1 0",
  [The first port is invalid. The fallback is valid, yet it never gets tried. The initializer reports failure to a caller that ignores its return value. The counter tells us how often the lambda actually ran.],
  "Which result does the flag see?",
  [`call_once` uses a shared flag to coordinate initialization. It records whether a call returned normally, not whether the application liked the answer. These two calls run in one thread so their order is predictable.],
  ("std::call_once(flag, init, 0);", [The flag starts unset. This call invokes `init(0)` and increments `attempts`. The final argument is passed to the callable. It is not a key that selects a separate flag for each port.]),
  ("if (n == 0) return false;", [The lambda returns without writing `port`. Returning `false` is still a normal return. `call_once` discards the boolean, marks the operation complete and returns `void`.]),
  ("std::call_once(flag, init, 443);", [The second call uses the same flag. It skips the lambda, so the value 443 never reaches `port`. Even passing a different callable here would not reopen the flag.]),
  [With concurrent callers, completion of the successful invocation synchronizes with the returns of passive calls on that flag. They can read the initialized state afterward. The flag doesn’t protect later writes, or decide which caller’s arguments should win a race.],
  "flag, init, 0", "flag, init, 80", "1 80",
  [The first call stores 80 and returns true. Exactly one invocation still ran. If zero means “try the fallback”, choose the fallback inside the initializer before it returns.],
  "What permits a retry?", [If the callable throws, the standard requires the exception to reach its caller and leaves the flag available for another attempt. Earlier side effects aren’t rolled back. For a single local object, compare block-static initialization.])

#lesson(168, "Drain a queue on shutdown", "wait / close", 162,
```cpp
#include <condition_variable>
#include <mutex>
#include <print>
#include <queue>
#include <thread>

int main() {
    std::mutex m;
    std::condition_variable cv;
    std::queue<int> jobs, batch;
    batch.push(3);
    batch.push(5);
    bool closed{};
    int total{};
    std::jthread worker{[&] {
        std::unique_lock lock{m};
        for (;;) {
            cv.wait(lock, [&] {
                return closed
                    || !jobs.empty();
            });
            if (jobs.empty()) break;
            int n = jobs.front();
            jobs.pop();
            lock.unlock();
            total += n;
            lock.lock();
        }
    }};
    {
        std::lock_guard lock{m};
        jobs.swap(batch);
        closed = true;
    }
    cv.notify_one();
    worker.join();
    std::println("{}", total);
}
```,
  "8",
  [Closing the queue means there will be no more arrivals. It says nothing about work already accepted. The worker needs one rule for waking up and a different rule for leaving the loop.],
  "Which states permit progress?",
  [The producer builds a batch before launching the worker, so a failed allocation can’t leave a thread waiting forever. It swaps the batch into an empty queue and closes it under one lock. The worker cannot observe the producer halfway through those updates.],
  ("return closed\n    || !jobs.empty();", [With the mutex held, check for work or closure. If neither is true, `wait` releases the lock while blocking and reacquires it before rechecking. Even if the notification came first, the state still makes the predicate true.]),
  ("if (jobs.empty()) break;", [The predicate is true and the lock is held. An empty queue now implies closure. Otherwise copy the front value and pop it. The first two passes take 3 and 5. Only the third finds the closed queue empty.]),
  ("worker.join();", [Only the worker updates `total`, so it can do that outside the queue lock. Joining waits for completion and orders those writes before the read in `main`. The producer has already released the mutex the worker needs to finish.]),
  [Unlocking around the work lets a producer use the queue while a job runs. The local integer remains valid after `pop`. Keeping a reference to `front()` instead would leave the worker using an erased element.],
  "if (jobs.empty()) break;", "if (closed) break;", "0",
  [The worker now quits before taking either job. This is deterministic: the same lock protects the swap and the close, so every successful wait sees `closed` set. No scheduling delay can rescue the lost batch.],
  "Choosing a shutdown policy.", [A stop request can mean cancel pending work; a closed queue can mean drain it first. Decide which rule wins if both occur. Here the queue state alone controls shutdown.],
  revisit: ((161, "Wait predicates"), (158, "Joining")))

#lesson(169, "Wait for two results", "latch", 158,
```cpp
#include <latch>
#include <print>
#include <thread>

int main() {
    int slots[2]{};
    std::latch ready{2};
    auto work = [&](int i, int n) {
        slots[i] = n * n;
        ready.count_down();
    };
    std::jthread a{work, 0, 3};
    std::jthread b{work, 1, 4};
    ready.wait();
    std::println("{}",
                 slots[0] + slots[1]);
}
```,
  "25",
  [One worker computes 9 and the other 16. The main thread can read both results before either thread object is destroyed. A latch marks completion of a particular phase, independent of thread lifetime.],
  "Which writes are ordered?",
  [The counter starts at two. Each worker owns one slot for writing and reports one arrival. The order in which those arrivals happen does not determine the printed value.],
  ("slots[i] = n * n;", [The two array elements are separate memory locations. No two workers write the same integer. That fact alone would not make it safe for the main thread to read them immediately.]),
  ("ready.count_down();", [The worker stores its answer before decrementing the latch. Arriving does not require it to wait for the other worker. The final arrival releases the waiters.]),
  ("ready.wait();", [Once this returns, the writes made before both arrivals are visible here. If both arrivals happened first, the wait can return immediately. No polling loop or sleep is required.]),
  [The latch does not join either worker. The `jthread` destructors still do that at scope exit. The slots and latch are declared before the workers so they remain alive through both joins.],
  "work, 1, 4", "work, 1, 5", "34",
  [The second result becomes 25. The count is still two because it measures completed contributions, not their magnitudes.],
  "One phase only.", [A latch can reach zero once. Use a new latch for a new batch or consider `std::barrier` for participants that repeatedly meet between phases.])

#lesson(170, "A timeout fires early", "chrono::ceil", 156,
```cpp
#include <chrono>
#include <print>

using namespace std::chrono;

int main() {
    auto delay = 1500us;
    auto ticks = duration_cast<
        milliseconds>(delay);
    std::println("{}", ticks.count());
}
```,
  "1",
  [A timer accepts whole milliseconds. Its contract says never request less than the caller’s nonnegative delay. One millisecond is too short for 1500 microseconds. No actual clock is needed to test the conversion.],
  "Which direction is safe?",
  [An exact duration and a count of whole ticks answer different questions. First express the requested duration in ticks, then decide how to handle the fraction.],
  ("auto delay = 1500us;", [The literal carries a unit. Its value is exactly one and a half milliseconds, not 1500 milliseconds.]),
  ("duration_cast<\n    milliseconds>(delay)", [Converting between these integral representations discards the fraction toward zero. For a positive duration the conversion can shorten the request by almost a whole tick.]),
  ("ticks.count()", [This extracts the count after conversion. The missing fraction is already gone. Applying a rounding function to the integer 1 here cannot recover it.]),
  [Choose the rounding direction from the contract. For a maximum budget you may need to round down. A minimum delay needs the smallest representable duration at least as large as the input.],
  "duration_cast", "ceil", "2",
  [Chrono’s `ceil` receives the original duration and rounds up to a whole millisecond. Exact multiples remain unchanged. This fixes the requested interval, not the scheduler’s timing precision.],
  "Probe a tiny delay.", [At one microsecond, truncation turns a positive delay into an immediate request. A zero-duration test alone would never reveal that distinction.],
  review: ("A positive delay becomes zero ticks", "1500us", "2000us", "2", "1us", "0", "1"))

// Chapter 12
#lesson(171, "Take a string to keep", "value parameter", 22,
```cpp
#include <print>
#include <string>
#include <utility>

struct User {
    std::string name;
    explicit User(std::string s)
        : name(std::move(s)) {}
};

int main() {
    std::string n{"Ada"};
    User a{n};
    User b{std::move(n)};
    std::println("{} {}", a.name, b.name);
}
```,
  "Ada Ada",
  [#flow([`a` \ copy → move],[`b` \ move → move]) The parameter owns a string. Naming it makes `s` an lvalue, so the member initializer moves explicitly. A same-type prvalue argument would construct the parameter directly.],
  "Count two construction sites",
  [Each call initializes a parameter of type `std::string` and then a member of the same type. They are distinct destinations. Decide which constructor initializes each one by looking at its immediate source expression.],
  ("User a{n};", [`n` names a live string. Initializing `s` from that lvalue copies the string. The caller can still use the original text for the next call.]),
  (": name(std::move(s)) {}", [The expression `s` would be an lvalue. Casting it to an xvalue lets the member’s constructor reuse its state. The parameter has no further job to do.]),
  ("User b{std::move(n)};", [The caller is finished with `n`, so it gives the same permission at the outer boundary. The parameter moves from `n`, then the member moves from the parameter.]),
  [A move isn’t a promise of zero byte copies. Short strings often store characters within the object. A destination can’t keep a pointer into a parameter that’s about to die. Moving such a string can involve copying its small inline buffer.],
  "name(std::move(s))", "name(s)", "Ada Ada",
  [The printed strings still agree. Now each member is copy-constructed from the parameter. Even the caller that supplied an expiring string pays for a copy at the inner boundary.],
  "Trade-off.", [For inspection, accept `string_view` by value. In a setter, assigning from a const reference may reuse capacity. A move can still copy short strings.])

#lesson(172, "Return an ID, not a borrow", "max_element", 104,
```cpp
#include <algorithm>
#include <optional>
#include <print>
#include <span>

struct Job { int id; int rank; };

std::optional<int> best_id(
    std::span<const Job> jobs) {
    auto p = std::ranges::max_element(
        jobs, {}, &Job::rank);
    if (p == jobs.end()) return {};
    return p->id;
}
int main() {
    Job xs[]{{7, 4}, {8, 4}, {3, 1}};
    std::println("{}",
        best_id(xs).value());
    std::println("{}",
        best_id({}).has_value());
}
```,
  "7\\nfalse",
  [`max_element` keeps the first maximum on ties. It compares projected ranks without sorting or copying whole records. `p->id` initializes a new integer inside the optional. Nothing in the result depends on the span.],
  "Separate the search from its result",
  [The algorithm needs a way to inspect records while the input lives. The caller needs only a number it can use afterward. Read `best_id` in two halves: the search returns a position and the wrapper turns that position into an independent answer.],
  ("jobs, {}, &Job::rank", [Project each job to its rank. The first rank 4 becomes the current best. The second 4 doesn’t beat it. The final 1 is smaller. The winning position still refers to id 7.]),
  ("if (p == jobs.end()) return {};", [With no jobs, the returned position equals the boundary. `return {};` initializes a disengaged optional. The code never tries to access a nonexistent record.]),
  ("return p->id;", [Read the winning id while the span is valid. The optional constructs its own integer. Destroying the array later cannot change this result.]),
  [The first caller uses `value()` because the sample array is known to be nonempty. The second asks only about presence. If equal ranks were meant to favor smaller ids, that decision would need to become part of the ordering; it’s not implicit in `max_element`.],
  "{8, 4}", "{8, 5}", "8\\nfalse",
  [The second record now strictly beats the first. The result changes to 8. Notice that the function returns the id, not the winning rank 5 or the position 1.],
  "Alternative.", [A pointer to the winner, with `nullptr` on empty input, would borrow. The span could refer to a temporary container that dies at the semicolon.])

#lesson(173, "A reference to a copy", "pair<const K,V>", 6,
```cpp
#include <map>
#include <memory>
#include <print>
#include <utility>

using Pair = std::pair<int, int>;

int main() {
    std::map<int, int> m{{3, 7}};
    auto it = m.begin();
    const Pair& a = *it;
    const auto& b = *it;
    it->second = 8;
    std::println("{} {}",
        a.second, b.second);
    std::println("{}", std::addressof(b)
                 == std::addressof(*it));
}
```,
  "7 8\\ntrue",
  [The actual element is `std::pair<const int, int>`. `a` binds to a converted `Pair` whose lifetime is extended. `b` binds to the map element itself. `addressof` obtains the actual address even for types overloading unary `&`.],
  "Why const reference can copy",
  [Write out the two types side by side. The map’s key is const *inside* the pair type. The alias `Pair` uses a nonconst key. Applying const to the whole pair doesn’t turn one class template specialization into the other.],
  ("const Pair& a = *it;", [The element can’t bind directly to `const Pair&`. A converting pair constructor initializes a temporary `Pair` from its two fields. The reference binds to that temporary.]),
  ("const auto& b = *it;", [Here deduction preserves the actual pair specialization. The new reference binds to the map element itself. Only the outer access path is made read-only.]),
  ("it->second = 8;", [The iterator provides a mutable path to the mapped integer. Writing 8 changes what `b` sees. The independent integer in the temporary observed through `a` is still 7.]),
  [This is why a reference alone doesn’t prove an operation avoided copying. Check whether a conversion is needed *before* the binding. For a complex record that conversion could involve allocation, or fail entirely if a field cannot be copied.],
  "std::pair<int, int>", "std::pair<const int, int>", "8 8\\ntrue",
  [The alias now names the exact element type. Both references bind directly to the same pair. Both see 8 after the update, and the address comparison still reports true.],
  "In a hot loop.", [`for (const Pair& e : m)` performs this conversion per element. With string keys it can copy text. Use `const auto&` or `const auto& [key, value]` to match the stored type.])

#lesson(174, "When moving could throw", "move_if_noexcept", 117,
```cpp
#include <print>
#include <utility>

struct Entry {
    Entry() = default;
    Entry(const Entry&) {
        std::println("copy");
    }
    Entry(Entry&&) noexcept(false) {
        std::println("move");
    }
};

int main() {
    Entry a;
    Entry b{std::move_if_noexcept(a)};
    Entry c{std::move(a)};
}
```,
  "copy\\nmove",
  [`move_if_noexcept` returns `const Entry&` here because the move might throw and copying is available. Otherwise it returns `Entry&&`. Ordinary `move` always produces an xvalue. Neither utility constructs an object itself.],
  "A choice before construction",
  [Imagine moving a collection to a larger buffer. If the fifth move throws, the first four sources may already have lost their values. Copying can keep the entire original collection usable until all destination objects have been constructed.],
  ("Entry(Entry&&) noexcept(false)", [`noexcept(false)` makes move construction potentially throwing. The library uses this declared property. It doesn’t inspect a particular run to see whether a throw happened.]),
  ("Entry b{std::move_if_noexcept(a)};", [A copy constructor is available. Since the move could throw, `move_if_noexcept` supplies a const lvalue. The constructor of `b` therefore copies.]),
  ("Entry c{std::move(a)};", [The cast in the initialization of `c` produces an xvalue regardless of the exception specification. The move overload is preferred and prints `move`.]),
  [If copying were unavailable, the utility would offer an rvalue even for a potentially throwing move. It chooses which kind of reference to supply, not whether the destination operation is guaranteed to succeed. A copy itself can also throw.],
  "noexcept(false)", "noexcept", "move\\nmove",
  [The move is now declared nonthrowing, so both initializations select it. This example’s constructor logs: if output were to throw through the new promise, the program would terminate.],
  "During vector growth.", [Copying can leave the old elements intact until relocation succeeds. For a move-only type with a throwing move, some strong guarantees are waived. Use `noexcept` only if an exception really must never escape.])

#lesson(175, "Look up a borrowed key", "less<>", 68,
```cpp
#include <functional>
#include <map>
#include <print>
#include <string>
#include <string_view>

using Table = std::map<
    std::string, int, std::less<>>;

int main() {
    Table counts{{"lib", 7}};
    std::string_view path = "lib/io";
    auto key = path.substr(0, 3);
    if (auto it = counts.find(key);
        it != counts.end())
        std::println("{}", it->second);
}
```,
  "7",
  [`std::less<>` selects a transparent comparator. It can compare different types. That enables heterogeneous `find`: here the map compares the characters without constructing a temporary `std::string` key.],
  "Compare without constructing a key",
  [The table stores `std::string` objects. The search argument is a `std::string_view`. The map doesn’t need to turn that view into a stored key merely to discover whether an equivalent one already exists.],
  ("std::less<>", [The empty angle brackets select the transparent `std::less` specialization. Its comparison can accept operands of different types, so the map can offer templated lookup.]),
  ("auto key = path.substr(0, 3);", [The key covers only the first three characters of `lib/io`. The following character is a slash, not a terminator. A length-aware comparison still sees exactly `lib`.]),
  ("counts.find(key)", [Compare that slice with the owning key. Neither compares less than the other, so the iterator locates the pair. The mapped integer is 7.]),
  [The search borrows the characters only for the duration of the call. The map doesn’t save the view, and the returned iterator belongs to the map. A map storing views as keys would have a much stronger requirement: stable backing text for each stored key.],
  "std::less<>", "std::less<std::string>", "!",
  [The comparator now expects strings. The heterogeneous overload is unavailable and a view doesn’t implicitly convert to `std::string`. An explicit conversion would restore the call at the cost of constructing a key.],
  "In a hash table.", [Heterogeneous lookup in `unordered_map` requires both a transparent hash and a transparent equality predicate. Equivalent strings and views must give the same hash. C++23 `operator[]` still takes the key type.],
  repair: ("A view misses map lookup", "find(std::basic_string_view<char>&)",
    "counts.find(key)", "counts.find(std::string{key})", "7",
    [Construct an owning search key that the fixed comparator accepts. The temporary survives the search. The returned iterator refers to the stored map entry, not that temporary. This recovers correctness but pays for a string construction on each lookup.]))

#lesson(176, "Write into the result", "resize_and_overwrite", 75,
```cpp
#include <charconv>
#include <print>
#include <string>
#include <system_error>

int main() {
    std::string s;
    s.resize_and_overwrite(16,
        [](char* p, auto n) noexcept {
            auto [q, ec] = std::to_chars(
                p, p + n, 255, 16);
            return ec == std::errc{}
                ? q - p : 0;
        });
    std::println("{} {}", s, s.size());
}
```,
  "ff 2",
  [`to_chars` writes hexadecimal digits into `[p, p + n)` without a terminator. On success `q` points one past the digits. C++23 `resize_and_overwrite` uses the returned count as the new size. The string supplies its own terminator.],
  "The callback returns a length",
  [The number 16 appears twice for unrelated reasons. The outer call requests space for sixteen characters. The last argument of `to_chars` specifies base sixteen. Neither number says how many characters the final string will contain.],
  ("[](char* p, auto n) noexcept", [The callback receives a writable pointer and a count. Use only the provided range. Newly exposed character positions must be written before their values are used.]),
  ("std::to_chars(p, p + n, 255, 16)", [255 is fifteen groups of sixteen plus fifteen. The two hexadecimal digits are `f` and `f`. The returned pointer `q` is two positions past `p`.]),
  ("return ec == std::errc{} ? q - p : 0;", [Check the error code before using the length. On success subtract the two pointers to count written characters. Returning 2 tells the string which prefix to retain.]),
  [There’s no append of a separate formatted string. The callback writes into storage supplied by the destination. On a too-small range the conversion would report an error. Returning zero in that case deliberately discards any partial contents.],
  "255, 16", "255, 2", "11111111 8",
  [Only the radix changes. The sixteen-character buffer can hold the eight binary digits of 255. The returned difference is now eight and the final size agrees.],
  "Callback contract.", [Don’t throw or keep `p`. Return a count from zero through `n` and ensure every retained character is initialized. Here zero signals failure because a formatted integer is never empty.])

#lesson(177, "Give a batch an arena", "pmr", 66,
```cpp
#include <cstddef>
#include <memory_resource>
#include <print>
#include <string>
#include <vector>

namespace pm = std::pmr;

int main() {
    std::byte buffer[1024];
    pm::monotonic_buffer_resource arena{
        buffer, sizeof buffer};
    pm::vector<pm::string> names{&arena};
    names.reserve(2);
    names.emplace_back(40, 'a');
    names.emplace_back(50, 'b');
    auto alloc = names[0].get_allocator();
    std::println("{}",
        alloc.resource() == &arena);
}
```,
  "true",
  [The `pmr` allocator passes this resource to each `pmr::string`. With plain `std::string`, only the outer vector would use the arena. Exhaustion here can allocate upstream.],
  "Follow each allocation request",
  [There are three layers: the memory resource supplies storage, the vector constructs string objects in that storage, and each string may need storage for characters. The allocator type determines whether a request at each layer can reach this resource.],
  ("pm::monotonic_buffer_resource arena{\n    buffer, sizeof buffer};", [The arena starts with the local byte buffer. It can advance through that buffer, allowing for alignment, then acquire larger blocks upstream if required.]),
  ("pm::vector<pm::string> names{&arena};", [The vector’s polymorphic allocator refers to the arena. `reserve(2)` requests room for two string objects before either string exists.]),
  ("names.emplace_back(40, 'a');", [Construction passes a compatible allocator to the new `pmr::string`. Its own character allocations use the same resource. The comparison inspects this association directly.]),
  [`true` proves which resource the string uses, not that every byte came from the initial buffer. The arena could have obtained upstream storage. At scope exit the strings and vector are destroyed before the arena, which in turn goes away before the local bytes.],
  "names.reserve(2);", "~", "true",
  [The allocator relationship is unchanged. Growth can now require another vector buffer. The arena won’t reclaim the old buffer individually, so peak space can increase even though the result still prints true.],
  "Bulk lifetime.", [Individual deallocations don’t reclaim space. Destroy containers before the resource, as here. Reserving avoids abandoning old buffers in the arena.])

#lesson(178, "Select one rank", "nth_element", 97,
```cpp
#include <algorithm>
#include <print>
#include <vector>

int main() {
    std::vector v{9, 4, 7, 1, 3, 8};
    if (v.empty()) return 0;
    auto mid = v.begin() + v.size() / 2;
    std::ranges::nth_element(v, mid);
    std::println("upper {}", *mid);
    if (v.size() % 2 == 0) {
        auto low = std::max_element(
            v.begin(), mid);
        std::println("lower {}", *low);
    }
}
```,
  "upper 7\\nlower 4",
  [#flow([1, 3, 4 \ any order],[7 \ fixed],[8, 9 \ any order]) The element at `mid` is where sorting would place it. No element after it precedes an element in the left partition. For this even count, the largest member of the left partition is the lower middle.],
  "Select the two middle values",
  [Sort the six numbers on paper solely to identify the targets: `1, 3, 4, 7, 8, 9`. With zero-based indexing the central positions are 2 and 3. The program needs their values but has no use for a complete ordering.],
  ("auto mid = v.begin() + v.size() / 2;", [Integer division gives 3. Adding this count to `begin()` produces an iterator to the fourth position. It doesn’t yet say what value belongs there.]),
  ("std::ranges::nth_element(v, mid);", [`nth_element` puts 7 at that position. The three positions before it contain 1, 3 and 4 in some order. The last two contain 8 and 9.]),
  ("std::max_element(v.begin(), mid)", [The largest value in the first three positions must be 4. `max_element` examines that half-open prefix, excluding the already selected 7.]),
  [Why not read `*(mid - 1)`? Its position lies in the correct partition, but no promise makes it the largest element there. A particular implementation might happen to put 4 there. Relying on that would make correctness depend on an unspecified order.],
  "9, 4, 7, 1, 3, 8", "9, 4, 7, 1, 3", "upper 4",
  [With five elements the sole middle rank is 2, whose value is 4. The even-size branch is skipped, so only `upper 4` is printed.],
  "Different contracts.", [`nth_element` mutates the range and takes linear comparisons on average. The partitions needn’t be sorted. Use `partial_sort` for a sorted prefix or `min_element` for just the minimum.])

#lesson(179, "Relink without moving", "list::splice", 71,
```cpp
#include <list>
#include <memory>
#include <print>

struct Job {
    int id;
    explicit Job(int n) : id(n) {}
    Job(const Job&) = delete;
};
int main() {
    std::list<Job> todo, done;
    todo.emplace_back(7);
    auto it = todo.begin();
    auto p = std::addressof(*it);
    done.splice(done.end(), todo, it);
    std::println("{} {}",
        todo.empty(), it->id);
    std::println("{}",
        p == &done.front());
}
```,
  "true 7\\ntrue",
  [`Job` can’t be copied; its declared copy constructor also suppresses implicit move construction. Single-node `splice` relinks the existing node. The iterator and pointer still designate the same object, but `it` now belongs to `done`.],
  "The node keeps its identity",
  [Imagine a list node as links surrounding a live `Job`. The iterator identifies that node, while the saved pointer addresses the job inside it. Transferring the node changes its neighbors and its list membership without ending the lifetime of its value.],
  ("todo.emplace_back(7);", [Construct the job from an integer directly inside `todo`. No temporary job needs to be copied or moved into place.]),
  ("done.splice(done.end(), todo, it);", [The first argument supplies the destination position: just before the end of `done`. The second names the source list. The third selects a single existing node.]),
  ("p == &done.front()", [The old iterator still reaches id 7, but traversal from it now follows `done`. The address of the new first job equals the pointer saved in `todo`.]),
  [This operation requires equal allocators so that a list can eventually deallocate a node acquired by the other list. Constant-time transfer also relies on already knowing the position. A linear search to find a particular id could dominate the cost.],
  "todo.emplace_back(7);", "todo.push_back(Job{7});", "!",
  [This constructs a temporary job and asks the list to construct another from it. There’s no usable move constructor and copying is deleted. Direct construction avoids that requirement.],
  "Cost and contract.", [The two lists must have equal allocators. Relinking a known node is cheap. Finding it still requires a traversal unless you already have its iterator. A contiguous vector often wins for repeated scans.],
  repair: ("Inserting an immovable job", "use of deleted function 'Job::Job(const Job&)'",
    "todo.push_back(Job{7});", "todo.emplace(todo.end(), 7);", "true 7\\ntrue",
    [Supply the position and the constructor argument. The list constructs a job directly in a node before `end()`. There is no temporary job to relocate. `emplace_back(7)` is the shorter spelling when the position is always the end.]))

#lesson(180, "Sort by two fields", "tuple ordering", 44,
```cpp
#include <algorithm>
#include <print>
#include <tuple>

struct Job { int due, id; };

int main() {
    Job jobs[]{{3, 1}, {2, 8}, {2, 5}};
    auto key = [](const Job& j) {
        return std::tie(j.due, j.id);
    };
    std::ranges::sort(jobs, {}, key);
    for (auto [due, id] : jobs)
        std::print("{}:{} ", due, id);
}
```,
  "2:5 2:8 3:1",
  [Tuple ordering is lexicographic: compare `due`, then `id` only on a tie. The tuples here borrow the fields of the live arguments. Returning `std::tie` from a projection taking `Job` by value would instead give dangling references.],
  "Compare one field at a time",
  [The projection turns each job into a tuple of references. The sort uses its default comparison on those tuples. A lexicographic comparison uses a later field only when the earlier fields fail to distinguish the records.],
  ("return std::tie(j.due, j.id);", [`std::tie` borrows the two members of a live record. The first tuple position has higher priority, so the order of arguments is part of the policy.]),
  ("std::ranges::sort(jobs, {}, key);", [Compare `(3, 1)` with `(2, 8)`. The second job has the earlier deadline. Its larger id cannot undo that decision.]),
  ("for (auto [due, id] : jobs)", [Between `(2, 8)` and `(2, 5)` the deadlines agree. Compare the ids next. Job 5 comes before job 8, producing the first two printed records.]),
  [The projection is evaluated on records as sorting needs keys. The algorithm rearranges complete records; the returned references are for comparison, not a separate array of permanently attached keys. Records with identical keys have no guaranteed relative order under this sort.],
  "std::tie(j.due, j.id)", "std::tie(j.id, j.due)", "3:1 2:5 2:8",
  [The smaller id now takes priority. The print loop still lists deadline first, so the leading record is `3:1`. Reading the output field order alone wouldn’t tell you the sorting policy.],
  "Counterexample.", [Compare `(3,1)` with `(2,8)`. The first has a smaller ID, the second an earlier deadline. An OR comparator puts *each* before the other, violating the sorting precondition. A value tuple is also cheap here.])

#lesson(181, "Validate at construction", "factory", 112,
```cpp
#include <expected>
#include <print>
#include <string_view>

class Port {
    unsigned n_;
    explicit Port(unsigned n) : n_(n) {}
public:
    using Error = std::string_view;
    static std::expected<Port, Error>
    make(unsigned n) {
        if (n == 0 || n > 65535)
            return std::unexpected("bad");
        return Port{n};
    }
    unsigned get() const { return n_; }
};
int main() {
    auto p = Port::make(443);
    if (p) std::println("{}", p->get());
    auto q = Port::make(0);
    if (!q) std::println("{}", q.error());
}
```,
  "443\\nbad",
  [The constructor is private. The factory checks before constructing. `p->get()` accesses the contained `Port` on success. The error borrows a string literal, independent of the input.],
  "Where the guarantee begins",
  [There are two different types at this boundary. An `unsigned` can represent many numbers that are invalid in this application. A `Port` represents only accepted values. The factory converts between those domains and makes rejection explicit.],
  ("explicit Port(unsigned n) : n_(n) {}", [The constructor appears before `public:` in a class. Clients cannot use it to bypass validation. Declaring it also means there’s no automatically supplied default constructor.]),
  ("if (n == 0 || n > 65535)", [`make` is a static member. It can use private declarations without needing an existing port. Zero and numbers above 65535 take the error path before any `Port` is built.]),
  ("return Port{n};", [For 443 the factory directly initializes a `Port`. The returned `expected` holds that value. `p->get()` reaches the public observer only after the success check.]),
  [The invariant applies to this application’s chosen range; it is not a universal networking rule. Input parsing still has a job: check a signed or wider input before narrowing it to `unsigned`. The factory can only validate the number it receives.],
  "int main() {", "int main() { Port invalid{0};", "!",
  [Direct construction fails at the access check. To inspect failure in the original program, keep the result of `make`: it represents either a validated port or the error, not an invalid port.],
  "The payoff.", [A function taking `Port` no longer needs a range check. The caller can’t pass an arbitrary unsigned integer or default-construct an invalid port.],
  repair: ("The private constructor", "'Port::Port(unsigned int)' is private within this context",
    "Port invalid{0};", "if (Port::make(0)) return 1;", "443\\nbad",
    [Route the request through the factory. It returns an error for zero, so the guard does not return from `main`. No invalid port ever exists. A public constructor would have to enforce the same rule by some other means.]))

#lesson(182, "Move a prefix out of a batch", "as_rvalue", 22,
```cpp
#include <memory>
#include <print>
#include <ranges>
#include <vector>

int main() {
    using Item = std::unique_ptr<int>;
    std::vector<Item> batch;
    for (int n = 4; n <= 6; ++n)
        batch.push_back(
            std::make_unique<int>(n));

    auto send = batch
        | std::views::take(2)
        | std::views::as_rvalue;
    std::println("{}", *batch[0]);
    auto out = std::ranges::to<
        std::vector<Item>>(send);
    for (const auto& p : batch)
        std::print("{} ", p ? *p : 0);
    std::println("| {}", out.size());
}
```,
  "4\\n0 0 6 | 2",
  [The first print still sees a live owner. Building a pipeline has transferred nothing. After collecting the view, the original vector still has three slots, but the first two handles are empty. The destination owns those two integers.],
  "Locate the consuming operation",
  [The input vector owns handles and each handle owns an integer. Moving a handle transfers responsibility for deletion. It doesn’t relocate the integer or erase the vector element that held the handle.],
  ("batch | std::views::take(2)", [Limit traversal to at most two elements. The view borrows the lvalue vector. Constructing it neither copies the handles nor removes the selected prefix.]),
  ("std::views::as_rvalue", [For these elements, dereferencing the adapted iterator produces an `Item&&` result. That allows a consumer to move from the slot. The adaptor itself doesn’t perform a move construction, so the first print can still dereference the handle to 4.]),
  ("std::ranges::to<\n    std::vector<Item>>(send)", [The destination constructs its elements from those rvalues. Each `unique_ptr` move transfers the pointer and leaves the source null. The final loop prints a zero for each null slot and 6 for the untouched third owner.]),
  [The new vector needs storage for its handles. The existing integers need no new allocations. Traversing `send` again would now encounter empty handles, even though the view still has the same length.],
  "std::views::take(2)", "std::views::take(1)", "4\\n0 5 6 | 1",
  [Only the first handle moves. The second still owns 5, and the output vector contains one element. Changing the prefix length doesn’t affect the print before collection.],
  "Moved-from states.", [The null result is a guarantee of moving these unique pointers. A moved-from string, for example, is valid but need not be empty. Don’t generalize the zero markers to other element types.])

#lesson(183, "Sort indices, not rows", "index sort", 178,
```cpp
#include <algorithm>
#include <functional>
#include <iterator>
#include <numeric>
#include <print>
#include <string>
#include <vector>

struct Row { std::string name; int pts; };

int main() {
    Row rows[]{{"Ada", 4}, {"Ben", 7},
               {"Cal", 7}};
    std::vector<int> order(
        std::size(rows));
    std::iota(order.begin(), order.end(),
              0);
    auto score = [&](int i) {
        return rows[i].pts;
    };
    std::ranges::stable_sort(
        order, std::greater{}, score);

    for (int i : order)
        std::print("{} ", rows[i].name);
    std::println("| {}", rows[0].name);
}
```,
  "Ben Cal Ada | Ada",
  [The leaderboard needs the highest score first. Another reader needs the rows in arrival order. Both can use the same records: sort a separate list of positions and use it only when traversing by score.],
  "Sort the route through the rows",
  [Draw two lines. The upper line always reads `Ada Ben Cal`. The lower line starts as `0 1 2`. The algorithm can rearrange only the lower line, because that’s the range passed to it.],
  ("std::iota(order.begin(), order.end(),\n    0);", [The vector’s size constructor created three writable elements. `iota` assigns successive integers starting at zero. Calling `reserve` on an empty vector instead would leave `begin()` equal to `end()` and give `iota` nothing to write.]),
  ("return rows[i].pts;", [Each element being compared is an index. The projection turns 0 into 4 and both 1 and 2 into 7. The lambda borrows the array for the duration of the sort. It never copies a name.]),
  ("order, std::greater{}, score", [Compare projected scores in descending order. Stability preserves the input order of equal scores, so 1 stays ahead of 2. The sorted positions are `1 2 0`. The last print bypasses the index and still finds Ada first.]),
  [An index costs one entry per row, and a stable sort can need temporary storage too. Moving small indices can be cheaper than moving large records, but indirect reads can hurt locality. For a large table choose an index type that can represent every position.],
  "std::greater{}", "std::less{}", "Ada Ben Cal | Ada",
  [The smaller score comes first. The tied rows still appear as Ben then Cal. Reversing the entire descending sequence instead would have put Cal before Ben, breaking the arrival-order rule.],
  "When does the ranking expire?", [Editing a score can leave every position valid but the ranking wrong. Inserting or erasing rows can change which record an index names. Rebuild the order when those assumptions change.],
  revisit: ((97, "Stable sort"), (66, "Vector size")))

#lesson(184, "Keep just the best three", "partial_sort_copy", 178,
```cpp
#include <algorithm>
#include <array>
#include <functional>
#include <print>

int main() {
    int scores[]{4, 9, 1, 9, 7};
    std::array<int, 3> top{};
    auto r =
        std::ranges::partial_sort_copy(
            scores, top, std::greater{});
    for (auto p = top.begin(); p != r.out;
         ++p)
        std::print("{} ", *p);
    std::println("| {}", scores[0]);
}
```,
  "9 9 7 | 4",
  [The caller wants the three largest scores in descending order while keeping arrival order in the source. A fixed output range sets the limit. Equal values occupy separate places.],
  "Read both ranges",
  [The algorithm consumes the input and writes a sorted selection into existing output elements. It never needs to reorder the source array.],
  ("std::array<int, 3> top{};", [Three writable elements are available. The result can contain at most three values. A vector with reserved capacity but zero size would provide no writable elements to this overload.]),
  ("scores, top, std::greater{}", [The comparator defines which elements come first. Here a larger score wins. Both 9s qualify and the next largest score is 7.]),
  ("p != r.out", [The result includes the position one past the last output written. Stop there rather than assuming every destination slot was filled. The final 4 comes from the unchanged source.]),
  [For a small output bound K, a typical implementation maintains a heap of K candidates, then orders the survivors. It scans the input once and uses roughly N log K comparisons for K greater than one.],
  "std::array<int, 3>", "std::array<int, 6>", "9 9 7 4 1 | 4",
  [The destination now has room for more scores than exist. The sixth slot is not part of the answer. The returned endpoint prevents a misleading extra zero.],
  "Which selection?", [`nth_element` can isolate one rank in a mutable range without sorting the prefix. Here the caller needs a sorted prefix and a separate destination.])

#lesson(185, "A read copies every row", "range copies", 173,
```cpp
#include <print>
#include <vector>

struct Row {
    inline static int copies{};
    int cost{7};
    Row() = default;
    Row(const Row& r) : cost(r.cost) {
        ++copies;
    }
};

int main() {
    std::vector<Row> rows(3);
    Row::copies = 0;
    int sum{};
    for (auto r : rows) sum += r.cost;
    std::println("{} {}", sum,
                 Row::copies);
}
```,
  "21 3",
  [The total is correct. The performance contract is not: summing a read-only column should copy no records. A counter in the copy constructor makes the extra work observable without timing the program.],
  "Isolate the measured operation",
  [Each row costs 7. The container is fully constructed before measurement. The two output columns report the answer and the number of calls to the row copy constructor during traversal.],
  ("Row(const Row& r) : cost(r.cost)", [A copy takes the source cost and increments a shared counter in its body. This is a measuring instrument for a single-threaded example. It says nothing about bytes moved by unrelated operations.]),
  ("Row::copies = 0;", [Reset after setup. If the container were built differently, earlier copies would not contaminate the count for the loop.]),
  ("for (auto r : rows)", [Dereferencing this vector’s iterator yields `Row&`. Plain `auto` declares a separate `Row`, initialized from that lvalue on each iteration. The sum uses it once and discards it.]),
  [Optimizers can remove unobservable work. Here the final print observes the counter, so the implementation must preserve the result. This test counts semantic copies, not elapsed time or machine instructions.],
  "auto r : rows", "const auto& r : rows", "21 0",
  [The reference binds directly to each stored object. The loop reads the same values and constructs no row copies. It does not retain the reference beyond the iteration.],
  "Test both columns.", [A test checking only the sum passes in both versions. A copy budget is a separate requirement. Even one element is sufficient to expose the difference.],
  review: ("A read-only pass copies all records", "rows(3)", "rows(0)", "0 0", "rows(1)", "7 1", "7 0"))

#set page(height:height)
// Linked index. Rows are built from the lesson titles and search terms.
#let tabs(labels, base, active, cols: 5) = {
  grid(columns: (1fr,) * cols, gutter: 3.5pt, ..labels.enumerate().map(((i,s)) => {
    let here = i + base == active
    go(i + base, block(width: 100%, radius: 4pt, fill: if here {nightbg} else {soft.first()},
      inset: (y: 6pt), align(center, text(size: 10.6pt, weight: 685, fill: if here {mint} else {teal}, s))))
  }))
}
#let jump-row(dest, name, term, p, i, extra: false, issue:false) = context {
  let col = tones.at(i)
  let label = text(size:13.2pt,weight:if extra {720} else {550},name)
  let sub = digits(term,size:11.55pt,col:if extra {col} else {muted})
  let k = calc.min(1,(cw - 43pt - measure(sub).width)/measure(label).width)
  assert(not strict or k >= .846,message:"Long index entry: "+name)
  link(dest,block(width:100%,above:0pt,below:0pt,inset:(x:4pt,y:if issue {7.6pt} else {8pt}),
    stroke:if extra {none} else {(top:.55pt+hair)},fill:if extra {soft.at(i)} else {none},radius:if extra {5pt} else {0pt},
    grid(columns:(1fr,auto,29pt),align:horizon,
      text(size:k*13.2pt,weight:if extra {735} else {550},fill:if extra {col} else {ink},name),
      sub,align(end,digits(pad(p),col:col,size:12.25pt)))))
}
#let pos(p) = (page:p,x:0pt,y:0pt)
#context {
  let list = query(metadata)
  assert(list.len() == 183)
  if strict {
    for m in list {
      assert(m.value.page == m.location().page(), message: "Check pagination before " + m.value.name)
    }
  }
  let all = list.map(m=>m.value)
  for j in range(12) {
    let c = j + 1
    let i = tone(c)
    let col = tones.at(i)
    pagebreak()
    banner("Chapter index","Chapter "+pad(c),chapters.at(j))
    v(11pt)
    go(start(c),block(width:100%,above:0pt,below:0pt,radius:5pt,inset:9pt,fill:nightbg,[
      #text(weight:690,size:12.9pt,fill:ivory)[Start chapter →]
      #h(1fr)#digits(pad(start(c))+" – "+pad(start(c)+14),col:bright.at(i))
    ]))
    space
    for row in all.slice(start(c)-3,start(c)+12) {
      jump-row(pos(row.page),row.name,row.term,row.page,i,extra:row.page==start(c)+14)
    }
    space
    caps("Jump to chapter",col:col)
    v(7pt)
    tabs(range(1,13).map(pad),186,186+j,cols:6)
  }
  let fixes=all.filter(row=>row.fix!=none)
  assert(fixes.len()==32)
  for i in range(2) {
    pagebreak()
    banner("Error finder","GCC 14.2  /  "+str(i+1)+" of 2",if i==0 {"Types & objects"} else {"Library & templates"})
    v(10pt)
    [Tap a symptom to jump to the failed edit. Read the diagnostic, then apply the repair to that version.]
    space
    for row in fixes.slice(i*16,(i+1)*16) {
      [#jump-row(label("edit-"+str(row.page)),row.fix,row.term,row.page,tone(chapter(row.page)),issue:true)#label("fix-"+row.fix)]
    }
    space
    tabs(("Types & objects","Library & templates"),198,198+i,cols:2)
  }
  pagebreak()
  banner("In context","12 case studies","Read the whole program")
  v(10pt)
  [Predict the output. Each case links back to the two lessons it draws on.]
  space
  let cases = all.filter(item => item.case!=none)
  assert(not strict or cases.len()==12)
  for row in cases {
    let i = tone(chapter(row.page))
    go(row.page,block(width:100%,breakable:false,inset:(y:4pt),above:0pt,below:0pt,stroke:(top:.55pt+hair),
      grid(columns:(25pt,1fr,auto),column-gutter:7pt,align:horizon,
        block(width:100%,fill:soft.at(i),inset:(y:6pt),radius:4pt,align(center,digits(pad(chapter(row.page)),col:tones.at(i)))),
        [#text(size:13.25pt,weight:715,row.name)#v(3pt)#text(size:11.75pt,fill:muted,row.case.map(r=>r.last()).join("   +   "))],
        digits(pad(row.page),col:tones.at(i)))))
  }
  space
  go(198,block(width:100%,inset:9pt,fill:nightbg,radius:6pt,[#text(fill:ivory,weight:670)[Find a diagnostic]#h(1fr)#digits("32 repairs →",col:mint)]))
}

// Quick references. Every numbered row links back to its complete example.
#let start-ref(p, section, label) = {
  pagebreak()
  if strict {context assert(here().page() == p, message: "Check reference page " + str(p))}
  banner("Quick reference", section, label)
  v(11pt)
}
#let end-ref(p) = {
  space
  tabs(("Signs I","Signs II","Inputs","Validity","C++23","Headers","Legacy","Calls","Errors","Build"),201,p)
}
#let rows(..items, split: 102pt, size: 12.55pt, gap: 5.1pt) = {
  set par(leading: 5pt)
  for item in items.pos() {
    let (key, value, ..num) = item
    let dest = num.at(0, default: none)
    let cell = block(width:100%, breakable:false, above:0pt, below:0pt,
      stroke:(top:.55pt+hair),inset:(y:gap), {
        set text(size: size)
        grid(columns:(split,1fr,if dest==none {0pt} else {21pt}),column-gutter:5pt,align:top,
          key,value,if dest!=none {align(end,digits(pad(dest), col: teal, size:11.65pt))})
      })
    if dest == none {cell} else {go(dest,cell)}
  }
}
#let explain(name, body, i:0) = block(width:100%, fill:soft.at(i), radius:5pt,
  above:0pt,below:0pt, inset:(x:10pt,y:8pt), {
    set text(size:12.7pt)
    set par(leading:5.6pt)
    text(fill:tones.at(i),weight:755,name + "  ")
    body
  })
#let sub(s) = block(above:0pt,below:6pt,caps(s,col:teal))
#let web(url,s) = link(url,text(fill:teal,weight:700,s+" ↗"))
#start-ref(201,"Symbols  /  1 of 2","Pointers & references")
Same symbol, different job. Tap a row for the complete program.
#space
#rows(split: 103pt, gap: 5.9pt,
  ([`auto& r = x`], [Bind a reference to `x`], 9),
  ([`const T&`], [Read through an alias], 25),
  ([`&x`], [Take an address], 10),
  ([`[&x]`], [Capture by reference], 81),
  ([`a & b`], [Bitwise AND], 145),
  ([`a && b`], [Built-in AND short-circuits], 72),
  ([`Box&&`], [Rvalue reference], 21),
  ([`T&& x`], [May forward a deduced `T`], 133),
  ([`get() &&`], [Rvalue-qualified member], 29),
  ([`T* const p`], [Fixed pointer to mutable `T`], 10),
  ([`const T* p`], [Pointer to read-only `T`], 10),
  ([`T** out`], [Can write a pointer], 150),
  ([`*it`], [Dereference an iterator], 67),
  ([`*result`], [Access the success value], 112),
  ([`*this`], [The calling object], 43),
  ([`&Row::rank`], [Pointer to a member], 85),
  ([`r.*k` / `p->*k`], [Select that member], 85),
  ([`int (*f)(int)`], [Pointer to a function], 84),
  ([`auto f() -> T`], [Trailing return type], 11),
  ([`{ x } -> C`], [Constrain an expression], 130),
)
#end-ref(201)

#start-ref(202,"Symbols  /  2 of 2","Brackets, dots & colons")
#space
#rows(split:106pt, gap:4.6pt,
  ([`::name`], [Start at global scope], 14),
  ([`T::key`], [Name in class scope], 46),
  ([`T (&a)[N]`], [Reference to an array], 28),
  ([`g[r, c]`], [Two subscript arguments], 47),
  ([`x ? a : b`], [Can select an lvalue], 18),
  ([`auto [a,b]`], [Bind the parts of a value], 6),
  ([`[n = x]`], [Initialize a capture], 81),
  ([`[*this]`], [Copy the enclosing object], 82),
  ([`[[nodiscard]]`], [Warn on a discarded result], 11),
  ([`for (T x : xs)`], [Range-for over `xs`], 15),
  ([`if (init; ok)`], [Local for both branches], 11),
  ([`D : public B`], [Public inheritance], 56),
  ([`X() : n(0)`], [Member initialization], 36),
  ([`X{.id = 7}`], [Designated initializer], 7),
  ([`~X()`], [Destructor], 51),
  ([`= default`], [Request a generated body], 41),
  ([`= delete`], [Forbid a selected overload], 41),
  ([`virtual … = 0`], [Pure virtual function], 56),
  ([`a <=> b`], [Three-way comparison], 44),
  ([`v | filter(p)`], [Compose a range pipeline], 101),
  ([`Args...`], [Expand a parameter pack], 134),
  ([`f(...)`], [Catch-all parameter list], 148),
  ([`this Self&&`], [Explicit object parameter], 136),
  ([`#x` / `##`], [Stringize or paste tokens], 143),
)
#end-ref(202)

#start-ref(203,"Inputs","What can bind here?")
Let `T` be a copyable, mutable object type. A reference aliases its target. Assignment through it doesn’t reseat it.
#space
#sub("Direct matches  ·  one function per row")
#rows(split:76pt,gap:5.2pt,
  ([`f(T)`], [Own a parameter. Copy an lvalue; move if possible from an xvalue.], 171),
  ([`f(T&)`], [Bind a mutable lvalue of type `T`. No temporary or const object.], 21),
  ([`f(const T&)`], [Read through an alias. Accepts const objects and temporaries too.], 25),
  ([`f(T&&)`], [Bind a mutable rvalue. The parameter’s *name* is an lvalue.], 22),
  ([`f(T*)`], [Usually borrows. Can be null. Reassigning it is local.], 52),
  ([`f(T*&)`], [Can replace the caller’s pointer. `T**` can do so via its address.], 150),
)
#space
#explain("Deduced T&&.")[
  In `template<class T> void f(T&& x)`, a mutable `U` lvalue gives `T = U&`. A `U{}` temporary gives `T = U`. Only `&&` with `&&` collapses to `&&`. #ref(133)
]
#space
#explain("A view by value.",i:1)[
  `span<const T>` and `string_view` copy a small descriptor. Neither owns the underlying sequence. #ref(26) · #ref(27)
]
#end-ref(203)

#start-ref(204,"Validity","Which handles survive?")
Handles here are iterators, pointers and references to container elements.
#space
#sub("After a successful mutation")
#rows(split:91pt,gap:5pt,
  ([*Vector* \ reallocation], [All invalid. The old end iterator is invalid too.], 52),
  ([*Vector* \ insert, same capacity], [Positions before insertion survive. At or after it, including the old end, invalid.], 15),
  ([*Vector* \ erase], [At or after the erased position, invalid. Use the returned iterator.], 67),
  ([*Deque* \ push at ends], [All iterators invalid. References and pointers to existing elements survive.], 105),
  ([*List* \ splice], [Handles to moved nodes survive and follow them to the new list.], 179),
  ([*Map or set* \ insert, erase], [Insertion preserves handles. Erasure invalidates only those to erased elements.], 71),
  ([*Unordered* \ rehash], [Iterators invalid. Pointers and references survive. Insertions can cause rehashing.], 70),
  ([*String* \ append], [May invalidate handles and views even if the size stays within the old capacity.], 26),
)
#space
#explain("Views.")[
  A live owner can relocate its buffer. `span` and `string_view` don’t track changes of address or length. #ref(27)
]
#end-ref(204)

#start-ref(205,"Feature tour","What changed in C++23?")
Tap a C++23 addition to see it in use.
#space
#rows(split:141pt, gap:3.7pt, size:12.4pt,
  ([`print` / `println`], [Formatted output], 75),
  ([`to_underlying`], [Enum to integer], 13),
  ([`if consteval`], [Constant evaluation], 144),
  ([`grid[row, col]`], [Multi-index access], 47),
  ([`string_view{range}`], [Borrow a field], 107),
  ([`this auto const&`], [Name a closure], 83),
  ([`forward_like`], [Propagate qualifiers], 136),
  ([`expected` / `unexpected`], [Typed failure], 112),
  ([`and_then` / `transform`], [Chain successes], 114),
  ([`optional::or_else`], [Lazy recovery], 115),
  ([`move_only_function`], [Own a callable], 87),
  ([`invoke_r`], [Specify the result], 94),
  ([`string_view::contains`], [Find a substring], 80),
  ([`views::chunk`], [Batch a range], 109),
  ([`transform_error`], [Translate errors], 124),
  ([`ospanstream`], [Fixed output buffer], 154),
  ([`bind_back`], [Bind trailing inputs], 91),
  ([`views::as_rvalue`], [Expose rvalues], 182),
  ([`views::zip`], [Iterate in lockstep], 102),
  ([`views::enumerate`], [Attach indices], 102),
  ([`ranges::to`], [Collect results], 102),
  ([`views::join_with`], [Insert a separator], 103),
  ([`ranges::fold_left`], [Reduce in order], 99),
  ([`generator`], [Suspend and resume], 151),
  ([`byteswap`], [Reverse byte order], 146),
  ([`resize_and_overwrite`], [Write into a string], 176),
  ([`out_ptr`], [Adopt a result], 150),
)
#space
#web("https://en.cppreference.com/w/cpp/compiler_support/23.html","Compiler and standard library support")
#end-ref(205)

#start-ref(206,"Headers","Which header owns it?")
Include the declaring header directly. An include guard or `#pragma once` prevents repeated inclusion in one translation unit.
#space
#rows(split:98pt, size:12.3pt,gap:3.45pt,
  ([`<algorithm>`], [`sort`, `find`, `ranges::fold_left`, `max_element`, `clamp`]),
  ([`<numeric>`], [`accumulate`, `reduce`, `iota`]),
  ([`<ranges>`], [`views::iota`, `views::filter`, `ranges::to`]),
  ([`<iterator>`], [`ssize`, `end`, `back_inserter`]),
  ([`<utility>`], [`pair`, `move`, `forward`, `exchange`, `as_const`, `in_range`]),
  ([`<memory>`], [`unique_ptr`, `make_shared`, `weak_ptr`, `addressof`]),
  ([`<functional>`], [`invoke`, `ref`, `bind`, `less`, `function`, `move_only_function`]),
  ([`<concepts>`], [`same_as`, `integral`, `invocable`]),
  ([`<type_traits>`], [`is_same_v`, `remove_cvref_t`]),
  ([`<charconv>`], [`from_chars`, `to_chars`]),
  ([`<iostream>`], [`cin`, `cout`, `cerr`, `clog`]),
  ([`<fstream>`], [`ifstream`, `ofstream`, `fstream`]),
  ([`<system_error>`], [`error_code`, `errc`]),
  ([`<stdexcept>`], [`invalid_argument`, `out_of_range`]),
  ([`<cstddef>`], [`size_t`, `ptrdiff_t`, `byte`]),
  ([`<thread>`], [`jthread`, `this_thread`, `thread`]),
  ([`<mutex>`], [`lock_guard`, `unique_lock`, `scoped_lock`, `call_once`]),
)
#space
#explain("Modules.")[
  `export module net;` declares a module interface. `import net;` makes exported names available. C++23 `import std;` needs toolchain support. #web("https://en.cppreference.com/w/cpp/header.html","Standard headers")
]
#end-ref(206)

#start-ref(207,"Older code","Recognize older spellings")
Some forms are still valid. Others tell you which language version the author targeted.
#space
#rows(split:91pt,gap:5.2pt,
  ([`typedef T Id;`], [`using Id = T;` Both are aliases, not distinct types.], 84),
  ([`NULL` or `0`], [For a null pointer use `nullptr`. Zero is still an `int` in overload resolution.], 19),
  ([`throw()`], [Nonthrowing specification. Spell it `noexcept`.], 174),
  ([`private:` \ copy members], [Often declared but never defined to block copying. Write `= delete`.], 41),
  ([`auto_ptr<T>`], [Transfer on copy. Removed in C++17. Use `unique_ptr` with explicit moves.], 22),
  ([`new T[n]`], [Pairs with `delete[]`. Prefer a vector or `make_unique<T[]>(n)` for a fixed allocation.], 52),
  ([`std::bind`], [Placeholders select arguments. Often clearer with a lambda.], 92),
  ([`enable_if_t`], [A condition on an overload. Express it with `requires`.], 148),
  ([`out << x`], [Stream insertion. `std::endl` adds a newline and flushes.], 76),
)
#space
#web("https://isocpp.github.io/CppCoreGuidelines/CppCoreGuidelines","C++ Core Guidelines")
#end-ref(207)

#start-ref(208,"Overloads","Why this overload?")
Suppose only `f(int)` and `f(double)` are visible. Return types don’t select between them.
#space
#sub("Argument  →  selected parameter")
#rows(split:74pt, gap:5pt,
  ([`f(7)`], [*int.* Exact match beats conversion.]),
  ([`f(true)`], [*int.* Promotion beats conversion to `double`.]),
  ([`f(1.0f)`], [*double.* Promotion beats conversion to `int`.]),
  ([`f(7L)`], [*Ambiguous.* Both conversions from `long` have the same rank.]),
  ([`f(nullptr)`], [*No match.* Neither accepts `std::nullptr_t` here.]),
)
#space
#sub("Where the candidates went")
#rows(split:70pt,gap:5pt,
  ([*Lookup*], [Hiding can remove base overloads. ADL can add nonmembers.], 58),
  ([*Viability*], [Deduction and constraints can eliminate a template.], 130),
  ([*Ranking*], [A standard conversion beats a user-defined one.], 12),
  ([*Afterward*], [A deleted or inaccessible winner is an error. No retry.], 41),
)
#space
#explain("Several arguments.")[
  If one candidate wins on the first argument and loses on the second, neither is better. There is no sum of scores.
]
#end-ref(208)

#start-ref(209,"Diagnostics","Decode a rejection")
On #ref(126), try `larger(3.5, 4)` without the explicit template argument. GCC’s key line, shortened:
#space
#source(```text
deduced conflicting types for parameter
'T' ('double' and 'int')
```)
#space
Deduction fails before the body matters. `larger(3.5, 4.0)` gives `T = double` twice.
#space
#rows(split:101pt,gap:5pt,
  ([`required from`], [Instantiation chain. Find the call that supplied the types.], 127),
  ([`constraints not` \ `satisfied`], [Which requirement failed? Check const and references.], 130),
  ([`use of deleted` \ `function`], [A member can cause a class’s implicit copy to be deleted.], 39),
  ([`undefined` \ `reference`], [Check the definition’s namespace, qualifiers and linked target.], 141),
)
#space
#sub("Executed paths  /  GCC on Linux")
#source(```sh
g++ -std=c++23 -pthread -O1 -g \
    -fsanitize=address,undefined \
    -fno-omit-frame-pointer main.cpp
./a.out
```)
#space
#text(size:12.6pt)[For race detection use `-fsanitize=thread` in a separate supported build.]
#end-ref(209)

#start-ref(210,"Build","Compile one example")
Save the program on #ref(6) as `main.cpp`. With GCC 14.2 and libstdc++ it prints `3` then `4`.
#space
#source(```sh
g++ -std=c++23 -Wall -Wextra -pthread \
    main.cpp -o demo
./demo
```)
#space
#block(above:0pt,below:6pt)[#caps("CMake  /  save as", col: teal)#h(6pt)#digits("CMakeLists.txt",size:12pt)]
#source(```cmake
cmake_minimum_required(VERSION 3.20)
project(sample LANGUAGES CXX)
find_package(Threads REQUIRED)
add_executable(demo main.cpp)
target_compile_features(demo
    PRIVATE cxx_std_23)
target_link_libraries(demo
    PRIVATE Threads::Threads)
set_target_properties(demo PROPERTIES
    CXX_EXTENSIONS OFF)
```)
#space
#source(```sh
cmake -S . -B build
cmake --build build
./build/demo
```)
#space
#text(size:12.65pt)[`cxx_std_23` requests at least C++23. For `<print>` on MinGW GCC 14, append #box[`-lstdc++exp`] to the `g++` command or add `stdc++exp` after `Threads::Threads` in CMake. #ref(205)]
#space
#web("https://en.cppreference.com/w/cpp/language.html","Language reference")#h(1fr)#jump(2,"Map")
#end-ref(210)
#pagebreak()
#banner("Code review","12 challenges","It compiles. Is it right?")
#v(11pt)
Find the bug. Of the two extra tests on each page, only one exposes it.
#space
#context {
  let reviews = query(metadata).map(m=>m.value).filter(r=>r.issue!=none)
  assert(reviews.len()==12)
  for (j,r) in reviews.enumerate() {
    let i = tone(j+1)
    let col = tones.at(i)
    go(r.page,block(width:100%,breakable:false,above:0pt,below:0pt,inset:(y:4pt),stroke:(top:.55pt+hair),
      grid(columns:(23pt,1fr,22pt),column-gutter:6pt,align:horizon,
        block(width:100%,inset:(y:6pt),fill:soft.at(i),radius:4pt,align(center,digits(pad(j+1),col:col))),
        [#text(size:12.9pt,weight:700,r.name)#v(3pt)#text(size:11.6pt,fill:muted,r.issue)],
        align(end,digits(pad(r.page),col:col)))))
  }
}
#space
#go(198,block(width:100%,radius:6pt,inset:9pt,fill:nightbg,[#text(fill:ivory,weight:650)[Didn’t compile?]#h(1fr)#digits("Error finder →",col:mint)]))

// Entries below are sorted by spelling, ignoring case and the std:: prefix.
#let lexicon = (
  ("ADL and swap", 45),
  ("Aliasing owners", 55),
  ("and_then", 114),
  ("apply and tie", 90),
  ("Array bounds", 28),
  ("as_const", 34),
  ("as_rvalue", 182),
  ("assert and NDEBUG", 118),
  ("async and future", 163),
  ("Atomic counters", 164),
  ("auto and const", 9),
  ("back_inserter", 98),
  ("Binary frames", 153),
  ("bind", 92),
  ("bind_back", 91),
  ("Bit masks", 145),
  ("bit_cast", 146),
  ("Borrowed fields", 33),
  ("borrowed_range", 104),
  ("byteswap", 146),
  ("call_once", 167),
  ("Callback lifetime", 63),
  ("Capturing this", 82),
  ("char8_t", 77),
  ("chrono::ceil", 170),
  ("chunk", 109),
  ("cmp_less", 120),
  ("compare_exchange", 166),
  ("Compound checks", 130),
  ("Concept ordering", 131),
  ("Condition variables", 161),
  ("Conditional lvalue", 18),
  ("const_cast", 149),
  ("constinit", 144),
  ("Constructor order", 37),
  ("contains", 80),
  ("Copy budget", 185),
  ("Copy elision", 23),
  ("Coroutines", 151),
  ("CRTP", 147),
  ("CTAD", 127),
  ("Custom deleters", 53),
  ("dangling", 104),
  ("decltype", 16),
  ("decltype(auto)", 24),
  ("Deducing this", 136),
  ("Default arguments", 59),
  ("Deferred callbacks", 95),
  ("Deleted functions", 41),
  ("Designators", 7),
  ("duration_cast", 156),
  ("dynamic_cast", 60),
  ("enable_if", 148),
  ("equal_range", 72),
  ("erase_if", 67),
  ("Erase–remove", 100),
  ("error_code", 119),
  ("exchange", 31),
  ("expected", 112),
  ("expected<void, E>", 122),
  ("explicit", 36),
  ("explicit(bool)", 49),
  ("extern and inline", 141),
  ("Factory functions", 181),
  ("fetch_add", 164),
  ("filter and transform", 101),
  ("Flag checks", 155),
  ("Fold expressions", 134),
  ("fold_left", 99),
  ("format and println", 75),
  ("forward", 133),
  ("forward_like", 136),
  ("from_chars", 113),
  ("Function pointers", 84),
  ("generator", 151),
  ("getline", 76),
  ("if consteval", 144),
  ("if constexpr", 129),
  ("Implicit copies", 173),
  ("Index sorting", 183),
  ("index_sequence", 139),
  ("initializer_list", 8),
  ("Input ranges", 105),
  ("insert_or_assign", 79),
  ("Integer overflow", 121),
  ("Invariants", 118),
  ("invoke", 85),
  ("invoke_r", 94),
  ("Iterator pairs", 5),
  ("join_with", 103),
  ("jthread", 158),
  ("Key equivalence", 50),
  ("Lambda captures", 81),
  ("latch", 169),
  ("Lazy evaluation", 106),
  ("Lifetime extension", 25),
  ("lock_guard", 159),
  ("lower_bound", 110),
  ("Macros", 143),
  ("map lookup", 68),
  ("max_element", 172),
  ("Memory resources", 177),
  ("move", 22),
  ("move_if_noexcept", 174),
  ("move_only_function", 87),
  ("Multi-index access", 47),
  ("mutable", 38),
  ("Name lookup", 14),
  ("Nested requirements", 140),
  ("Nested types", 46),
  ("Node handles", 71),
  ("nodiscard", 11),
  ("Non-type arguments", 137),
  ("NRVO", 23),
  ("nth_element", 178),
  ("nullptr", 19),
  ("Object identity", 3),
  ("operator bool", 42),
  ("Operator overloads", 43),
  ("operator[]", 47),
  ("optional", 111),
  ("or_else", 115),
  ("ospanstream", 154),
  ("out_ptr", 150),
  ("Overload hiding", 58),
  ("Overload ranking", 12),
  ("Parameters", 4),
  ("partial_sort_copy", 184),
  ("Pimpl", 61),
  ("pmr", 177),
  ("Pointer constness", 10),
  ("predicate", 138),
  ("priority_queue", 78),
  ("Proxy references", 73),
  ("Queue shutdown", 168),
  ("RAII", 51),
  ("Range-for", 15),
  ("ranges::to", 102),
  ("Recursive lambdas", 83),
  ("Ref qualifiers", 29),
  ("reference_wrapper", 86),
  ("Release / acquire", 165),
  ("remove_cvref_t", 135),
  ("remove_prefix", 74),
  ("requires", 130),
  ("reserve and resize", 66),
  ("resize_and_overwrite", 176),
  ("Rethrowing", 116),
  ("Rule of zero", 39),
  ("Rvalue casts", 22),
  ("Scope guards", 48),
  ("scoped_lock", 160),
  ("Sentinels", 96),
  ("set_difference", 108),
  ("SFINAE", 148),
  ("shared_from_this", 63),
  ("shared_ptr", 65),
  ("Signed comparisons", 20),
  ("Sink parameters", 171),
  ("Slicing", 57),
  ("Snapshots", 35),
  ("source_location", 152),
  ("Spaceship operator", 44),
  ("span", 27),
  ("Special members", 40),
  ("splice", 179),
  ("split", 107),
  ("stable_sort", 97),
  ("State in visitors", 93),
  ("static", 142),
  ("Static extent", 27),
  ("Static members", 46),
  ("steady_clock", 157),
  ("stoi", 125),
  ("stop_token", 162),
  ("string_view", 26),
  ("Strong guarantee", 117),
  ("Structured bindings", 6),
  ("Subobjects", 32),
  ("Temporary ranges", 30),
  ("Three-way order", 44),
  ("Token validation", 123),
  ("transform_error", 124),
  ("Transparent lookup", 175),
  ("try_emplace", 69),
  ("Tuple ordering", 180),
  ("Type traits", 128),
  ("type_identity_t", 126),
  ("typename", 132),
  ("unique_ptr", 52),
  ("unordered_set", 70),
  ("Unwinding", 51),
  ("using enum", 13),
  ("UTF-8", 77),
  ("Value categories", 21),
  ("Value initialization", 17),
  ("variant", 88),
  ("vector<bool>", 73),
  ("Virtual calls in ctor", 62),
  ("Virtual clone", 64),
  ("Virtual dispatch", 56),
  ("visit", 89),
  ("weak_ptr", 54),
  ("zip and enumerate", 102),
)
#let groups = lexicon.chunks(34)
#let prefix(s) = upper(s.slice(0,3))
#let labels = groups.map(g=>prefix(g.first().first())+"–"+prefix(g.last().first()))
#let column(entries,i) = {
  for (key,p) in entries {
    let label = context {
      let k = calc.min(1,110pt / measure(text(size:12.55pt,weight:580,key)).width)
      assert(k >= .83,message:"Shorten lookup: "+key)
      text(size:k*12.55pt,weight:580,key)
    }
    go(p,block(width:100%,above:0pt,below:0pt,inset:(x:3pt,y:8pt),stroke:(top:.55pt+hair),
      grid(columns:(1fr,23pt),align:horizon,label,align(end,digits(pad(p),col:tones.at(i),size:11.8pt)))))
  }
}
#for (j,group) in groups.enumerate() {
  pagebreak()
  banner("A–Z lookup",str(j+1)+" of 6",labels.at(j))
  v(10pt)
  text(size:12.3pt,fill:muted)[Read down each column. Tap a term for the program.]
  space
  grid(columns:(1fr,1fr),column-gutter:10pt,
    column(group.slice(0,17),tone(j+1)),column(group.slice(17),tone(j+1)))
  space
  tabs(labels,212,212+j,cols:3)
}

#pagebreak()
#banner("Practice","24 predictions","Read before you run")
#v(11pt)
Trace code on the left or hunt bugs on the right. Choose A, B or C. ↵ marks a new line.
#space
#context {
  let prompts = drills.chunks(2)
  for (j,pair) in prompts.enumerate() {
    let i = tone(j+1)
    let col = tones.at(i)
    let card(k) = go(219+2*j+k,block(width:100%,inset:(x:6pt,y:8pt),radius:5pt,
      fill:if k==0 {soft.at(i)} else {nightbg},above:0pt,below:0pt,
      text(size:12.2pt,weight:670,fill:if k==0 {col} else {ivory},pair.at(k).at(1))))
    grid(columns:(20pt,1fr,1fr),column-gutter:5pt,align:horizon,
      digits(pad(j+1),col:col),card(0),card(1))
    v(4pt)
  }
}
#space
#go(219,block(fill:nightbg,width:100%,radius:6pt,inset:10pt,[#text(fill:ivory,weight:700)[Start the first trace]#h(1fr)#digits("01 / 24 →",col:mint)]))

#set page(height:auto)
#context {
  let examples = query(metadata).map(m=>m.value)
  for (j, drill) in drills.enumerate() {
    let (p,title,prompt,choices,answer,reason) = drill
    let i = tone(1+calc.floor(j/2))
    let col = tones.at(i)
    pagebreak(weak:true)
    context assert(here().page()==219+j)
    go(218,caps("Practice   /   "+(if calc.even(j) {"Trace"} else {"Bug hunt"}),col:col))
    h(1fr)
    digits(pad(j+1)+" / 24",col:muted)
    v(12pt)
    heading(level:2,text(size:23pt,weight:780,tracking:-.55pt,title))
    v(12pt)
    source(examples.at(p - 3).program)
    v(12pt)
    text(weight:620,prompt)
    v(9pt)
    for (k,s) in choices.enumerate() {
      block(width:100%,radius:5pt,above:0pt,below:5pt,fill:soft.at(i),inset:10pt,
        grid(columns:(23pt,1fr),align:horizon,digits(("A","B","C").at(k),col:col),digits(s,size:13.2pt)))
    }
    v(9pt)
    go(p,block(width:100%,radius:6pt,above:0pt,below:0pt,inset:12pt,fill:nightbg,[
      #text(fill:ivory,weight:730)[Check my prediction]#h(1fr)#digits("Answer ↗",col:bright.at(i))]))
    v(11pt)
    grid(columns:(1fr,auto),go(218,digits("All challenges",col:col)),
      go(if j==23 {219} else {220+j},digits(if j==23 {"Start over →"} else {"Next →"},col:col)))
  }
}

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


#lesson(244, "Decode one reading", "expected / views", 123,
```cpp
#include <charconv>
#include <expected>
#include <print>
#include <string_view>
#include <system_error>

using S = std::string_view;
struct Read { S key; unsigned n; };

std::expected<Read, S> parse(S line) {
    auto k = line.find(':');
    if (k == S::npos || k == 0)
        return std::unexpected("key");
    auto s = line.substr(k + 1);
    auto end = s.data() + s.size();
    unsigned n{};
    auto [p, ec] = std::from_chars(
        s.data(), end, n);
    if (ec != std::errc{} || p != end)
        return std::unexpected("value");
    return Read{line.substr(0, k), n};
}
int main() {
    auto r = parse("fan:12");
    if (r) std::println("{} {}", r->key,
                        r->n);
    else std::println("{}", r.error());
}
```,
  "fan 12",
  [A sensor sends a nonempty name, a colon and an unsigned decimal count. The decoder should hand back a name and a number together, or say which part failed. It never needs to copy the name.],
  "Follow both boundaries",
  [Walk `fan:12` from the left. The delimiter fixes the end of the key. The converter tells us where it stopped on the right. These are independent checks.],
  ("if (k == S::npos || k == 0)", [Reject a missing colon or an empty key before computing `k + 1`. Even a line ending in a colon now has a valid suffix position. The empty suffix will fail number conversion.]),
  ("if (ec != std::errc{} || p != end)", [A conversion error includes overflow. Success with the wrong endpoint means some bytes remain. Both paths produce `value`; the caller cannot mistake an invalid count for zero.]),
  ("return Read{line.substr(0, k), n};", [Construct the aggregate inside a successful result. The integer is independent. The key still views the original line, which is a literal in this program.]),
  [A reusable receive buffer changes the ownership question. Process the key before refilling the buffer or copy it into the destination table. Returning the result by value does not copy the bytes it views.],
  "\"fan:12\"", "\"fan:12V\"", "value",
  [The converter can read 12, but `p` points at `V`. Without the endpoint check, a change in units on the wire could silently pass validation.],
  "Next boundary.", [A table retaining the key should own it. The next example shows how to defer the string construction until a key is missing.],
  revisit: ((74, "Text slices"), (113, "Token parsing")))

#lesson(245, "Keep only new keys", "transparent lookup", 149,
```cpp
#include <functional>
#include <map>
#include <print>
#include <string>
#include <string_view>

using Table = std::map<
    std::string, unsigned, std::less<>>;

int main() {
    Table counts;
    auto add = [&](std::string_view k,
                   unsigned n) {
        auto it = counts.find(k);
        if (it == counts.end())
            counts.emplace(k, n);
        else it->second += n;
    };
    std::string buf{"fan"};
    add(buf, 12);
    buf[0] = 'p';
    add(buf, 4);
    for (const auto& [k, n] : counts)
        std::println("{} {}", k, n);
}
```,
  "fan 12\\npan 4",
  [Two readings arrive through the same three characters of scratch storage. The table keeps both names even though the caller overwrites the first byte. Lookup and storage use different types.],
  "Find the ownership boundary",
  [The map stores strings. Its comparator can also compare a string with a string view. A search can therefore borrow even when an insertion must own.],
  ("auto it = counts.find(k);", [The transparent comparator enables this lookup without first building a `std::string`. On a hit the existing mapped integer is updated directly.]),
  ("counts.emplace(k, n);", [On a miss the map constructs its own pair. Direct construction lets the stored string initialize from the view. This is where the characters become independent of the caller’s buffer.]),
  ("buf[0] = 'p';", [The first stored key stays `fan`. The next lookup sees `pan`, so the two counts appear on separate lines in key order.]),
  [A miss here can search the tree twice. For mostly new keys, building a string up front and using `try_emplace` may be a better trade. The small totals in this example fit; a long-running counter also needs an overflow policy.],
  "buf[0] = 'p';", "buf[0] = 'f';", "fan 16",
  [The same key arrives twice. Only the first call constructs a stored string. The second contributes 4 through the iterator, leaving one entry.],
  "Next boundary.", [The table owns its keys. A report that outlives the table needs to make its own ownership decision when selecting a winner.],
  revisit: ((59, "Lazy insertion"), (24, "Borrowed text")))

#lesson(246, "Return the busiest sensor", "projection", 146,
```cpp
#include <algorithm>
#include <map>
#include <optional>
#include <print>
#include <string>

using Counts = std::map<std::string, int>;

std::optional<std::string>
winner(const Counts& table) {
    using Pair = Counts::value_type;
    auto it = std::ranges::max_element(
        table, {}, &Pair::second);
    if (it == table.end())
        return std::nullopt;
    return it->first;
}

int main() {
    auto key = winner({{"fan", 12},
                       {"pan", 12}});
    std::println("{}", key.value_or("-"));
}
```,
  "fan",
  [The highest count wins. Break ties by choosing the first name in key order. The input exists only for the call, so returning a view or a map iterator would leave the report with no live table.],
  "Use two different orders",
  [The map visits entries by name. The algorithm compares them by count. The order of traversal still matters when the comparison sees a tie.],
  ("using Pair = Counts::value_type;", [Use the container’s own element type. Its key is const and its second field holds the count. This avoids accidentally describing a different pair type.]),
  ("table, {}, &Pair::second", [The empty braces select the default comparison. The member pointer projects each entry to its count. `max_element` keeps the first maximum, so `fan` beats `pan` on equal counts.]),
  ("return it->first;", [After the end check, copy just the winning key into an optional string. The temporary table can die at the end of the call statement. The next print still owns the name.]),
  [An unordered map would lose the deterministic key-order tie break. Either use an ordered input or put the tie rule into the comparison explicitly.],
  "\"pan\", 12", "\"pan\", 13", "pan",
  [With different counts the traversal order no longer decides the result. The later entry strictly beats the first.],
  "Empty input.", [The optional separates an empty table from a valid empty key. The display chooses a dash, but that convention does not leak into the selection API.],
  revisit: ((83, "Projections"), (93, "Optional values")))

#lesson(247, "Retire an old callback", "weak_ptr / epoch", 46,
```cpp
#include <memory>
#include <print>

struct Screen {
    int version{};
    int value{};
};

int main() {
    auto p = std::make_shared<Screen>();
    auto show = [w = std::weak_ptr{p},
                 v = p->version](int n) {
        auto live = w.lock();
        if (!live) return "gone";
        if (live->version != v)
            return "stale";
        live->value = n;
        return "shown";
    };
    std::println("{}", show(4));
    ++p->version;
    std::println("{}", show(8));
    p.reset();
    std::println("{}", show(9));
}
```,
  "shown\\nstale\\ngone",
  [A delayed response may be too late even when its screen still exists. One check answers whether the screen is alive. The other asks whether this response still belongs to the current request.],
  "Two reasons to skip a write",
  [The lambda captures a weak handle and a snapshot of version zero. It runs only on the event thread in this example. The three calls exercise three distinct states.],
  ("auto live = w.lock();", [On the first call the screen exists. The local strong handle keeps it alive during the update, but the closure does not keep it alive between calls.]),
  ("if (live->version != v)", [Incrementing the screen’s version invalidates the old request. The second call can still acquire ownership, but returns `stale` before writing 8.]),
  ("p.reset();", [The local handles from earlier calls are gone. Dropping the last owner destroys the screen. The final lock fails, so no field is accessed.]),
  [The version is a logical lifetime. A real request id must not be reused while an old response can still arrive. A weak handle protects object lifetime, not concurrent reads and writes of its fields.],
  "++p->version;", "p->version = 0;", "shown\\nshown\\ngone",
  [The second response now matches the recorded version and writes 8. Destruction still prevents the third update. The two checks answer independent questions.],
  "Next boundary.", [The callback belongs to a queue. Decide whether work added during a dispatch belongs to the current batch or the next one.],
  revisit: ((70, "Captures"), (47, "Owner groups")))

#lesson(248, "Freeze one dispatch batch", "move_only_function", 75,
```cpp
#include <functional>
#include <print>
#include <utility>
#include <vector>

using Task = std::move_only_function<
    void()>;
using Queue = std::vector<Task>;

void tick(Queue& pending) {
    auto batch = std::exchange(
        pending, Queue{});
    for (auto& run : batch) run();
}

int main() {
    Queue q;
    q.emplace_back([&q] {
        std::print("A");
        q.emplace_back([] {
            std::print("B");
        });
    });
    tick(q);
    std::print("|");
    tick(q);
}
```,
  "A|B",
  [A job schedules another job while it runs. The bar separates two dispatches. The policy says each dispatch handles only the work present when it started.],
  "Draw the two vectors",
  [Before the call there is one vector holding A. On entry, transfer its contents to a local vector and install a fresh empty queue at the original address.],
  ("std::exchange(\n    pending, Queue{})", [The returned value owns the old batch. The caller’s vector object still exists, now empty. The lambda’s reference to that object still denotes the live pending queue.]),
  ("for (auto& run : batch) run();", [The loop traverses the detached batch. A can grow the pending queue without invalidating the iterators of this loop. All stored targets are nonempty, as required for these calls.]),
  ("q.emplace_back([]", [A constructs B in the pending vector. The current batch ends after A. The next call to `tick` transfers B and invokes it.]),
  [Iterating the pending vector directly would make appends unsafe even with spare capacity: the saved end iterator would be invalidated. The exchange also specifies exactly when new work becomes eligible.],
  "std::print(\"|\");", "tick(q);", "AB",
  [There are now three dispatches. The extra middle call consumes B and the last finds an empty queue. No separator is printed.],
  "Failure policy.", [If a target throws, the remaining local batch is destroyed during unwinding. A queue promising retries must explicitly preserve unfinished work.],
  revisit: ((29, "Exchange"), (69, "Closure state")))

#lesson(249, "Clean a subscriber list", "erase_if / weak", 46,
```cpp
#include <memory>
#include <print>
#include <vector>

int main() {
    auto a = std::make_shared<int>(2);
    auto b = std::make_shared<int>(5);
    std::vector<std::weak_ptr<int>> subs{
        a, b, a};
    a.reset();
    auto gone = std::erase_if(subs,
        [](const auto& w) {
            return w.expired();
        });
    int sum{};
    for (const auto& w : subs)
        if (auto p = w.lock()) sum += *p;
    std::println("{} {}", gone, sum);
}
```,
  "2 5",
  [Three subscriptions point at two objects. Removing one owner drops two registrations. The first printed number counts removed entries, while the second sums values delivered through surviving subscriptions.],
  "Separate entries from owners",
  [Each subscription is weak. The vector deliberately permits the same subscriber to register more than once. It never decides how long the subscriber lives.],
  ("a, b, a", [The first and third weak handles identify the same ownership group. Resetting `a` expires both. There is still one owner of the other integer.]),
  ("return w.expired();", [The predicate selects expired registrations without acquiring strong ownership. `erase_if` removes them and returns the number erased. The scan is linear in registrations.]),
  ("if (auto p = w.lock()) sum += *p;", [Acquire a strong handle for the actual use. A previous observation that a weak pointer was live is not a guarantee it will still be live later.]),
  [This single-threaded example has no competing removals. In a concurrent dispatcher, acquiring ownership does not synchronize the container or the subscriber’s mutable data.],
  "a.reset();", "b.reset();", "1 4",
  [Only the middle entry expires. The other two each deliver the integer 2. A system promising one delivery per object needs an explicit deduplication policy.],
  "Which identity?", [Two smart pointers may share an ownership group while exposing different addresses. Decide whether a subscription belongs to an owner, a particular subobject or a registration id.],
  revisit: ((57, "Erasing"), (47, "Shared owners")))

#lesson(250, "Recover per-step changes", "pairwise_transform", 87,
```cpp
#include <print>
#include <ranges>

int main() {
    int samples[]{10, 14, 13, 19};
    auto change = [](int a, int b) {
        return b - a;
    };
    auto steps = samples |
        std::views::pairwise_transform(
            change);
    samples[1] = 15;
    for (int d : steps)
        std::print("{} ", d);
}
```,
  "5 -2 6",
  [The source holds cumulative readings. The report needs the signed change between neighbors. Four readings give three intervals, and revising one interior sample changes two of those intervals.],
  "Expand two adjacent calls",
  [In C++23 `pairwise_transform` is the two-element form of `adjacent_transform`. Picture the arguments as neighboring positions rather than two independent input arrays.],
  ("return b - a;", [The earlier sample is the first argument. Subtract it from the later one so a falling reading produces a negative change. The sample values here keep every subtraction representable.]),
  ("samples[1] = 15;", [No differences were stored when the view was created. The first two calls now see `(10, 15)` and `(15, 13)`. Updating an existing integer leaves all positions valid.]),
  ("for (int d : steps)", [The last call subtracts 13 from 19. There is no call with 19 as the first argument because it has no successor. Empty and single-element sources produce no differences.]),
  [As a check, the three changes add up to 9. The two interior readings cancel in the sum, leaving the final reading minus the initial one. That check alone cannot detect a wrong interior reading.],
  "samples[1] = 15;", "samples[1] = 12;", "2 1 6",
  [The dip disappears and the first two differences change. The endpoint difference stays 9. Record the individual changes when a local reversal matters.],
  "Next boundary.", [To combine each change with a weight from another range, establish that both inputs describe the same number of intervals.],
  revisit: ((88, "Zip views"), (92, "Lazy work")))

#lesson(251, "Reject a short weight list", "zip / expected", 88,
```cpp
#include <expected>
#include <print>
#include <ranges>
#include <span>
#include <string_view>

using Input = std::span<const int>;
using Score = std::expected<
    long long, std::string_view>;

Score score(Input x, Input weight) {
    if (x.size() != weight.size())
        return std::unexpected("length");
    long long total{};
    for (auto [a, b] :
         std::views::zip(x, weight))
        total += 1LL * a * b;
    return total;
}
int main() {
    int x[]{5, -2, 6};
    int w[]{2, 3, 4};
    auto r = score(x, w);
    if (r) std::println("{}", *r);
    else std::println("{}", r.error());
}
```,
  "28",
  [Weight the three changes by 2, 3 and 4. The result should include every interval or report a shape error. The range adaptor would happily compute a partial answer if one list ended early.],
  "Prove the lengths first",
  [The spans borrow arrays in `main`. Their sizes are available without traversing them. Checking those sizes strengthens the contract of the loop.],
  ("if (x.size() != weight.size())", [Stop before the first multiplication on a mismatch. A zero total is still a legitimate success, including for two empty inputs, so it cannot double as the error marker.]),
  ("std::views::zip(x, weight)", [Each iteration pairs elements at the same position. The shortest input controls the end. After the check, exhausting either one means both are exhausted.]),
  ("total += 1LL * a * b;", [Starting with a long long literal widens the first multiplication. The contributions are 10, −6 and 24. A wide destination alone would not change the type of an earlier int multiplication.]),
  [These inputs fit in the intermediate and final types. Widening does not prove arbitrary products and sums fit. A general scoring API needs bounds or checked arithmetic in addition to the shape check.],
  "int w[]{2, 3, 4};", "int w[]{2, 3};", "length",
  [The missing weight causes failure. Without the check, zip would have stopped after two products and returned a plausible 4 while omitting the largest contribution.],
  "Next boundary.", [If a weight applies to a whole interval of samples, decide whether incomplete windows are legal before choosing a range adaptor.],
  revisit: ((96, "Expected"), (85, "Seed type")))

#lesson(252, "Find the busiest window", "slide / fold_left", 85,
```cpp
#include <algorithm>
#include <functional>
#include <print>
#include <ranges>

int main() {
    int work[]{4, 1, 5, 3, 2};
    auto windows = work |
        std::views::slide(3);
    auto sum = [](auto part) {
        return std::ranges::fold_left(
            part, 0, std::plus{});
    };
    auto totals = windows |
        std::views::transform(sum);
    if (!totals.empty())
        std::println("{}",
            std::ranges::max(totals));
}
```,
  "10",
  [Find the largest sum over three consecutive samples. The first and third windows tie. We need the value only, so there is no tie-breaking rule about positions.],
  "Write out the windows",
  [Five samples allow three complete windows of width three. Their contents are `(4, 1, 5)`, `(1, 5, 3)` and `(5, 3, 2)`. Their sums are 10, 9 and 10.],
  ("std::views::slide(3)", [Each start advances by one position. A window shorter than three is never produced. Unlike `chunk`, adjacent windows overlap. The requested width must be positive.]),
  ("part, 0, std::plus{}", [Fold just this window. The integer seed is sufficient for these small counts. Each call starts again at zero, even when the current window shares elements with the last one.]),
  ("if (!totals.empty())", [`ranges::max` needs at least one element. The view over this array can test emptiness without consuming a window. If the input is shorter than the width, nothing is printed.]),
  [Views avoid materializing a table of windows. They do not turn these repeated sums into a rolling sum. For N samples and width W, the folds alone do W additions per full window. A running total could remove the outgoing sample and add the incoming one.],
  "slide(3)", "slide(2)", "8",
  [The four pair sums become 5, 6, 8 and 5. The maximum now belongs to the pair `(5, 3)`. No scalar in the reduction changed; the grouping changed.],
  "When to store a result.", [A second traversal can repeat the fold. Materialize the totals if several later passes need them and the extra storage is worthwhile.],
  revisit: ((87, "Range pipelines"), (146, "Max element")))

#lesson(253, "Claim a bounded slot", "compare_exchange", 144,
```cpp
#include <atomic>
#include <print>
#include <thread>

bool claim(std::atomic<int>& left) {
    int seen = left.load();
    while (seen > 0) {
        if (left.compare_exchange_weak(
                seen, seen - 1))
            return true;
    }
    return false;
}
int main() {
    std::atomic<int> slots{1};
    bool a{}, b{};
    {
        std::jthread x{[&] {
            a = claim(slots);
        }};
        std::jthread y{[&] {
            b = claim(slots);
        }};
    }
    std::println("{} {}", a + b,
                 slots.load());
}
```,
  "1 0",
  [Two callers compete for one slot. Which caller wins is unspecified. The number of winners and the remaining capacity are deterministic. The test prints those invariants rather than depending on a schedule.],
  "Imagine both read one",
  [The first load gives a candidate value. It grants no rights. Each caller has a private `seen`, but both operations refer to the same atomic counter.],
  ("while (seen > 0)", [A zero observation means the caller must stop. Checking the local value is sufficient only because the update must also confirm that the shared counter still matches it.]),
  ("left.compare_exchange_weak(\n    seen, seen - 1)", [If the comparison succeeds, the decrement is one atomic operation. On failure the expected argument receives the observed value. A weak operation can also fail spuriously, so the loop tests again.]),
  ("a + b", [Each worker writes a different boolean. Both destructors join before the read. Addition promotes the two booleans to integers, counting successful calls independently of worker identity.]),
  [A separate positive check followed by an unconditional atomic decrement could oversubscribe. Atomic operations individually prevent data races on the counter; the conditional update enforces the higher-level invariant.],
  "slots{1}", "slots{3}", "2 1",
  [Both calls now succeed, leaving one slot. A caller that loses its first comparison can still retry with the updated positive count.],
  "Next boundary.", [A successful claim is a reservation. Delivering the job’s result to another thread requires a separate communication mechanism.],
  revisit: ((142, "Atomic updates"), (134, "Joining")))

#lesson(254, "Deliver one result safely", "promise / future", 141,
```cpp
#include <expected>
#include <future>
#include <print>
#include <thread>
#include <utility>

using Reply = std::expected<int, int>;

int main() {
    std::promise<Reply> tx;
    auto rx = tx.get_future();
    std::jthread worker{
        [p = std::move(tx)](int n)
        mutable {
            if (n < 0)
                p.set_value(
                    std::unexpected(400));
            else p.set_value(n * 2);
        }, 6};
    auto r = rx.get();
    if (r) std::println("ok {}", *r);
    else std::println("bad {}",
                      r.error());
}
```,
  "ok 12",
  [A worker owns the sending end of a one-shot channel. The main thread keeps the receiving end. An invalid input is an ordinary job result, so the channel can work correctly even when the job fails.],
  "Separate delivery from success",
  [The promise and future share a state. The value stored in that state is itself a tagged result. Waiting for readiness and checking engagement answer different questions.],
  ("auto rx = tx.get_future();", [Obtain the receiving handle before transferring the promise. It stays connected to the same shared state even after the sender moves into the closure.]),
  ("p = std::move(tx)", [The initializer transfers the promise into the worker. The lambda is mutable so its body can call the nonconst setter. The original promise is no longer the sender.]),
  ("auto r = rx.get();", [Wait for readiness and take the result once. An ordinary successful reply holds 12. A reply carrying an error is still a delivered value. The future is consumed by this call.]),
  [An exception escaping a thread function would terminate the process. A promise does not automatically catch it. A worker that can throw should catch the exception and report it through the channel, or use an abstraction that does so.],
  "}, 6};", "}, -1};", "bad 400",
  [The worker sends a failed `expected`. Retrieving it does not throw merely because the result is disengaged. The caller checks the tag before reading the error code.],
  "Next boundary.", [Use one future per independent result. Keep any borrowed inputs alive until all work using them has finished.],
  revisit: ((134, "Worker lifetime"), (96, "Typed failure")))

#lesson(255, "Join two borrowed slices", "async / span", 141,
```cpp
#include <future>
#include <numeric>
#include <print>
#include <span>

using Part = std::span<const int>;
long long sum(Part p) {
    return std::accumulate(
        p.begin(), p.end(), 0LL);
}

int main() {
    int jobs[]{2, 3, 5, 7, 11};
    Part all{jobs};
    auto cut = all.size() / 2;
    auto left = std::async(
        std::launch::async, sum,
        all.first(cut));
    auto right = sum(all.subspan(cut));
    std::println("{} {}", right,
                 left.get() + right);
}
```,
  "23 28",
  [Compute a subtotal in the caller while another task sums the prefix. The total should not depend on where the work was split. Printing the right subtotal too makes the partition visible.],
  "Prove coverage before speed",
  [For five jobs the initial cut is 2. The left interval contains positions 0 and 1. The right interval starts at 2 and ends just past 4. There is neither a gap nor an overlap.],
  ("all.first(cut)", [The task receives a copy of a small read-only span. Copying it does not copy the array. The explicit launch policy requests asynchronous execution rather than deferring the call until `get`.]),
  ("auto right = sum(all.subspan(cut));", [The same boundary starts the second slice. It contributes `5 + 7 + 11`. The caller computes that result before asking for the first one.]),
  ("left.get() + right", [Retrieval waits if needed and adds the remaining 5. The local array is alive throughout the task. Both reductions use a long long seed, and all sums in this example fit.]),
  [The small input makes the ownership and arithmetic easy to check. Starting a thread for five additions is a poor performance trade. In a real workload measure task startup, memory bandwidth and the sequential baseline.],
  "all.size() / 2", "all.size()", "0 28",
  [The left slice takes every job. The right slice starts at the end, so its fold returns the seed zero. The combined total remains 28, testing an empty partition without a special branch.],
  "Changing the reduction.", [Integer addition here is exact. With floating-point samples, a different partition changes grouping and can change the rounded answer even when coverage is correct.],
  revisit: ((25, "Span bounds"), (85, "Fold seed")))

#context if strict {
  assert(counter(page).final().first() == count, message: "Check the size of the appendix.")
}
