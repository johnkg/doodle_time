"""Extract guide coordinates from existing, unchanged coloring sheets.
Run from the project root with numpy and opencv-python-headless.
"""
import json
from pathlib import Path

import cv2
import numpy as np

root = Path("assets/coloring")
bounds = json.loads((root / "bounds.json").read_text())
names = list(json.loads((root / "regions.json").read_text()))
plans = {line.split('|')[0]: line.split('|')[1:] for line in
         Path("tool/lesson_plans.txt").read_text().splitlines() if line}


construction = {name: (text, coords.split()) for name,coords,text in
                (line.split('|') for line in Path("tool/construction.txt").read_text().splitlines())}


def skeleton(ink):
    # Zhang-Suen thinning preserves junctions while reducing ink to centerlines.
    a = np.pad(ink, 1)
    while True:
        before = a.sum()
        for phase in range(2):
            n, ne, e, se, s, sw, w, nw = ring = [
                a[1+dy:a.shape[0]-1+dy, 1+dx:a.shape[1]-1+dx]
                for dy, dx in ((-1,0),(-1,1),(0,1),(1,1),(1,0),(1,-1),(0,-1),(-1,-1))]
            count = sum(ring)
            crossings = sum((1-p)*q for p,q in zip(ring,ring[1:]+ring[:1]))
            keep = (n*e*w + n*s*w) if phase else (n*e*s + e*s*w)
            a[1:-1,1:-1][(count>=2)&(count<=6)&(crossings==1)&(keep==0)] = 0
        if before == a.sum():
            return a[1:-1,1:-1]


def strokes(ink):
    pixels = set(zip(*np.where(skeleton(ink).T)))
    edges = {p:set() for p in pixels}
    for x,y in pixels:
        for dx,dy in ((1,0),(0,1),(1,1),(1,-1)):
            q = x+dx,y+dy
            if q not in pixels or (dx*dy and ((x+dx,y) in pixels or (x,y+dy) in pixels)):
                continue
            edges[x,y].add(q)
            edges[q].add((x,y))
    # Prefer a straight continuation through a crossing.
    for start in sorted(pixels,key=lambda p:(len(edges[p]),p[1],p[0])):
        while edges[start]:
            line = [start]
            p = start
            while edges[p]:
                x,y = p
                a,b = line[-min(5,len(line))]
                def alignment(q):
                    dx,dy = q[0]-x,q[1]-y
                    return ((x-a)*dx+(y-b)*dy)/(dx*dx+dy*dy)**.5
                q = max(sorted(edges[p]),key=alignment)
                edges[p].remove(q)
                edges[q].remove(p)
                line.append(q)
                p = q
            if len(line) >= 4:
                yield np.array(line,dtype=np.int32)


def lesson(index,name,image):
    x,y = index%3*418,index//3%3*418
    l,t,r,b,side = bounds.get(name,[x,y,x+418,y+418,418])
    scale = 100/side
    margin = np.array([(side-r+l)//2,(side-b+t)//2])
    ink = (image[t:b,l:r]<183).astype(np.uint8)
    widths = cv2.distanceTransform(ink,cv2.DIST_L2,5)
    paths = sorted(strokes(ink),key=len,reverse=True)
    plan = [s.split(' ',2) for s in plans[name]]
    anchors = np.array([[int(x),int(y)] for x,y,_ in plan])
    groups = [[] for _ in range(7)]
    def add(i,line):
        if len(line)<2: return
        weight = float(np.mean(widths[line[:,1],line[:,0]]))
        points = cv2.approxPolyDP(line,.85,False).reshape(-1,2)
        if len(points)<2: return
        coords = np.rint((points+margin)*scale*10).astype(int)
        groups[i].append([round(np.clip((weight*2-.65)*scale*10, 2,15)),*coords.flatten().tolist()])
    # Establish the longest contours, then work in local areas. Break a long
    # stroke at a change of area only after it has run a comfortable distance.
    for line in paths:
        zones = np.argmin(np.sum(((line[:,None,:]+margin)*scale-anchors)**2,axis=2),axis=1)
        start=0
        for k in range(15,len(line)-8):
            if k-start>=15 and zones[k]!=zones[start] and zones[k+6]!=zones[start]:
                add(1+zones[(start+k)//2],line[start:k+1])
                start=k
        add(1+zones[(start+len(line))//2],line[start:])
    # Solid pinpoints such as pupils can collapse to a single skeleton pixel.
    # Record the centers of thick marks that are wider than the usual outline.
    peaks = (widths >= 3.7) & (widths == cv2.dilate(widths,np.ones((7,7),np.uint8)))
    for y,x in zip(*np.where(peaks)):
        center = (np.array([x,y])+margin)*scale
        zone = int(np.argmin(np.sum((anchors-center)**2,axis=1)))
        px,py = np.rint(center*10).astype(int).tolist()
        groups[1+zone].append([round(float(widths[y,x])*scale*19),px,py,px+1,py])
    text, shape = construction[name]
    groups[0] = shape
    assert len(plan)==6 and all(groups), (name,list(map(len,groups)))
    # Each stroke carries width and x/y coordinates in tenths of a guide unit.
    return [[label,group] for label,group in zip(
        [text]+[p[2] for p in plan],groups)]


if __name__ == '__main__':
    result={}
    for i,name in enumerate(names):
        if i%9==0:
            sheet=cv2.imread(str(root/f'{i//9+1}.png'),cv2.IMREAD_GRAYSCALE)
        if name!='Sea turtle':
            result[name]=lesson(i,name,sheet)
    (root/'lessons.json').write_text(json.dumps(result,separators=(',',':'))+'\n')
