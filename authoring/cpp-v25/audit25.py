import classes
import audit23

if __name__=='__main__':
    data=classes.load()
    with classes.layout():
        audit23.verify(data)
