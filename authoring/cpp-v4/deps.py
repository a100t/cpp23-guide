from pathlib import Path
import json,subprocess as sp,urllib.request as req,concurrent.futures as cf,hashlib,zipfile,os
root=Path(__file__).parent
def fetch(url,path,sha):
    if not path.exists():path.write_bytes(req.urlopen(url,timeout=60).read())
    assert hashlib.sha256(path.read_bytes()).hexdigest()==sha
def install(name):
    if name in ('pymupdf','cmake'):
        obj=json.load(req.urlopen('https://pypi.org/pypi/'+name+'/json'))
        pack=next(x for x in obj['urls'] if 'manylinux' in x['filename'] and 'x86_64' in x['filename'] and ('abi3' in x['filename'] or 'py3' in x['filename']))
        p=root/pack['filename']
        fetch(pack['url'],p,pack['digests']['sha256'])
        zipfile.ZipFile(p).extractall(root)
        if name=='cmake':
            (root/'cmake/data/bin/cmake').chmod(0o755)
    else:
        info=sp.check_output(['apt-cache','show',name],text=True).split('\n\n')[0]
        fields=dict(line.split(': ',1) for line in info.splitlines() if ': ' in line)
        p=root/(name+'.deb')
        fetch('https://archive.ubuntu.com/ubuntu/'+fields['Filename'],p,fields['SHA256'])
        sp.run(['dpkg-deb','-x',p,root/'gcc'],check=True)
    return name
with cf.ThreadPoolExecutor(6) as pool:
    for p in pool.map(install,['pymupdf','cmake','gcc-14-x86-64-linux-gnu','g++-14-x86-64-linux-gnu','cpp-14-x86-64-linux-gnu','libgcc-14-dev','libstdc++-14-dev']):print(p)
