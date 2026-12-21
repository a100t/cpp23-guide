"""Assemble the two views from the same short, compiler-checked syntax records."""
import json
from pathlib import Path
import subprocess
import sys

import syntax
from syntax import read, root


def literal(x):
    if isinstance(x,(tuple,list)):
        return '(' + ', '.join(map(literal,x)) + ')'
    return json.dumps(x,ensure_ascii=False)


def source(data):
    palette=read(Path('cpp23-v9.typ'))
    palette=palette[palette.index('#let ink ='):palette.index('#let code-size')]
    entries=[]
    for s in data:
        headers='   '.join('<'+name+'>' for name in s.headers)
        cards=[(c.code,c.gloss) for c in s.cards]
        entries.append('  '+literal((s.n+2,s.title,s.symbol,headers,s.context,cards,s.end))+',')
    return ('// C++23 Syntax · standalone Typst 0.15.1 · Ubuntu Sans and Ubuntu Mono\n'
            '#set document(title:"C++23 · Syntax · Edition 12",date:none)\n'
            +palette+read(root/'reference.typ').replace('  // ENTRIES','\n'.join(entries))).rstrip()+'\n'


if __name__=='__main__':
    data=syntax.sheets()
    path=Path('cpp23-v12.typ')
    path.write_text(source(data),encoding='utf-8',newline='\n')
    subprocess.run(['typst','compile','--diagnostic-format','short',path],check=True)
    if '--final' in sys.argv:
        import atlas
        syntax.check(data)
        syntax.bundle(data)
        atlas.export(data)
