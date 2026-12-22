"""Extend the task catalogue and its two-way navigation without editing old snapshots."""
from contextlib import contextmanager
from pathlib import Path
import sys

root=Path(__file__).resolve().parent
sys.path.insert(0,str(root.parent/'cpp-v21'))
import checked
from checked import edition, read, separator
import writing


def task():
    return writing.exercise(20,'Keep the existing prices',120,['map','format','string'],
        'Move new keys from incoming to live. Preserve existing prices. Leave only conflicting entries in incoming. The helper prints the tea price, live size and remaining input size.',
        '''using Prices = std::map<char, int>;
void update(Prices& live,
            Prices& incoming) {
    «live.merge(incoming);»
}''',
        '''std::string run(Prices incoming) {
    Prices live{{'t', 4}};
    update(live, incoming);
    return std::format("{}:{}:{}",
        live.at('t'), live.size(),
        incoming.size());
}''',
        [('run({})','4:1:0','4:1:0'),("run({{'t',7}})",'4:1:1','4:1:1'),
         ("run({{'m',2}})",'4:2:0','4:2:1'),("run({{'t',7},{'m',2}})",'4:2:1','4:2:2')],
        ('live.merge(incoming);','live.insert(incoming.begin(),\n                incoming.end());'),
        'The operation must update both containers. Use the associative container operation that transfers nodes while retaining rejected keys in the source.',
        'Range insertion copies the missing entries without removing them from incoming. With only an existing key that difference is invisible. An entry for milk reveals it.')


def extend(guide,tasks,index,folder):
    first=len(index.destinations)+1
    terms={}
    for line in read(folder/'terms.txt').splitlines():
        num,*aliases=line.split(separator)
        n=int(num)
        assert n not in terms
        for word in aliases:
            i=next(i for i,(label,_) in enumerate(index.groups) if label[0]<=word[0].upper()<=label[-1])
            index.groups[i][1].append((word,n))
            terms.setdefault(n,i)
    assert sorted(terms)==list(range(first,len(guide.rows)+1))
    for _,entries in index.groups:
        entries.sort(key=lambda x:x[0].casefold())
    assert len({s.casefold() for _,entries in index.groups for s,_ in entries})==index.terms
    decoder=folder/'decoder.txt'
    if decoder.exists():
        for group in read(decoder).strip().removeprefix('@@ ').split('\n@@ '):
            header,*rows=group.splitlines()
            entries=[]
            for line in rows:
                n,code,note=line.split(separator)
                assert code in guide.rows[int(n)-1].program and 0<len(code)<=42,code
                entries.append((int(n),code,note))
            assert len(entries)==6
            index.signs.append((*header.split(separator),entries))
    index.destinations.extend((terms[n],None) for n in sorted(terms))
    for i,(_,_,entries) in enumerate(index.signs):
        for n,_,_ in entries:
            where,sign=index.destinations[n-1]
            if sign is None:
                index.destinations[n-1]=(where,i)
    index.start=guide.last_page+2+2*len(tasks)


def load():
    guide,tasks,index,edits=checked.load()
    guide.edition=22
    guide.groups.append(('Keys and records','Project, order, deduplicate and update records'))
    edition.add_examples(guide,root/'records.txt')
    for source,target in [(14,115),(27,116),(91,117),(79,118),(23,120),(92,119)]:
        guide.rows[source-1].related=target
    guide.validate()
    tasks.append(task())
    extend(guide,tasks,index,root)
    edits.extend(checked.contrasts(guide,root/'edits.txt'))
    return guide,tasks,index,edits


@contextmanager
def layout():
    # The inherited renderer and audit consume the same list of routes.
    group=edition.paths[2][1]
    group.append((20,'Query and edit records'))
    try:
        yield
    finally:
        group.pop()


if __name__=='__main__':
    data=load()
    with layout():
        checked.build(*data)
