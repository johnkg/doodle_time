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
    'Whale','Strawberry','Kite','Bee','Shell','Dinosaur','Jellyfish','Tulip','Snail',
    'Red panda','Hibiscus','Sea turtle','Horse','Pineapple','Hummingbird','Crab','Eagle','Maple leaf',
    'Ocean sunset','Peaks','Lighthouse','Palm beach','Waterfall','Country road',
    'Moonlit lake','Desert sunset','Evening sail',
]

def regions(gray, name, origin):
    # A little clearance bridges breaks in contours and ignores faint hatching.
    radius = 2
    cutoff = {'Fox': 210, 'Octopus': 202, 'Giraffe': 192, 'Dog': 184, 'Bunny': 204, 'Snail': 100, 'Shell': 110, 'Red panda': 205, 'Maple leaf': 114}.get(name,160)
    ink = (gray < cutoff).astype('uint8')
    if name == "Bee":
        # Keep the head selectable despite the dense texture around the eye.
        ink[168:238, 294:342] = gray[168:238, 294:342] < 100
    blocked = cv2.dilate(ink, cv2.getStructuringElement(cv2.MORPH_ELLIPSE,(2*radius+1,)*2))
    # Close open ends in the hit map only. Coordinates are local to a tile.
    seams = {
        'Tulip': [[(174,448),(215,448)]],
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
    # Join the tiny scales and feathers inside each contour into one
    # tappable area. These inset polygons are in source sheet coordinates.
    groups = {
        'Sea turtle': [
            [(891,75),(933,47),(989,32),(1032,37),(1067,58),(1073,76),(1026,78),(979,74)],
            [(1151,150),(1194,160),(1222,190),(1242,227),(1241,275),(1226,330),(1206,351),(1198,322),(1192,246),(1176,196),(1152,187)],
            [(832,322),(862,278),(896,253),(906,282),(882,306)],
            [(910,405),(909,359),(937,311),(1004,312),(977,361),(942,399),(920,408)],
            [(1117,77),(1152,45),(1192,22),(1217,25),(1226,42),(1198,73),(1170,93),(1151,124)],
        ],
        'Hummingbird': [
            [(1061,584),(1080,551),(1100,535),(1130,533),(1153,541),(1128,555),(1102,594),(1100,613)],
        ],
    }
    for polygon in groups.get(name, []):
        local = np.array(polygon)-origin
        cv2.fillPoly(blocked, [local], 0)
        cv2.polylines(blocked, [local], True, 1, 5)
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

# Individual crop boxes keep the tips of tails and petals inside each tile.
# Pad the tap map to a square without stretching the original art.
boxes = {
    'Ocean sunset': (0,0,419,420), 'Peaks': (419,0,829,420),
    'Lighthouse': (829,0,1254,421), 'Palm beach': (0,420,415,839),
    'Waterfall': (415,420,827,839), 'Country road': (827,421,1254,839),
    'Moonlit lake': (0,839,415,1254), 'Desert sunset': (415,839,827,1254),
    'Evening sail': (827,839,1254,1254),
    "Red panda": (0, 0, 422, 436), "Hibiscus": (422, 0, 816, 415),
    "Sea turtle": (816, 0, 1254, 420), "Horse": (0, 436, 430, 830),
    "Pineapple": (430, 415, 820, 836), "Hummingbird": (820, 420, 1254, 835),
    "Crab": (0, 830, 413, 1254), "Eagle": (413, 836, 839, 1254),
    "Maple leaf": (839, 835, 1254, 1254),
    'Whale': (0, 0, 422, 420), 'Strawberry': (422, 0, 820, 420),
    'Kite': (822, 0, 1254, 430), 'Bee': (0, 420, 416, 814),
    'Shell': (416, 420, 814, 814), 'Dinosaur': (814, 430, 1254, 814),
    'Jellyfish': (0, 814, 396, 1254), 'Tulip': (396, 814, 792, 1254),
    'Snail': (792, 814, 1254, 1254),
}
bounds={}
output={}
assert len(names) % 9 == 0 and len(set(names)) == len(names)
for sheet in range(len(names) // 9):
    image=cv2.imread(str(folder/f'{sheet+1}.png'),cv2.IMREAD_GRAYSCALE)
    assert image.shape==(1254,1254)
    for tile in range(9):
        x,y=tile%3*418,tile//3*418
        name=names[9*sheet+tile]
        x,y,right,bottom = boxes.get(name,(x,y,x+418,y+418))
        crop = image[y:bottom,x:right]
        height,width = crop.shape
        size = max(width,height) + (36 if name in boxes else 0)
        top,left = (size-height)//2,(size-width)//2
        gray = np.full((size,size),255,dtype=np.uint8)
        gray[top:top+height,left:left+width] = crop
        if name in boxes:
            bounds[name] = [x,y,right,bottom,size]
        output[name]=regions(gray,name,(x-left,y-top))
(folder/'regions.json').write_text(json.dumps(output,separators=(',',':')))
(folder/'bounds.json').write_text(json.dumps(bounds,indent=2)+'\n')
