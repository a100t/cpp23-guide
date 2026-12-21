from cxx import *
def load(*, verify=True):
    fixes={}
    for block in (root/'repairs.txt').read_text(encoding='utf-8').strip().split('\n\n'):
        header,msg,old,new,outcome,note=block.splitlines()
        p,title=header.split(' ',1);p=int(p)
        if verify:
            assert msg in diag(p),(p,msg)
        code,expected,bad,_=v4[p]
        old=old.replace('\\n','\n');new=new.replace('\\n','\n')
        assert bad.count(old)==1,(p,old,bad)
        fixed=bad.replace(old,new)
        assert fixed!=code
        for x in (old,new):
            assert max(map(len,x.splitlines()))<=42,(p,x)
        fixes[p]=(title,msg,old,new,expected if outcome=='=' else outcome.replace('\\n','\n'),note,fixed)
    assert set(fixes)=={p for p,data in v4.items() if data[3].startswith('!')}
    return fixes
if __name__=='__main__':
    run([(f'fix{p}',code,'' if ans.startswith('~') else ans) for p,(_,_,_,_,ans,note,code) in load().items()])
