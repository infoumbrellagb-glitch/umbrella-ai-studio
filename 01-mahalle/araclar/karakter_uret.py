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
    ages=[('young',1-old),('old',old)]; mus=c.get('kas',.6); kg=c.get('kilo',.5); bo=c.get('boy',.5)-.5; h=.49+bo*(.26 if bo>0 else .5); pr=c.get('oran',.6)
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
def kil(stil,x,y,z):
    """sakal/bıyık maskesi (0-1): tam, kisa, keci, biyik, pala, favori"""
    line=np.interp(np.nan_to_num(x),[0,.22,.32,.5,.72,.85],[-.02,-.04,.0,.16,.55,.9])
    jaw=ss(.05,-.06,y-line)*ss(-1.35,-1.0,y)*ss(-.35,-.05,z); lips=ss(1.12,.86,np.sqrt((x/.29)**2+((y+.015)/.125)**2)); jaw=jaw*(1-lips)
    must=ss(.34,.25,x)*ss(.06,.10,y+x*.22)*ss(.25,.20,y+x*.22)*ss(.6,.9,z)*(1-ss(1.05,.8,np.sqrt((x/.27)**2+((y+.01)/.10)**2)))
    if stil=='keci': jaw=jaw*ss(.34,.24,x)
    if stil=='cene': jaw=jaw*ss(.5,.42,x)
    if stil=='favori': jaw=jaw*ss(.45,.6,x)
    if stil=='pala': must=np.maximum(must,ss(.44,.36,x)*ss(-.10,-.02,y+x*.35)*ss(.24,.17,y+x*.3)*ss(.5,.8,z)*(1-ss(.30,.24,x)*ss(.09,.05,y+x*.1)))
    jaw=jaw*np.where(y>.12,ss(.70,.62,x),1)*ss(.92,.8,y) # kulağa taşmasın
    return np.nan_to_num(jaw),np.nan_to_num(must)
def skin(c,name):
    SZ=c.get('doku',1024); s=c.get('cilt','young_caucasian_male'); a=im(R+f'textures/skin_{s}.jpg',SZ)
    P,M=headpos(1024); x=P[...,0];y=P[...,1]-M[1];z=P[...,2]
    if SZ!=1024:
        k=SZ//1024; up=lambda q:np.asarray(Image.fromarray(np.nan_to_num(q,nan=9.).astype('f4')).resize((SZ,SZ),Image.BILINEAR)); x,y,z=up(x),up(y),up(z)
    x,y,z=(np.nan_to_num(q,nan=9.) for q in (x,y,z)); sx=x; x=np.abs(x); S1=np.tile(ST1,(SZ//1024,)*2); S2=np.tile(ST2,(SZ//1024,)*2)
    a=np.power(a,c.get('gama',1.12))*np.array(c.get('ton',(.95,.88,.82)))
    g=lambda cx,cy,r1,r2:np.nan_to_num(np.exp(-(((x-cx)/r1)**2+((y-cy)/r2)**2))*(z>.3))
    kad=c.get('kadin',False); r=np.random.default_rng(sum(map(ord,name)))
    # kan dolaşımı: burun, yanak, kulak kızarıklığı; göz altı koyuluğu; T bölgesi parlaklığı
    kz=(g(0,.38,.16,.14)*.55+g(.42,.32,.22,.18)*.45)*c.get('kizar',.6)*.55; a=a*(1-kz[...,None]*np.array([.0,.17,.15]))
    ga=g(.31,.72,.15,.07)*c.get('gozalti',.4); a=a*(1-ga[...,None]*np.array([.22,.27,.2]))
    dd=g(0,-.02,.24,.075)*(1-ss(.27,.33,x)); lk=np.array(c.get('dudak',(1.0,.80,.78) if not kad else (1.03,.68,.70))); a=a*(1-dd[...,None]*(1-lk))
    # gözenek ve leke dokusu
    n=r.standard_normal((SZ,SZ)).astype('f4'); po=gaussian_filter(n,.8*SZ/1024)*1.6; le=gaussian_filter(n,14*SZ/1024)*24
    a=a*(1+.022*po[...,None]+.028*le[...,None]*np.array([.7,1.,1.]))
    for q in range(c.get('ben',2)):  # benler
        bx,by=r.uniform(-.6,.6),r.uniform(-.4,1.2); d=np.nan_to_num(np.exp(-(((sx-bx)**2+(y-by)**2)/.00016))*(z>.4)); a=a*(1-d[...,None]*np.array([.5,.6,.65]))
    if c.get('cil'): f=gaussian_filter((r.random((SZ,SZ))>.9965).astype('f4'),1.3*SZ/1024)*14; f=np.clip(f,0,1)*np.maximum(g(.3,.42,.35,.2),g(0,.5,.2,.2)); a=a*(1-f[...,None]*np.array([.2,.35,.4])*c['cil'])
    for (x0,y0,x1,y1,w) in c.get('yara',[]):  # yara izi: ağız merkezine göre dm
        t=np.clip(((sx-x0)*(x1-x0)+(y-y0)*(y1-y0))/((x1-x0)**2+(y1-y0)**2),0,1); d=np.hypot(sx-x0-t*(x1-x0),y-y0-t*(y1-y0)); q=np.nan_to_num(ss(w*1.6,w*.5,d+gaussian_filter(n,3)*.05*w)*(z>.2))[...,None]; a=a*(1-q)+q*(a*np.array([1.12,.86,.84])+np.array([.10,.05,.05]))
    yas=c.get('yas',25)
    if yas>38: # alın çizgileri, göz kenarı
        k=min(1,(yas-38)/25)
        for cy in (1.22,1.34,1.46): d=np.nan_to_num(np.exp(-((y-cy-.03*np.cos(x*4+cy*9))/.012)**2)*ss(.55,.3,x)*(z>.3)); a=a*(1-d[...,None]*.20*k)
        for q in (-.06,0,.06): d=np.nan_to_num(np.exp(-((y-.80-q*(x-.40)*6)/.010)**2)*ss(.46,.50,x)*ss(.66,.58,x)*(z>-.1)); a=a*(1-d[...,None]*.22*k)
    sak=c.get('sakal',0); biy=c.get('biyik',0); hc=np.array(c.get('sac_renk',(.09,.065,.05)))
    if not kad:
        jaw,must=kil(c.get('sakal_tip','tam'),x,y,z); tj,tm=kil('tam',x,y,z); n2=S1*.75+S2*.4
        shadow=np.clip(tj*c.get('golge',.35)+tm*c.get('golge',.35),0,1)[...,None]
        a=a*(1-shadow*.34)+shadow*.34*np.array([.23,.2,.19])
        for m,k in ((jaw,sak),(must,biy)):
            if k: q=np.clip(gaussian_filter(m,2)*(n2*1.1+k*.55)*min(1,k*1.6),0,.96)[...,None]; a=a*(1-q)+hc*(.8+.5*S2[...,None])*q
        if c.get('kazik') or c.get('sapka_tip'): # kazınmış / şapka altındaki kafa
            m=np.nan_to_num(np.maximum(ss(1.45,1.62,y+np.clip(z,-1,1)*-.12),ss(.35,-.05,z)*ss(.35,.6,y))); q=(m*(.30+.25*S2)*c.get('kazik',1.))[...,None]; a=a*(1-q)+hc*1.2*q
    return save(a,name+'_cilt.jpg',91)
_sk={}
def sakal_doku(stil,uz,kat,N):
    """kat kat kıl kabuğu için alfa dokusu"""
    ad=f'kil_{stil}_{kat}.png'
    if not os.path.exists(TEX+ad):
        P,M=headpos(1024); x=np.abs(P[...,0]);y=P[...,1]-M[1];z=P[...,2]; j,m=kil(stil.split('-')[0],x,y,z); q=np.maximum(j if 'b' not in stil.split('-')[1] else 0*j,m if 'j' not in stil.split('-')[1] else 0*m)
        n=strokes(1024,11,150000,6,np.pi/2,.45); al=gaussian_filter(q,1.5)*np.clip(n*1.5-.25-.62*kat/N,0,1)*2.2; L=.45+.55*kat/N+.25*ST2
        save(np.dstack([L,L,L,np.clip(al,0,1)]),ad)
    return 'doku/'+ad
def nmap(h,s):
    gx=np.gradient(h,axis=1)*s; gy=np.gradient(h,axis=0)*s; n=np.stack([-gx,gy,np.ones_like(h)],-1); return n/np.linalg.norm(n,axis=-1,keepdims=True)*.5+.5
def shared(src,dst,sz,fn=None,q=88):
    if not os.path.exists(TEX+dst):
        a=im(R+'textures/'+src,sz,'RGBA' if dst.endswith('png') else 'RGB'); save(fn(a) if fn else a,dst,q)
    return 'doku/'+dst
def cinfo(o): return next(x for k in ('outfits','shoes','hair','hats') for x in CAT[k] if x['id']==o)
def kirp(q,f):
    """üçgenleri f(köşe)>=0 düzleminde kes"""
    d=f(q['pos']); I=q['idx']; k=d[I]>=0; tam=I[k.all(1)]; kar=I[k.any(1)&~k.all(1)]; ks=[(q[n],[]) for n in('pos','nrm','uv','joints','weights')]; n0=len(q['pos']); yeni=[]; h={}
    def ara(a,b):
        key=(min(a,b),max(a,b))
        if key not in h:
            t=d[a]/(d[a]-d[b]); h[key]=n0+len(h)
            for o,l in ks[:3]: l.append(o[a]*(1-t)+o[b]*t)
            w=a if t<.5 else b
            for o,l in ks[3:]: l.append(o[w])
        return h[key]
    for tr in kar:
        p=[]
        for i in range(3):
            a,b=tr[i],tr[(i+1)%3]
            if d[a]>=0: p.append(a)
            if (d[a]>=0)!=(d[b]>=0): p.append(ara(a,b))
        for i in range(1,len(p)-1): yeni.append([p[0],p[i],p[i+1]])
    r=dict(q); 
    for (o,l),n in zip(ks,('pos','nrm','uv','joints','weights')): r[n]=np.concatenate([o,np.array(l,o.dtype).reshape(-1,o.shape[1])]) if l else o
    r['idx']=np.concatenate([tam,np.array(yeni,I.dtype).reshape(-1,3)]); return r
def boru(yol,r,kemik,n=8,kapali=True,esneme=None):
    """nokta dizisi boyunca boru; kemik: tek kemik adı"""
    yol=np.asarray(yol,'f8'); m=len(yol); t=(np.roll(yol,-1,0)-np.roll(yol,1,0)) if kapali else np.gradient(yol,axis=0); t/=np.linalg.norm(t,axis=1,keepdims=True)+1e-9
    u=np.tile([0,1.,0],(m,1)); s=np.cross(t,u); bad=np.linalg.norm(s,axis=1)<.1; s[bad]=np.cross(t[bad],[1.,0,0]); s/=np.linalg.norm(s,axis=1,keepdims=True); u=np.cross(s,t); an=np.arange(n)/n*2*np.pi; r=np.broadcast_to(r,(m,)); e=esneme or (1,1)
    nr=(np.cos(an)[None,:,None]*s[:,None]*e[0]+np.sin(an)[None,:,None]*u[:,None]*e[1]); pos=yol[:,None]+nr*r[:,None,None]; nr/=np.linalg.norm(nr,axis=2,keepdims=True)
    I=[]
    for i in range(m if kapali else m-1):
        for j in range(n): a=i*n+j; b=i*n+(j+1)%n; c_=((i+1)%m)*n+j; d=((i+1)%m)*n+(j+1)%n; I+=[[a,c_,b],[b,c_,d]]
    N=m*n; J=np.zeros((N,4),int); J[:,0]=IX[kemik]; W4=np.zeros((N,4),'f4'); W4[:,0]=1
    return dict(pos=pos.reshape(-1,3),nrm=nr.reshape(-1,3),uv=np.stack([np.repeat(np.arange(m)/m*6,n),np.tile(np.arange(n)/n,m)],1),joints=J,weights=W4,idx=np.array(I),morphs=None)
def ekle_p(*L):
    o=0; I=[]
    for q in L: I.append(q['idx']+o); o+=len(q['pos'])
    r={k:np.concatenate([q[k] for q in L]) for k in('pos','nrm','uv','joints','weights')}; r['idx']=np.concatenate(I); r['morphs']=None; return r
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
        if p['meta']['kind']!='shoes' and (isalt.all() or not isalt.any()) and oid.startswith(('male_c','female_c')): isalt=pv[:,1]<waist-.55  # tek parça ağ: kemer çizgisinden ayır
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
                    col=np.array(dye[nm]); ref=np.percentile(L[sel],85) if sel.any() else 1.; q=np.clip(L/max(ref,.05),0,1.12)
                    q=q**dye.get('kontrast',1.)
                    if nm=='ust' and dye.get('serit'):  # göğüs/kol şeridi (eşofman)
                        pass
                    a[sel]=(q[...,None]*col)[sel]
            if dye.get('desen'):
                yy,xx=np.mgrid[0:sz,0:sz]/sz; f=dye['desen']; sel=(m>.75)
                if f=='kare': w=((np.sin(xx*220)>.2)*.5+(np.sin(yy*220)>.2)*.5); a[sel]*=(.45+.75*w[...,None])[sel]
                if f=='cizgi': w=(np.sin(xx*330)>.55); a[sel]=(a*(1-w[...,None]*.8)+w[...,None]*.8*np.array(dye.get('desen_renk',(.9,.9,.9))))[sel]
                if f=='enine': w=(np.sin(yy*170)>.0); a[sel]=(a*(1-w[...,None]*.9)+w[...,None]*.9*np.array(dye.get('desen_renk',(.9,.9,.9))))[sel]
            if not dye.get('ham') and 'ust' in dye and 'alt' in dye: # boyasız kenar ve zemini en yakın kumaşla doldur (dikişte açık çizgi kalmasın)
                from scipy.ndimage import distance_transform_edt,binary_erosion
                dl=binary_erosion((m>.75)|(m<.25),iterations=4); _,(iy,ix)=distance_transform_edt(~dl,return_indices=True); a=a[iy,ix]
            tx=save(a,f'{name}_k{k}.jpg',88)
        else: tx=shared(src,'o_'+src.replace('.png','.jpg'),sz)
        nm=shared(mat['normal'],'o_'+mat['normal'],sz) if 'normal' in mat else None
        rg=dye.get('rough',mat['roughness']) if dye else mat['roughness']
        M=g.mat(f'K_{oid}_{part}',tex=tx,normal=nm,rough=rg,metal=0,double=True)
        infl=dye.get('sisir',0) if dye else 0
        nr=normals(pv,t); pv=pv+nr*infl; q=split(P(pv),nr,pw(p),t,u,p['uv']); parts.append(('Kiyafet%d'%k,q,M,None))
        if k==0 and c.get('kat'): # üst katman: yelek / açık ceket / önlük
            K=c['kat']; tip=K['tip']; sw=top4(pw(p)); kol=np.isin(sw[0][:,0],[IX[b+S] for b in('Kol','OnKol','El') for S in 'LR']); ust=~isalt
            hh=pv[:,1]; et=K.get('etek',-.9); tt=t[(ust[t]).all(1)]; uu=u[(ust[t]).all(1)]
            of=K.get('ofs',.09); bx=np.array([v[BM['joints'][bh['upperarm01.'+S]]].mean(0) for S in 'LR']); ob=np.abs(bx[:,0]).mean()
            of=of*np.ones(len(pv))
            if tip=='sisme': of=of+.075*np.abs(np.sin((hh-waist)*np.pi/1.05))**.6
            of=of*np.interp(np.abs(pv[:,0]),[ob-.35,ob+.05,ob+.7],[1,.45,.75])
            o2=pv+nr*(of[:,None]-infl); n2=normals(o2,tt); q2=split(o2,n2,pw(p),tt,uu,p['uv']); zc=v[BM['joints'][bh['spine02']]].mean(0)[2]; top=v[BM['joints'][bh['neck01']]].mean(0)[1]
            ar0,ar1=K.get('aralik',(.42,.62)); fn=lambda X:np.where(X[:,2]>zc-.1,np.abs(X[:,0])-np.interp(X[:,1],[waist-1.,waist+.5,top-.2],[ar1,ar0,ar0*1.25]),9.)
            if ar0>0: q2=kirp(q2,fn)
            if ar0>0: # kıvrılmış ön kenar (klapa / fermuar payı)
                ke=np.where(np.abs(fn(q2['pos']))<1e-5)[0]
                for yn in(1,-1):
                    e_=ke[q2['pos'][ke,0]*yn>0]; e_=e_[np.argsort(q2['pos'][e_,1])]; Y_=q2['pos'][e_]; 
                    if len(e_)<6: continue
                    sec_=[e_[0]]
                    for i_ in e_[1:]:
                        if q2['pos'][i_,1]-q2['pos'][sec_[-1],1]>.12: sec_.append(i_)
                    if len(sec_)<5: continue
                    yl=q2['pos'][sec_]; yl=np.stack([np.convolve(np.r_[yl[0,j],yl[:,j],yl[-1,j]],[.25,.5,.25],'valid') for j in range(3)],1); tt_=np.linspace(0,1,len(yl)); kl=.085 if tip=='ceket' else .04
                    b_=boru(yl+[yn*.02,0,.012],np.interp(tt_,[0,.45,.88,1],[.022,.03,kl,.03]),'UstGogus',8,False,(1.15,.34)); b_['joints']=np.repeat(q2['joints'][sec_],8,0); b_['weights']=np.repeat(q2['weights'][sec_],8,0); b_['uv']=np.repeat(q2['uv'][sec_],8,0); _kn=globals().setdefault('_kenar',[]); _kn.append(b_)
            if tip in('yelek','sisme'): q2=kirp(q2,lambda X:ob-.02+np.clip((X[:,1]-top+.9)*.10,-.1,.1)-np.abs(X[:,0]))
            for b_ in globals().pop('_kenar',[]): q2=ekle_p(q2,b_)
            q2['pos']=P(q2['pos']); L=lum(im(R+'textures/'+mat.get('solid',src),512)); L=np.clip(L/max(np.percentile(L,70),.05),.35,1.15); al=np.array(K['renk'])[None,None]*L[...,None]
            if K.get('desen')=='kare': yy,xx=np.mgrid[0:512,0:512]/512; al=al*(.35+.75*((np.sin(xx*150)>0)*.5+(np.sin(yy*150)>0)*.5))[...,None]
            M2=g.mat('K_kat',tex=save(al,f'{name}_kat.jpg',88),normal=nm,rough=K.get('rough',.8),double=True); parts.append(('Kat',q2,M2,None)); q=q2
            if tip=='ceket' and K.get('yaka',1): globals()['_yaka']=(M2,ar0)
        ust_p=globals().setdefault('_u',{}); 
        if k==0: ust_p['q']=q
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
    # hacimli sakal/bıyık
    if not c.get('kadin') and c.get('hacim',1) and max(c.get('sakal',0),c.get('biyik',0))>=.45:
        sj,sb=c.get('sakal',0)>=.45,c.get('biyik',0)>=.45; st=c.get('sakal_tip','tam')+'-'+('' if sj and sb else 'j' if sj else 'b')+'x'
        # 'j' yalnız sakal, 'b' yalnız bıyık
        PP,MM=headpos(1024); xx=np.abs(PP[...,0]);yy=PP[...,1]-MM[1]; j_,m_=kil(c.get('sakal_tip','tam'),xx,yy,PP[...,2]); mk=np.maximum(j_*sj,m_*sb); mk=gaussian_filter(mk,3); uvp=np.clip((np.stack([UV[:,0],1-UV[:,1]],1)*1024).astype(int),0,1023); mv=mk[uvp[:,1],uvp[:,0]]
        sf=f&hd&(mv[FT].max(1)>.06); a,b=FV[sf],FT[sf]; t=np.concatenate([a[:,[0,1,2]],a[:,[0,2,3]]]);u=np.concatenate([b[:,[0,1,2]],b[:,[0,2,3]]]); NK=c.get('kil_kat',4); uz=c.get('kil_uz',.035+.05*max(c.get('sakal',0)*sj,.6*sb)); hk=np.array(c.get('sakal_renk',c.get('sac_renk',(.09,.065,.05))))*1.5; qs=[]
        for kk in range(NK):
            q=split(P(v+(n_all+[0,-.35,0])*uz*(kk+1)/NK),n_all,W,t,u,UV,[(x-v)*sc for x in vm]); parts.append((f'Kil{kk}',q,g.mat('Kil',tex=sakal_doku(st,uz,kk,NK),color=(*np.clip(hk+.01,0,1),1),rough=.75,alpha='MASK',double=True,cutoff=.42),morN))
    # göz, diş, dil, kaş, kirpik, saç
    def add(nm_,f_,M,mo,pick=None,infl=0):
        p=proxy(f_); pv=fit(p,v); t,u=tris(p['fs'],p['fv'],p['ft']); nr=normals(pv,t); w=pw(p)
        if nm_=='Goz': w[:]=0; w[pv[:,0]>0,IX['GozL']]=1; w[pv[:,0]<=0,IX['GozR']]=1
        parts.append((nm_,split(P(pv+nr*infl),nr,w,t,u,p['uv'],[(fit(p,x)-pv)*sc for x in vm] if mo else None),M,morN if mo else None))
    add('Goz','proxies/eyes_low-poly.pack',g.mat('Goz',tex=shared(f"eyes_{c.get('goz','brown')}.png",f"goz_{c.get('goz','brown')}.png",512),rough=.12),False)
    add('Dis','proxies/teeth_teeth_base.pack',g.mat('Dis',tex=shared('teeth_teeth_base.png','dis.png',256),rough=.35,color=(.75,.72,.66,1),alpha='MASK'),True)
    kc=np.array(c.get('kas_renk',c.get('sac_renk',(.09,.065,.05))))
    def dark(a): r=a.copy(); r[...,:3]=np.clip(lum(a)[...,None]*.6+.35,0,1); r[...,3]=np.clip(r[...,3]*1.9,0,1); return r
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
    # ---- aksesuarlar
    ey_=np.array([v[BM['joints'][bh['eye.'+S]]].mean(0) for S in 'LR']); E=np.array([0,ey_[:,1].mean(),ey_[:,2].mean()]); gx=np.abs(ey_[:,0]).mean(); kf=np.where((REG!=255)&(W[:,IX['Kafa']]>.6)&~np.isin(REG,[4,5,6]))[0]
    if c.get('sapka_tip'):
        tp=c['sapka_tip']; tepe=v[kf,1].max(); hf=body&hd; a,b=FV[hf],FT[hf]; t=np.concatenate([a[:,[0,1,2]],a[:,[0,2,3]]]);u=np.concatenate([b[:,[0,1,2]],b[:,[0,2,3]]]); zo,za=v[kf,2].max(),v[kf,2].min(); zm=(zo+za)/2
        dz={'bere':(.62,.05),'kasket':(.80,.42),'takke':(1.02,.80)}[tp]; ses_=lambda X:X[:,1]-(E[1]+np.interp(X[:,2],[za,zo],[dz[1],dz[0]]))
        kal={'bere':.13,'kasket':.15,'takke':.10}[tp]; me=np.array([0,E[1]+.6,zm]); dv=v-me; dv/=np.linalg.norm(dv,axis=1,keepdims=True)+1e-9; o2=v+(n_all*.35+dv*.65)*kal
        kulak=np.zeros(NV,bool); kulak[kf]=np.abs(v[kf,0])>np.percentile(np.abs(v[kf,0]),97); 
        o2[:,0]=np.sign(o2[:,0])*np.minimum(np.abs(o2[:,0]),np.percentile(np.abs(v[kf][v[kf,1]>E[1]+.7][:,0]),99)+kal)
        if tp=='kasket': o2[:,1]=np.maximum(np.where(o2[:,1]>tepe-.15,tepe-.15+(o2[:,1]-tepe+.15)*.7,o2[:,1]),v[:,1]+.05); o2[:,2]+=np.clip((o2[:,1]-E[1]-.6)*.10,0,.2)
        if tp=='bere': o2[:,1]+=np.clip(o2[:,1]-tepe+.5,0,1)*.22
        q=kirp(split(o2,normals(o2,t),W*0+np.eye(len(BN))[IX['Kafa']],t,u,UV),ses_); q['morphs']=None; pr_=[q]
        an=np.linspace(0,2*np.pi,49)[:-1]; al_=q['pos']; band=[]
        for th in an:
            dd=np.array([np.sin(th),np.cos(th)]); w=al_[:,[0,2]]-[0,zm]; kos=w@dd/np.maximum(np.linalg.norm(w,axis=1),1e-6); ok=(kos>.985)&(np.abs(ses_(al_))<.22); rr=np.max((w@dd)[ok]) if ok.any() else .8; X=np.array([[dd[0]*rr,0,zm+dd[1]*rr]]); band.append([X[0,0],E[1]+np.interp(X[0,2],[za,zo],[dz[1],dz[0]])+.05,X[0,2]])
        pr_.append(boru(band,.045 if tp!='bere' else .05,'Kafa',6,True,(.5,1.3 if tp!='bere' else 2.4)))
        if tp=='kasket': # siperlik
            bz=np.array(band); on=bz[(bz[:,2]>zo-.55)]; on=on[np.argsort(on[:,0])]; V_=[]; U_=[]
            for i,x in enumerate(on): 
                w=1-(x[0]/max(abs(on[:,0]).max(),.1))**2
                for h_ in (0,.5,1): V_.append(x+[0,.0-.10*h_*h_-.06*h_,.50*w**.6*h_]); U_.append([i/len(on),h_])
            V_=np.array(V_); n_=len(on); I_=[]
            for i in range(n_-1):
                for j in range(2): a0=i*3+j; I_+=[[a0,a0+1,a0+3],[a0+1,a0+4,a0+3]]
            J_=np.zeros((len(V_),4),int); J_[:,0]=IX['Kafa']; W_=np.zeros((len(V_),4),'f4'); W_[:,0]=1; I_=np.array(I_); pr_.append(dict(pos=V_,nrm=np.abs(normals(V_,I_))*[0,1,.2]+[0,.01,0],uv=np.array(U_),joints=J_,weights=W_,idx=I_))
        q=ekle_p(*pr_); q['pos']=P(q['pos']); 
        if not os.path.exists(TEX+'orgu.jpg'): yy_,xx_=np.mgrid[0:256,0:256]/256; save(np.repeat((.72+.2*np.abs(np.sin(xx_*np.pi*48))*(.7+.3*np.sin(yy_*np.pi*96)))[...,None],3,2),'orgu.jpg')
        parts.append(('Sapka',q,g.mat('K_sapka',tex='doku/orgu.jpg',color=(*c.get('sapka_renk',(.08,.08,.09)),1),rough=.92,double=True),None))
    if c.get('gozluk'):
        gz=c['gozluk']; zc=v[kf][(np.abs(v[kf,0])<gx+.15)&(np.abs(v[kf,0])>gx-.15)&(np.abs(v[kf,1]-E[1])<.16)][:,2].max()+.075; rx,ry=(.235,.17) if gz=='gunes' else (.20,.165); an=np.linspace(0,2*np.pi,29)[:-1]; L_=[]; cam=[]
        for s_ in(1,-1):
            pt=np.stack([s_*gx+np.sign(np.cos(an))*np.abs(np.cos(an))**.8*rx,E[1]-.01+np.sign(np.sin(an))*np.abs(np.sin(an))**.8*ry,zc-.10*(np.abs(np.cos(an)*rx+gx)-gx+.1)],1); L_.append(boru(pt,.014 if gz!='gunes' else .02,'Kafa',6)); L_.append(boru([[s_*(gx+rx),E[1]+.03,zc-.05],[s_*(gx+rx+.12),E[1]+.03,zc-.22],[s_*(np.abs(v[kf][np.abs(v[kf,1]-E[1])<.2][:,0]).max()*.93),E[1]+.02,E[2]-.75],[s_*(np.abs(v[kf][np.abs(v[kf,1]-E[1])<.2][:,0]).max()*.90),E[1]-.10,E[2]-1.0]],.013,'Kafa',5,False))
            C_=np.vstack([pt.mean(0)+[0,0,.02],pt]); I_=np.array([[0,i+1,(i+1)%28+1] for i in range(28)]); cam.append(dict(pos=C_,nrm=np.tile([0,0,1.],(29,1)),uv=np.zeros((29,2)),joints=np.tile([IX['Kafa'],0,0,0],(29,1)),weights=np.tile([1.,0,0,0],(29,1)).astype('f4'),idx=I_))
        L_.append(boru([[gx-rx+.01,E[1]+.05,zc],[0,E[1]+.075,zc+.02],[-gx+rx-.01,E[1]+.05,zc]],.014,'Kafa',5,False)); q=ekle_p(*L_); q['pos']=P(q['pos']); parts.append(('Gozluk',q,g.mat('Cerceve',color=(*c.get('cerceve',(.05,.045,.04)),1),rough=.35,metal=.4),None)); q=ekle_p(*cam); q['pos']=P(q['pos'])
        parts.append(('Cam',q,g.mat('Cam',color=(.02,.02,.025,.88) if gz=='gunes' else (.8,.85,.9,.10),rough=.05,metal=.0,alpha='BLEND',double=True),None))
    def cevre(yk,ony,bosluk,n=56): # boyun çevresinde yüzeyi izleyen yol
        X=np.concatenate([v[(REG!=255)&~np.isin(REG,[4,5,6])],_u['q']['pos']/sc+[0,y0,0]]); X=X[np.abs(X[:,1]-yk)<1.6]; o=v[BM['joints'][bh['neck01']]].mean(0); yl=[]
        for th in np.linspace(0,2*np.pi,n+1)[:-1]:
            dd=np.array([np.sin(th),np.cos(th)]); yy_=yk-ony*max(0,np.cos(th))**1.5; w=X[:,[0,2]]-o[[0,2]]; rr=w@dd; kos=rr/np.maximum(np.linalg.norm(w,axis=1),1e-6); ok=(kos>.975)&(np.abs(X[:,1]-yy_)<.09); yl.append([rr[ok].max() if ok.any() else np.nan,th,yy_])
        yl=np.array(yl); b_=np.isnan(yl[:,0]); yl[b_,0]=np.interp(np.where(b_)[0],np.where(~b_)[0],yl[~b_,0]); rr=yl[:,0]; rr=np.convolve(np.r_[rr[-2:],rr,rr[:2]],[.1,.2,.4,.2,.1],'valid')+bosluk; return np.stack([o[0]+np.sin(yl[:,1])*rr,yl[:,2],o[2]+np.cos(yl[:,1])*rr],1)
    ny=v[BM['joints'][bh['neck01']]].mean(0)[1]
    if c.get('kat') and c['kat']['tip'] in('ceket','sisme') and not c.get('atki'): # yaka
        M2=next(m for n_,_,m,_ in parts if n_=='Kat'); kl=.13 if c['kat']['tip']=='ceket' else .17; A=cevre(ny+.26,.55,.04,60); A=A[7:-6]; q=boru(A,np.interp(np.arange(len(A)),[0,6,len(A)-7,len(A)-1],[.03,kl,kl,.03]),'UstGogus',8,False,(.32,1.35)); q['uv']=q['uv']*.1+.3; q['pos']=P(q['pos']); parts.append(('Yaka',q,M2,None))
    if c.get('zincir'): q=boru(cevre(ny+.28,c.get('zincir_uz',.95),.03,110),np.tile([.020,.011],55),'UstGogus',5); q['pos']=P(q['pos']); parts.append(('Zincir',q,g.mat('Zincir',color=(.83,.62,.22,1) if c['zincir']=='altin' else (.75,.76,.78,1),rough=.28,metal=1.),None))
    if c.get('atki'):
        A=cevre(ny+.34,.42,.05); q=ekle_p(boru(A,.17,'Boyun',9,True,(.75,1.1)),boru(A-[0,.22,0]+(A-A.mean(0))*[.10,0,.10],.15,'UstGogus',9,True,(.8,1.))); q['pos']=P(q['pos'])
        if not os.path.exists(TEX+'posu.jpg'): yy_,xx_=np.mgrid[0:256,0:256]/256; d_=((np.sin(xx_*np.pi*24)*np.sin(yy_*np.pi*24))>.15).astype('f4'); save(np.repeat((.18+.75*(1-d_))[...,None],3,2),'posu.jpg')
        parts.append(('Atki',q,g.mat('K_atki',tex='doku/posu.jpg',color=(*c['atki'],1),rough=.95,double=True),None))
    if c.get('saat'):
        a_,b_=v[BM['joints'][bh['lowerarm01.L']]].mean(0),v[BM['joints'][bh['wrist.L']]].mean(0); ax=(b_-a_)/np.linalg.norm(b_-a_); m_=b_-ax*.18; X=np.concatenate([v[REG!=255],_u['q']['pos']/sc+[0,y0,0]]); w=X-m_; ya=np.abs(w@ax)<.10; w=w[ya&(np.linalg.norm(w,axis=1)<.7)]; e1=np.cross(ax,[0,0,1.]); e1/=np.linalg.norm(e1); e2=np.cross(ax,e1); yl=[]
        for th in np.linspace(0,2*np.pi,25)[:-1]: dd=e1*np.cos(th)+e2*np.sin(th); rr=w@dd; yl.append(m_+dd*((rr.max() if len(rr) else .3)+.02))
        q=boru(yl,.05,'OnKolL',6,True,(1.4,.5)); q['pos']=P(q['pos']); parts.append(('Saat',q,g.mat('Saat',color=(.72,.73,.75,1),rough=.25,metal=1.),None))
    # düğümler
    lift=-sole; jp=jp+[0,lift,0]
    rel=[jp[i]-(jp[PAR[i]] if PAR[i]>=0 else 0) for i in range(len(BN))]
    for i,n in enumerate(BN):
        ch=[j for j in range(len(BN)) if PAR[j]==i]; g.node(n,translation=[float(x) for x in rel[i]],**({'children':ch} if ch else {}))
    ib=np.tile(np.eye(4,dtype='f4'),(len(BN),1,1)); ib[:,3,:3]=-jp
    g.j['skins'].append(dict(joints=list(range(len(BN))),skeleton=0,inverseBindMatrices=g.acc(ib.reshape(-1,16),'MAT4')))
    ns=[0]; tc=0
    for nm_,q,M,mo in parts:
        if not len(q['idx']) or not len(q['pos']): print('BOŞ PARÇA',name,nm_); continue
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
