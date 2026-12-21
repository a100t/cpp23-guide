"""Build the short course. No package or include is required by the exported Typst file."""
import json
from pathlib import Path
import subprocess

from course import lessons, read, root


def q(s):
    return json.dumps(s,ensure_ascii=False)


def lesson(r):
    notes=',\n    '.join(f'({q(code)}, [{why}])' for code,why in r['notes'])
    sample,expected=r['checks'][0]
    before,after=r['demo']
    return f'''#lesson({r['id']}, {q(r['title'])}, {q(r['unit'])}, {q(r['topic'])},
```cpp
{r['code']}
```, {q(before)}, {q(after)},
  ({notes}),
  [{r['rule']}],
  [{r['task']}], {q(sample)}, {q(expected)})'''


def source(rows):
    previous=read(Path('cpp23-v9.typ'))
    shared=previous[previous.index('#let strict'):previous.index('#let total')]
    shared=shared.replace('#fff2c0','#80ecce').replace('#efb24b','#31b196').replace('#9a521e','#09685f')
    shared=shared.replace('solid(k,8,12,(mint,rgb("#2fb9a1"),rgb("#087d78")))',
                          'solid(k,8,12,(honey,rgb("#e88852"),rgb("#ad4527")))')
    tail=read(root/'project.typ')
    for filename in ['stock.hpp','stock.cpp','main.cpp','CMakeLists.txt']:
        language='cmake' if filename.endswith('txt') else 'cpp'
        code=read(root/'stockroom'/filename).rstrip()
        tail=tail.replace('// SOURCE '+filename,'#source(```'+language+'\n'+code+'\n```)')
    return ('// Portable Typst source · 0.15.1 · Ubuntu Sans and Ubuntu Mono\n'
            '#set document(title:"Write modern C++23 · From a blank file",date:none)\n'
            +shared+read(root/'book.typ')+'\n\n'+'\n\n'.join(map(lesson,rows))+'\n\n'+tail.rstrip()+'\n')


def export(rows):
    file=Path('cpp23-v11.typ')
    file.write_text(source(rows),encoding='utf-8',newline='\n')
    subprocess.run(['typst','compile','--diagnostic-format','short',file],check=True)


if __name__=='__main__':
    export(lessons())
