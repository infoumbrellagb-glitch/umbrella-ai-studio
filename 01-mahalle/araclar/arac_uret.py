"""Parametrik araç üretici (özgün tasarımlar; marka logosu yok). İleri yön +Z, sol +X."""
import numpy as np,os,math
from scipy.interpolate import PchipInterpolator as PC
from glb import Glb
O=os.path.join(os.path.dirname(os.path.abspath(__file__)),'../oyun/varliklar/arac/'); os.makedirs(O,exist_ok=True)
MT={'Boya':((1,1,1,1),.28,.25),'Cam':((.03,.04,.05,.55),.04,0),'Siyah':((.03,.03,.032,1),.55,0),'Krom':((.75,.76,.78,1),.18,1.),'Far':((.9,.92,.95,1),.08,.1),'Stop':((.55,.02,.02,1),.12,0),'Sinyal':((.9,.4,.03,1),.15,0),'Lastik':((.028,.028,.03,1),.9,0),'Jant':((.55,.56,.58,1),.3,.85),'Ic':((.06,.058,.06,1),.75,0),'Deri':((.16,.13,.11,1),.6,0),'Plaka':((.95,.95,.95,1),.5,0),'Beyaz':((.93,.93,.93,1),.35,0),'Mavi':((.02,.08,.45,1),.3,0),'Kirmizi':((.75,.02,.03,1),.3,0),'TepeMavi':((.05,.1,.9,1),.2,0),'TepeKirmizi':((.9,.03,.03,1),.2,0),'Taksi':((1,.75,.05,1),.4,0)}
class B:
    def __init__(s): s.g={}
    def tri(s,node,mat,P,T,N=None):
        P=np.asarray(P,float);T=np.asarray(T,int)
        if N is None:
            n=np.cross(P[T[:,1]]-P[T[:,0]],P[T[:,2]]-P[T[:,0]]); N=np.zeros_like(P); [np.add.at(N,T[:,i],n) for i in range(3)]; N/=np.maximum(np.linalg.norm(N,axis=1,keepdims=True),1e-9)
        q=s.g.setdefault(node,{}).setdefault(mat,[[],[],[],0]); q[0].append(P);q[1].append(N);q[2].append(T+q[3]);q[3]+=len(P)
    def grid(s,node,mat,G,flip=False,mask=None,N=None):
        h,w=G.shape[:2]; i=np.arange(h*w).reshape(h,w); a,b,c,d=i[:-1,:-1],i[:-1,1:],i[1:,1:],i[1:,:-1]; q=np.stack([a,b,c,d],-1).reshape(-1,4)
        if mask is not None: q=q[mask.reshape(-1)]
        if flip: q=q[:,::-1]
        s.tri(node,mat,G.reshape(-1,3),np.concatenate([q[:,[0,1,2]],q[:,[0,2,3]]]),N)
    def box(s,node,mat,c,e,bev=.0):
        c=np.array(c);e=np.array(e)/2; 
        for ax in range(3):
            for sg in(-1,1):
                u,v=[k for k in range(3) if k!=ax]; P=[]
                for a,b in((-1,-1),(1,-1),(1,1),(-1,1)): p=np.zeros(3);p[ax]=sg*e[ax];p[u]=a*(e[u]-bev);p[v]=b*(e[v]-bev);P.append(c+p)
                n=np.cross(P[1]-P[0],P[2]-P[0]); t=[[0,1,2],[0,2,3]] if n[ax]*sg>0 else [[0,2,1],[0,3,2]]; s.tri(node,mat,P,t)
    def rbox(s,node,mat,c,e,r=.05,n=4,rot=0.):
        """yuvarlatılmış kutu (süperküre)"""
        c=np.array(c);e=np.array(e)/2; u=np.linspace(-np.pi,np.pi,4*n+1);v=np.linspace(-np.pi/2,np.pi/2,2*n+1); U,V=np.meshgrid(u,v); d=np.stack([np.cos(V)*np.sin(U),np.sin(V),np.cos(V)*np.cos(U)],-1); r=np.minimum(r,e.min()); G=np.sign(np.round(d,6))*(e-r)+d*r
        if rot: ca,sa=math.cos(rot),math.sin(rot); G=np.stack([G[...,0],G[...,1]*ca-G[...,2]*sa,G[...,1]*sa+G[...,2]*ca],-1)
        s.grid(node,mat,G+c)
    def lathe(s,node,mat,c,prof,n=24,ax='x',flip=False):
        a=np.linspace(0,2*np.pi,n+1); p=np.array(prof,float); G=np.stack([np.stack([np.full(n+1,q[0]),q[1]*np.cos(a),q[1]*np.sin(a)],-1) for q in p]); 
        if ax=='y': G=G[...,[1,0,2]];flip=not flip
        if ax=='z': G=G[...,[1,2,0]]
        s.grid(node,mat,G+np.array(c),flip)
    def tube(s,node,mat,pts,r,n=8):
        P=np.array(pts,float); G=[]
        for i,p in enumerate(P):
            d=P[min(i+1,len(P)-1)]-P[max(i-1,0)]; d/=np.linalg.norm(d); u=np.cross(d,[0,1,0] if abs(d[1])<.9 else [1,0,0]);u/=np.linalg.norm(u);v=np.cross(d,u); a=np.linspace(0,2*np.pi,n+1); G.append(p+r*(np.cos(a)[:,None]*u+np.sin(a)[:,None]*v))
        s.grid(node,mat,np.array(G),True)
    def save(s,ad,piv={},ext=None):
        g=Glb(); mi={}; ns=[]; t=0
        for nd,ms in s.g.items():
            pv=np.array(piv.get(nd,(0,0,0)),float); ps=[]
            for m,(P,N,T,_) in ms.items():
                if m not in mi: c,ro,me=MT[m]; mi[m]=g.mat(m,color=c,rough=ro,metal=me,alpha='BLEND' if m=='Cam' else None,double=m!='Cam')
                P=np.concatenate(P)-pv;N=np.concatenate(N);T=np.concatenate(T); a=np.linalg.norm(np.cross(P[T[:,1]]-P[T[:,0]],P[T[:,2]]-P[T[:,0]]),axis=1); T=T[a>1e-9]; t+=len(T); ps.append(g.prim(P,N,np.stack([P[:,2]*.5,-P[:,1]*.5],1),T,mi[m]))
            ns.append(g.node(nd,mesh=g.mesh(nd,ps),translation=[float(x) for x in pv]))
        g.j['scenes'][0]['nodes']=ns; g.save(O+ad+'.glb'); print(ad,t)
def lp(a,b,t): return a+(b-a)*t
def araba(ad,L=4.75,W=1.8,H=1.43,dt=2.83,r=.325,on=.0,pr=None,**k):
    """pr: profil anahtarları"""
    s=B(); hw=W/2; p=dict(kaput=.86,burun=.70,bel=.93,bagaj=1.0,kuyruk=.93,alt=.22,zf0=.92,zf1=.25,zr1=-1.05,zr0=-1.72,yuv=.22,kapi=2,tum=.76,krs='sedan',boy_b=.04); p.update(pr or {})
    zf=dt/2+on; zb=-dt/2+on; e=L/2
    K=[(-e,p['kuyruk']-(.10 if p['krs']=='sedan' else .01)),(-e+.12,p['kuyruk']),(p['zr0'],p['bagaj']),(p['zr1'],p['bel']+.02),(0,p['bel']),(p['zf0'],p['kaput']+.05),(e-.55,lp(p['kaput'],p['burun'],.45)),(e-.1,p['burun']),(e,p['burun']-.07)]
    if p['zr0']<-e+.16: K.pop(1)
    if p['zf0']>e-.6: K=[q for q in K if q[0]!=e-.55]
    belt=PC([q[0] for q in K],[q[1] for q in K])
    wd=lambda z:hw*(1-.5*np.clip((np.abs(z)-(e-p['yuv']*1.6))/(p['yuv']*1.6),0,1)**2.6*(.55))*(1-.035*np.clip(np.abs(z)/e,0,1)**2)
    bot=PC([-e,-e+.35,-e+.7,e-.7,e-.3,e],[p['alt']+.12,p['alt']+.02,p['alt'],p['alt'],p['alt']+.0,p['alt']+.04])
    # yan yüzey: v 0..1 alttan bele
    vs=np.array([0,.06,.16,.28,.40,.52,.62,.72,.80,.88,.94,1.]); sh=PC([0,.08,.3,.55,.78,.86,.95,1],[.93,.975,.995,1.,.992,.984,.965,.93])
    kr=p['boy_b']
    def side(z,v): y0,y1=bot(z),belt(z); y=y0+(y1-y0)*v; w=wd(z)*sh(v); w=w-kr*0*np.exp(-((v-.80)/.03)**2); return np.stack(np.broadcast_arrays(w,y,z),-1)
    zs=np.unique(np.concatenate([np.linspace(-e,e,int(L/.075)),[-e+.02,-e+.05,-e+.09,e-.02,e-.05,e-.09],zf+np.linspace(-.45,.45,25),zb+np.linspace(-.45,.45,25)])); vv=np.unique(np.concatenate([vs,np.linspace(0,.75,16)]))
    Z,V=np.meshgrid(zs,vv); G=side(Z,V); R=r+.055; msk=np.ones((len(vv)-1,len(zs)-1),bool); cy=r
    for c in(zf,zb):
        d=np.hypot(G[...,2]-c,G[...,1]-cy); ins=d<R; near=(d<R+.05)&~ins
        f=ins&(d>R-.075); 
        for A in(f,near): 
            sc=(R/np.maximum(d,1e-6))[...,None]; tgt=np.stack([G[...,0],cy+(G[...,1]-cy)*sc[...,0],c+(G[...,2]-c)*sc[...,0]],-1)
            if A is f: G[A]=tgt[A]
            else: G[A]=lp(tgt[A],G[A],.35)
        i2=ins&~f; msk&=~(i2[:-1,:-1]|i2[1:,:-1]|i2[:-1,1:]|i2[1:,1:]); fl=np.exp(-((np.hypot(G[...,2]-c,G[...,1]-cy)-R)/.05)**2)*.014; G[...,0]+=fl
        a=np.linspace(-.35,np.pi+.35,20); y=np.maximum(cy+R*np.sin(a),p['alt']); zz=c+R*np.cos(a); xw=np.array([wd(c)*.985]*20); inn=np.stack([np.stack([xw,y,zz],-1),np.stack([xw-.24,y,zz],-1)]); 
        for sx in(1,-1): q=inn*[sx,1,1]; s.grid('Govde','Ic',q,sx<0); s.grid('Govde','Ic',np.stack([q[1],np.stack([q[1][:,0],np.full(20,cy),np.full(20,c)],-1)]),sx<0)
    # kapı bölgeleri
    dz=[p['zf0']-.12]; zbp=p.get('zb',-.12); doors=[('Kapi1',zbp,dz[0],.10)]; 
    if p['kapi']==4 or p['kapi']==2 and p['krs']=='sedan': doors.append(('Kapi2',max(zb+R*.62,p['zr1']-.02),zbp,.10))
    if p.get('tek'): doors=doors[:1]
    cz=(zs[:-1]+zs[1:])/2; cv=(vv[:-1]+vv[1:])/2; CZ,CV=np.meshgrid(cz,cv); rem=msk.copy()
    for sx,sn in((1,'L'),(-1,'R')):
        GG=G*[sx,1,1]; rem=msk.copy()
        for nm,a,b,v0 in doors:
            m=msk&(CZ>a)&(CZ<b)&(CV>v0); 
            if nm=='Kapi2': d=np.hypot(CZ-zb,(bot(CZ)+(belt(CZ)-bot(CZ))*CV)-cy); m&=d>R+.03
            rem&=~m; s.grid(nm+sn,'Boya',GG,sx<0,m); GI=GG.copy(); GI[...,0]-=sx*.07; s.grid(nm+sn,'Ic',GI,sx>0,m)
            # kapı aralığı çizgileri + kol
            for zz in(a,b):
                q=np.array([side(zz,v) for v in np.linspace(max(v0,.1),.995,12)]); 
                if nm=='Kapi2' and zz==a: q=q[np.hypot(q[:,2]-zb,q[:,1]-cy)>R+.03]
                if len(q)<2: continue
                q=q*[sx,1,1]; g2=np.stack([q+[sx*.0025,0,-.004],q+[sx*.0025,0,.004]]); s.grid('Govde','Siyah',g2,sx>0)
            q=np.array([side(z,v0) for z in np.linspace(a,b,10)])*[sx,1,1]; s.grid('Govde','Siyah',np.stack([q+[sx*.0025,-.004,0],q+[sx*.0025,.004,0]]),sx<0)
            h=side(a+.16,.80); s.rbox(nm+sn,p.get('kol','Boya'),(sx*(h[0]+.012),h[1],a+.17),(.03,.028,.17),.012,2)
        s.grid('Govde','Boya',GG,sx<0,rem)
        # çıta
        if p.get('cita',1): q=[]; zz=np.linspace(zb+R+.03,zf-R-.03,16); a_=np.array([side(z,p.get('citav',.45)) for z in zz])*[sx,1,1]; s.grid('Govde',p.get('citam','Siyah'),np.stack([a_+[sx*.0,-.03,0],a_+[sx*.014,-.024,0],a_+[sx*.014,.024,0],a_+[0,.03,0]]),sx<0)
        # marşpiyel
        q=np.array([side(z,.0) for z in np.linspace(zb+R,zf-R,8)])*[sx,1,1]; s.grid('Govde','Siyah',np.stack([q+[-sx*.12,-.02,0],q+[sx*.005,-.02,0],q+[sx*.012,.06,0]]),sx<0)
        # ayna
        m=side(p['zf0']-.28,1.); s.rbox('Kapi1'+sn,p.get('ayna','Boya'),(sx*(m[0]+.13),m[1]+.09,p['zf0']-.30),(.2,.13,.10),.045,3); s.box('Kapi1'+sn,'Siyah',(sx*(m[0]+.03),m[1]+.05,p['zf0']-.30),(.08,.04,.05)); s.box('Kapi1'+sn,'Krom',(sx*(m[0]+.13),m[1]+.09,p['zf0']-.352),(.15,.09,.004))
    # üst yüzeyler: kaput, bagaj (bel hattından ortaya)
    def deck(z0,z1,n,cr,node='Govde'):
        z=np.linspace(z0,z1,n); u=np.linspace(-1,1,15); Zz,Uu=np.meshgrid(z,u,indexing='ij'); w=wd(Zz)*.93; y=belt(Zz)+cr*(1-np.abs(Uu)**2.6)*np.clip((e-np.abs(Zz))/.35,0.05,1); s.grid(node,'Boya',np.stack([Uu*w,y,Zz],-1),True); return w
    deck(p['zf0']-.12,e,26,p.get('kb',.055)); 
    if p['krs'] in('sedan','kamyonet'): deck(-e,p['zr0']+.12,16,.03) if p['krs']=='sedan' else None
    # panjur hattı kaput
    for sx in(1,-1):
        z=np.linspace(p['zf0'],e-.14,12); q=np.stack([sx*wd(z)*.80,belt(z)+p.get('kb',.055)*(1-.8**2.6)*np.clip((e-z)/.35,.05,1)+.003,z],-1); s.grid('Govde','Siyah',np.stack([q-[.004,0,0],q+[.004,0,0]]),True)
        z=np.linspace(p['zf0']-.1,e-.3,12); 
        if p.get('kas',1): q=np.stack([sx*wd(z)*np.linspace(.52,.34,12),belt(z)+p.get('kb',.055)*.93+.0,z],-1); s.grid('Govde','Boya',np.stack([q+[-.03,-.004,0],q+[0,.012,0],q+[.03,-.004,0]]),True)
    # ön/arka kapak
    for zc,fl in((e,False),(-e,True)):
        v=np.linspace(0,1,14); u=np.linspace(-1,1,17); Vv,Uu=np.meshgrid(v,u,indexing='ij'); q=side(np.full_like(Vv,zc),Vv); X=q[...,0]*Uu; bz=.075*(1-np.abs(Uu)**2.2)*(1 if zc>0 else -1); s.grid('Govde','Boya',np.stack([X,q[...,1],np.full_like(X,zc)+bz],-1),fl)
        # tampon
        u=np.linspace(-1,1,25); w0=wd(zc*.93)*1.012; th=np.clip((np.abs(u)-.80)/.20,0,1); X=np.sign(u)*np.minimum(np.abs(u)/.9,1)*w0*(1-.0*th); Zb=(e+.10+.03*(1-u**2)-.42*th**1.6)*(1 if zc>0 else -1); y0=p['alt']+.03; bt=p.get('tampon','Boya'); bh=p.get('tamponh',.30)
        prof=[(-.06,-.02),(0,0),(0.02,bh*.4),(.012,bh*.75),(-.05,bh)]; Gt=np.array([[ (x*(1+dz_*.05),y0+dy,z+(dz_ if zc>0 else -dz_)) for x,z in zip(X,Zb)] for dz_,dy in prof]); s.grid('Govde',bt,Gt,zc<0)
        q=Gt[2]; s.grid('Govde','Siyah',np.stack([q+[0,-.028,.004*np.sign(zc)],q+[0,-.02,.014*np.sign(zc)],q+[0,.02,.014*np.sign(zc)],q+[0,.028,.004*np.sign(zc)]]),zc<0)
    zfr=e+.078; yb=float(belt(e)); y_h=yb-.10
    st=p.get('far','yuvarlak')
    for sx in(1,-1):
        wx=float(wd(e))*.93
        if st=='yuvarlak':  # çift yuvarlak far, cam altında
            s.rbox('Govde','Siyah',(sx*(wx-.24),y_h,e+.03),(.44,.15,.10),.03,3)
            for o,q in((-.10,.062),(.09,.066)): c=(sx*(wx-.24)+sx*o*1.0,y_h,e+.082); s.lathe('Govde','Krom',c,[(-.03,q*.3),(-.01,q*.8),(.006,q)],16,'z'); s.lathe('Govde','Far',c,[(.016,0.0),(.013,q*.5),(.004,q*.92)],16,'z',True)
            s.rbox('Govde','Sinyal',(sx*(wx+.005),y_h,e-.02),(.07,.13,.12),.03,2)
        elif st=='goz': 
            for a in range(5): t=a/4; s.rbox('Govde','Far',(sx*(wx-.40+.34*t),y_h+.03*t,e+.045-.11*t**2),(.13,.15-.045*(1-t),.07),.03,3)
            s.rbox('Govde','Sinyal',(sx*(wx-.0),y_h+.06,e-.12),(.05,.05,.2),.02,2)
            for o in(-.32,-.16): s.lathe('Govde','Krom',(sx*(wx+o),y_h+.0,e+.085-(.02 if o>-.2 else 0)),[(0,.05),(.005,.055)],14,'z')
        else: 
            s.box('Govde','Krom',(sx*(wx-.21),y_h,e+.035),(.38,.17,.06)); s.box('Govde','Far',(sx*(wx-.19),y_h,e+.06),(.29,.14,.03)); s.box('Govde','Sinyal',(sx*(wx-.005),y_h,e+.02),(.06,.14,.08))
        # stoplar
        yt=float(belt(-e))-.12; tw=p.get('stopw',.36); s.rbox('Govde','Stop',(sx*(wx-tw/2+.03),yt,-e-.02),(tw,p.get('stoph',.17),.12),.03,3); s.box('Govde','Beyaz',(sx*(wx-tw+.06),yt,-e-.083),(.07,p.get('stoph',.17)*.55,.006)); s.box('Govde','Sinyal',(sx*(wx-.02),yt+.02,-e-.075),(.09,p.get('stoph',.17)*.5,.02))
    if p.get('panjur')=='cift':
        for sx in(1,-1): s.rbox('Govde','Krom',(sx*.115,y_h,zfr+.0),(.20,.16,.05),.045,4); s.rbox('Govde','Siyah',(sx*.115,y_h,zfr+.012),(.165,.128,.045),.035,4); [s.box('Govde','Krom',(sx*.115+(i-2.5)*.027,y_h,zfr+.034),(.006,.11,.01)) for i in range(6)]
        s.box('Govde','Siyah',(0,p['alt']+.12,e+.135),(.9,.10,.03)); [s.lathe('Govde','Far',(sx*.62,p['alt']+.12,e+.115),[(.02,0),(.01,.05)],12,'z',True) for sx in(1,-1)]
    else: 
        s.box('Govde','Siyah',(0,y_h,zfr-.005),(2*wx-.80,.13,.03)); [s.box('Govde','Krom',(0,y_h+(i-2)*.026,zfr+.012),(2*wx-.82,.007,.01)) for i in range(5)]; s.box('Govde','Siyah',(0,p['alt']+.12,e+.135),(.8,.09,.03))
    s.box('Govde','Plaka',(0,p['alt']+.215,e+.158),(.52,.11,.012)); yp=float(belt(-e))-.14 if not p.get('plakaalt') else p['alt']+.2; s.box('Govde','Plaka',(0,yp,-e-.092 if not p.get('plakaalt') else -e-.15),(.52,.11,.012)); s.tube('Govde','Krom',[(-.45,p['alt']+.0,-e+.3),(-.45,p['alt']+.0,-e-.09)],.032,10)
    # kabin
    wb=lambda z:float(wd(z))*.925; wr=hw*p['tum']; hh=H; z0f,z1f,z1r,z0r=p['zf0'],p['zf1'],p['zr1'],p['zr0']
    A0=np.array([wb(z0f)*.97,float(belt(z0f))-.01,z0f]);A1=np.array([wr*.93,hh-.045,z1f]);C1=np.array([wr*.93,hh-.05,z1r]);C0=np.array([wb(z0r)*.96,float(belt(z0r))-.01,z0r])
    def patch(a,b,c,d,us,vs_,bul,mats,node,flip):
        """a-b alt kenar, d-c üst kenar"""
        for i in range(len(us)-1):
            for j in range(len(vs_)-1):
                m=mats(i,j)
                if not m: continue
                U,Vv=np.meshgrid(np.linspace(us[i],us[i+1],7),np.linspace(vs_[j],vs_[j+1],4)); Q=(lp(a,b,U[...,None])*(1-Vv[...,None])+lp(d,c,U[...,None])*Vv[...,None])+bul(U,Vv); s.grid(node,m,Q,flip)
    mir=np.array([-1,1,1]); rv=lambda P:P*mir
    # ön/arka cam
    bf=lambda U,V_:np.stack([0*U,.012*(1-(2*U-1)**2),.10*(1-(2*U-1)**2)],-1); patch(rv(A0),A0,A1,rv(A1),[0,.035,.965,1],[0,.05,.95,1],bf,lambda i,j:'Cam' if i==1 and j==1 else ('Siyah' if i==1 else 'Boya'),'Govde',False)
    bk_=lambda U,V_:np.stack([0*U,.012*(1-(2*U-1)**2),-.08*(1-(2*U-1)**2)],-1); patch(C0,rv(C0),rv(C1),C1,[0,.05,.95,1],[0,.06,.93,1],bk_,(lambda i,j:'Cam' if i==1 and j==1 else ('Siyah' if i==1 else 'Boya')) if not p.get('kapali') else (lambda i,j:'Boya'),'Govde',False)
    # tavan
    u=np.linspace(-1,1,17);z=np.linspace(z1r,z1f,12); Zz,Uu=np.meshgrid(z,u,indexing='ij'); t=(Zz-z1r)/(z1f-z1r); y=hh-.045+.055*(1-np.abs(Uu)**2.4)*np.clip(np.minimum(t,1-t)/.12+.25,0,1)+.012*np.sin(np.pi*t); Zz=Zz+(1-Uu**2)*(.105*t**6-.085*(1-t)**6); s.grid('Govde','Boya',np.stack([Uu*wr*.93,y,Zz],-1),True); s.grid('Govde','Beyaz',np.stack([Uu*wr*.88,np.minimum(y-.012,hh-.05),Zz*.96],-1),False)
    # yan camlar
    sp=p.get('dir',[0,.05,.47,.53,.86,1.]); nb=p.get('camlar',[None,1,None,2,None]); 
    for sx,sn in((1,'L'),(-1,'R')):
        a,b,c,d=A0*[sx,1,1],C0*[sx,1,1],C1*[sx,1,1],A1*[sx,1,1]
        def bl(U,V_): return np.stack([sx*(.035*np.sin(np.pi*V_)*.6+.012*np.sin(np.pi*U)),.0*U-0*(1-V_)+(belt(lp(z0f,z0r,U))-lp(A0[1],C0[1],U)-.01)*(1-V_),0*U],-1)
        for i in range(len(sp)-1):
            for j,(v0,v1) in enumerate(((0,.07),(.07,.9),(.9,1))):
                gl=nb[i]; m='Cam' if gl and j==1 and gl!=9 else ('Siyah' if gl and j!=1 and gl!=9 else ('Boya' if not (gl is None and i==2) else p.get('bdirek','Siyah'))); nd='Govde' if gl in(None,3,9) else f'Kapi{gl}'+sn
                if p.get('tek') and gl==2: nd='Govde'
                U,Vv=np.meshgrid(np.linspace(sp[i],sp[i+1],7),np.linspace(v0,v1,4)); Q=(lp(a,b,U[...,None])*(1-Vv[...,None])+lp(d,c,U[...,None])*Vv[...,None])+bl(U,Vv); s.grid(nd,m,Q,sx<0)
    # iç mekân
    fy=p['alt']+.06; s.box('Govde','Ic',(0,fy,-.2),(W*.86,.04,L*.62)); s.box('Govde','Ic',(0,(fy+p['bel'])/2,p['zf0']+.02),(W*.86,p['bel']-fy-.1,.03)); s.rbox('Govde','Ic',(0,p['bel']-.09,p['zf0']-.20),(W*.82,.2,.42),.07,4); s.rbox('Govde','Siyah',(W*.2,p['bel']+.02,p['zf0']-.24),(.36,.09,.2),.04,3); s.box('Govde','Far',(W*.2,p['bel']+.0,p['zf0']-.352),(.26,.05,.004)); s.rbox('Govde','Ic',(0,fy+.2,.15),(.22,.3,1.),.05,3)
    sz=p.get('kol_z',.0); W2=W*.215
    for sx in(1,-1): koltuk(s,(sx*W2,fy+.0,sz-.08))
    if not p.get('tek'): s.rbox('Govde','Deri',(0,fy+.26,sz-1.0),(W*.78,.18,.5),.07,3); s.rbox('Govde','Deri',(0,fy+.58,sz-1.29),(W*.78,.58,.16),.07,3,-.2)
    c=np.array([W2,p['bel']-.03,p['zf0']-.50]); a=np.linspace(0,2*np.pi,21); til=.45; ring=[(.185*np.cos(q),.185*np.sin(q)*np.cos(til),.185*np.sin(q)*np.sin(til)) for q in a]; s.tube('Direksiyon','Ic',np.array(ring)+c,.014,6); s.rbox('Direksiyon','Ic',c,(.12,.10,.05),.02,2); s.box('Direksiyon','Ic',c,(.35,.03,.018)); s.tube('Govde','Ic',[c,c+[0,-.16,.35]],.025,6)
    ek=k.get('ek'); 
    if ek: ek(s,p,dict(L=L,W=W,H=H,belt=belt,wd=wd,side=side,e=e,zb=zb,zf=zf,R=R))
    piv={'Direksiyon':c}
    for sx,sn in((1,'L'),(-1,'R')): piv['Kapi1'+sn]=(sx*hw*.96,.6,doors[0][2]); piv['Kapi2'+sn]=(sx*hw*.96,.6,doors[0][1])
    s.save(ad,piv); return dict(L=L,W=W,H=H,zf=zf,zb=zb,iz=hw-.13,r=r,surucu=[W2,fy+.27,sz-.05],yolcu=[-W2,fy+.27,sz-.05],arka=[[W2*1.05,fy+.33,sz-1.0],[-W2*1.05,fy+.33,sz-1.0]] if not p.get('tek') else [],bel=p['bel'],alt=p['alt'])
def koltuk(s,c):
    x,y,z=c; s.rbox('Govde','Deri',(x,y+.24,z+.02),(.48,.16,.5),.06,3); s.rbox('Govde','Deri',(x,y+.60,z-.27),(.46,.62,.14),.06,3,-.2); s.rbox('Govde','Deri',(x,y+.99,z-.36),(.24,.17,.09),.04,2,-.2)
def teker(ad,stil,r=.325,w=.205):
    s=B(); h=w/2; ri=r*.68; s.lathe('Teker','Lastik',(0,0,0),[(-h*.8,ri),(-h,ri+.03),(-h,r-.03),(-h*.82,r-.004),(-h*.4,r),(h*.4,r),(h*.82,r-.004),(h,r-.03),(h,ri+.03),(h*.8,ri)],28,'x',True); s.lathe('Teker','Jant',(0,0,0),[(h*.86,ri+.008),(h*.86,ri-.012),(h*.5,ri-.03),(-h*.8,ri-.03)],28,'x',True); s.lathe('Teker','Siyah',(0,0,0),[(-h*.2,ri-.03),(-h*.2,0)],20,'x'); s.lathe('Teker','Jant',(0,0,0),[(h*.02,ri*.62),(h*.02,.03)],20,'x',True)
    n={'sacjant':0,'bes':5,'yedi':7,'cok':14,'yildiz':5}[stil]
    if n==0: s.lathe('Teker','Jant',(0,0,0),[(h*.45,ri-.02),(h*.3,ri*.72),(h*.62,ri*.45),(h*.62,.03),(h*.7,.028),(h*.7,0)],24,'x',True)
    for i in range(n):
        a=2*np.pi*i/n; tw={'bes':.055,'yedi':.036,'cok':.017,'yildiz':.028}[stil]
        for o in((0,) if stil!='yildiz' else (-.17,.17)):
            pts=[]; 
            for q,wx,hx in((.045,tw*.9,.72),(ri*.5,tw,.80),(ri-.015,tw*1.25,.86)):
                for sg in(-1,1): b=a+o*(q/ri)*.9; d=np.array([0,math.cos(b),math.sin(b)]);t=np.array([0,-math.sin(b),math.cos(b)]); pts.append(d*q+t*sg*wx+np.array([h*hx,0,0]))
            G=np.array(pts).reshape(3,2,3); s.grid('Teker','Jant',G,True); D=G-np.array([.035,0,0]); s.grid('Teker','Jant',np.stack([G[:,0],D[:,0]],1),False); s.grid('Teker','Jant',np.stack([D[:,1],G[:,1]],1),False)
    if n: s.lathe('Teker','Jant',(0,0,0),[(h*.5,.06),(h*.80,.055),(h*.84,.03),(h*.84,0)],16,'x',True)
    s.save(ad)
def e_taksi(s,p,q): s.rbox('Govde','Taksi',(0,q['H']+.09,-.25),(.42,.13,.16),.03,3); [s.grid('Govde','Siyah',np.array([[ (sx*(float(q['side'](z,v)[0])+.003),float(q['side'](z,v)[1]),z) for z in(z0,z0+.09)] for v in(.60+.05*(i%2),.65+.05*(i%2))]),sx>0) for sx in(1,-1) for i,z0 in enumerate(np.arange(-.9,.8,.09))]
def e_polis(s,p,q):
    s.box('Govde','Siyah',(0,q['H']+.04,-.3),(1.15,.05,.24)); s.rbox('Govde','TepeMavi',(.33,q['H']+.11,-.3),(.46,.11,.22),.04,3); s.rbox('Govde','TepeKirmizi',(-.33,q['H']+.11,-.3),(.46,.11,.22),.04,3)
    for sx in(1,-1):
        for v0,v1,m in((.50,.66,'Mavi'),(.68,.71,'Kirmizi')): z=np.linspace(q['zb']+q['R']+.02,q['zf']-q['R']-.02,18); s.grid('Govde',m,np.array([[ (sx*(float(q['side'](a,v)[0])+.003),float(q['side'](a,v)[1]),a) for a in z] for v in(v0,v1)]),sx<0)
def kasa_(s,p,q):  # kamyonet kasası
    e=q['e'];w=q['W']/2-.04; z0,z1=-e+.02,p['zr0']+.02; y=.62; s.box('Govde','Ic',(0,y,(z0+z1)/2),(w*2,.05,z1-z0)); [s.box('Govde','Boya',(sx*w,y+.2,(z0+z1)/2),(.05,.42,z1-z0)) for sx in(1,-1)]; s.box('Govde','Boya',(0,y+.2,z0),(w*2,.42,.05)); s.box('Govde','Boya',(0,y+.2,z1),(w*2,.42,.05))
def e_amb(s,p,q):
    s.box('Govde','Siyah',(0,q['H']+.03,.6),(1.2,.05,.24)); s.rbox('Govde','TepeMavi',(.35,q['H']+.1,.6),(.5,.12,.24),.04,3); s.rbox('Govde','TepeKirmizi',(-.35,q['H']+.1,.6),(.5,.12,.24),.04,3)
    for sx in(1,-1): x=sx*(q['W']/2+.004); s.box('Govde','Kirmizi',(x*.985,1.0,-.8),(.012,.16,2.2)); s.box('Govde','Kirmizi',(x*.94,1.55,-1.2),(.02,.42,.13)); s.box('Govde','Kirmizi',(x*.94,1.55,-1.2),(.02,.13,.42))
def motor():
    s=B(); r=.31
    s.tube('Govde','Siyah',[(0,.52,-.35),(0,.72,-.1),(0,.80,.35),(0,.62,.42)],.035); s.tube('Govde','Siyah',[(0,.62,.42),(0,.32,.2),(0,.30,-.15),(0,.45,-.35)],.03); s.rbox('Govde','Boya',(0,.86,.18),(.27,.24,.5),.10,5); s.rbox('Govde','Deri',(0,.84,-.38),(.27,.10,.66),.05,4); s.rbox('Govde','Boya',(0,.72,-.45),(.2,.16,.5),.07,4); s.rbox('Govde','Jant',(0,.42,.05),(.26,.34,.36),.06,3); [s.box('Govde','Jant',(0,.46+i*.035,.12),(.3,.012,.26)) for i in range(5)]; s.tube('Govde','Krom',[(-.12,.42,.2),(-.14,.24,.12),(-.17,.27,-.3),(-.17,.36,-.75)],.032,10)
    for sx in(1,-1): s.tube('Govde','Siyah',[(sx*.09,.36,-.1),(sx*.10,.31,-.62)],.02); s.tube('Govde','Krom',[(sx*.12,.76,-.4),(sx*.12,.36,-.55)],.022); s.tube('Direksiyon','Krom',[(sx*.085,.95,.36),(sx*.085,.31,.62)],.022); s.tube('Direksiyon','Siyah',[(0,1.0,.33),(sx*.18,1.04,.30),(sx*.34,1.0,.20)],.014); s.tube('Direksiyon','Lastik',[(sx*.24,1.03,.27),(sx*.36,.995,.19)],.02); s.tube('Direksiyon','Siyah',[(sx*.2,1.05,.28),(sx*.27,1.2,.27)],.008); s.rbox('Direksiyon','Siyah',(sx*.28,1.23,.27),(.12,.08,.03),.02,3); s.box('Direksiyon','Krom',(sx*.28,1.23,.253),(.1,.06,.004)); s.rbox('Govde','Sinyal',(sx*.13,.74,-.74),(.05,.05,.05),.02,2); s.box('Govde','Siyah',(sx*.16,.33,-.02),(.1,.02,.04))
    s.lathe('Direksiyon','Krom',(0,.90,.42),[(-.08,.04),(-.02,.09),(.03,.095)],18,'z'); s.lathe('Direksiyon','Far',(0,.90,.42),[(.045,0),(.035,.06),(.028,.092)],18,'z',True); s.rbox('Govde','Stop',(0,.76,-.72),(.12,.07,.06),.02,2)
    a=np.linspace(.2,2.4,9); s.grid('Direksiyon','Boya',np.array([[ (x,r+.35*math.sin(q),.64+.35*math.cos(q)) for q in a] for x in(-.07,.07)])); s.grid('Govde','Boya',np.array([[ (x,r+.36*math.sin(q),-.62+.36*math.cos(q)) for q in np.linspace(.9,2.9,9)] for x in(-.08,.08)])); s.box('Govde','Plaka',(0,.6,-.95),(.2,.14,.01)); s.save('motosiklet',{'Direksiyon':(0,.95,.36)}); return dict(L=2.05,W=.75,H=1.2,zf=.64,zb=-.62,iz=0.,r=r,surucu=[0,.90,-.28],yolcu=[0,.90,-.62],arka=[],bel=.9,alt=.3)
if __name__=='__main__':
    import json; T={}
    T['sedan_e39']=araba('sedan_e39',4.78,1.80,1.43,2.83,.33,pr=dict(far='yuvarlak',panjur='cift',citam='Boya'))
    T['sedan_e60']=araba('sedan_e60',4.84,1.85,1.47,2.89,.34,pr=dict(far='goz',panjur='cift',bel=.97,bagaj=1.06,kuyruk=1.0,burun=.74,kaput=.90,zf0=.98,zf1=.30,zr1=-1.05,zr0=-1.80,yuv=.28,cita=0,stopw=.44,stoph=.19))
    T['sedan_e36']=araba('sedan_e36',4.43,1.70,1.39,2.70,.31,pr=dict(far='kose',panjur='cift',bel=.89,bagaj=.95,kuyruk=.90,burun=.68,kaput=.82,zf0=.86,zf1=.20,zr1=-1.0,zr0=-1.58,yuv=.16,stopw=.34,tampon='Boya'))
    T['klasik']=araba('klasik',4.26,1.64,1.42,2.51,.29,pr=dict(far='kose',bel=.90,bagaj=.95,kuyruk=.92,burun=.76,kaput=.85,zf0=.74,zf1=.26,zr1=-1.0,zr0=-1.36,yuv=.07,tampon='Siyah',tamponh=.17,citam='Krom',kol='Krom',ayna='Siyah',kas=0,kb=.03,stopw=.26,stoph=.2,tum=.82,bdirek='Boya',zb=-.2))
    T['alman_eski']=araba('alman_eski',4.6,1.74,1.42,2.8,.31,pr=dict(far='kose',bel=.90,bagaj=.94,kuyruk=.88,burun=.78,kaput=.86,zf0=.84,zf1=.26,zr1=-1.05,zr0=-1.62,yuv=.09,tampon='Krom',tamponh=.16,citam='Krom',kol='Krom',ayna='Krom',kas=1,stopw=.38,tum=.79))
    T['taksi']=araba('taksi',4.45,1.74,1.45,2.65,.31,ek=e_taksi,pr=dict(far='goz',bel=.94,bagaj=1.02,kuyruk=.98,burun=.74,kaput=.88,zf0=.95,zf1=.25,zr1=-.95,zr0=-1.55,yuv=.22,cita=0))
    T['polis']=araba('polis',4.6,1.78,1.47,2.70,.32,ek=e_polis,pr=dict(far='goz',bel=.95,bagaj=1.03,kuyruk=.98,burun=.75,kaput=.89,zf0=.95,zf1=.26,zr1=-1.0,zr0=-1.62,yuv=.24,cita=0))
    T['suv']=araba('suv',4.75,1.92,1.76,2.85,.38,pr=dict(far='goz',alt=.32,bel=1.12,bagaj=1.14,kuyruk=1.12,burun=.92,kaput=1.06,zf0=1.0,zf1=.35,zr1=-1.85,zr0=-2.22,yuv=.2,krs='suv',tampon='Siyah',tamponh=.34,cita=0,tum=.82,dir=[0,.05,.36,.41,.66,.70,.95,1.],camlar=[None,1,None,2,None,3,None],kol_z=.0,stopw=.24,stoph=.34,plakaalt=0,zb=-.1))
    van=dict(far='goz',alt=.28,bel=1.10,bagaj=1.12,kuyruk=1.12,burun=.86,kaput=1.0,zf0=1.62,zf1=.98,zr1=-2.28,zr0=-2.42,yuv=.14,krs='van',tampon='Siyah',tamponh=.32,cita=1,tum=.90,kol_z=.72,zb=.55,stopw=.16,stoph=.42,plakaalt=1)
    T['minibus']=araba('minibus',4.95,1.92,2.05,3.0,.34,pr=dict(van,dir=[0,.045,.27,.31,.52,.55,.75,.78,.96,1.],camlar=[None,1,None,3,None,3,None,3,None],tek=1))
    T['panelvan']=araba('panelvan',4.95,1.92,2.05,3.0,.34,pr=dict(van,dir=[0,.045,.27,.31,1.],camlar=[None,1,None,9],tek=1,kapali=1,bdirek='Boya'))
    T['ambulans']=araba('ambulans',5.2,1.98,2.25,3.15,.35,ek=e_amb,pr=dict(van,zf0=1.72,zf1=1.05,zr1=-2.4,zr0=-2.54,dir=[0,.045,.27,.31,1.],camlar=[None,1,None,9],tek=1,kapali=1,bdirek='Boya',kol_z=.8,zb=.62))
    T['kamyonet']=araba('kamyonet',5.0,1.80,1.72,3.05,.35,ek=kasa_,pr=dict(far='kose',alt=.32,bel=1.06,bagaj=1.02,kuyruk=1.02,burun=.92,kaput=1.02,zf0=1.15,zf1=.65,zr1=-.35,zr0=-.45,yuv=.10,krs='kamyonet',tampon='Siyah',tamponh=.22,tek=1,dir=[0,.07,.82,.9,1.],camlar=[None,1,None,None],kol_z=.32,zb=-.32,tum=.86,plakaalt=1,bdirek='Boya'))
    T['motosiklet']=motor()
    for a,b in(('jant1','sacjant'),('jant2','bes'),('jant3','yedi'),('jant4','cok'),('jant5','yildiz')): teker(a,b)
    teker('jant_motor','cok',.31,.11); json.dump(T,open(O+'araclar.json','w'),indent=0)
