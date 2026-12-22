"""Class operations, including direct experiments with the generated special members."""
from contextlib import contextmanager
from pathlib import Path
import sys

root=Path(__file__).resolve().parent
sys.path.insert(0,str(root.parent/'cpp-v24'))
import depth
from depth import generic,writing


chapters=[
    (0,24,'Construct, copy and assign','Class operations','Delegation, subobject order and generated operations','construction.txt'),
    (0,25,'Select a member function','Member calls','Receivers, conversions, overloads and virtual calls','interfaces.txt'),
]


def tasks():
    yield writing.exercise(24,'Replace a job ticket',144,['memory','utility','string','format'],
        'Move the ticket from src to dst, replacing any previous ticket. Leave src empty. The jobs are distinct. The helper uses zero for an empty slot and prints destination then source.',
        '''struct Job { std::unique_ptr<int> id; };
void replace(Job& dst, Job& src) {
    «dst = std::move(src);»
}''',
        '''std::string run(int a, int b) {
    Job dst, src;
    if (a)
        dst.id = std::make_unique<int>(a);
    if (b)
        src.id = std::make_unique<int>(b);
    replace(dst, src);
    return std::format("{}:{}",
        dst.id ? *dst.id : 0,
        src.id ? *src.id : 0);
}''',
        [('run(0,7)','7:0','7:0'),('run(3,7)','7:0','7:3'),('run(3,0)','0:0','0:3'),('run(0,0)','0:0','0:0')],
        ('dst = std::move(src);','dst.id.swap(src.id);'),
        'The generated move assignment already delegates to the owning member. A separate reset is unnecessary.',
        'Swapping preserves the old ticket in the source. Both versions agree when the destination starts empty. A populated destination exposes the ownership difference.')
    yield writing.exercise(25,'Expose a counter by reference',146,['type_traits'],
        'Write one C++23 accessor for named counters. Return a writable int reference for a mutable counter and a const int reference for a const counter. Reject temporary receivers.',
        '''struct Counter {
    int value{};
    «auto& get(this auto& self) {
        return self.value;
    }
    void get(this const Counter&&)
        = delete;»
};''',
        '''int run(int n) {
    Counter c{2};
    auto&& target = c.get();
    target += n;
    return c.value;
}
bool exact() {
    const Counter c{};
    return std::is_same_v<
        decltype(c.get()), const int&>;
}''',
        [('run(0)','2','2'),('run(3)','5','2'),('run(-1)','1','2'),('exact()','true','false')],
        ('auto& get','auto get'),
        'Preserve the reference in the return type. A deleted overload taking a const rvalue receiver prevents a borrow from a temporary, including a const temporary.',
        'Plain auto returns a copy. The helper binds that temporary to a local rvalue reference, so the addition is valid but changes only the copy. The final case also checks read-only access at the type level.')


def load():
    data=depth.extend(depth.load(),root,25,chapters,tasks(),[
        (9,139),(7,140),(13,141),(11,142),(15,143),(100,144),
        (18,145),(134,146),(37,147),(5,148),(101,149),(53,150)])
    guide=data[0]
    for _,_,cells in guide.tables:
        for i,(n,name,expr,note) in enumerate(cells):
            if name=='Import a hidden overload':
                cells[i]=(148,name,'using Sink::write;',note)
            elif name=='Refer to the current object':
                cells[i]=(138,name,expr,note)
    return data


@contextmanager
def layout():
    with depth.layout(),depth.add_routes(chapters):
        yield


def check_access(task):
    program='''#include <type_traits>
#include <print>
#include <utility>
'''+task.solution+'''
template<class T> concept CanRead = requires(T&& obj) {
    std::forward<T>(obj).get();
};
static_assert(CanRead<Counter&> && CanRead<const Counter&>);
static_assert(!CanRead<Counter> && !CanRead<const Counter>);
static_assert(std::is_same_v<decltype(std::declval<Counter&>().get()), int&>);
int main() {
    Counter c{3};
    auto& alias = c.get();
    ++alias;
    std::println("{}", std::as_const(c).get());
}'''
    generic.content.cxx.run([('counter25',program,'4')])


if __name__=='__main__':
    data=load()
    with layout():
        depth.check_forms(data[0],depth.root)
        depth.check_forms(data[0],root)
        check_access(data[1][-1])
        generic.build(*data)
