"""MakeHuman (CC0) verisinden oyun karakteri üretir: python3 karakter_uret.py [ad ...]"""
import sys,os,json,numpy as np
from PIL import Image,ImageFilter
from scipy.interpolate import LinearNDInterpolator
from scipy.ndimage import gaussian_filter
from scipy.sparse import coo_matrix
from scipy.sparse.csgraph import connected_components
sys.path.insert(0,os.path.dirname(__file__))
from mhpack import load,R
from glb import Glb
OUT=os.path.join(os.path.dirname(__file__),'../oyun/varliklar/karakter/'); TEX=OUT+'doku/'; os.makedirs(TEX,exist_ok=True)
BM,B=load('base.pack'); TM,T=load('targets.pack'); CAT=json.load(open(R+'catalog.json'))
BASE=B['positions'].reshape(-1,3).astype('f8'); NV=len(BASE); REG=B['regions']
FV=B['faceVerts'].reshape(-1,4); FT=B['faceUVs'].reshape(-1,4); UV=B['uvs'].reshape(-1,2)
MHT='/home/user/tools/mh/makehuman/data/targets/'; _tc={}
def target(n):
    if n not in _tc:
        r=np.array([[float(q) for q in l.split()] for l in open(MHT+n+'.target') if l.strip() and l[0]!='#']).reshape(-1,4); _tc[n]=(r[:,0].astype('i8'),r[:,1:])
    return _tc[n]
# ---- iskelet
BN=['Kalca','Bel','Gogus','UstGogus','Boyun','Kafa','GozL','GozR']
PAR=[-1,0,1,2,3,4,5,5]; HEAD=['root','spine04','spine03','spine02','neck01','head','eye.L','eye.R']
for S in 'LR':
    b=len(BN)
    BN+=[x+S for x in ('Kopru','Kol','OnKol','El','Bas1','Bas2','Isaret1','Isaret2','Parmak1','Parmak2','Uyluk','Baldir','Ayak','AyakUcu')]
    PAR+=[3,b,b+1,b+2,b+3,b+4,b+3,b+6,b+3,b+8,0,b+10,b+11,b+12]
    HEAD+=[x+'.'+S for x in ('clavicle','upperarm01','lowerarm01','wrist','finger1-1','finger1-2','finger2-1','finger2-2','finger3-1','finger3-2','upperleg01','lowerleg01','foot','toe2-1')]
IX={n:i for i,n in enumerate(BN)}; BONES=BM['bones']; bh={b['name']:b['head'] for b in BONES}; bp={b['name']:b['parent'] for b in BONES}
def bmap(n):
    S=n[-1] if n[-2:] in('.L','.R') else ''; q=n.split('.')[0]
    M={'root':'Kalca','pelvis':'Kalca','spine05':'Kalca','spine04':'Bel','spine03':'Gogus','spine02':'UstGogus','spine01':'UstGogus','breast':'UstGogus','neck01':'Boyun','neck02':'Boyun','neck03':'Boyun','eye':'Goz'+S,
     'clavicle':'Kopru'+S,'shoulder01':'Kopru'+S,'upperarm01':'Kol'+S,'upperarm02':'Kol'+S,'lowerarm01':'OnKol'+S,'lowerarm02':'OnKol'+S,'wrist':'El'+S,'upperleg01':'Uyluk'+S,'upperleg02':'Uyluk'+S,'lowerleg01':'Baldir'+S,'lowerleg02':'Baldir'+S,'foot':'Ayak'+S}
    if q in M: return M[q]
    if q.startswith('metacarpal'): return 'El'+S
    if q.startswith('finger'):
        f,k=q[6],q[8]; p={'1':'Bas','2':'Isaret'}.get(f,'Parmak'); return p+('1' if k=='1' else '2')+S
    if q.startswith('toe'): return 'AyakUcu'+S
    return 'Kafa'
bm=np.array([IX[bmap(b['name'])] for b in BONES])
rows=np.repeat(np.arange(NV),np.diff(B['wOff'])); W=np.zeros((NV,len(BN)),'f4'); np.add.at(W,(rows,bm[B['wBone']]),B['wVal']); W/=np.maximum(W.sum(1,keepdims=True),1e-6)
# ---- yüz morfları
EX='expression/units/caucasian/'
MORPH={'AgizAc':[('mouth-open',1.)],'Gulumse':[('mouth-corner-puller',1.)],'Uzgun':[('mouth-depression',1.)],'Genis':[('mouth-retraction',1.)],'Yuvarlak':[('mouth-pursing',1.)],'Kirp':[('eye-left-closure',1.),('eye-right-closure',1.)],'KasCat':[('eyebrows-left-down',1.),('eyebrows-right-down',1.)],'KasKaldir':[('eyebrows-left-up',1.),('eyebrows-right-up',1.)]}
MD={}
for k,v in MORPH.items():
    d=np.zeros((NV,3))
    for t,w in v: i,x=target(EX+t); np.add.at(d,i,x*w)
    MD[k]=d
def shape(c):
    v=BASE.copy(); g='female' if c.get('kadin') else 'male'; age=c.get('yas',25)
    old=np.clip((age-25)/65,0,1)
    def ap(n,w):
        if abs(w)>1e-4 and n in TM['targets']: i,x=target(n); np.add.at(v,i,x*w)
    ages=[('young',1-old),('old',old)]; mus=c.get('kas',.6); kg=c.get('kilo',.5); h=.5+(c.get('boy',.5)-.5)*.4; pr=c.get('oran',.6)
    ms=[('minmuscle',max(0,1-2*mus)),('averagemuscle',1-abs(2*mus-1)),('maxmuscle',max(0,2*mus-1))]
    ws=[('minweight',max(0,1-2*kg)),('averageweight',1-abs(2*kg-1)),('maxweight',max(0,2*kg-1))]
    race=c.get('irk',{'caucasian':1.})
    for a,aw in ages:
        for r,rw in race.items(): ap(f'macrodetails/{r}-{g}-{a}',aw*rw)
        for m,mw in ms:
            for w,ww in ws:
                q=aw*mw*ww
                if q<=0: continue
                ap(f'macrodetails/universal-{g}-{a}-{m}-{w}',q)
                ap(f'macrodetails/height/{g}-{a}-{m}-{w}-'+('maxheight' if h>.5 else 'minheight'),q*abs(2*h-1))
                ap(f'macrodetails/proportions/{g}-{a}-{m}-{w}-'+('idealproportions' if pr>.5 else 'uncommonproportions'),q*abs(2*pr-1))
    for n,w in c.get('yuz',{}).items():
        if w<0:
            for a,b in (('incr','decr'),('up','down'),('out','in'),('forward','backward'),('convex','concave')):
                if n.endswith(a): n=n[:-len(a)]+b;break
            w=-w
        cat,t=n.split('/')
        for nm in ([f'{cat}/{t}'] if n in TM['targets'] else [f'{cat}/l-{t}',f'{cat}/r-{t}']):
            if nm not in TM['targets']: raise SystemExit('hedef yok '+nm)
            ap(nm,w)
    return v
def proxy(f):
    m,A=load(f); return dict(meta=m,refs=A['refs'].reshape(-1,3),w=A['weights'].reshape(-1,3),off=A['offsets'].reshape(-1,3),fs=A['faceSizes'],fv=A['faceVerts'],ft=A['faceUVs'],uv=A['uvs'].reshape(-1,2),dele=A.get('deleteVerts',np.zeros(0,'u4')))
def fit(p,v):
    s=np.array([abs(v[a,i]-v[b,i])/d for i,(a,b,d) in enumerate(p['meta']['scale'])])
    return (v[p['refs']]*p['w'][...,None]).sum(1)+p['off']*s
def pw(p):
    w=(W[p['refs']]*p['w'][...,None]).sum(1); w=np.clip(w,0,None); return w/np.maximum(w.sum(1,keepdims=True),1e-6)
def tris(fs,fv,ft):
    fs=fs.astype('i8'); fv=fv.astype('i8'); ft=ft.astype('i8'); o=np.concatenate([np.zeros(1,'i8'),np.cumsum(fs)[:-1]]); V=[];U=[]
    for s in np.unique(fs):
        q=o[fs==s]
        for k in range(1,s-1): V.append(np.stack([fv[q],fv[q+k],fv[q+k+1]],1)); U.append(np.stack([ft[q],ft[q+k],ft[q+k+1]],1))
    return np.concatenate(V),np.concatenate(U)
def comps(n,t):
    e=np.concatenate([t[:,:2],t[:,1:]]); return connected_components(coo_matrix((np.ones(len(e)),(e[:,0],e[:,1])),(n,n)),directed=False)[1]
def normals(v,t):
    n=np.cross(v[t[:,1]]-v[t[:,0]],v[t[:,2]]-v[t[:,0]]); r=np.zeros_like(v); [np.add.at(r,t[:,i],n) for i in range(3)]
    return r/np.maximum(np.linalg.norm(r,axis=1,keepdims=True),1e-9)
def top4(w):
    j=np.argsort(-w,1)[:,:4]; x=np.take_along_axis(w,j,1); x[x<.01]=0; x/=np.maximum(x.sum(1,keepdims=True),1e-6); j[x==0]=0; return j,x
def split(v,nr,w,t,u,uv,mor=None):
    key=t.reshape(-1).astype('i8')*1000003+u.reshape(-1); q,f,inv=np.unique(key,return_index=True,return_inverse=True)
    vi=t.reshape(-1)[f]; ui=u.reshape(-1)[f]; uvv=uv[ui].copy(); uvv[:,1]=1-uvv[:,1]; j,x=top4(w[vi])
    return dict(pos=v[vi],nrm=nr[vi],uv=uvv,joints=j,weights=x,idx=inv.reshape(-1,3),morphs=[m[vi] for m in mor] if mor else None)
# ---- doku
def im(p,sz=None,mode='RGB'):
    import warnings; warnings.simplefilter('ignore')
    a=Image.open(p); a=a.convert('RGBA') if mode=='RGBA' else a.convert(mode)
    if sz: a=a.resize((sz,sz),Image.LANCZOS)
    return np.asarray(a).astype('f4')/255
def lum(a): return (a[...,:3]*[.3,.59,.11]).sum(-1)
def save(a,n,q=90):
    a=Image.fromarray((np.clip(a,0,1)*255).astype('u1')); 
    if n.endswith('.jpg'): a.save(TEX+n,quality=q)
    else: a.save(TEX+n,optimize=True)
    return 'doku/'+n
_hp=None
def headpos(sz):
    global _hp
    if _hp is None:
        f=np.where((REG[FV]<=1).all(1))[0]; k,i=np.unique(FT[f].reshape(-1),return_index=True); vi=FV[f].reshape(-1)[i]
        # morf uygulanmış standart erkek
        v=shape({}); g=np.stack(np.meshgrid((np.arange(sz)+.5)/sz,1-(np.arange(sz)+.5)/sz),-1)
        P=LinearNDInterpolator(UV[k],v[vi])(g); ok=(g[...,0]>.62)&(g[...,1]>.1)&(g[...,1]<.8)
        P[~ok]=np.nan; mi,_=target('mouth/mouth-scale-horiz-incr'); mi=mi[REG[mi]==0]
        lip=v[target('mouth/mouth-lowerlip-volume-incr')[0]]; up=v[target('mouth/mouth-upperlip-volume-incr')[0]]
        M=np.array([0,(lip[:,1].mean()+up[:,1].mean())/2,lip[:,2].max()]); _hp=(P,M)
    return _hp
def strokes(sz,seed,n,L,ang=np.pi/2,spread=.5):
    r=np.random.default_rng(seed); a=np.zeros((sz,sz),'f4'); x=r.random(n)*sz;y=r.random(n)*sz;t=ang+r.normal(0,spread,n)
    for k in range(L):
        X=(x+np.cos(t)*k).astype(int)%sz; Y=(y+np.sin(t)*k).astype(int)%sz; np.maximum.at(a,(Y,X),1-k/L*.6)
    return a
ST1=strokes(1024,1,90000,7); ST2=strokes(1024,2,60000,3)
def ss(a,b,x): t=np.clip((x-a)/(b-a),0,1); return t*t*(3-2*t)
def skin(c,name):
    s=c.get('cilt','young_caucasian_male'); a=im(R+f'textures/skin_{s}.jpg',1024)
    a=np.power(a,c.get('gama',1.12))*np.array(c.get('ton',(.95,.88,.82)))
    P,M=headpos(1024); x=np.abs(P[...,0]);y=P[...,1]-M[1];z=P[...,2]
    sak=c.get('sakal',0); biy=c.get('biyik',0); hc=np.array(c.get('sac_renk',(.09,.065,.05)))
    if not c.get('kadin'):
        line=np.interp(np.nan_to_num(x),[0,.22,.32,.5,.72,.85],[-.02,-.04,.0,.16,.55,.9])  # yanak çizgisi
        jaw=ss(.05,-.06,y-line)*ss(-1.35,-1.0,y)*ss(-.35,-.05,z)
        lips=ss(.30,.24,x)*ss(-.19,-.15,y)*ss(.15,.11,y); jaw=jaw*(1-lips)
        must=ss(.34,.25,x)*ss(.06,.10,y+x*.22)*ss(.25,.20,y+x*.22)*ss(.6,.9,z)
        jaw=np.nan_to_num(jaw); must=np.nan_to_num(must); n=ST1*.75+ST2*.4
        shadow=np.clip(jaw*c.get('golge',.35)+must*c.get('golge',.35),0,1)[...,None]
        a=a*(1-shadow*.34)+shadow*.34*np.array([.23,.2,.19])
        for m,k in ((jaw,sak),(must,biy)):
            if k: q=np.clip(gaussian_filter(m,2)*(n*1.1+k*.55)*min(1,k*1.6),0,.96)[...,None]; a=a*(1-q)+hc*(.8+.5*ST2[...,None])*q
    return save(a,name+'_cilt.jpg',92)
def nmap(h,s):
    gx=np.gradient(h,axis=1)*s; gy=np.gradient(h,axis=0)*s; n=np.stack([-gx,gy,np.ones_like(h)],-1); return n/np.linalg.norm(n,axis=-1,keepdims=True)*.5+.5
def shared(src,dst,sz,fn=None,q=88):
    if not os.path.exists(TEX+dst):
        a=im(R+'textures/'+src,sz,'RGBA' if dst.endswith('png') else 'RGB'); save(fn(a) if fn else a,dst,q)
    return 'doku/'+dst
def cinfo(o): return next(x for k in ('outfits','shoes','hair','hats') for x in CAT[k] if x['id']==o)
def build(name,c):
    v=shape(c); ey=v[REG!=255]; y0=ey[:,1].min(); g=Glb(); sc=.1
    P=lambda q:(q-[0,y0,0])*sc; jp=np.array([v[BM['joints'][bh[h]]].mean(0) for h in HEAD]); jp=P(jp)
    morN=list(MORPH); vm=[v+MD[k] for k in morN]
    parts=[]; dele=np.zeros(NV,bool); waist=v[BM['joints'][bh['spine05']]].mean(0)[1]
    neck=v[BM['joints'][bh['neck01']]].mean(0)[1]
    sole=0.
    # kıyafet parçaları: (kaynak, 'hepsi'|'ust'|'alt', boya) boya: {'ust':rgb,'alt':rgb,'grafik':bool}
    for k,(oid,part,dye) in enumerate(c['kiyafet']):
        info=cinfo(oid); p=proxy(info['file']); pv=fit(p,v); t,u=tris(p['fs'],p['fv'],p['ft']); cp=comps(len(pv),t); 
        my=np.array([pv[cp==i][:,1].mean() for i in range(cp.max()+1)]); isalt=my[cp]<waist-.35
        if part!='hepsi': 
            keep=isalt[t[:,0]] if part=='alt' else ~isalt[t[:,0]]; t=t[keep];u=u[keep]
        d=np.zeros(NV,bool); d[p['dele'][p['dele']<NV]]=True
        if part=='alt': d&=(v[:,1]<waist+.25)&~np.isin(REG,[4,5,6])
        if part=='ust': d&=(v[:,1]>waist-.6)|np.isin(REG,[4,5])
        dele|=d
        # doku
        mat=info['material']; src=mat['diffuse']; sz=1024 if p['meta']['kind']!='shoes' else 512
        a=im(R+'textures/'+src,sz)
        if dye:
            # üst/alt maskesi: UV adalarını parça sınıfına göre boya
            from PIL import ImageDraw
            mk=Image.new('L',(sz,sz),128); dr=ImageDraw.Draw(mk); t0,u0=tris(p['fs'],p['fv'],p['ft'])
            U=p['uv'].copy(); U[:,1]=1-U[:,1]; U*=sz
            for q,al in zip(u0,isalt[t0[:,0]]): dr.polygon([tuple(U[i]) for i in q],fill=0 if al else 255,outline=0 if al else 255)
            m=np.asarray(mk.filter(ImageFilter.MaxFilter(3))).astype('f4')/255
            if 'dye' in mat and not dye.get('ham'): dy=im(R+'textures/'+mat['dye'],sz); L=lum(dy)
            else: L=lum(a)
            if dye.get('duz') and 'solid' in mat: L=lum(im(R+'textures/'+mat['solid'],sz))
            for nm,sel in (('ust',m>.75),('alt',m<.25)):
                if nm in dye:
                    col=np.array(dye[nm]); ref=np.percentile(L[sel],85) if sel.any() else 1.; q=np.clip(L/max(ref,.05),0,1.4)
                    q=q**dye.get('kontrast',1.)
                    if nm=='ust' and dye.get('serit'):  # göğüs/kol şeridi (eşofman)
                        pass
                    a[sel]=(q[...,None]*col)[sel]
            if dye.get('desen'):
                yy,xx=np.mgrid[0:sz,0:sz]/sz; f=dye['desen']; sel=(m>.75)
                if f=='kare': w=((np.sin(xx*220)>.2)*.5+(np.sin(yy*220)>.2)*.5); a[sel]*=(.45+.75*w[...,None])[sel]
                if f=='cizgi': w=(np.sin(xx*330)>.55); a[sel]=(a*(1-w[...,None]*.8)+w[...,None]*.8*np.array(dye.get('desen_renk',(.9,.9,.9))))[sel]
                if f=='enine': w=(np.sin(yy*170)>.0); a[sel]=(a*(1-w[...,None]*.9)+w[...,None]*.9*np.array(dye.get('desen_renk',(.9,.9,.9))))[sel]
            tx=save(a,f'{name}_k{k}.jpg',88)
        else: tx=shared(src,'o_'+src.replace('.png','.jpg'),sz)
        nm=shared(mat['normal'],'o_'+mat['normal'],sz) if 'normal' in mat else None
        rg=dye.get('rough',mat['roughness']) if dye else mat['roughness']
        M=g.mat(f'K_{oid}_{part}',tex=tx,normal=nm,rough=rg,metal=0,double=True)
        infl=dye.get('sisir',0) if dye else 0
        nr=normals(pv,t); pv=pv+nr*infl; q=split(P(pv),nr,pw(p),t,u,p['uv']); parts.append(('Kiyafet%d'%k,q,M,None))
        if p['meta']['kind']=='shoes': dele|=(REG==9)&(v[:,1]<v[BM['joints'][bh['foot.L']]].mean(0)[1]-.1); sole=min(sole,(pv[:,1].min()-y0)*sc)
    # gövde
    n_all=normals(v,np.concatenate([FV[:,[0,1,2]],FV[:,[0,2,3]]])[np.repeat((REG[FV]!=255).all(1)[None],2,0).reshape(-1)])
    body=(REG[FV]!=255).all(1)
    f=body&~dele[FV].all(1); stx=skin(c,name)
    sn=c.get('cilt','young_caucasian_male'); snm='cilt_n_'+sn+'.jpg'
    if not os.path.exists(TEX+snm): l=lum(im(R+f'textures/skin_{sn}.jpg',1024)); save(nmap(gaussian_filter(l,.7)-gaussian_filter(l,6),5.),snm,90)
    SK=g.mat('Cilt',tex=stx,normal='doku/'+snm,rough=.6)
    hd=(v[FV].mean(1)[:,1]>neck+.1)&~np.isin(REG[FV][:,0],[4,5,6])
    for nm_,sel,mo in (('KafaYuz',f&hd,True),('Govde',f&~hd,False)):
        if not sel.any(): continue
        a,b=FV[sel],FT[sel]; t=np.concatenate([a[:,[0,1,2]],a[:,[0,2,3]]]);u=np.concatenate([b[:,[0,1,2]],b[:,[0,2,3]]])
        parts.append((nm_,split(P(v),n_all,W,t,u,UV,[(x-v)*sc for x in vm] if mo else None),SK,morN if mo else None))
    # göz, diş, dil, kaş, kirpik, saç
    def add(nm_,f_,M,mo,pick=None,infl=0):
        p=proxy(f_); pv=fit(p,v); t,u=tris(p['fs'],p['fv'],p['ft']); nr=normals(pv,t); w=pw(p)
        if nm_=='Goz': w[:]=0; w[pv[:,0]>0,IX['GozL']]=1; w[pv[:,0]<=0,IX['GozR']]=1
        parts.append((nm_,split(P(pv+nr*infl),nr,w,t,u,p['uv'],[(fit(p,x)-pv)*sc for x in vm] if mo else None),M,morN if mo else None))
    add('Goz','proxies/eyes_low-poly.pack',g.mat('Goz',tex=shared(f"eyes_{c.get('goz','brown')}.png",f"goz_{c.get('goz','brown')}.png",256),rough=.12),False)
    add('Dis','proxies/teeth_teeth_base.pack',g.mat('Dis',tex=shared('teeth_teeth_base.png','dis.png',256),rough=.35,color=(.75,.72,.66,1),alpha='MASK'),True)
    kc=np.array(c.get('kas_renk',c.get('sac_renk',(.09,.065,.05))))
    def dark(a): r=a.copy(); r[...,:3]=np.clip(lum(a)[...,None]*1.2+.55,0,1); return r
    kn=c.get('kas_tip','002')
    add('Kas',f'proxies/eyebrows_eyebrow{kn}.pack',g.mat('Kas',tex=shared(f'eyebrows_eyebrow{kn}.png',f'kas_{kn}.png',256,dark),color=(*kc,1),rough=.9,alpha='BLEND',double=True),True)
    add('Kirpik','proxies/eyelashes_eyelashes02.pack',g.mat('Kirpik',tex=shared('eyelashes_eyelashes02.png','kirpik.png',256),color=(.1,.08,.07,1),rough=.9,alpha='BLEND',double=True),True)
    if c.get('sac'):
        h=cinfo(c['sac']); m=h['material']
        def hd_(a): r=a.copy(); l=lum(a); s=a[...,3]>.4; q=l-np.percentile(l[s],2); q=np.clip(q/max(np.percentile(q[s],94),1e-3),0,1); r[...,:3]=(.28+.72*q**.8)[...,None]; return r
        tx=shared(m['diffuse'],'sac_'+c['sac']+'.png',1024,hd_)
        hc=np.array(c.get('sac_renk',(.09,.065,.05)))*1.9
        add('Sac',h['file'],g.mat('Sac',tex=tx,color=(*np.clip(hc,0,1),1),rough=.55,alpha='MASK',double=True,cutoff=.45),False)
    if c.get('sapka'):
        h=cinfo(c['sapka']); add('Sapka',h['file'],g.mat('Sapka',tex=shared(h['material']['diffuse'],'sapka.jpg',512),color=(*c.get('sapka_renk',(.5,.5,.5)),1),rough=.9),False)
    # düğümler
    lift=-sole; jp=jp+[0,lift,0]
    rel=[jp[i]-(jp[PAR[i]] if PAR[i]>=0 else 0) for i in range(len(BN))]
    for i,n in enumerate(BN):
        ch=[j for j in range(len(BN)) if PAR[j]==i]; g.node(n,translation=[float(x) for x in rel[i]],**({'children':ch} if ch else {}))
    ib=np.tile(np.eye(4,dtype='f4'),(len(BN),1,1)); ib[:,3,:3]=-jp
    g.j['skins'].append(dict(joints=list(range(len(BN))),skeleton=0,inverseBindMatrices=g.acc(ib.reshape(-1,16),'MAT4')))
    ns=[0]; tc=0
    for nm_,q,M,mo in parts:
        pr=g.prim(q['pos']+[0,lift,0],q['nrm'],q['uv'],q['idx'],M,q['joints'],q['weights'],q['morphs'] if mo else None); tc+=len(q['idx'])
        ns.append(g.node(nm_,mesh=g.mesh(nm_,[pr],mo),skin=0))
    g.j['scenes'][0]['nodes']=ns; g.save(OUT+name+'.glb')
    print(name,'üçgen',tc,'boy %.2f'%((ey[:,1].max()-y0)*sc+lift),flush=True); return jp
if __name__=='__main__':
    from karakterler import K
    from multiprocessing import Pool
    names=sys.argv[1:] or list(K); headpos(1024)
    if len(names)<2: [build(n,K[n]) for n in names]
    else:
        build(names[0],K[names[0]])
        with Pool(4) as p: p.starmap(build,[(n,K[n]) for n in names[1:]],chunksize=1)
