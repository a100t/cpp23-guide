#top(34,"Build Stockroom","01 / 05","Plan the behavior")
#source(```text
add pen 5
add book 2
sell pen 3
sell book 8
show pen
list
```,connected:true)
#io("Output","refused\n2\nbook 2\npen 2")
#v(10pt)
Write a terminal program that remembers stock across commands. Input is whitespace-separated. Names are one word, commands are known and counts fit `int`. Read until EOF. Print no prompts.
#section("First make it observable",0)
#excerpt("add pen 5",[Store a positive count. Repeated adds accumulate. Reject nonpositive values and signed overflow. A successful change prints nothing.],0)
#v(10pt)
#excerpt("show pen",[Print the quantity or `missing`. A sold-out product still exists. Look up without creating a new record.],1)
#section("Then add two operations",2)
#excerpt("sell pen 3",[Require a positive count and sufficient stock. Every rejected update prints `refused` and leaves the table unchanged.],2)
#v(10pt)
#excerpt("list",[Print every product and its count, one pair per line in name order. An empty store prints nothing.],3)
#v(14pt)
In `work/stockroom/` the header is supplied. Implement the two source files before reading the answer pages. Try `add` and `show` first. Then `sell`. Then `list`.
#v(12pt)
#tile(38,"Build and check your version","38",0)

#top(35,"Build Stockroom","02 / 05","Design the interface")
// SOURCE stock.hpp
#v(10pt)
This header is a promise to other files. The class owns the table. A caller can name the operations, but cannot change the table directly.
#v(12pt)
#excerpt("#pragma once",[A widely supported directive that prevents repeated inclusion in one translation unit. A traditional include guard serves the same purpose.],0)
#v(10pt)
#excerpt("namespace shop",[Group project names together. Outside the namespace, spell the type `shop::Stock`. This is the same lookup syntax as `std::string`.],1)
#v(10pt)
#excerpt("void list(std::ostream& out) const;",[A declaration ends in a semicolon. The final const makes the stock read-only through this member. The output stream must stay writable.],2)
#v(12pt)
Use `<iosfwd>` for the stream declaration here. The file that actually writes through the stream includes `<ostream>`.

#top(36,"Stockroom answer","03 / 05","Implement the rules")
// SOURCE stock.cpp
#v(10pt)
Write definitions outside the class as `Stock::add` and `Stock::sell`. Match the header, including parameter types and any trailing const. Include your own header first to catch missing dependencies.
#v(12pt)
#excerpt("auto& current = units_[name];",[Only add may create a key. Check for a positive count first. A new key starts at zero, so its first positive int always fits.],0)
#v(10pt)
#excerpt("if (count > limit - current)",[Current stock is nonnegative. Subtract it from the maximum first to find the available room. Adding first could cause signed overflow.],1)
#v(10pt)
#excerpt("it->second -= count;",[This statement is the sale. All rejection paths must finish before it runs. The key remains present even when its value reaches zero.],2)

#top(37,"Stockroom answer","04 / 05","Connect the commands")
// SOURCE main.cpp
#v(10pt)
The command loop handles text. The Stock class handles business rules. That split lets a different interface reuse the same operations.
#v(12pt)
#excerpt("shop::Stock stock;",[Construct the store once, outside the loop. Moving this line inside would forget every update before the next command.],0)
#v(10pt)
#excerpt("if (command == \"list\")",[Dispatch in order of required input. List needs no more values. Show needs a name. Add and sell need both a name and count.],1)
#v(10pt)
#excerpt("if (!ok) std::cout << \"refused\\n\";",[Both updates return a decision. Report refusal in one place rather than making the model print to a specific output device.],2)

#top(38,"Build Stockroom","05 / 05","Compile and extend")
#source(```sh
g++ -std=c++23 -Wall -Wextra \
    main.cpp stock.cpp -o stockroom
./stockroom < demo.txt
```)
#v(10pt)
Run these from `work/stockroom`. Each `.cpp` is compiled separately. The linker needs both. The header is included by each source file. For PowerShell use `Get-Content demo.txt | .\stockroom.exe` for the run.
#section("From the kit root",0)
#source(```sh
python check.py project
```)
#v(8pt)
The checker runs 12 command sequences. Start by fixing the first failed case. Verify a failed sale leaves the old count intact and never inserts an unknown key.
#section("The same build with CMake",1)
// SOURCE CMakeLists.txt
#v(8pt)
From `work/stockroom`, run `cmake -S . -B build -G Ninja`, then `cmake --build build`. The executable target names its source files and requests C++23. This alternative needs CMake 3.20+ and Ninja.
#section("Your next independent feature",2)
#source(```text
add pen 5
add book 2
low 3
```,connected:true)
#io("Output","book 2")
#v(10pt)
Design `low n` to report items with fewer than n units. Keep the old list behavior. Choose the method’s parameters, declare it, define it and call it from the command loop. Test equality and an empty store.

#top(39,"Quick reference","Syntax","Read the punctuation")
#for (token,why,p) in (
  ("std::vector<int> ids;","A name in a namespace, specialized for integers.",13),
  ("int n{};","A zero-initialized integer. Use = to assign a new value.",5),
  ("const auto& item","Deduce the type and borrow without writing.",12),
  ("T* p = &value;","Store the address. *p accesses the object.",22),
  ("p->name","Use a member through a pointer or pointer-like object.",22),
  ("bool ready() const;","Read-only member function declaration.",20),
  ("[limit](int n) { return n > limit; }","Capture now, call later.",17),
  ("a && b","Logical AND. Skip b if a is false.",8),
  ("T&& value","An rvalue reference for a fixed T. A deduced T in a function template can also accept lvalues.",25),
  ("condition ? yes : no","Evaluate just the selected expression.",8),
  (".size() / .empty()","Ask a container for its count or whether it has no elements.",14),
  ("return {};","Initialize the declared result type. Its meaning depends on that type.",23),
) {
  go(p,block(width:100%,above:0pt,below:0pt,stroke:(top:.55pt+hair),inset:(y:8pt),[
    #digits(token,col:teal,size:12.7pt)#h(1fr)#digits(pad(p),col:muted)
    #v(4pt)#text(size:12.7pt,why)]))
}

#top(40,"Read existing code","Then and now","Work backwards")
Start with the operation you recognize. Check whether the old spelling has the same ownership, lifetime and conversion rules before rewriting it.
#for (old,new,why,p) in (
  ("typedef std::string Name;","using Name = std::string;","Two ways to name the same type. Neither creates a distinct type.",16),
  ("Tab* p = NULL;","Tab* p = nullptr;","A typed null pointer literal avoids accidental integer overloads.",22),
  ("Job* p = new Job{7};","auto p = std::make_unique<Job>(7);","Look for the matching delete and all transfers before changing an ownership contract. A borrowed pointer needs no delete.",25),
  ("const int* data, std::size_t n","std::span<const int> data","Borrow a contiguous sequence. Check whether the old count measured bytes or elements.",24),
  ("std::sort(v.begin(), v.end());","std::ranges::sort(v);","The iterator pair describes a half-open range. The second form uses the whole container.",18),
  ("v.erase(std::remove_if(\n    v.begin(), v.end(), bad), v.end());","std::erase_if(v, bad);","Remove matching elements from a vector. The call to remove_if alone would leave the size unchanged.",27),
  ("Base* p = &derived;","Base& ref = derived;","Both can preserve virtual dispatch. Only the pointer can be null or reassigned to a different object.",26),
) {
  block(width:100%,above:14pt,below:0pt,{
    block(width:100%,above:0pt,below:0pt,fill:nightbg,inset:9pt,radius:6pt,{
      show raw.where(block:true): set text(size:12.4pt,font:mono,fill:ivory,ligatures:false)
      raw(old,block:true,lang:"cpp")
      v(6pt)
      text(size:12.4pt,font:mono,fill:mint,ligatures:false,new)
    })
    v(7pt)
    go(p,[#text(size:12.9pt,why) #digits("↗ "+pad(p),col:teal)])
  })
}
#v(15pt)
#tile(34,"Build Stockroom from memory","34",1)
#context assert(counter(page).final().first()==total)
