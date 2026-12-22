"""Extend the field guide by chapter. The built snapshots remain self-contained."""
from contextlib import contextmanager
from os import environ
from pathlib import Path
import subprocess
import sys

root=Path(__file__).resolve().parent
sys.path.insert(0,str(root.parent/'cpp-v23'))
import generic
from generic import checked, edition, records, writing, read


def tasks():
    yield writing.exercise(22,'Read a bit before setting it',132,['vector','cstddef'],
        'Set the selected bit and return its previous value. An out-of-range index returns false and leaves the vector untouched. The helper shows the return value and both final bits.',
        '''using Flags = std::vector<bool>;
bool mark(Flags& bits, std::size_t i) {
    «if (i >= bits.size()) return false;
    bool old = bits[i];
    bits[i] = true;
    return old;»
}''',
        '''int run(std::size_t i) {
    Flags bits{false, true};
    bool old = mark(bits, i);
    return 100 * old + 10 * bits[0]
         + bits[1];
}''',
        [('run(0)','11','111'),('run(1)','101','101'),('run(2)','1','1'),('run(9)','1','1')],
        ('bool old = bits[i];','auto old = bits[i];'),
        'Make the conversion to bool before writing. In the helper, the hundreds digit is the returned value. The tens and units digits show the two stored bits.',
        'A saved proxy observes the new bit when converted at return. Setting an already true bit hides the mistake. The initially false first bit distinguishes a snapshot from a proxy.')
    yield writing.exercise(23,'Keep a name for later',138,['string','string_view'],
        'Return a callback that produces an owned copy of the original name on each call. The caller may change or destroy the source string before invoking it.',
        '''auto remember(std::string_view name) {
    «return [s = std::string{name}] {
        return std::string{s};
    };»
}''',
        '''std::string run(std::string s, char c) {
    auto read = remember(s);
    if (!s.empty()) s.front() = c;
    return "[" + read() + "]";
}''',
        [('run("Ada",\'I\')','[Ada]','[Ida]'),('run("Bo",\'B\')','[Bo]','[Bo]'),
         ('run("",\'X\')','[]','[]'),('run("a",\'b\')','[a]','[b]')],
        ('[s = std::string{name}]','[s = name]'),
        'Copy the characters when building the callback. The returned string on each call is independent of the stored snapshot.',
        'The edit copies only a view. The helper keeps the source alive and changes one character in place, exposing the error safely. After destruction, reading the dangling view would be invalid.')


chapters=[
    (0,22,'Trace types and references','Deduction and references','Const, arrays, value categories and proxies','deduction.txt'),
    (1,23,'Keep borrowed data alive','Owners and borrows','Temporaries, getters, borrowed ranges and closures','lifetimes.txt'),
]


def extend(data,folder,version,groups,exercises,connections):
    guide,problems,index,edits=data
    guide.edition=version
    first=len(guide.rows)+1
    for _,number,_,name,summary,source in groups:
        assert number==len(guide.groups)+1
        guide.groups.append((name,summary))
        edition.add_examples(guide,folder/source)
        assert len(guide.rows)==6*number
    for src,dest in connections:
        guide.rows[src-1].related=dest
    choices=folder/'choices.txt'
    if choices.exists():
        for block in read(choices).strip().removeprefix('@@ ').split('\n@@ '):
            head,*rows=block.splitlines()
            cells=[]
            for line in rows:
                n,task,code,note=line.split(edition.separator)
                assert 0<len(code)<=42,(n,code)
                cells.append((int(n),task,code,note))
            assert len(cells)==10
            guide.tables.append((*head.split(edition.separator),cells))
    guide.validate()
    problems.extend(exercises)
    assert len(problems)==len(guide.groups)
    records.extend(guide,problems,index,folder)
    extra=list(checked.contrasts(guide,folder/'edits.txt'))
    assert [e.n for e in extra]==list(range(first,len(guide.rows)+1))
    edits.extend(extra)
    return data


def load():
    return extend(generic.load(),root,24,chapters,tasks(),[
        (2,127),(1,128),(31,129),(99,130),(15,131),(122,132),
        (13,133),(18,134),(35,135),(26,136),(34,137),(49,138)])


@contextmanager
def add_routes(groups):
    for area,n,title,*_ in groups:
        edition.paths[area][1].append((n,title))
    try:
        yield
    finally:
        for area,*_ in reversed(groups):
            edition.paths[area][1].pop()


@contextmanager
def layout():
    with generic.layout(),add_routes(chapters):
        yield


def check_forms(guide,folder):
    # Check individual claims in the same translation units as the printed programs.
    cxx=edition.content.cxx
    count=0
    for line in read(folder/'forms.txt').splitlines():
        n,original,replacement,expect=line.split(edition.separator)
        source=guide.rows[int(n)-1].program
        assert source.count(original)==1,(n,original)
        result=subprocess.run([cxx.g,*cxx.flags,'-x','c++','-fsyntax-only','-'],
            input=source.replace(original,replacement),text=True,encoding='utf-8',
            env={**environ,'LC_ALL':'C'},capture_output=True,timeout=90)
        if expect=='ok':
            assert result.returncode==0 and not result.stderr,(n,result.stderr[:900])
        else:
            assert result.returncode and 'error:' in result.stderr and expect in result.stderr,(n,result.stderr[:900])
        count+=1
    print(f'{count} additional type and overload checks passed')


if __name__=='__main__':
    data=load()
    with layout():
        check_forms(data[0],root)
        generic.build(*data)
