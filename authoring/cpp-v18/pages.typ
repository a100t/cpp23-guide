#let practice-table(tests, answer:false) = {
  let cells(a,b,c) = grid(columns:(1fr,if answer {66pt} else {75pt},if answer {63pt} else {0pt}),column-gutter:3pt,align:horizon,
    a,align(end,b),if answer {align(end,c)})
  cells(caps("Call"),caps("Expected"),caps("Near miss"))
  v(5pt)
  for (expr,want,got) in tests {
    block(width:100%,above:0pt,below:0pt,inset:(y:8pt),stroke:(top:.6pt+hair),{
      cells(digits(expr,size:11.9pt),digits(want,size:11.9pt,col:teal),
        digits(got,size:11.9pt,col:if want==got {muted} else {tones.last()}))
    })
  }
}
#start(practice-page,"Write C++","14 exercises","Write the missing code")
Each starter contains the test harness. Replace the `#error` line in `work.cpp` with your implementation. A passing run returns zero without printing. The numbered folders in the ZIP match this list.
#v(14pt)
#for (i,task) in practice.enumerate() {
  let tone=tones.at(calc.rem(i,4))
  let lesson=task.at(1)
  go(practice-page+1+i,block(width:100%,inset:(y:7pt),above:0pt,below:0pt,stroke:(top:.6pt+hair),{
    grid(columns:(23pt,1fr,26pt),align:horizon,digits(pad(i+1),col:tone),text(size:13.4pt,weight:720,task.first()),
      align(end,digits(str(practice-page+1+i),col:tone)))
    v(4pt)
    text(size:12.1pt,fill:muted,groups.at(i).first()+"  /  "+topics.at(lesson - 1).at(2))
  }))
}
#v(10pt)
#chip(practice-page+1,"Start writing",i:0)
#v(6pt)
#chip(answers-page,"Solutions & near misses",i:2)
#for (i,task) in practice.enumerate() {
  let (title,lesson,headers,goal,starter,solution,probe,tests,good,bad,hint,why)=task
  let col=tones.at(calc.rem(i,4))
  let p=practice-page+1+i
  start(p,"Write  /  "+pad(i+1),"work.cpp",title,col:col)
  goal
  v(9pt)
  text(font:mono,size:11.7pt,fill:muted,headers)
  v(8pt)
  codebox(starter)
  if probe!="" {
    v(12pt)
    caps("How the tests call it",col:col)
    v(7pt)
    codebox(probe,light:true,i:calc.rem(i,4))
  }
  v(16pt)
  practice-table(tests)
  v(10pt)
  chip(answers-page+i,"Check my answer",i:calc.rem(i,4))
  v(6pt)
  chip(lesson+3,topics.at(lesson - 1).at(1))
  v(10pt)
  grid(columns:(1fr,auto),go(practice-page,digits("All exercises",col:teal)),
    go(if i==practice.len() - 1 {answers-page} else {p+1}, digits(if i==practice.len() - 1 {"Solutions →"} else {"Next task →"},col:teal)))
}
#for (i,task) in practice.enumerate() {
  let (title,lesson,headers,goal,starter,solution,probe,tests,good,bad,hint,why)=task
  let col=tones.at(calc.rem(i,4))
  start(answers-page+i,"Solution  /  "+pad(i+1),"answer.cpp",title,col:col)
  codebox(solution)
  v(10pt)
  hint
  v(14pt)
  caps("Replace",col:teal)
  v(6pt)
  codebox(good,light:true)
  v(8pt)
  caps("With this near miss",col:tones.last())
  v(8pt)
  codebox(bad,light:true,i:3)
  v(14pt)
  practice-table(tests,answer:true)
  v(8pt)
  why
  v(15pt)
  chip(practice-page+1+i,"Return to the exercise",i:calc.rem(i,4))
  v(6pt)
  if i < practice.len() - 1 {
    chip(practice-page+2+i,"Try the next problem")
  } else {
    chip(practice-page,"All exercises")
  }
}
