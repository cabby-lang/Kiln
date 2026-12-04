#!/usr/bin/env python3
# tests/turned-rig.py: makes tests/turned-rig.glb (numpy), for import-test.cby.
# root, bones turned at rest, inverse bind matrices, keyed turns and a move
import json, struct, numpy as np, math
def q(axis, deg):
    a=math.radians(deg)/2; s=math.sin(a); x,y,z=axis
    return [x*s,y*s,z*s,math.cos(a)]
def qm(qq):
    x,y,z,w=qq
    return np.array([[1-2*(y*y+z*z),2*(x*y-z*w),2*(x*z+y*w)],[2*(x*y+z*w),1-2*(x*x+z*z),2*(y*z-x*w)],[2*(x*z-y*w),2*(y*z+x*w),1-2*(x*x+y*y)]])
nodes=[
 {"name":"Z_UP","matrix":[1,0,0,0, 0,0,-1,0, 0,1,0,0, 0,0,0,1],"children":[1,4]},
 {"name":"Armature","rotation":q((0,0,1),90),"scale":[0.5,0.5,0.5],"children":[2]},
 {"name":"upper","translation":[0,0,0],"rotation":q((1,0,0),-90),"children":[3]},
 {"name":"lower","translation":[0,2,0],"rotation":q((0,0,1),30)},
 {"name":"arm","mesh":0,"skin":0},
]
def local(n):
    M=np.eye(4)
    if 'matrix' in n: return np.array(n['matrix']).reshape(4,4).T
    M[:3,:3]=qm(n.get('rotation',[0,0,0,1]))*np.array(n.get('scale',[1,1,1]))
    M[:3,3]=n.get('translation',[0,0,0]); return M
G1=local(nodes[0])@local(nodes[1]); G2=G1@local(nodes[2]); G3=G2@local(nodes[3])
# the arm, in the scene at rest: two boxes of corners, one along each bone
pts=[]; joints=[]; weights=[]
for (G,j,ys) in [(G2,0,[0,1.4]),(G3,1,[0.6,2.0])]:
    for y in ys:
        for (x,z) in [(-.2,-.2),(.2,-.2),(.2,.2),(-.2,.2)]:
            pts.append((G@np.array([x,y,z,1]))[:3]); joints.append([j,0,0,0]); weights.append([1,0,0,0])
pts=np.array(pts,np.float32)
faces=[]
for b in (0,8):
    for k in range(4):
        a0=b+k; a1=b+(k+1)%4; c0=a0+4; c1=a1+4
        faces += [a0,a1,c1, a0,c1,c0]
ibm=np.concatenate([np.linalg.inv(G2).T.flatten(), np.linalg.inv(G3).T.flatten()]).astype(np.float32)
times=np.array([0,1],np.float32)
rots=np.array(q((0,0,1),30)+q((0,0,1),120),np.float32)
moves=np.array([0,0,0, 0,0.5,0],np.float32)
blobs=[pts.tobytes(), np.array(faces,np.uint16).tobytes(), np.array(joints,np.uint8).tobytes(), np.array(weights,np.float32).tobytes(), ibm.tobytes(), times.tobytes(), rots.tobytes(), moves.tobytes()]
views=[];acc=[];binb=b''
spec=[("VEC3",5126,len(pts)),("SCALAR",5123,len(faces)),("VEC4",5121,len(pts)),("VEC4",5126,len(pts)),("MAT4",5126,2),("SCALAR",5126,2),("VEC4",5126,2),("VEC3",5126,2)]
for blob,(t,c,n) in zip(blobs,spec):
    while len(binb)%4: binb+=b'\0'
    views.append({"buffer":0,"byteOffset":len(binb),"byteLength":len(blob)}); binb+=blob
    a={"bufferView":len(views)-1,"componentType":c,"count":n,"type":t}
    if len(acc)==0: a["min"]=pts.min(0).tolist(); a["max"]=pts.max(0).tolist()
    if len(acc)==5: a["min"]=[0]; a["max"]=[1]
    acc.append(a)
while len(binb)%4: binb+=b'\0'
g={"asset":{"version":"2.0"},"scene":0,"scenes":[{"nodes":[0]}],"nodes":nodes,
 "meshes":[{"name":"arm","primitives":[{"attributes":{"POSITION":0,"JOINTS_0":2,"WEIGHTS_0":3},"indices":1}]}],
 "skins":[{"joints":[2,3],"inverseBindMatrices":4}],
 "animations":[{"name":"bend","samplers":[{"input":5,"output":6},{"input":5,"output":7}],"channels":[{"sampler":0,"target":{"node":3,"path":"rotation"}},{"sampler":1,"target":{"node":2,"path":"translation"}}]}],
 "buffers":[{"byteLength":len(binb)}],"bufferViews":views,"accessors":acc}
js=json.dumps(g).encode()
while len(js)%4: js+=b' '
out=struct.pack('<III',0x46546C67,2,12+8+len(js)+8+len(binb))+struct.pack('<II',len(js),0x4E4F534A)+js+struct.pack('<II',len(binb),0x004E4942)+binb
open(__file__.replace('.py', '.glb'),'wb').write(out)
