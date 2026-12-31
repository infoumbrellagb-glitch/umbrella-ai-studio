"""Küçük GLB yazıcı (dokular dışarıdan URI ile bağlanır)."""
import json,struct,numpy as np
class Glb:
    def __init__(s):
        s.b=bytearray(); s.j=dict(asset=dict(version='2.0',generator='mahalle'),buffers=[],bufferViews=[],accessors=[],meshes=[],nodes=[],materials=[],textures=[],images=[],samplers=[dict(magFilter=9729,minFilter=9987,wrapS=10497,wrapT=10497)],skins=[],animations=[],scenes=[dict(nodes=[])],scene=0); s.im={}
    def acc(s,a,t,target=None,mm=False):
        a=np.asarray(a); ct={'f4':5126,'u4':5125,'u2':5123,'u1':5121}[a.dtype.str[1:]]
        while len(s.b)%4: s.b.append(0)
        o=len(s.b); s.b+=a.tobytes(); bv=dict(buffer=0,byteOffset=o,byteLength=a.nbytes)
        if target: bv['target']=target
        s.j['bufferViews'].append(bv); n=len(a)
        d=dict(bufferView=len(s.j['bufferViews'])-1,componentType=ct,count=n,type=t)
        if mm:
            r=a.reshape(n,-1); d['min']=[float(x) for x in r.min(0)]; d['max']=[float(x) for x in r.max(0)]
        s.j['accessors'].append(d); return len(s.j['accessors'])-1
    def tex(s,uri):
        if uri not in s.im:
            s.j['images'].append(dict(uri=uri)); s.j['textures'].append(dict(source=len(s.j['images'])-1,sampler=0)); s.im[uri]=len(s.j['textures'])-1
        return dict(index=s.im[uri])
    def mat(s,name,color=(1,1,1,1),tex=None,normal=None,orm=None,rough=.8,metal=0.,alpha=None,double=False,emis=None,cutoff=.5):
        p=dict(baseColorFactor=[float(c) for c in color],roughnessFactor=float(rough),metallicFactor=float(metal))
        if tex: p['baseColorTexture']=s.tex(tex)
        if orm: p['metallicRoughnessTexture']=s.tex(orm)
        m=dict(name=name,pbrMetallicRoughness=p)
        if normal: m['normalTexture']=s.tex(normal)
        if alpha: m['alphaMode']=alpha
        if alpha=='MASK': m['alphaCutoff']=cutoff
        if double: m['doubleSided']=True
        if emis: m['emissiveFactor']=list(emis)
        s.j['materials'].append(m); return len(s.j['materials'])-1
    def kaynak(s,pos,nrm,uv,idx,mat,color=None):
        """aynı köşeleri birleştirip küçük biçimde yaz (dünya parçaları)"""
        P=np.round(np.asarray(pos,'f8'),3); idx=np.asarray(idx).reshape(-1); cols=[P*1000]
        if nrm is not None: n8=np.round(np.asarray(nrm)*127); cols.append(n8)
        if uv is not None: uv=np.round(np.asarray(uv,'f8'),3); cols.append(uv*1000)
        if color is not None: c8=np.round(np.clip(np.asarray(color),0,1)*255); cols.append(c8)
        K=np.round(np.concatenate(cols,1)).astype('i4'); used=np.unique(idx); u,first,inv=np.unique(K[used],axis=0,return_index=True,return_inverse=True); inv=inv.reshape(-1); mp=np.zeros(len(P),int); mp[used]=inv; src=used[first]; idx=mp[idx].reshape(-1,3)
        idx=idx[(idx[:,0]!=idx[:,1])&(idx[:,1]!=idx[:,2])&(idx[:,0]!=idx[:,2])].reshape(-1); A=dict(POSITION=s.acc(P[src].astype('f4'),'VEC3',34962,True))
        if nrm is not None: A['NORMAL']=s.acc(np.asarray(nrm)[src].astype('f4').round(3),'VEC3',34962)
        if uv is not None: A['TEXCOORD_0']=s.acc(uv[src].astype('f4'),'VEC2',34962)
        if color is not None: A['COLOR_0']=s.acc(c8[src].astype('u1'),'VEC4',34962); s.j['accessors'][-1]['normalized']=True
        return dict(attributes=A,indices=s.acc(idx.astype('u2' if len(src)<65535 else 'u4'),'SCALAR',34963),material=mat)
    def prim(s,pos,nrm,uv,idx,mat,joints=None,weights=None,morphs=None,color=None,tangent=None,uv2=None):
        idx=np.asarray(idx).reshape(-1); A=dict(POSITION=s.acc(np.asarray(pos,'f4'),'VEC3',34962,True),NORMAL=s.acc(np.asarray(nrm,'f4'),'VEC3',34962))
        if uv is not None: A['TEXCOORD_0']=s.acc(np.asarray(uv,'f4'),'VEC2',34962)
        if uv2 is not None: A['TEXCOORD_1']=s.acc(np.asarray(uv2,'f4'),'VEC2',34962)
        if color is not None:
            c=np.asarray(color); c=np.c_[c,np.ones(len(c))] if c.shape[1]==3 else c
            A['COLOR_0']=s.acc(np.clip(c*255,0,255).astype('u1'),'VEC4',34962); s.j['accessors'][-1]['normalized']=True
        if joints is not None:
            A['JOINTS_0']=s.acc(np.asarray(joints,'u1'),'VEC4',34962); A['WEIGHTS_0']=s.acc(np.asarray(weights,'f4'),'VEC4',34962)
        i=idx.astype('u2') if len(pos)<65535 else idx.astype('u4')
        p=dict(attributes=A,indices=s.acc(i,'SCALAR',34963),material=mat)
        if morphs: p['targets']=[dict(POSITION=s.acc(np.asarray(m,'f4'),'VEC3',34962,True)) for m in morphs]
        return p
    def mesh(s,name,prims,morph_names=None):
        m=dict(name=name,primitives=prims)
        if morph_names: m['extras']=dict(targetNames=morph_names); m['weights']=[0.]*len(morph_names)
        s.j['meshes'].append(m); return len(s.j['meshes'])-1
    def node(s,name,**k):
        s.j['nodes'].append(dict(name=name,**k)); return len(s.j['nodes'])-1
    def save(s,path):
        while len(s.b)%4: s.b.append(0)
        s.j['buffers']=[dict(byteLength=len(s.b))]; j={k:v for k,v in s.j.items() if v not in ([],)}
        if 'textures' not in j: j.pop('samplers',None)
        t=json.dumps(j,separators=(',',':')).encode(); t+=b' '*(-len(t)%4)
        open(path,'wb').write(struct.pack('<III',0x46546C67,2,28+len(t)+len(s.b))+struct.pack('<II',len(t),0x4E4F534A)+t+struct.pack('<II',len(s.b),0x004E4942)+bytes(s.b))
