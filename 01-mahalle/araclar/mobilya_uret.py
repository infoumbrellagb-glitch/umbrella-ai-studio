"""fitout-assets (Poly Haven, CC0) mobilyalarını sade GLB'ye çevirir."""
import re,base64,json,struct,io,os,sys,numpy as np,meshoptimizer as mo
from PIL import Image
from glb import Glb
from meshoptimizer._loader import lib as LIB
D='/home/user/tools/npm/fitout-assets/models/'; O=os.path.join(os.path.dirname(os.path.abspath(__file__)),'../oyun/varliklar/mobilya/')
CT={5120:'i1',5121:'u1',5122:'i2',5123:'u2',5125:'u4',5126:'f4'};NC={'SCALAR':1,'VEC2':2,'VEC3':3,'VEC4':4}
def rd(n):
    b=base64.b64decode(re.search(r'"([A-Za-z0-9+/=]+)"',open(D+n+'.js').read()).group(1)); jl=struct.unpack('<I',b[12:16])[0]; return json.loads(b[20:20+jl]),b[28+jl:]
def bv(j,bn,i):
    v=j['bufferViews'][i]; e=v.get('extensions',{}).get('EXT_meshopt_compression')
    if not e: return bn[v.get('byteOffset',0):v.get('byteOffset',0)+v['byteLength']],v.get('byteStride')
    s=np.frombuffer(bn,'u1',e['byteLength'],e.get('byteOffset',0)).tobytes(); c,st=e['count'],e['byteStride']
    if e['mode']=='ATTRIBUTES':
        d=np.zeros(c*st,'u1'); LIB.meshopt_decodeVertexBuffer(d.ctypes.data_as(__import__('ctypes').c_void_p),c,st,(__import__('ctypes').c_ubyte*len(s)).from_buffer_copy(s),len(s))
        f=e.get('filter','NONE')
        L=LIB
        fn={'OCTAHEDRAL':'meshopt_decodeFilterOct','QUATERNION':'meshopt_decodeFilterQuat','EXPONENTIAL':'meshopt_decodeFilterExp'}.get(f)
        if fn: getattr(L,fn)(d.ctypes.data_as(__import__('ctypes').c_void_p),c,st)
        return d.tobytes(),st
    a=np.zeros(c,'u4' if st==4 else 'u2'); L=LIB; fn='meshopt_decodeIndexBuffer' if e['mode']=='TRIANGLES' else 'meshopt_decodeIndexSequence'
    getattr(L,fn)(a.ctypes.data_as(__import__('ctypes').c_void_p),c,st,(__import__('ctypes').c_ubyte*len(s)).from_buffer_copy(s),len(s)); return a.tobytes(),None
def acc(j,bn,i):
    a=j['accessors'][i]; d,st=bv(j,bn,a['bufferView']); t=np.dtype(CT[a['componentType']]); n=NC[a['type']]; o=a.get('byteOffset',0); st=st or t.itemsize*n
    r=np.stack([np.frombuffer(d,t,1*n,o+k*st) for k in range(a['count'])]) if st!=t.itemsize*n else np.frombuffer(d,t,a['count']*n,o).reshape(-1,n)
    if a.get('normalized'): r=np.maximum(r.astype('f4')/np.iinfo(t).max,-1)
    return r
def quat(q):
    x,y,z,w=q; return np.array([[1-2*(y*y+z*z),2*(x*y-z*w),2*(x*z+y*w)],[2*(x*y+z*w),1-2*(x*x+z*z),2*(y*z-x*w)],[2*(x*z-y*w),2*(y*z+x*w),1-2*(x*x+y*y)]])
def conv(n,ad,sz=512,lite=True):
    j,bn=rd(n+'-lite' if lite else n); jt,bt=rd(n); g=Glb(); PR=[]; tris=0; mats={}
    def img(ti,tag):
        t=jt['textures'][ti]; s=t.get('source',t.get('extensions',{}).get('EXT_texture_webp',{}).get('source')); v=jt['bufferViews'][jt['images'][s]['bufferView']]; o=v.get('byteOffset',0)
        im=Image.open(io.BytesIO(bt[o:o+v['byteLength']])); al=im.mode=='RGBA' and tag=='d' and np.asarray(im)[...,3].min()<100
        f=f'{ad}_{tag}{s}.'+('png' if al else 'jpg'); im.convert('RGBA' if al else 'RGB').resize((sz,sz),Image.LANCZOS).save(O+'doku/'+f,quality=88); return 'doku/'+f
    def mat(mi):
        if mi not in mats:
            nm=j['materials'][mi].get('name'); m=next((x for x in jt['materials'] if x.get('name')==nm),jt['materials'][min(mi,len(jt['materials'])-1)]); p=m.get('pbrMetallicRoughness',{})
            mats[mi]=g.mat(f'M_{ad}{mi}',color=p.get('baseColorFactor',(1,1,1,1)),tex=img(p['baseColorTexture']['index'],'d') if 'baseColorTexture' in p else None,normal=img(m['normalTexture']['index'],'n') if 'normalTexture' in m else None,orm=img(p['metallicRoughnessTexture']['index'],'r') if 'metallicRoughnessTexture' in p else None,rough=p.get('roughnessFactor',1),metal=p.get('metallicFactor',1),alpha=m.get('alphaMode') if m.get('alphaMode')!='BLEND' else 'MASK',double=m.get('doubleSided',False))
        return mats[mi]
    lo=[];
    def walk(i,M):
        nonlocal tris
        nd=j['nodes'][i]; T=np.eye(4)
        if 'matrix' in nd: T=np.array(nd['matrix']).reshape(4,4).T
        else: T[:3,:3]=quat(nd.get('rotation',(0,0,0,1)))*np.array(nd.get('scale',(1,1,1))); T[:3,3]=nd.get('translation',(0,0,0))
        M=M@T
        if 'mesh' in nd:
            for p in j['meshes'][nd['mesh']]['primitives']:
                A=p['attributes']; v=acc(j,bn,A['POSITION']).astype('f8')@M[:3,:3].T+M[:3,3]; q=acc(j,bn,A['NORMAL']).astype('f8')[:,:3]@np.linalg.inv(M[:3,:3]); q/=np.maximum(np.linalg.norm(q,axis=1,keepdims=True),1e-9)
                uv=acc(j,bn,A['TEXCOORD_0']).astype('f8') if 'TEXCOORD_0' in A else np.zeros((len(v),2))
                bt_=j['materials'][p['material']].get('pbrMetallicRoughness',{}).get('baseColorTexture',{}).get('extensions',{}).get('KHR_texture_transform')
                if bt_: uv=uv*np.array(bt_.get('scale',(1,1)))+np.array(bt_.get('offset',(0,0)))
                ix=acc(j,bn,p['indices']).reshape(-1); tris+=len(ix)//3; lo.append(v); PR.append((v,q,uv,ix,mat(p['material'])))
        for c in nd.get('children',[]): walk(c,M)
    for r in j['scenes'][0]['nodes']: walk(r,np.eye(4))
    a=np.concatenate(lo); mn,mx=a.min(0),a.max(0); off=np.array([(mn[0]+mx[0])/2,mn[1],(mn[2]+mx[2])/2])
    ps=[g.prim(v-off,q,uv,ix,m) for v,q,uv,ix,m in PR]; g.j['scenes'][0]['nodes']=[g.node(ad,mesh=g.mesh(ad,ps))]; g.save(O+ad+'.glb'); print(ad,tris,(mx-mn).round(2))
if __name__=='__main__':
    for n,a in {'sofa.two-seat':'koltuk2','sofa.three-seat':'koltuk3','chair.arm-classic':'berjer','chair.shell-stacking':'sandalye','chair.dining':'sandalye_ahsap','table.cafe-round':'masa_yuvarlak','table.coffee-rect':'sehpa','cabinet.wood-modern':'dolap','shelf.steel-frame':'raf','shelf.display-oak':'kitaplik','plant.floor-tall':'bitki','plant.floor-02':'bitki2','bench.painted':'bank','light.pendant-modern':'avize','light.pendant-industrial':'lamba','art.frame-landscape':'tablo','decor.books':'kitap','outdoor.table-set':'bahce_takimi','stool.bar-metal':'tabure','planter.box-low':'saksi'}.items(): conv(n,a)
