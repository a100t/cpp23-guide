from pathlib import Path
import json
import subprocess
import content
from content import read,root,chapters


def encode(v):
    if isinstance(v,(tuple,list)):
        return '('+', '.join(encode(x) for x in v)+')'
    return json.dumps(v,ensure_ascii=False)


def source(rows,boards):
    base=read(Path('cpp23-v12.typ'))
    theme=base[base.index('#let ink ='):base.index('#let sheets =')]
    data=['#let topics = (']
    for r in rows:
        headers,decls,body=r.fields
        head=', '.join(encode(x) for x in [r.num,r.title,r.term,headers.replace('\n','  '),decls,body,r.answer])
        notes=',\n    '.join(f'({encode(piece)}, [{why}])' for piece,why in r.notes)
        data.append(f'  ({head},\n    ({notes}),\n    [{r.rule}], {r.related}),')
    data.extend([')', '#let groups = '+encode(chapters), '#let boards = ('])
    for b in boards:
        data.append('  '+encode(b)+',')
    data.append(')')
    return ('// C++23 · Modern idioms · Typst 0.15.1 · Ubuntu Sans + Ubuntu Mono\n'
            '#set document(title:"Modern C++23 · Edition 16",date:none)\n'+theme+'\n'.join(data)+'\n'+read(root/'field.typ')).rstrip()+'\n'


def export(rows,boards):
    path=Path('cpp23-v16.typ')
    path.write_text(source(rows,boards),encoding='utf-8',newline='\n')
    subprocess.run(['typst','compile','--diagnostic-format','short',path],check=True)


if __name__=='__main__':
    export(content.topics(),content.tables())
