"""Extend the v19 catalogue without changing its input files or topic numbers."""
from dataclasses import dataclass
from pathlib import Path
import sys
import subprocess
from tempfile import TemporaryDirectory

root=Path(__file__).resolve().parent
sys.path.insert(0,str(root.parent/'cpp-v19'))
import lookup
import practice
import writing
from catalogue import add_examples, content, read, separator


# Chapters retain their source numbers. The entry points follow the reader's task.
paths=[
    ('Define types and functions',[
        (1,'Pass arguments and return values'),(2,'Construct and compare values'),
        (17,'Implement a class interface'),(10,'Write generic functions')]),
    ('Manage lifetimes and results',[
        (3,'Borrow or transfer ownership'),(7,'Represent alternative states'),
        (8,'Report and handle failure'),(14,'Combine library operations')]),
    ('Store and transform data',[
        (4,'Store and look up elements'),(13,'Group fields and queue work'),
        (18,'Build and edit sequences'),(5,'Search, order and reduce'),
        (16,'Update, group and rank records')]),
    ('Process text and files',[
        (6,'Borrow text and build views'),(15,'Parse and edit fields'),
        (11,'Read, format and convert'),(19,'Write files and measure time')]),
    ('Run and coordinate work',[
        (9,'Pass and store callbacks'),(12,'Coordinate concurrent work')]),
]


@dataclass
class Change:
    n: int
    before: str
    after: str
    output: str
    why: str
    program: str

    @property
    def filename(self):
        return f'{self.n:02}-edited.cpp'


def changes(guide):
    result=[]
    for line in read(root/'edits.txt').splitlines():
        num,before,after,output,why=line.split(separator)
        row=guide.rows[int(num)-1]
        output=output.replace('\\n','\n')
        assert row.program.count(before)==1 and before!=after and output!=row.answer,num
        assert any(s.strip()==before for s in row.program.splitlines()),num
        assert max(len(before),len(after))<=42,num
        changed=row.program.replace(before,after)
        result.append(Change(row.num,before,after,output,why,changed))
    assert [edit.n for edit in result]==list(range(85,len(guide.rows)+1))
    return result


def extend_lookup(guide,tasks,index):
    for line in read(root/'terms.txt').splitlines():
        num,*terms=line.split(separator)
        assert int(num)==len(index.destinations)+1
        for j,term in enumerate(terms):
            initial=term[0].upper()
            i=next(i for i,(label,_) in enumerate(index.groups) if label[0]<=initial<=label[-1])
            index.groups[i][1].append((term,int(num)))
            if not j:
                index.destinations.append((i,None))
    for _,group in index.groups:
        group.sort(key=lambda pair:pair[0].casefold())
    assert index.terms==len({s.casefold() for _,group in index.groups for s,_ in group})
    assert len(index.destinations)==len(guide.rows)
    index.start=guide.last_page+2+2*len(tasks)


def load():
    guide=lookup.catalogue()
    tasks=lookup.exercises(guide)
    index=lookup.make_index(guide,tasks)
    guide.edition=20
    guide.groups[6]=('Alternative states','Optional values, tagged alternatives and visitors')
    guide.groups.extend([
        ('Text processing','Split, trim, edit, join, parse and handle missing fields'),
        ('Working with collections','Update maps, find extremes, group jobs and rank scores'),
        ('Class interfaces','Factories, operators, lifetimes, interfaces and callbacks'),
        ('Editing sequences','Construct, insert, copy, erase, relink and swap'),
        ('Streams and time','Output, byte counts, clocks and calendar fields'),
    ])
    assert sorted(n for _,chapters in paths for n,_ in chapters)==list(range(1,len(guide.groups)+1))
    for name in ('text.txt','collections.txt','types.txt','sequences.txt','io.txt'):
        add_examples(guide,root/name)
    for source,target in [(32,85),(33,88),(38,90),(62,89),(22,92),(23,91),(27,94),(28,95),(77,96),
                          (9,97),(12,98),(18,99),(11,100),(53,101),(51,102),(19,103),(30,105),
                          (76,107),(63,109),(84,110),(61,111),(64,112),(65,113)]:
        guide.rows[source-1].related=target
    targets={'Modify a string':87,'Select one rank':95,'Flatten a nested sequence':88,
             'Relink existing nodes':107,'Vector middle insertion':104,'Behavior chosen at runtime':101}
    for _,_,cells in guide.tables:
        for i,(n,task,expr,note) in enumerate(cells):
            cells[i]=(targets.get(task,n),task,expr,note)
    head,*items=read(root/'choices.txt').splitlines()
    cells=[]
    for item in items:
        n,task,expr,note=item.split(separator)
        assert len(expr)<=42,expr
        cells.append((int(n),task,expr,note))
    assert len(cells)==10
    guide.tables.append((*head.removeprefix('@@ ').split(separator),cells))
    guide.validate()
    tasks.extend(writing.tasks())
    assert len(tasks)==len(guide.groups)
    assert all(t.number==i==guide.rows[t.topic-1].group+1 for i,t in enumerate(tasks,1))
    extend_lookup(guide,tasks,index)
    return guide,tasks,index,changes(guide)


def verify_creation(program,want):
    # Give each run fresh names; verify bytes and a repeat without touching a reader's files.
    cxx=content.cxx
    with TemporaryDirectory(dir=cxx.out) as directory:
        src=Path(directory)/'save.cpp'
        exe=src.with_suffix('.exe' if cxx.windows else '')
        src.write_text(program+'\n',encoding='utf-8')
        subprocess.run([cxx.g,*cxx.flags,'-Werror',src,'-o',exe,*cxx.libs],check=True,timeout=120)
        first=Path(directory)/'scores-demo.txt'
        second=Path(directory)/'second-demo.txt'
        for run,expected in enumerate((want,'false false')):
            result=subprocess.run([exe],cwd=directory,text=True,capture_output=True,check=True,timeout=10)
            assert (result.stdout.strip(),result.stderr)==(expected,''),result
            assert first.read_text()=='Ada 7\n'
            assert second.exists()==('second-demo.txt' in program)
            if second.exists():
                assert second.read_text()=='Ada 7\n'


def verify(guide,tasks,edits):
    content.compile_all([r for r in guide.rows if r.num!=110])
    content.cxx.run([(f'edit20-{e.n}',e.program,e.output) for e in edits if e.n!=110])
    verify_creation(guide.rows[109].program,guide.rows[109].answer)
    save=next(e for e in edits if e.n==110)
    verify_creation(save.program,save.output)
    print('File example and edit: exclusive creation, contents and repeat runs verified')
    practice.verify(tasks)


if __name__=='__main__':
    guide,tasks,index,edits=load()
    verify(guide,tasks,edits)
