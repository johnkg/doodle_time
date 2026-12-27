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
    'Tiger cub','Squirrel','Stag','Flamingo','Toucan','Bear','Koala','Dragonfly','Kingfisher',
    'Daffodil','Water lily','Orchid','Magnolia','Poppy','Cactus pot','Cherries','Lemon','Pine cone',
    'Beach parasol','Forest cabin','City skyline','Stone bridge','Windmill','Cliff falls','Palm island','Snow village','Fuji garden',
    'Side braid','Spectacles','High bun','Curls','Sun hat','Ball cap','Short bob','Profile','Wavy hair',
    'Camera','Teapot','Guitar','Tall ship','Biplane','Bicycle','Violin','Hiking boot','Lantern',

]

def regions(gray, name, origin):
    # A little clearance bridges breaks in contours and ignores faint hatching.
    radius = 2
    cutoff = {'Fox': 210, 'Octopus': 202, 'Giraffe': 192, 'Dog': 184, 'Bunny': 204, 'Red panda': 190, 'Maple leaf': 148}.get(name,160)
    ink = (gray < cutoff).astype('uint8')
    blocked = cv2.dilate(ink, cv2.getStructuringElement(cv2.MORPH_ELLIPSE,(2*radius+1,)*2))
    # Close open ends in the hit map only. Coordinates are local to a tile.
    seams = {
        'Tulip': [[(171,445),(217,445)]],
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
    # Extend cropped shoulders, open collars and braids to the bottom of
    # the hit map. This keeps the face, shirt and background separate.
    hems = {
        'Side braid': [(14,382),(112,400),(210,399),(227,399),(290,399),(351,397),(395,389)],
        'Spectacles': [(12,344),(158,372),(194,395),(251,398),(402,350)],
        'High bun': [(66,401),(180,400),(262,400),(295,400),(367,400)],
        'Curls': [(16,361),(102,368),(203,406),(297,369),(394,362)],
        'Sun hat': [(8,393),(187,404),(234,407),(268,405),(409,398)],
        'Ball cap': [(16,350),(215,406),(232,405),(403,358)],
        'Short bob': [(14,393),(105,396),(193,400),(224,403),(304,396),(393,392)],
        'Profile': [(18,359),(145,400),(221,403),(391,348)],
        'Wavy hair': [(12,397),(105,405),(188,402),(233,404),(269,404),(389,398)],
    }
    for x,y in hems.get(name,[]):
        x+=18
        y+=18
        # Snap to real ink rather than leaving a one-pixel leak.
        ys,xs=np.where(ink[max(0,y-20):y+12,x-14:x+15])
        if len(xs):
            k=np.argmin((xs-14)**2+(ys-20)**2)
            xx,yy=int(xs[k])+x-14,int(ys[k])+y-20
            cv2.line(blocked,(xx,yy),(xx,len(blocked)),1,4)
    for line in seams.get(name,[]):
        cv2.polylines(blocked,[np.array(line)],False,1,4)
    # Carry the open horizons across the white margins in the tap map.
    # These coordinates are on the original sheet. Nothing is drawn here.
    edges = {
        'Ocean sunset': [[(-60,224),(19,224)],[(390,230),(460,230)], [(-60,336),(25,332)]],
        'Peaks': [[(360,278),(449,278)],[(810,258),(870,258)],[(389,308),(440,305)],[(478,141),(488,133)],[(801,165),(875,165)]],
        'Lighthouse': [[(790,244),(850,244)],[(1031,244),(1061,237),(1134,232),(1210,242),(1310,240)],[(1226,260),(1310,260)]],
        'Palm beach': [[(-60,672),(23,672)],[(391,672),(476,672)],[(375,794),(467,793)]],
        'Waterfall': [[(362,641),(430,627)],[(802,550),(888,550)],[(360,687),(438,686)],[(800,748),(880,748)]],
        'Country road': [[(785,672),(851,667)],[(1232,565),(1310,564)],[(1233,671),(1310,671)],[(1015,802),(1019,874)],[(1199,803),(1218,875)]],
        'Moonlit lake': [[(-70,1096),(25,1097)],[(394,1095),(460,1095)],[(111,1014),(137,1012)],[(386,981),(460,981)]],
        'Desert sunset': [[(368,1052),(436,1049)],[(800,1056),(884,1056)],[(365,1100),(442,1100)],[(804,1096),(881,1096)]],
        'Evening sail': [[(770,1087),(855,1087)],[(1228,1087),(1310,1087)]],
    }
    edges.update({
        'Beach parasol': [[(-25,249),(17,249)],[(394,249),(438,249)],[(-25,284),(16,284)],[(391,363),(438,369)]],
        'City skyline': [[(810,290),(863,290)],[(1221,277),(1280,277)]],
        'Cliff falls': [[(805,737),(870,737)],[(1226,743),(1290,743)]],
        'Palm island': [[(395,1145),(438,1145)],[(-25,1190),(18,1186)]],
    })
    for line in edges.get(name, []):
        cv2.polylines(blocked,[np.array(line)-origin],False,1,5)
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
    "Pineapple": (430, 415, 820, 834), "Hummingbird": (820, 420, 1254, 835),
    "Crab": (0, 830, 413, 1254), "Eagle": (413, 835, 839, 1254),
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
        if sheet >= 7:
            boxes[name]=(x,y,right,bottom)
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
