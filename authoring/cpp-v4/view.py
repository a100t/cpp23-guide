from pathlib import Path
import pymupdf as pdf,sys
d=Path(__file__).parent
doc=pdf.open('cpp23-v4.pdf' if 'f' in sys.argv else d/'draft.pdf')
for item in sys.argv[1:]:
    if item=='f':continue
    page=doc[int(item)-1]
    page.get_pixmap(matrix=pdf.Matrix(1.32,1.32)).save(str(d/('p'+item+'.png')))
