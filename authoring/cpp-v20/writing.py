"""New exercises use the same starter, answer and counterexample harness as v18."""
from practice import Exercise


def exercise(n,title,topic,headers,goal,source,probe,cases,edit,hint,why):
    first,body=source.split('«')
    body,last=body.split('»')
    answer=first+body+last
    good,bad=edit
    assert good in body and answer.count(good)==1 and good!=bad
    assert len(cases)==len({call for call,_,_ in cases})==4
    assert {a==b for _,a,b in cases}=={True,False}
    starter=first+'…'+last
    for block in (starter,answer,probe,good,bad):
        assert all(len(line)<=42 for line in block.splitlines()),(n,block)
    return Exercise(n,title,topic,headers,goal,starter,answer,probe,cases,good,bad,hint,why)


def tasks():
    yield exercise(15,'Strip a trailing comment',86,['format','string','string_view'],
        'Keep the part before the first `#`. Remove trailing spaces and tabs from that part. Preserve internal and leading spaces. Return a view of the input.',
        r'''using Text = std::string_view;
Text tag(Text s) {
    «s = s.substr(0, s.find('#'));
    auto end = s.find_last_not_of(" \t");
    if (end == Text::npos) return {};
    return s.substr(0, end + 1);»
}''',
        '''std::string show(Text s) {
    return std::format("[{}]", tag(s));
}''',
        [('show("red  #x")','[red]','[red]'),
         ('show("a b ")','[a b]','[a b]'),
         ('show(" #x")','[]','[]'),
         ('show("a#b#c")','[a]','[a#b]')],
        ("s.find('#')","s.rfind('#')"),
        'As the count in `substr(0, count)`, `npos` means take the whole view. Trim only after cutting off the comment.',
        'A backward search keeps the start of a comment when there is a second marker. With no marker or a single marker the two searches agree.')

    yield exercise(16,'Raise the stock floor',91,['algorithm','format','map','string'],
        'Raise every stored count below the floor to that floor. Keep larger counts. Update the original map without inserting or removing keys.',
        '''using Stock = std::map<char, int>;
void raise(Stock& stock, int floor) {
    «for (auto& [key, count] : stock)
        count = std::max(count, floor);»
}''',
        '''std::string test(int a, int b) {
    Stock s{{'a', a}, {'b', b}};
    raise(s, 3);
    return std::format("{}:{}",
        s.at('a'), s.at('b'));
}''',
        [('test(2, 7)','3:7','2:7'),('test(3, 3)','3:3','3:3'),
         ('test(4, 6)','4:6','4:6'),('test(0, 1)','3:3','0:1')],
        ('auto& [key, count]','auto [key, count]'),
        'Bind to the stored pair. The key is const, but the count can be assigned the larger of the two integers.',
        'Passing the map by reference is only half the job. With a value binding the assignment updates a copy. The tests read through the original map after the call.')

    yield exercise(17,'Construct a bounded level',97,['optional'],
        'Complete the factory. Values from 0 through 10 are valid. Return absence for every other input. Keep the constructor private.',
        '''class Level {
    int n_;
    explicit Level(int n) : n_(n) {}
public:
    int get() const { return n_; }
    static std::optional<Level> make(int);
};
std::optional<Level> Level::make(int n) {
    «if (n < 0 || n > 10)
        return std::nullopt;
    return Level{n};»
}''',
        '''int level(int n) {
    auto v = Level::make(n);
    return v ? v->get() : -1;
}''',
        [('level(-1)','-1','-1'),('level(0)','0','-1'),('level(10)','10','10'),('level(11)','-1','-1')],
        ('n < 0','n <= 0'),
        'Reject values outside the closed interval before invoking the private constructor.',
        'Zero is a valid level. The extra equality excludes it. The test helper uses a negative sentinel only to display an absent result.')

    yield exercise(18,'Copy the positive readings',105,['algorithm','iterator','vector','format','string'],
        'Return all strictly positive readings in input order. Keep duplicates. Leave the input untouched.',
        '''using Data = std::vector<int>;
Data positive(const Data& values) {
    «Data result;
    std::ranges::copy_if(values,
        std::back_inserter(result),
        [](int n) { return n > 0; });
    return result;»
}''',
        '''std::string show(const Data& xs) {
    std::string s{"["};
    for (int n : positive(xs))
        s += std::format("{};", n);
    return s + "]";
}''',
        [('show({})','[]','[]'),('show({-3,0})','[]','[0;]'),
         ('show({3,1,3})','[3;1;3;]','[3;1;3;]'),('show({0,4})','[4;]','[0;4;]')],
        ('n > 0','n >= 0'),
        'Start with an empty destination and use an appending output iterator. The predicate selects each value independently.',
        'The incorrect predicate includes zero. Looking only at a mixed set of nonzero readings would hide the mistake.')

    yield exercise(19,'Read a two-byte tag',111,['istream','optional','sstream','string'],
        'Read exactly two characters, including spaces, without consuming a third. Return absence for short input.',
        '''std::optional<std::string> tag(
        std::istream& in) {
    «char b[2];
    if (!in.read(b, 2))
        return std::nullopt;
    return std::string(b, 2);»
}''',
        '''std::string test(std::string s) {
    std::istringstream in{s};
    auto t = tag(in);
    if (!t) return "short";
    char next;
    return *t + (in.get(next) ? next
                              : '-');
}''',
        [('test("")','short','short'),('test("A")','short','short'),
         ('test("AB")','AB-','AB-'),('test(" XY")',' XY','XY-')],
        ('in.read(b, 2)','(in >> std::ws).read(b, 2)'),
        'Read a fixed count into the array and test the stream before constructing a counted string. The helper appends the next character or a dash.',
        'Skipping leading whitespace changes a fixed-width field. The space belongs to the tag, and the third character should remain in the stream.')
