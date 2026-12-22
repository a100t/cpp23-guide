import depth
import audit23

if __name__=='__main__':
    data=depth.load()
    with depth.layout():
        audit23.verify(data)
