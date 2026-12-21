"""Reviewed examples, executable single-line changes and independent boundary checks."""
from pathlib import Path
import sys
from textwrap import indent

root=Path(__file__).resolve().parent
sys.path.insert(0,str(root.parent/'cpp-v20'))
import edition
import release20
from edition import Change, content, practice, read, separator


def revise(guide):
    changed=set()
    for line in read(root/'review.txt').splitlines():
        n,part,text=line.split(separator)
        assert (n,part) not in changed and part in ('rule','1','2')
        changed.add((n,part))
        row=guide.rows[int(n)-1]
        if part=='rule':
            row.rule=text
        else:
            row.notes[int(part)-1][1]=text
    fixes={
        50:[('#include <span>', '#include <span>\n#include <cstddef>'),
            ('int count_if(std::span<const int> times,\n             auto accept)',
             'using Times = std::span<const int>;\nstd::size_t count_if(Times times,\n                     auto accept)'),
            ('int matches{};', 'std::size_t matches{};'),('int delayed =','auto delayed =')],
        63:[('#include <format>','#include <format>\n#include <string>')],
        113:[('using Time = Clock::time_point;\n',''),('bool expired(Time now, Time limit)',
              'template<class Time>\nbool expired(Time now, Time limit)')],
    }
    for n,edits in fixes.items():
        row=guide.rows[n-1]
        row.marker=f'checked21-{n}'
        for old,new in edits:
            assert row.program.count(old)==1,(n,old)
            row.program=row.program.replace(old,new)
    corrections={
        'Need the first match':'Check against end before reading. A temporary non-borrowed range such as an rvalue vector yields ranges::dangling instead of an iterator.',
        'Select one rank':'Average linear work. Neither side needs to be sorted. Use partial_sort for a sorted prefix.',
        'Vector erasure':'Iterators and references at or after the erased position are invalidated. Use the returned successor without incrementing it first.',
        'Modify a string':'An append can invalidate old handles. A write through an existing character reference does not change the storage.',
        'Find all matching sorted keys':'A half-open subrange. Sorting with the same comparison and projection guarantees the required partitioning for every key.',
        'Small independent value':'A separate int parameter. A copied pointer or view, by contrast, can still refer to the caller’s storage.',
    }
    for _,_,cells in guide.tables:
        for i,(n,name,expr,note) in enumerate(cells):
            if name in corrections:
                cells[i]=(n,name,expr,corrections.pop(name))
    assert not corrections,corrections
    guide.validate()


def contrasts(guide,file):
    for line in read(file).splitlines():
        num,before,after,output,why=line.split(separator)
        row=guide.rows[int(num)-1]
        assert row.program.count(before)==1 and before!=after,num
        assert any(line.strip()==before for line in row.program.splitlines()),num
        assert max(len(before),len(after))<=42,(num,after)
        output=output.replace('\\n','\n')
        assert output!=row.answer,num
        yield Change(row.num,before,after,output,why,row.program.replace(before,after))


def load():
    guide,tasks,index,_=edition.load()
    guide.edition=21
    revise(guide)
    edits=[*contrasts(guide,root/'contrasts.txt'),*contrasts(guide,edition.root/'edits.txt')]
    assert [e.n for e in edits]==sorted({e.n for e in edits})
    return guide,tasks,index,edits


def probes(guide):
    for record in read(root/'probes.txt').strip().removeprefix('@@ ').split('\n@@ '):
        header,body=record.split('\n',1)
        num,want=header.split(separator)
        prefix=guide.rows[int(num)-1].program.split('int main() {')[0]
        code=prefix+'int main() {\n'+indent(body,'    ')+'\n}'
        yield f'boundary21-{num}',code,want.replace('\\n','\n')


def build(guide,tasks,index,edits):
    edition.verify(guide,tasks,edits)
    content.cxx.run(list(probes(guide)))
    render=release20.render
    render.export(guide,release20.book(guide,tasks,index,edits),release20.website(guide,tasks,index,edits))
    practice.package(guide,tasks)
    release20.package(guide,edits)


if __name__=='__main__':
    build(*load())
