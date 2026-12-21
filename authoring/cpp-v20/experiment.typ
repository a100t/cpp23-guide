  for (number,before,after,output,why) in edits.filter(e=>e.first()==n) {
    rule()
    v(10pt)
    grid(columns:(1fr,auto),caps("Change one line",col:col),digits("Replace ↓",col:muted))
    v(7pt)
    codebox(before,light:true,i:i)
    v(6pt)
    caps("With",col:col)
    v(6pt)
    codebox(after)
    v(4pt)
    result(output,tag:"Now")
    v(8pt)
    why
    v(15pt)
  }
