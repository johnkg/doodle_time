"""Build tap polygons for the coloring sheets. Run from the project root with
Python 3, numpy and opencv-python-headless. Never changes the original artwork.
"""
import json
from pathlib import Path

import cv2
import numpy as np

folder = Path('assets/coloring')
names = [
    'House','Fish','Flower','Rocket','Car','Butterfly','Rainbow','Cat','Boat',
    'Snowman','Ice cream','Turtle','Pear','Fox','Sun','Moon','Tree','Mushroom',
    'Apple','Train','Robot','Bird','Octopus','Penguin','Bunny','Dog','Giraffe',
    'Lion','Dolphin','Balloon','Elephant','Owl','Cake','Castle','Seahorse','Rose',
]

def regions(gray, name):
    # A little clearance bridges breaks in contours and ignores faint hatching.
    radius = 2
    cutoff = {'Fox': 210, 'Octopus': 202, 'Giraffe': 192, 'Dog': 184, 'Bunny': 204}.get(name,160)
    ink = (gray < cutoff).astype('uint8')
    blocked = cv2.dilate(ink, cv2.getStructuringElement(cv2.MORPH_ELLIPSE,(2*radius+1,)*2))
    # Close open ends in the hit map only. Coordinates are local to a tile.
    seams = {
        'Tree': [[(72,378),(196,384),(322,378)]],
        'Fish': [[(178,171),(174,199),(179,219)]],
        'Giraffe': [[(196,390),(350,390)]],
        'Sun': [[(14,270),(14,325),(268,353),(399,315),(399,269)]],
        'Flower': [[(201,396),(217,396)]],
        'Rocket': [[(120,394),(215,397),(310,392)]],
        'Octopus': [[(153,167),(194,194),(232,194),(267,167)]],
        'Fox': [[(50,177),(103,205),(145,220),(174,271)],
                [(360,177),(313,205),(274,220),(246,271)]],
    }
    for line in seams.get(name,[]):
        cv2.polylines(blocked,[np.array(line)],False,1,4)
    n, labels, stats, _ = cv2.connectedComponentsWithStats(1-blocked, connectivity=4)
    ids = [i for i in range(1,n) if stats[i,4]>=215]
    # Extend each tappable area back to the pencil line. Ignore tiny flecks.
    seeds = np.isin(labels,ids).astype('uint8')
    _, owner = cv2.distanceTransformWithLabels(1-seeds,cv2.DIST_L2,5,labelType=cv2.DIST_LABEL_CCOMP)
    result = []
    for i in range(1,owner.max()+1):
        area = (owner==i).astype('uint8')
        paths,_=cv2.findContours(area,cv2.RETR_LIST,cv2.CHAIN_APPROX_SIMPLE)
        outlines=[]
        for path in paths:
            pts=cv2.approxPolyDP(path,0.85,True)
            if len(pts)>=3:
                outlines.append(pts.flatten().tolist())
        result.append(outlines)
    counts=np.bincount(owner.flatten())[1:]
    print(name,len(result),counts[0],min(counts),owner[209,209])
    return result

output={}
assert len(names) % 9 == 0 and len(set(names)) == len(names)
for sheet in range(len(names) // 9):
    image=cv2.imread(str(folder/f'{sheet+1}.png'),cv2.IMREAD_GRAYSCALE)
    assert image.shape==(1254,1254)
    for tile in range(9):
        x,y=tile%3*418,tile//3*418
        name=names[9*sheet+tile]
        output[name]=regions(image[y:y+418,x:x+418],name)
(folder/'regions.json').write_text(json.dumps(output,separators=(',',':')))
