import records
import audit21

if __name__=='__main__':
    data=records.load()
    with records.layout():
        audit21.verify(data)
