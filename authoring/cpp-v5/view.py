from cxx import *
import pymupdf as pdf
d=pdf.open('cpp23-v5.pdf' if 'f' in sys.argv else root/'draft.pdf')
for v in sys.argv[1:]:
    if v=='f':continue
    pg=d[int(v)-1]
    pg.get_pixmap(matrix=pdf.Matrix(1.28,1.28)).save(str(root/('p'+v+'.png')))
