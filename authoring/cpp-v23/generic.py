"""Concrete generic interfaces with executable type, call and lifetime checks."""
from contextlib import contextmanager
from os import environ
from pathlib import Path
import subprocess
import sys

root=Path(__file__).resolve().parent
sys.path.insert(0,str(root.parent/'cpp-v22'))
import records
from records import checked, edition, read, writing
from checked import release20, content, practice


def task():
    return writing.exercise(21,'Borrow a fixed-size suffix',124,['span','optional','cstddef'],
        'Return the final N elements without copying them. Preserve the element type and return absence for a short buffer. A zero-length suffix is valid.',
        '''template<std::size_t N, class T>
auto suffix(std::span<T> s)
    -> std::optional<std::span<T, N>> {
    «if (s.size() < N) return std::nullopt;
    return s.template last<N>();»
}''',
        '''template<std::size_t N>
int probe() {
    int a[]{4, 5, 6};
    auto r = suffix<N>(std::span<int>{a});
    if (!r) return -1;
    if constexpr (N > 0) {
        r->front() = 9;
        return a[0] * 10 + a[1];
    }
    return 0;
}''',
        [('probe<0>()','0','0'),('probe<2>()','49','95'),('probe<3>()','95','95'),('probe<4>()','-1','-1')],
        ('s.template last<N>()','s.template first<N>()'),
        'Check the dynamic length before requesting the subview. The compile-time count is part of the returned span’s type.',
        'Both views cover the same elements when the request fills the buffer. With N equal to two, changing the first suffix element writes to the second array slot. The helper encodes the first two slots as decimal digits.')


def load():
    guide,tasks,index,edits=records.load()
    guide.edition=23
    guide.groups.append(('Generic interfaces','Type parameters, constraints, member templates and folds'))
    edition.add_examples(guide,root/'generic.txt')
    for src,target in [(56,121),(99,122),(50,123),(20,124),(55,125),(58,126)]:
        guide.rows[src-1].related=target
    for _,_,cells in guide.tables:
        for i,(n,name,expr,note) in enumerate(cells):
            if name=='Dependent nested type':
                cells[i]=(122,name,'typename C::value_type',note)
            if name=='Dependent member template':
                cells[i]=(124,name,'data.template first<N>()',note)
    guide.validate()
    tasks.append(task())
    records.extend(guide,tasks,index,root)
    edits.extend(checked.contrasts(guide,root/'edits.txt'))
    return guide,tasks,index,edits


@contextmanager
def layout():
    with records.layout():
        group=edition.paths[0][1]
        group.append((21,'Read a template signature'))
        try:
            yield
        finally:
            group.pop()


def diagnostics(guide):
    for line in read(root/'rejections.txt').splitlines():
        num,original,bad,repair,message,note=line.split(edition.separator)
        n=int(num)
        source=guide.rows[n-1].program
        assert source.count(original)==1 and original in [s.strip() for s in source.splitlines()],(n,original)
        assert max(map(len,(bad,repair)))<=42 and bad!=repair,n
        yield n,original,bad,repair,message,note


def check_diagnostics(guide):
    # The repair must compile in exactly the same context as the rejected line.
    cxx=content.cxx
    for n,original,bad,repair,message,_ in diagnostics(guide):
        for replacement in (bad,repair):
            source=guide.rows[n-1].program.replace(original,replacement)
            proc=subprocess.run([cxx.g,*cxx.flags,'-x','c++','-fsyntax-only','-'],
                input=source,text=True,encoding='utf-8',capture_output=True,timeout=90,
                env={**environ,'LC_ALL':'C'})
            if replacement==bad:
                assert proc.returncode!=0 and 'error:' in proc.stderr and message in proc.stderr,(n,proc.stderr[:1200])
            else:
                assert proc.returncode==0 and not proc.stderr,(n,proc.stderr[:1200])
    print('Generic interfaces: six expected compiler errors and six accepted repairs')


def book(guide,tasks,index,edits):
    text=release20.book(guide,tasks,index,edits)
    encode=release20.render.encode
    examples=',\n'.join(f'  ({n},{encode(bad)},{encode(repair)},[{why}])'
                          for n,_,bad,repair,_,why in diagnostics(guide))
    return release20.render.transform(text,[
        ('if half==0 {"Values to templates"} else {"I/O and applied idioms"}',
         '"Examples "+pad(1+6*split*half)+"–"+pad(calc.min(topics.len(),6*split*(half+1)))'),
        ('#for row in topics {','#let failures = (\n'+examples+'\n)\n#for row in topics {'),
        ('  let (word-page,sign-page)=','''  for (_,bad,repair,why) in failures.filter(e=>e.first()==n) {
    rule()
    v(10pt)
    caps("Rejected",col:tones.last())
    v(6pt)
    codebox(bad,light:true,i:3)
    v(7pt)
    caps("Accepted",col:teal)
    v(6pt)
    codebox(repair,light:true)
    v(8pt)
    why
    v(14pt)
  }
  let (word-page,sign-page)='''),
    ])


def website(guide,tasks,index,edits):
    html=release20.website(guide,tasks,index,edits)
    css=read(edition.root/'experiment.css')
    html=release20.render.transform(html,[(css,css.replace('.experiment',':is(.experiment,.diagnostic)'))])
    parts=html.split('<article class="topic ')
    render=release20.render
    for n,_,bad,repair,_,why in diagnostics(guide):
        marker='<details class="practice">'
        pair=f'''<section class="diagnostic"><h2>Why is this rejected?</h2>
        <small>Rejected</small><pre class="listing">{render.cpp(bad)}</pre>
        <details><summary>Show the correction</summary><small>Accepted</small>
        <pre class="listing">{render.cpp(repair)}</pre><p>{render.prose(why)}</p></details></section>'''
        parts[n]=parts[n].replace(marker,pair+marker)
    return '<article class="topic '.join(parts)


def extra_checks(guide,tasks):
    # Instantiate with a proxy range, a move-only type, and read-only storage.
    blocks=[(122,'memory','''
std::vector<bool> flags{true};
auto v = take(flags);
std::vector<std::unique_ptr<int>> jobs;
jobs.push_back(std::make_unique<int>(7));
auto owned = take(jobs);
std::println("{} {} {} {}", v.value(), flags.empty(), **owned, !take(jobs));''', 'true true 7 true'),
            (124,'type_traits','''
const int raw[]{1,2,3};
std::span<const int> s{raw};
auto pair = prefix<2>(s);
static_assert(std::is_same_v<decltype(pair), std::optional<std::span<const int,2>>>);
std::println("{} {} {}", pair->data()==s.data(), prefix<0>(s)->empty(), !prefix<4>(s));''','true true true'),
            (126,'type_traits','''
static_assert(positive() && !positive(-1) && !positive(0u));
static_assert(positive(1,2L,3u));
std::println("{}", positive(false));''','false')]
    for n,header,body,result in blocks:
        prefix=guide.rows[n-1].program.split('int main() {')[0]
        code=f'#include <{header}>\n'+prefix+'int main() {'+body+'\n}'
        yield f'generic23-{n}',code,result
    solution=tasks[20].solution
    code='''#include <optional>
#include <span>
#include <cstddef>
#include <print>
#include <type_traits>
'''+solution+'''
int main() {
    const int raw[]{1,2,3};
    auto tail = suffix<2>(std::span<const int>{raw});
    static_assert(std::is_same_v<decltype(tail),std::optional<std::span<const int,2>>>);
    std::println("{}",tail.value().data()==raw+1);
}'''
    yield 'generic23-suffix',code,'true'


def build(guide,tasks,index,edits):
    assert sorted(ch for _,area in edition.paths for ch,_ in area)==list(range(1,len(guide.groups)+1))
    assert len(tasks)==len(guide.groups) and all(t.number==i==guide.rows[t.topic-1].group+1 for i,t in enumerate(tasks,1))
    edition.verify(guide,tasks,edits)
    content.cxx.run([*checked.probes(guide),*extra_checks(guide,tasks)])
    check_diagnostics(guide)
    release20.render.export(guide,book(guide,tasks,index,edits),website(guide,tasks,index,edits))
    practice.package(guide,tasks)
    release20.package(guide,edits)


if __name__=='__main__':
    data=load()
    with layout():
        build(*data)
