"""Field guide data, with the first 72 topic numbers kept stable for incoming links."""
from dataclasses import dataclass
from pathlib import Path
import sys

root = Path(__file__).resolve().parent
parent = root.parent / 'cpp-v16'
sys.path.insert(0, str(parent))
import content
from content import read, separator, Topic
from idioms import Example


@dataclass
class Guide:
    edition: int
    rows: list
    groups: list
    tables: list
    recall: list

    @property
    def first_table(self):
        return len(self.rows)+4

    @property
    def last_page(self):
        return self.first_table+len(self.tables)-1

    @property
    def split(self):
        return (len(self.groups)+1)//2

    def validate(self):
        assert len(self.groups)*6==len(self.rows)==len(self.recall)
        assert len({r.filename for r in self.rows})==len(self.rows)
        for i,(row, (a,token,b,_)) in enumerate(zip(self.rows,self.recall,strict=True),1):
            assert row.num==i and row.related!=i and 1<=row.related<=len(self.rows),i
            assert all(piece in row.program and len(piece)<=42 for piece,_ in row.notes),i
            assert a+token+b in row.program and len(a+token+b)<=42,(i,a+token+b)
            for piece in row.fields[1:]:
                assert all(len(line)<=42 for line in piece.splitlines()),(i,piece)
        assert all(1<=cell[0]<=len(self.rows) for _,_,cells in self.tables for cell in cells)


def add_examples(guide, path):
    for entry in read(path).strip().removeprefix('@@ ').split('\n@@ '):
        header,body=entry.split('\n',1)
        num,title,term,related,deps=header.split(separator)
        n=int(num)
        code,rest=body.split('\n==\n')
        output,note1,note2,rule,drill=rest.splitlines()
        headers=['print',*deps.split(',')]
        example=Example(n,title,headers,code,output,'','','','','')
        notes=[s.split(separator) for s in (note1,note2)]
        guide.rows.append(Topic(n,'extra'+num,title,term,int(related),notes,rule,example.program(),
                                output.replace('\\n','\n'),f'field{guide.edition}-{n}'))
        marked,hint=drill.split(separator)
        left,part=marked.split('«')
        token,right=part.split('»')
        guide.recall.append((left,token,right,hint))


def catalogue():
    import guide16
    base=content.topics()
    guide=Guide(17,base,content.chapters+[
        ('Records & queues','Tuples, arrays, type erasure, queues, hashing'),
        ('Compose operations','Unique keys, batches, invocation, recovery, paths'),
    ],content.tables(),guide16.drills(base))
    add_examples(guide,root/'extra.txt')
    # Route the lookup directly to the worked example rather than just the chapter.
    targets={'Several positional fields':73,'A type chosen outside the list':75,
             'Fixed extent, owns values':74,'Both ends are active':76,'First in, first out':76,
             'Repeatedly remove the best':77,'Hashed lookup':78,'Remove consecutive duplicates':79,
             'Generate a bounded sequence':80,'Batches or rolling windows':80,'Select a data member':81,
             'Produce a common result':82,'Several variants at once':82}
    for _,_,cells in guide.tables:
        for i,(n,name,expr,note) in enumerate(cells):
            cells[i]=(targets.get(name,n),name,expr,note)
    # Continue through the sum types without sending readers back through the index.
    for n,related in [(42,82),(45,83),(46,84),(24,78),(6,73),(56,74),(20,74),
                      (25,79),(36,80),(54,81),(76,77),(82,75),(75,53)]:
        guide.rows[n-1].related=related
    guide.validate()
    return guide


if __name__=='__main__':
    content.compile_all(catalogue().rows)
