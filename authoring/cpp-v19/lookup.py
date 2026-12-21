"""Navigation built on anchors in the verified source, with no renumbering of v18."""
from dataclasses import dataclass
from html import escape as h
from pathlib import Path
import sys

root=Path(__file__).resolve().parent
sys.path.insert(0,str(root.parent/'cpp-v18'))
import release18
from practice import read, separator, exercises
from release18 import render


def catalogue():
    guide=release18.catalogue()
    guide.edition=19
    # Spell out the terms a reader arrives with, even where the idiom uses shorthand.
    explanations={
        (1,0): 'Parentheses select the count-and-value constructor: three elements, each 7. Braces prefer the viable `std::initializer_list` constructor and store just 3 and 7.',
        (4,1): 'Here `name` is a sink parameter: the function keeps its value. Passing the lvalue `draft` copies it into the parameter. Move assignment then transfers the contents to the member.',
        (17,1): '`weak_ptr::lock` returns a `shared_ptr`. The first call keeps the panel alive through the branch. After reset the panel is gone, so the next lock returns an empty handle.',
        (37,0): 'This condition means `flag.has_value()`. Passing false constructs an engaged optional containing false. Only the call with `std::nullopt` takes the else branch.',
        (56,1): 'Class template argument deduction (CTAD) selects `std::array<int, 3>`. Calling last deduces T and N from the array. `static_assert` rejects zero length at instantiation.',
    }
    for (n,i),text in explanations.items():
        guide.rows[n-1].notes[i][1]=text
    guide.rows[44].rule=('For 3 the first call to `half` fails, so both `and_then` and `transform` skip their callbacks. '
                         'To act on failure, use `transform_error` to translate the error or `or_else` to return another expected with the same success type.')
    return guide


@dataclass
class Index:
    signs: list
    groups: list
    destinations: list
    start: int

    @property
    def words(self):
        return self.start+len(self.signs)

    @property
    def size(self):
        return len(self.signs)+len(self.groups)

    @property
    def terms(self):
        return sum(len(entries) for _,entries in self.groups)


def make_index(guide,tasks):
    signs=[]
    for section in read(root/'signs.txt').strip().removeprefix('@@ ').split('\n@@ '):
        header,*records=section.splitlines()
        title,tag=header.split(separator)
        group=[]
        for line in records:
            n,expr,note=line.split(separator)
            n=int(n)
            assert 1<=n<=len(guide.rows) and 0<len(expr)<=42 and expr in guide.rows[n-1].program,(n,expr)
            group.append((n,expr,note))
        assert len(group)==6
        signs.append((title,tag,group))
    first={}
    words=[]
    for line in read(root/'terms.txt').splitlines():
        n,*terms=line.split(separator)
        n=int(n)
        assert n not in first and 1<=n<=len(guide.rows)
        first[n]=terms[0]
        words.extend((term,n) for term in terms)
    words.sort(key=lambda item:item[0].casefold())
    assert len(words)==len({word.casefold() for word,_ in words})==192
    assert len(first)==len(guide.rows)
    groups=[]
    positions={}
    # Keep whole initial letters together so a term always has one obvious tab.
    for low,high in [('a','c'),('d','f'),('g','l'),('m','p'),('q','s'),('t','z')]:
        section=[(term,n) for term,n in words if low<=term[0].casefold()<=high]
        name=low.upper()+'–'+high.upper()
        for word,n in section:
            if word==first[n]:
                positions[n]=len(groups)
        groups.append((name,section))
    assert [entry for _,section in groups for entry in section]==words
    destinations=[]
    for row in guide.rows:
        match=next((i for i,(_,_,entries) in enumerate(signs) if any(n==row.num for n,_,_ in entries)),None)
        destinations.append((positions[row.num],match))
    return Index(signs,groups,destinations,guide.last_page+2+2*len(tasks))


def book(guide,tasks,index):
    groups=[]
    for title,tag,records in index.signs:
        entries=',\n    '.join(f'({num}, {render.encode(code)}, [{why}])' for num,code,why in records)
        groups.append(f'  ({render.encode(title)}, {render.encode(tag)}, (\n    {entries})),')
    data=('#let syntax-groups = (\n'+'\n'.join(groups)+'\n)\n'
          +'#let word-groups = (\n'+'\n'.join('  '+render.encode(group)+',' for group in index.groups)+'\n)\n'
          +'#let destinations = '+render.encode([(i,j if j is not None else 0) for i,j in index.destinations])+'\n')
    return render.transform(release18.book(guide,tasks),[
        ('#let total=answers-page+practice.len() - 1',data+'''#let signs-page=answers-page+practice.len()
#let words-page=signs-page+syntax-groups.len()
#let total=words-page+word-groups.len() - 1'''),
        ('#chip(practice-page,"Write · one exercise per chapter")','''#chip(practice-page,"Write · one exercise per chapter")
#v(6pt)
#grid(columns:(1fr,1fr),gutter:6pt,chip(signs-page,"Decode syntax",i:1),chip(words-page,"A–Z lookup",i:2))'''),
        ('  chip(practice-page+1+group(n)', '''  let (word-page,sign-page)=destinations.at(n - 1)
  grid(columns:(1fr,1fr),gutter:6pt,chip(words-page+word-page,"A–Z",i:i),chip(signs-page+sign-page,"Syntax",i:i))
  v(6pt)
  chip(practice-page+1+group(n)'''),
        ('#context assert(counter(page).final().first()==total)',read(root/'lookup.typ')+'\n#context assert(counter(page).final().first()==total)'),
    ])


def website(guide,tasks,index):
    directory=[]
    decoder=[]
    for i,(title,tag,records) in enumerate(index.signs):
        cards=''.join(f'<a href="{render.link(n)}"><pre class="listing">{render.cpp(expr)}</pre><p>{render.prose(note)}</p><b>{h(guide.rows[n-1].title)} ↗</b></a>' for n,expr,note in records)
        decoder.append(f'<section class="decoder unit{i%4}" id="sign{i}"><h2>{h(title)}</h2><div class="examples">{cards}</div></section>')
    for i,(title,words) in enumerate(index.groups):
        terms=''.join(f'<a href="{render.link(n)}"><span>{h(word)}</span><small>{n:02}</small></a>' for word,n in words)
        directory.append(f'<section class="entry-list unit{i%4}" id="words{i}"><h2>{h(title)}</h2><div class="all-terms">{terms}</div></section>')
    shortcuts=''.join(f'<a href="#words{i}">{h(title)}</a>' for i,(title,_) in enumerate(index.groups))
    tags=''.join(f'<a href="#sign{i}">{h(tag)}</a>' for i,(_,tag,_) in enumerate(index.signs))
    extra=f'''<div id="lookup" tabindex="-1"><small>{index.terms} terms · all {len(guide.rows)} topics</small><h1>A–Z lookup</h1>
    <div class="shortcuts">{shortcuts}<a href="#symbols">Decode symbols ↗</a></div><div class="grid">{''.join(directory)}</div></div>
    <div id="symbols" tabindex="-1"><small>{sum(len(g) for _,_,g in index.signs)} expressions</small><h1>Read the punctuation</h1>
    <div class="shortcuts">{tags}<a href="#lookup">A–Z lookup ↗</a></div><div class="grid">{''.join(decoder)}</div></div>'''
    text=render.transform(release18.website(guide,tasks),[
        ('</style>',read(root/'lookup.css')+'</style>'),
        ('<a href="#choose">Choose</a>','<a href="#lookup">A–Z</a><a href="#choose">Choose</a>'),
        ('<h1>Modern C++23</h1>', f'<h1>Modern C++23</h1><div class="quick-index unit0"><a class="lookup-index" href="#lookup">{index.terms} terms →</a><a class="code-key" href="#symbols">Decode syntax →</a></div>'),
        ('<div id="all"',extra+'\n<div id="all"'),
    ])
    first,*articles=text.split('<article class="topic ')
    assert len(articles)==len(guide.rows)
    result=[first]
    for fragment,(word,sign) in zip(articles,index.destinations,strict=True):
        dest='#symbols' if sign is None else f'#sign{sign}'
        links=f'<div class="lookup-pair"><a class="lookup-index" href="#words{word}">A–Z lookup ↗</a><a class="code-key" href="{dest}">Decode syntax ↗</a></div>'
        result.append('<article class="topic '+fragment.replace('<a class="exercise-link"',links+'\n    <a class="exercise-link"'))
    return ''.join(result)


if __name__=='__main__':
    guide=catalogue()
    tasks=exercises(guide)
    index=make_index(guide,tasks)
    release18.export(guide,tasks,book(guide,tasks,index),website(guide,tasks,index))
