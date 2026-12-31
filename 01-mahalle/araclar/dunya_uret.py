"""Adana esintili mahalle: parça (chunk) GLB'leri + dunya.json + harita.png"""
import numpy as np,json,os,random,math,sys,glob
from collections import defaultdict
from glb import Glb
O=os.path.join(os.path.dirname(os.path.abspath(__file__)),'../oyun/varliklar/dunya/'); os.makedirs(O+'parca',exist_ok=True)
CH=70.; r=random.Random(101)
TS=dict(tugla=1/1.5,siva=1/4.,badana=1/3.,beton=1/3.5,asfalt=1/7.,kilittas=1/2.2,kaldirim=1/2.4,toprak=1/6.,cimen=1/4.,sac=1/3.,demir=1/2.5,kiremit=1/2.2,karo=1/2.,parke=1/2.,deri=1.,mozaik=1/2.,cam=1.,cizgi=1.,tabela=0,grafiti=0,yaprak=0,duz=1.,isik=1.,plastik=1.)
MATS=list(TS)
class M:
    def __init__(s): s.d=defaultdict(lambda:[[],[],[],[],0]); s.c=defaultdict(list); s.st=[(0.,0.,0.,1.,0.)]; s.key=None; s.lay='ana'
    def push(s,x,z,yaw=0.,y=0.):
        ox,oy,oz,c,q=s.st[-1]; X,Z=ox+x*c+z*q,oz-x*q+z*c; a=math.atan2(q,c)+yaw; s.st.append((X,oy+y,Z,math.cos(a),math.sin(a)))
    def pop(s): s.st.pop()
    def W(s,p):
        ox,oy,oz,c,q=s.st[-1]; return (ox+p[0]*c+p[2]*q,oy+p[1],oz-p[0]*q+p[2]*c)
    def yaw(s): return math.atan2(s.st[-1][4],s.st[-1][3])
    def k(s,p): return s.key or (int(math.floor((p[0]+CH/2)/CH)),int(math.floor((p[2]+CH/2)/CH)))
    def quad(s,m,a,b,c,d,col=(1,1,1),uv=None,uo=(0,0),cols=None,al=1.):
        P=[s.W(p) for p in(a,b,c,d)]; mid=[(P[0][i]+P[2][i])/2 for i in range(3)]; D=s.d[(s.k(mid),s.lay,m)]
        A=np.array(P); n=np.cross(A[1]-A[0],A[3]-A[0]); l=np.linalg.norm(n); 
        if l<1e-9: n=np.cross(A[2]-A[1],A[3]-A[1]); l=np.linalg.norm(n) or 1.
        n/=l
        if uv is None:
            t=TS[m]
            if abs(n[1])>.8: uv=[(p[0]*t+uo[0],p[2]*t+uo[1]) for p in P]
            else:
                e=A[1]-A[0]; e/=np.linalg.norm(e) or 1.; uv=[(float((A[i]-A[0])@e)*t+uo[0],-P[i][1]*t+uo[1]) for i in range(4)]
        D[0]+=P; D[1]+=[tuple(n)]*4; D[2]+=uv; D[3]+=[(*q,al) for q in cols] if cols else [(*col,al)]*4; D[4]+=1
    def box(s,m,x0,y0,z0,x1,y1,z1,col=(1,1,1),faces='xXyYzZ',coll=False,uo=(0,0)):
        q=lambda *a:s.quad(m,*a,col=col,uo=uo)
        if 'z' in faces: q((x1,y0,z0),(x0,y0,z0),(x0,y1,z0),(x1,y1,z0))
        if 'Z' in faces: q((x0,y0,z1),(x1,y0,z1),(x1,y1,z1),(x0,y1,z1))
        if 'x' in faces: q((x0,y0,z0),(x0,y0,z1),(x0,y1,z1),(x0,y1,z0))
        if 'X' in faces: q((x1,y0,z1),(x1,y0,z0),(x1,y1,z0),(x1,y1,z1))
        if 'Y' in faces: q((x0,y1,z1),(x1,y1,z1),(x1,y1,z0),(x0,y1,z0))
        if 'y' in faces: q((x0,y0,z0),(x1,y0,z0),(x1,y0,z1),(x0,y0,z1))
        if coll: s.col(x0,y0,z0,x1,y1,z1)
    def col(s,x0,y0,z0,x1,y1,z1):
        V=[(x0,y0,z0),(x1,y0,z0),(x1,y0,z1),(x0,y0,z1),(x0,y1,z0),(x1,y1,z0),(x1,y1,z1),(x0,y1,z1)]; P=[s.W(p) for p in V]; mid=[(P[0][i]+P[6][i])/2 for i in range(3)]
        for f in((0,1,2),(0,2,3),(4,6,5),(4,7,6),(0,5,1),(0,4,5),(1,6,2),(1,5,6),(2,7,3),(2,6,7),(3,4,0),(3,7,4)): s.c[s.k(mid)]+=[P[i] for i in f]
    def ctri(s,*t):
        P=[s.W(p) for p in t]; s.c[s.k(P[0])]+=P
    def cyl(s,m,x,y0,z,y1,ra,rb=None,n=8,col=(1,1,1),cap=True,ax=None):
        rb=ra if rb is None else rb; a=[(math.cos(2*math.pi*i/n),math.sin(2*math.pi*i/n)) for i in range(n+1)]
        for i in range(n):
            (c0,s0),(c1,s1)=a[i],a[i+1]; s.quad(m,(x+c1*ra,y0,z+s1*ra),(x+c0*ra,y0,z+s0*ra),(x+c0*rb,y1,z+s0*rb),(x+c1*rb,y1,z+s1*rb),col)
            if cap and rb>.01: s.quad(m,(x+c1*rb,y1,z+s1*rb),(x+c0*rb,y1,z+s0*rb),(x,y1,z),(x,y1,z),col)
    def tube(s,m,a,b,ra,n=5,col=(1,1,1)):
        A,B=np.array(a,float),np.array(b,float); d=B-A; d/=np.linalg.norm(d) or 1; u=np.cross(d,[0,1,0] if abs(d[1])<.9 else [1,0,0]); u/=np.linalg.norm(u); v=np.cross(d,u)
        c=[(u*math.cos(2*math.pi*i/n)+v*math.sin(2*math.pi*i/n))*ra for i in range(n+1)]
        for i in range(n): s.quad(m,tuple(A+c[i]),tuple(A+c[i+1]),tuple(B+c[i+1]),tuple(B+c[i]),col)
W=M()
J=dict(kapilar=[],esyalar=[],lambalar=[],park=[],noktalar={},oturma=[],bolge=[],yaya=[],yol=[],ganimet=[],icler=[],agac=[],isiklar=[],kopru=[])
MAP=[] # harita çizimi (tür, poligon)
def wp(x,y,z): p=W.W((x,y,z)); return [round(q,3) for q in p]
def esya(ad,x,z,yaw=0.,y=0.): J['esyalar'].append([ad,*wp(x,y,z),round(W.yaw()+yaw,3)])
def nokta(ad,x,z,y=0.,yaw=0.): J['noktalar'][ad]=[*wp(x,y,z),round(W.yaw()+yaw,3)]
def otur(x,z,yaw,y=.45,tur='kahve'): J['oturma'].append([*wp(x,y,z),round(W.yaw()+yaw,3),tur])
def isik(x,y,z,g=1.,menzil=7.,tur='ic'): J['isiklar'].append([*wp(x,y,z),g,menzil,tur])
def kapi(x,z,w,h,yaw=0.,y=0.,tur='demir',col=(.35,.2,.15),kilit=0,ad=''): J['kapilar'].append([*wp(x,y,z),round(W.yaw()+yaw,3),w,h,tur,list(col),kilit,ad])
CM=dict(col=(.72,.8,.85))
def pencere(o,u,n,u0,u1,v0,v1,dep,fr,seed,gl=True,kafes=False):
    """açıklık içi: söve + çerçeve + cam. o:köşe u:yön n:dış normal"""
    P=lambda a,v,t:tuple(o[i]+u[i]*a+(v if i==1 else 0)-n[i]*t for i in range(3)); c=(.8,.8,.78)
    W.quad('siva',P(u0,v0,dep),P(u1,v0,dep),P(u1,v0,0),P(u0,v0,0),c) if False else W.quad('siva',P(u1,v0,dep),P(u0,v0,dep),P(u0,v0,0),P(u1,v0,0),c)
    W.quad('siva',P(u0,v1,dep),P(u1,v1,dep),P(u1,v1,0),P(u0,v1,0),(.45,.45,.45)); W.quad('siva',P(u0,v0,dep),P(u0,v1,dep),P(u0,v1,0),P(u0,v0,0),(.6,.6,.6)); W.quad('siva',P(u1,v1,dep),P(u1,v0,dep),P(u1,v0,0),P(u1,v1,0),(.6,.6,.6))
    if not gl: return
    f=.06; t=dep-.03
    # local right-handed: bakan taraf n
    def Q(m,a0,a1,b0,b1,tt,col,al=1.,uv=None): W.quad(m,P(a1,b0,tt),P(a0,b0,tt),P(a0,b1,tt),P(a1,b1,tt),col,uv=uv,al=al)
    Q('cam',u0,u1,v0,v1,dep-.005,(seed,.5,.5),1.,[(u1-u0,v1-v0),(0,v1-v0),(0,0),(u1-u0,0)])
    mid=(u0+u1)/2
    for a0,a1,b0,b1 in((u0,u0+f,v0,v1),(u1-f,u1,v0,v1),(u0+f,u1-f,v0,v0+f),(u0+f,u1-f,v1-f,v1))+(((mid-f/2,mid+f/2,v0+f,v1-f),) if u1-u0>.9 else ()): Q('duz',a0,a1,b0,b1,t,fr)
    if kafes:
        for k in range(1,int((u1-u0)/.16)): a=u0+k*(u1-u0)/int((u1-u0)/.16); Q('duz',a-.01,a+.01,v0,v1,.02,(.12,.12,.12))
        for v in np.linspace(v0+.15,v1-.15,3): Q('duz',u0,u1,v-.012,v+.012,.015,(.12,.12,.12))
def duvar(o,u,n,L,H,ac,mat,col,dep=.14,kir=True,uo=None,coll=None,fr=(.85,.85,.83),kafes=False,cam=True):
    """delikli duvar. ac:[(u0,u1,v0,v1,tur)] tur: p pencere, k kapı boşluğu, b boşluk. (u x yukarı) dışa n verecek şekilde: dıştan bakınca u SAĞDAN SOLA gider"""
    uo=uo or (r.random()*3,r.random()*3); us=sorted({0,L,*[a for q in ac for a in q[:2]]}); vs=sorted({0,H,*([.7] if kir and H>1.2 else []),*[a for q in ac for a in q[2:4]]})
    P=lambda a,v:(o[0]+u[0]*a,o[1]+v,o[2]+u[2]*a); dk=tuple(c*.66 for c in col); md=tuple(c*.95 for c in col); t=TS[mat]
    for i in range(len(us)-1):
        for j in range(len(vs)-1):
            a0,a1,b0,b1=us[i],us[i+1],vs[j],vs[j+1]; am,bm=(a0+a1)/2,(b0+b1)/2
            if any(q[0]<am<q[1] and q[2]<bm<q[3] for q in ac): continue
            c0=dk if b0==0 and kir and o[1]<.5 else col; c1=md if b0==0 and kir else col
            uv=[(-a*t+uo[0],-(o[1]+b)*t+uo[1]) for a,b in((a1,b0),(a0,b0),(a0,b1),(a1,b1))]
            W.quad(mat,P(a1,b0),P(a0,b0),P(a0,b1),P(a1,b1),uv=uv,cols=[c0,c0,c1,c1])
    for q in ac:
        if q[4]=='p': pencere(o_(o),u,n,q[0],q[1],q[2],q[3],dep,fr,r.random(),cam,kafes)
def o_(o): return o
SID={'z':((0,-1)),}
def kabuk(x0,z0,x1,z1,y,H,ac,mats,cols,ic=None,icol=(.86,.84,.78),th=.2,**k):
    """dört duvar. ac/mats/cols: 'n'(ön,-z) 's'(arka) 'e'(+x) 'w'(-x). açıklık konumu dıştan bakınca soldan sağa ölçülür."""
    S={'n':((x0,z0),(1,0),(0,-1),x1-x0),'s':((x1,z1),(-1,0),(0,1),x1-x0),'e':((x1,z0),(0,1),(1,0),z1-z0),'w':((x0,z1),(0,-1),(-1,0),z1-z0)}
    for s,((ox,oz),(ux,uz),(nx,nz),L) in S.items():
        if mats.get(s,1) is None: continue
        A=[(L-q[1],L-q[0],q[2],q[3],q[4]) for q in ac.get(s,[])]  # dıştan soldan sağa -> u
        duvar((ox,y,oz),(ux,0,uz),(nx,0,nz),L,H,A,mats.get(s,mats.get('*')),cols.get(s,cols.get('*')),**k)
        if ic: # iç yüzey + çarpışma dilimleri
            t=th; B=[(L-a1-t,L-a0-t,b0,b1,'b') for a0,a1,b0,b1,_ in A]; 
            duvar((ox+ux*L-nx*t-ux*t,y,oz+uz*L-nz*t-uz*t),(-ux,0,-uz),(-nx,0,-nz),L-2*t,H,[(max(0,a),min(L-2*t,b),c,d,e) for a,b,c,d,e in B],ic,icol,kir=False)
            for a0,a1,b0,b1,tur in A:
                if tur!='p':
                    P=lambda a,v,tt:(ox+ux*a-nx*tt,y+v,oz+uz*a-nz*tt); c=(.7,.68,.62)
                    W.quad('siva',P(a0,b0,t),P(a0,b1,t),P(a0,b1,0),P(a0,b0,0),c); W.quad('siva',P(a1,b1,t),P(a1,b0,t),P(a1,b0,0),P(a1,b1,0),c); W.quad('siva',P(a0,b1,t),P(a1,b1,t),P(a1,b1,0),P(a0,b1,0),c)
        # çarpışma
        t=th; cuts=sorted([q for q in A if q[4]!='p'] )
        def cb(a0,a1,b0,b1):
            if a1-a0<.02 or b1-b0<.02: return
            xs=sorted((ox+ux*a0,ox+ux*a1,ox+ux*a0-nx*t,ox+ux*a1-nx*t)); zs=sorted((oz+uz*a0,oz+uz*a1,oz+uz*a0-nz*t,oz+uz*a1-nz*t)); W.col(xs[0],y+b0,zs[0],xs[-1],y+b1,zs[-1])
        p=0
        for a0,a1,b0,b1,_ in cuts: cb(p,a0,0,H); cb(a0,a1,b1,H); cb(a0,a1,0,b0); p=a1
        cb(p,L,0,H)
SIVA=[(.93,.89,.78),(.86,.74,.56),(.72,.80,.82),(.90,.78,.72),(.82,.84,.72),(.95,.93,.88),(.70,.72,.76),(.88,.68,.55),(.78,.86,.80),(.93,.84,.62)]
PLS=[(.9,.9,.92),(.15,.35,.75),(.75,.12,.1),(.1,.45,.25),(.95,.92,.85)]
def det(f):
    def g(*a,**k): l=W.lay; W.lay='detay'; f(*a,**k); W.lay=l
    return g
@det
def klima(x,y,z,yaw):
    W.push(x,z,yaw,y); W.box('demir',-.4,0,-.32,.4,.55,-.04,(.92,.92,.9)); W.cyl('duz',0,0,0,0,.01,n=3); 
    for i in range(6): W.box('duz',-.3,.08+i*.07,-.335,.12,.10+i*.07,-.32,(.25,.25,.26),'zY')
    W.box('demir',-.34,-.04,-.3,-.3,0,0,(.4,.4,.4)); W.box('demir',.3,-.04,-.3,.34,0,0,(.4,.4,.4)); W.tube('duz',(.38,.2,-.1),(.38,-1.6,-.03),.018,4,(.85,.85,.82)); W.pop()
@det
def uydu(x,y,z,yaw=None):
    W.push(x,z,yaw if yaw is not None else 2.6+r.random()*.3,y); W.tube('demir',(0,0,0),(0,.75,0),.025,5,(.6,.6,.6)); n=10; R_=.42; c=[(math.cos(2*math.pi*i/n)*R_,math.sin(2*math.pi*i/n)*R_) for i in range(n+1)]
    for i in range(n):
        a,b=c[i],c[i+1]; f=lambda p,k=1:(p[0]*k,.95+p[1]*k*.86,-.12+p[1]*k*.45-(1-k)*-.13); W.quad('demir',f(a),f(b),f(b,.35),f(a,.35),(.86,.86,.84)); W.quad('demir',f(b),f(a),f(a,.35),f(b,.35),(.7,.7,.7)); W.quad('demir',f(a,.35),f(b,.35),f(b,0),f(b,0),(.86,.86,.84))
    W.tube('demir',(0,.7,0),(0,.88,-.55),.012,4,(.5,.5,.5)); W.box('duz',-.04,.86,-.6,.04,.94,-.5,(.2,.2,.22)); W.pop()
@det
def depo_su(x,y,z,c=(.2,.35,.7)): W.cyl('plastik',x,y+.1,z,y+1.3,.55,.55,10,c); W.cyl('plastik',x,y+1.3,z,y+1.42,.55,.2,10,c); W.box('beton',x-.6,y,z-.6,x+.6,y+.1,z+.6)
@det
def gunes(x,y,z):
    W.quad('cam',(x-1,y+.25,z+.9),(x+1,y+.25,z+.9),(x+1,y+1.15,z-.5),(x-1,y+1.15,z-.5),(.0,.2,.2)); W.quad('demir',(x+1,y+.25,z+.9),(x-1,y+.25,z+.9),(x-1,y+1.15,z-.5),(x+1,y+1.15,z-.5),(.5,.5,.5)); W.tube('demir',(x-1.1,y+1.4,z-.6),(x+1.1,y+1.4,z-.6),.24,8,(.85,.85,.85))
    for s in(-.9,.9): W.tube('demir',(x+s,y,z-.6),(x+s,y+1.3,z-.6),.02,4,(.5,.5,.5))
@det
def camasir(x0,x1,y,z):
    W.tube('duz',(x0,y,z),(x1,y,z),.008,3,(.8,.8,.8)); x=x0+.25
    while x<x1-.6:
        w=.35+r.random()*.5; h=.5+r.random()*.5; c=r.choice([(.85,.85,.88),(.7,.12,.12),(.15,.25,.5),(.9,.8,.4),(.3,.5,.35),(.12,.12,.13),(.8,.5,.6)]); b=.06*r.random(); W.quad('plastik',(x,y-h,z+b),(x+w,y-h,z-b),(x+w,y,z),(x,y,z),c); W.quad('plastik',(x+w,y-h,z-b),(x,y-h,z+b),(x,y,z),(x+w,y,z),c); x+=w+.08+.3*r.random()
def balkon(x0,x1,y,z,d=1.15,c=(.8,.8,.78),kapali=False):
    W.box('beton',x0,y-.16,z-d,x1,y,z,(.85,.85,.82)); W.col(x0,y-.16,z-d,x1,y,z); st=r.random()
    if st<.55: # demir korkuluk
        l=W.lay;W.lay='detay'; k=(.1,.1,.11) if r.random()<.6 else (.55,.55,.52); W.box('demir',x0,y+.95,z-d,x1,y+1.,z-d+.04,k); W.box('demir',x0,y+.95,z-d,x0+.04,y+1.,z,k); W.box('demir',x1-.04,y+.95,z-d,x1,y+1.,z,k); n=int((x1-x0)/.14)
        for i in range(n+1): a=x0+i*(x1-x0)/n; W.box('demir',a-.008,y,z-d+.01,a+.008,y+.95,z-d+.026,k,'xXzZ')
        W.lay=l
    else: W.box('siva',x0,y,z-d,x1,y+.95,z-d+.1,c); W.box('siva',x0,y,z-d+.1,x0+.1,y+.95,z,c); W.box('siva',x1-.1,y,z-d+.1,x1,y+.95,z,c)
    W.col(x0,y,z-d,x1,y+1.,z-d+.1)
    if r.random()<.45: camasir(x0+.1,x1-.1,y+2.,z-d+.1)
    if r.random()<.4: W.lay='detay'; W.cyl('kiremit',x1-.3,y,z-.35,y+.3,.12,.17,7); bitki_k(x1-.3,y+.3,z-.35,.45); W.lay='ana'
def bitki_k(x,y,z,s):
    for a in(0,1.05,2.1): c,q=math.cos(a)*s,math.sin(a)*s; W.quad('yaprak',(x-c,y,z-q),(x+c,y,z+q),(x+c,y+s*1.7,z+q),(x-c,y+s*1.7,z-q),(1,1,1),[(.02,.48),(.48,.48),(.48,.02),(.02,.02)])
def tabela(i,x0,x1,y,z,n=-1,h=None):
    h=h or (x1-x0)/8; a,b=(i%2)*.5,(i//2)/16; e=.004; uv=[(a+.5-e,b+1/16-e),(a+e,b+1/16-e),(a+e,b+e),(a+.5-e,b+e)]
    W.box('duz',x0,y,z,x1,y+h,z+.12,(.15,.15,.15),'xXyY')
    W.quad('tabela',(x1,y,z),(x0,y,z),(x0,y+h,z),(x1,y+h,z),uv=[uv[1],uv[0],uv[3],uv[2]] if False else [(a+e,b+1/16-e),(a+.5-e,b+1/16-e),(a+.5-e,b+e),(a+e,b+e)])
@det
def grafiti(x0,y,z,w,i=None):
    i=r.randrange(16) if i is None else i; a,b=(i%4)/4,(i//4)/4; h=w/2; W.quad('grafiti',(x0+w,y,z),(x0,y,z),(x0,y+h,z),(x0+w,y+h,z),uv=[(a,b+.25),(a+.25,b+.25),(a+.25,b),(a,b)])
def tente(x0,x1,y,z,d,c):
    n=max(2,int((x1-x0)/.5))
    for i in range(n):
        a,b=x0+i*(x1-x0)/n,x0+(i+1)*(x1-x0)/n; k=c if i%2 else (.92,.9,.85); W.quad('plastik',(b,y-.55,z-d),(a,y-.55,z-d),(a,y,z),(b,y,z),k); W.quad('plastik',(a,y-.55,z-d),(b,y-.55,z-d),(b,y,z),(a,y,z),tuple(q*.6 for q in k)); W.quad('plastik',(b,y-.75,z-d),(a,y-.75,z-d),(a,y-.55,z-d),(b,y-.55,z-d),k)
def kepenk(x0,x1,h,z,c): W.quad('sac',(x1,0,z),(x0,0,z),(x0,h,z),(x1,h,z),c)
def cati(x0,z0,x1,z1,y,c,filiz=True,esyali=True,par=.5):
    """düz teras: korkuluk, demir filizleri, depo, anten"""
    W.quad('beton',(x0,y,z1),(x1,y,z1),(x1,y,z0),(x0,y,z0),(.8,.78,.74)); t=.15
    if par:
        for a in((x0,z0,x1,z0+t),(x0,z1-t,x1,z1),(x0,z0+t,x0+t,z1-t),(x1-t,z0+t,x1,z1-t)): W.box('siva',a[0],y,a[1],a[2],y+par,a[3],c,coll=True,faces='xXzZY')
    W.lay='detay'
    if filiz:
        for x in(x0+.25,x1-.25):
            for z in(z0+.25,z1-.25):
                W.box('beton',x-.18,y,z-.18,x+.18,y+.9,z+.18,(.8,.8,.78),'xXzZY')
                for a,b in((-.1,-.1),(.1,-.1),(.1,.1),(-.1,.1)): W.tube('duz',(x+a,y+.9,z+b),(x+a*1.6+r.uniform(-.05,.05),y+1.7+r.random()*.3,z+b*1.6),.011,3,(.33,.17,.09))
    W.lay='ana'
    if esyali:
        w,d=x1-x0,z1-z0
        if r.random()<.7: depo_su(x0+w*.2+.5,y,z1-1.3,r.choice([(.2,.35,.7),(.85,.85,.85),(.25,.28,.3)]))
        if r.random()<.55: gunes(x1-1.6,y,z0+d*.6)
        for _ in range(r.randint(1,3)): uydu(x0+.5+r.random()*(w-1),y,z0+.4+r.random()*(d-.9))
        if r.random()<.4: camasir(x0+.6,x1-.6,y+1.8,z0+d*.45)
        if r.random()<.25: esya('koltuk2',x0+w/2,z1-1.,math.pi,y)
def kolon_izgara(w,d,H,fl,mat_c=(.72,.71,.68),sides='ew'):
    """betonarme çerçeve: tuğla duvarların üstünde görünen kolon/kiriş"""
    e=.02
    for f in range(fl):
        y=f*H
        if 'e' in sides: W.box('beton',w-.02,y+H-.28,0,w+e,y+H,d,mat_c,'XYy')
        if 'w' in sides: W.box('beton',-e,y+H-.28,0,.02,y+H,d,mat_c,'xYy')
        if 's' in sides: W.box('beton',0,y+H-.28,d-.02,w,y+H,d+e,mat_c,'ZYy')
    for z in(0,d/2-.15,d-.3):
        if 'e' in sides: W.box('beton',w-.02,0,z,w+e,H*fl,z+.3,mat_c,'XzZ')
        if 'w' in sides: W.box('beton',-e,0,z,.02,H*fl,z+.3,mat_c,'xzZ')
    if 's' in sides:
        for x in(0,w/2-.15,w-.3): W.box('beton',x,0,d-.02,x+.3,H*fl,d+e,mat_c,'xXZ')
KAPI=[(.32,.16,.10),(.12,.25,.18),(.18,.2,.3),(.4,.38,.35),(.25,.12,.1)]
def ev(w,d,fl,dukkan=False,tip=0,bitis='en',col=None,H=2.95):
    """kapalı (girilmeyen) mahalle evi, ön yüz -z"""
    col=col or r.choice(SIVA); tugla=r.random()<.38; on='tugla' if tugla and r.random()<.5 else 'siva'; yan='tugla' if tugla or r.random()<.55 else 'siva'; g=.35+.25*r.random()
    c1=(1,1,1) if on=='tugla' else col; c2=(1,1,1) if yan=='tugla' else tuple(q*.95 for q in col); fr=r.choice([(.88,.88,.86),(.35,.2,.12),(.88,.88,.86),(.6,.62,.65)])
    hd=H+(.5 if dukkan else 0)
    for f in range(fl):
        y=0 if f==0 else hd+(f-1)*H; h=hd if f==0 else H; an=[];n=max(1,int(w/3.1)); sl=w/n
        bk=r.randrange(n) if f>0 and r.random()<.62 else -1; dk=r.randrange(n) if f==0 else -1
        if f==0 and dukkan: an=[(.4,w-.4,.05,2.75,'b')]
        else:
            for i in range(n):
                c=(i+.5)*sl
                if i==dk: an.append((c-.5,c+.5,.12,2.25,'b'))
                elif i==bk: an.append((c-.95,c-.05,.05,2.2,'p')); an.append((c+.15,c+.95,.95,2.2,'p'))
                else: q=.6+.2*r.random(); an.append((c-q,c+q,.95,2.25,'p'))
        ar=[((i+.5)*w/2-.45,(i+.5)*w/2+.45,1.1,2.1,'p') for i in range(2) if r.random()<.7]; ey=[(d*.5-.4,d*.5+.4,1.1,2.1,'p')] if r.random()<.45 else []
        kabuk(0,0,w,d,y,h,{'n':an,'s':ar,'e':ey,'w':ey},{'n':on,'*':yan},{'n':c1,'*':c2},fr=fr,kafes=f==0 and r.random()<.7)
        if bk>=0: c=w-(bk+.5)*sl; balkon(c-sl*.46,c+sl*.46,y,0,1.+.25*r.random(),col)
        if dk>=0 and not dukkan:
            c=w-(dk+.5)*sl; kc=r.choice(KAPI); W.box('demir',c-.5,.12,.08,c+.5,2.25,.14,kc,'z'); W.box('demir',c-.42,.25,.05,c-.05,2.1,.08,tuple(q*1.3 for q in kc)); W.box('demir',c+.05,.25,.05,c+.42,2.1,.08,tuple(q*1.3 for q in kc)); W.box('beton',c-.75,0,-.45,c+.75,.12,.1,(.8,.8,.78),coll=False)
        for i in range(n):
            if f>0 and r.random()<.3: klima(w-(i+.5)*sl+sl*.36,y+.35,0,0)
    top=hd+(fl-1)*H
    if dukkan is not False:
        i=dukkan if isinstance(dukkan,int) and dukkan is not True else r.choice([10,11,12,13,14,15,16,17,18,19,21,22,23]); c=r.choice([(.55,.6,.65),(.3,.45,.6),(.6,.6,.55),(.25,.4,.3)]); ack=r.random()<.6
        W.quad('duz',(w-.4,2.8,.5),(.4,2.8,.5),(.4,2.8,0),(w-.4,2.8,0),(.2,.2,.2))
        if ack: W.quad('cam',(w-.4,.35,.35),(.4,.35,.35),(.4,2.8,.35),(w-.4,2.8,.35),(.93,.5,.9),[(w,2.4),(0,2.4),(0,0),(w,0)]); W.box('karo',.4,0,.0,w-.4,.35,.4,(.6,.6,.6),'zY'); tente(.3,w-.3,2.85,0,1.2,r.choice([(.7,.1,.1),(.1,.35,.2),(.12,.2,.5)]))
        else: kepenk(.4,w-.4,2.8,.1,c)
        tabela(i,max(.2,w/2-3.4),min(w-.2,w/2+3.4),2.82,-.12); isik(w/2,2.6,-1.2,.7,6,'dis')
    if yan=='tugla': kolon_izgara(w,d,H,fl)
    if tip==1: # kiremit çatı
        k=1.5; e=.4; W.quad('kiremit',(w+e,top,-e),(-e,top,-e),(-e,top+k,d/2),(w+e,top+k,d/2)); W.quad('kiremit',(-e,top,d+e),(w+e,top,d+e),(w+e,top+k,d/2),(-e,top+k,d/2))
        for x,s in((0,1),(w,-1)): W.quad('tugla',*([(x,top,0),(x,top,d),(x,top+k,d/2),(x,top+k,d/2)] if s>0 else [(x,top,d),(x,top,0),(x,top+k,d/2),(x,top+k,d/2)]))
        W.box('tugla',w*.25,top,d*.6,w*.25+.5,top+k+.7,d*.6+.5); W.quad('beton',(0,top-.01,0),(w,top-.01,0),(w,top-.01,d),(0,top-.01,d))
    else: cati(0,0,w,d,top,col,filiz=fl<4 and r.random()<.7,par=.5 if fl<4 else 1.)
    if r.random()<.33: grafiti(r.random()*max(.1,w-3),.6,-.012,2.6) if not dukkan else None
    if r.random()<.25: W.push(w,0,-math.pi/2); grafiti(r.random()*(d-3),.7,-.03,3.); W.pop()
    W.lay='detay'; x=.12 if r.random()<.5 else w-.12; W.tube('plastik',(x,.1,-.07),(x,top,-.07),.05,6,(.75,.75,.72)); W.lay='ana'
    p=[W.W(q)for q in((0,0,0),(w,0,0),(w,0,d),(0,0,d))]; MAP.append(('bina',[(q[0],q[2]) for q in p])); return top
def basamak(x,z,yaw,w,h,run,y=0.,m='beton',col=(.8,.79,.76),kork=True):
    """-z yönünden +z'ye doğru çıkan merdiven"""
    W.push(x,z,yaw,y); n=max(2,round(h/.18)); s,t=h/n,run/n
    for i in range(n): W.box(m,0,i*s if i else 0,i*t,w,(i+1)*s,(i+1)*t if i<n-1 else run,col,'zY'); W.box(m,0,max(0,(i-1)*s),i*t,w,(i+1)*s,(i+1)*t,col,'xX')
    W.quad(m,(0,0,run),(w,0,run),(w,h,run),(0,h,run),col)
    W.quad(m,(0,-.0,0),(0,0,0),(0,0,0),(0,0,0),col)
    A,B,C,D=(0,0,-t),(w,0,-t),(w,h,run),(0,h,run); W.ctri(A,C,B); W.ctri(A,D,C); W.ctri((0,0,0),(0,0,run),(0,h,run)); W.ctri((w,0,run),(w,0,0),(w,h,run)); W.ctri((0,0,run),(w,0,run),(w,h,run)); W.ctri((0,0,run),(w,h,run),(0,h,run))
    if kork:
        l=W.lay;W.lay='detay'
        for x_ in(.03,w-.03): W.tube('demir',(x_,.95,0),(x_,h+.95,run),.022,5,(.12,.12,.13)); [W.tube('demir',(x_,i*s+s,i*t+t/2),(x_,(i+.5)*s+.95,i*t+t/2),.01,3,(.12,.12,.13)) for i in range(0,n,2)]
        W.lay=l
    W.pop()
def doseme(x0,z0,x1,z1,y,m,col=(1,1,1),tav=None,delik=None,th=.18,coll=True):
    """delik=(x0,z0,x1,z1) merdiven boşluğu"""
    R=[(x0,z0,x1,z1)]
    if delik: a,b,c,d=delik; R=[(x0,z0,x1,b),(x0,d,x1,z1),(x0,b,a,d),(c,b,x1,d)]
    for a,b,c,d in R:
        if c-a<.01 or d-b<.01: continue
        W.quad(m,(a,y,d),(c,y,d),(c,y,b),(a,y,b),col)
        if tav: W.quad('siva',(a,y-th,b),(c,y-th,b),(c,y-th,d),(a,y-th,d),tav)
        if coll: W.col(a,y-th,b,c,y,d)
    if delik and tav:
        a,b,c,d=delik; k=(.7,.7,.68); W.quad('siva',(a,y-th,b),(a,y-th,d),(a,y,d),(a,y,b),k) ; W.quad('siva',(c,y-th,d),(c,y-th,b),(c,y,b),(c,y,d),k); W.quad('siva',(a,y-th,b),(a,y,b),(c,y,b),(c,y-th,b),k); W.quad('siva',(c,y-th,d),(c,y,d),(a,y,d),(a,y-th,d),k)
def bolme(x0,z0,x1,z1,y,H,ac=(),col=(.86,.84,.78),t=.12):
    """iç bölme duvarı (x ya da z boyunca). ac: [(a0,a1,h)] kapı boşluğu"""
    X=abs(x1-x0)>abs(z1-z0); L=(x1-x0) if X else (z1-z0); p=0; segs=[]
    for a0,a1,h in sorted(ac): segs+=[(p,a0,0,H),(a0,a1,h,H)]; p=a1
    segs.append((p,L,0,H))
    for a0,a1,b0,b1 in segs:
        if a1-a0<.01: continue
        q=(x0+a0,y+b0,z0-t/2,x0+a1,y+b1,z0+t/2) if X else (x0-t/2,y+b0,z0+a0,x0+t/2,y+b1,z0+a1); W.box('siva',*q,col,coll=True)
def alan(ad,x0,z0,x1,z1,tur=''):
    a=wp(x0,0,z0);b=wp(x1,0,z1); J['bolge'].append([ad,min(a[0],b[0]),min(a[2],b[2]),max(a[0],b[0]),max(a[2],b[2]),tur])
def ic(ad,x0,z0,x1,z1,y0=0,y1=3.):
    a=wp(x0,y0,z0);b=wp(x1,y1,z1); J['icler'].append([ad,min(a[0],b[0]),a[1],min(a[2],b[2]),max(a[0],b[0]),b[1],max(a[2],b[2])])
def girilir_ev(ad,w=9.,d=9.5,col=None,oyuncu=False):
    """iki katlı girilebilir ev: salon+mutfak, üst yatak odası, teras"""
    H=3.; col=col or r.choice(SIVA); mt={'n':'siva','*':'tugla'}; cl={'n':col,'*':(1,1,1)}; mc=(w-3.7,4.35,w-2.6,8.55)
    kabuk(0,0,w,d,0,H,{'n':[(1.0,2.1,0,2.2,'k'),(4.6,6.4,.95,2.25,'p')],'w':[(3,4.4,1,2.2,'p')],'e':[(1.2,2.6,1,2.2,'p')]},mt,cl,ic='badana',kafes=True,coll=1)
    kabuk(0,0,w,d,H,H,{'n':[(1.2,2.2,0,2.15,'k'),(4.6,6.4,.95,2.25,'p')],'w':[(1.6,3.,1,2.2,'p')],'e':[(1.2,2.6,1,2.2,'p')]},mt,cl,ic='badana',icol=(.80,.85,.84),coll=1)
    kolon_izgara(w,d,H,2)
    x=w-1.55; kapi(x+.55,.1,1.1,2.2,math.pi,0,'demir',(.3,.15,.1),0,ad); kapi(w-1.7+.5,.1,1.,2.15,math.pi,H,'ahsap',(.8,.78,.7),0,ad+'_balkon')
    doseme(.02,.02,w-.02,d-.02,.03,'karo',coll=False); mx=w-1.45; md=(mx,4.2,mx+1.2,8.4)
    doseme(.02,.02,w-.02,d-.02,H,'parke',tav=(.95,.94,.9),delik=md); basamak(mx,4.2,0,1.2,H,4.2,0,'mozaik')
    balkon(w-4.2,w-.3,H,0,1.4,col); W.box('beton',w-2.6,0,-.6,w-.6,.1,0,(.8,.8,.78))
    # üst teras çıkışı
    bolme(.2,5.2,w-1.6,5.2,0,H-.18,[(1.2,2.2,2.1)]); bolme(.2,5.,w-1.6,5.,H,H-.18,[(3.6,4.6,2.1)],(.80,.85,.84))
    T=2*H; md2=(.35,5.3,1.5,9.2); doseme(.02,.02,w-.02,d-.02,T,'beton',(.85,.84,.8),tav=(.95,.94,.9),delik=md2); basamak(.35,5.3,0,1.15,H,3.9,H,'mozaik')
    for a in((0,0,w,.15),(0,d-.15,w,d),(0,.15,.15,d-.15),(w-.15,.15,w,d-.15)): W.box('siva',a[0],T,a[1],a[2],T+.9,a[3],col,coll=True,faces='xXzZY')
    depo_su(w-1.2,T,d-1.3); uydu(w-.6,T,1); gunes(w-2,T,3.2); camasir(2.5,w-.8,T+1.9,5.); esya('bahce_takimi',4,2.2,.4,T); isik(4.4,2.6,2.6,1.,6); isik(4,H+2.6,2.6,1.,6); isik(2.5,2.6,7,.8,5)
    # eşyalar
    esya('koltuk3',.75,2.4,math.pi/2); esya('sehpa',2.2,2.4,0); esya('berjer',3.6,3.9,math.pi); esya('dolap',4.6,4.85,math.pi); esya('tablo',.23,2.4,math.pi/2,1.55); esya('bitki2',.6,.7); hali(1.4,1.2,4.6,4.2,.045); 
    mutfak(.25,8.8,4.2); esya('masa_yuvarlak',3.4,7.2); esya('sandalye_ahsap',2.7,7.2,math.pi/2); esya('sandalye_ahsap',4.1,7.2,-math.pi/2)
    yatak(1.3,1.3,H,0); esya('sehpa',2.9,.9,0,H); esya('dolap',5.,4.65,math.pi,H); yatak(6.,8.,H,math.pi/2) if False else None; esya('kitaplik',.42,3.6,math.pi/2,H); esya('tablo',3.4,.23,0,H+1.5); hali(2.2,1.4,5.2,3.8,H+.012,(.2,.28,.45)); esya('raf',4.6,9.05,math.pi,H)
    nokta(ad+'_yatak',2.6,2.4,H); nokta(ad+'_salon',2.8,3.1); nokta(ad+'_kapi',w-1.55,-1.6); nokta(ad+'_ic',w-1.6,1.3); ic(ad,0,0,w,d,0,2*H); otur(1.0,1.8,math.pi/2,.42,'ev'); otur(1.0,3.,math.pi/2,.42,'ev')
    p=[W.W(q)for q in((0,0,0),(w,0,0),(w,0,d),(0,0,d))]; MAP.append(('ozel' if oyuncu else 'bina',[(q[0],q[2]) for q in p]))
def hali(x0,z0,x1,z1,y,c=(.45,.12,.1)):
    W.quad('plastik',(x0,y,z1),(x1,y,z1),(x1,y,z0),(x0,y,z0),c); k=.22; W.quad('plastik',(x0+k,y+.004,z1-k),(x1-k,y+.004,z1-k),(x1-k,y+.004,z0+k),(x0+k,y+.004,z0+k),(.75,.62,.42)); k=.32; W.quad('plastik',(x0+k,y+.008,z1-k),(x1-k,y+.008,z1-k),(x1-k,y+.008,z0+k),(x0+k,y+.008,z0+k),tuple(q*.8 for q in c))
def yatak(x,z,y,yaw):
    W.push(x,z,yaw,y); W.box('parke',-.8,.0,-1.05,.8,.32,1.05,(.55,.4,.3)); W.box('parke',-.8,0,-1.1,.8,.95,-1.02,(.5,.35,.25)); W.box('plastik',-.76,.32,-1.,.76,.52,1.02,(.9,.9,.88)); W.box('plastik',-.78,.4,-.35,.78,.56,1.05,(.25,.32,.5)); W.box('plastik',-.6,.52,-.95,-.08,.64,-.6,(.95,.95,.93)); W.box('plastik',.08,.52,-.95,.6,.64,-.6,(.95,.95,.93)); W.col(-.8,0,-1.05,.8,.5,1.05); W.pop()
def mutfak(x,z,L):
    W.box('parke',x,0,z,x+L,.86,z+.55,(.8,.75,.68),coll=True); W.box('mozaik',x,.86,z-.03,x+L,.9,z+.55,(.9,.9,.9)); W.box('parke',x,1.5,z+.2,x+L,2.2,z+.55,(.8,.75,.68)); W.box('demir',x+1.2,.88,z+.08,x+1.8,.92,z+.45,(.75,.77,.8)); W.box('duz',x+2.3,.9,z+.05,x+2.9,.94,z+.5,(.08,.08,.08))
    for i in range(int(L/.6)): W.box('duz',x+.1+i*.6,.7,z-.02,x+.4+i*.6,.72,z,(.3,.3,.3),'zYy')
    W.box('demir',x+L+.05,0,z-.1,x+L+.7,1.75,z+.55,(.95,.95,.95),coll=True)
@det
def plastik_sandalye(x,z,yaw,y=0.,c=(.93,.93,.92)):
    W.push(x,z,yaw,y)
    for a,b in((-.2,-.2),(.2,-.2),(-.19,.2),(.19,.2)): W.tube('plastik',(a*1.15,0,b*1.15),(a,.42,b),.022,4,c)
    W.box('plastik',-.24,.41,-.24,.24,.45,.24,c)
    for i in range(5): X=-.2+i*.1; W.quad('plastik',(X+.04,.45,.22),(X-.04,.45,.22),(X-.035,.86,.31),(X+.035,.86,.31),c); W.quad('plastik',(X-.04,.45,.24),(X+.04,.45,.24),(X+.035,.86,.33),(X-.035,.86,.33),c)
    W.box('plastik',-.24,.84,.29,.24,.9,.34,c); W.box('plastik',-.27,.64,-.18,-.22,.67,.27,c); W.box('plastik',.22,.64,-.18,.27,.67,.27,c); W.tube('plastik',(-.245,.42,-.18),(-.245,.65,-.18),.02,4,c); W.tube('plastik',(.245,.42,-.18),(.245,.65,-.18),.02,4,c); W.pop()
@det
def kahve_masa(x,z,y=0.,tavla=True,c=(.12,.35,.25)):
    W.push(x,z,0,y); W.box('parke',-.4,.7,-.4,.4,.74,.4,(.6,.42,.3)); W.box('plastik',-.37,.74,-.37,.37,.745,.37,c,'Y')
    for a in(-.34,.34):
        for b in(-.34,.34): W.box('parke',a-.025,0,b-.025,a+.025,.7,b+.025,(.45,.3,.2),'xXzZ')
    if tavla:
        W.box('parke',-.24,.745,-.19,.24,.775,.19,(.42,.22,.12)); W.box('parke',-.215,.776,-.165,-.01,.778,.165,(.85,.68,.45),'Y'); W.box('parke',.01,.776,-.165,.215,.778,.165,(.85,.68,.45),'Y')
        for i in range(9): W.cyl('plastik',-.18+.045*(i%5)+(.2 if i>4 else 0),.778,-.12+.24*(i%2),.79,.018,n=6,col=(.9,.88,.8) if i%2 else (.1,.08,.07))
    for a,b in((.3,.28),(-.3,-.28)): cay(a,.745,b)
    W.pop(); W.col(*[ (x-.4),y,z-.4,x+.4,y+.74,z+.4])
def cay(x,y,z): W.cyl('plastik',x,y,z,y+.008,.045,n=8,col=(.92,.9,.88)); W.cyl('cam',x,y+.008,z,y+.05,.022,.018,6,(.02,.3,.0)); W.cyl('duz',x,y+.009,z,y+.072,.018,.024,7,(.42,.1,.02))
def cop(x,z,yaw=0.):
    W.push(x,z,yaw); c=(.2,.33,.26); W.box('demir',-.75,.2,-.5,.75,1.15,.5,c); W.quad('demir',(-.8,1.15,.55),(.8,1.15,.55),(.8,1.35,-.0),(-.8,1.35,0),c); W.quad('demir',(.8,1.15,-.55),(-.8,1.15,-.55),(-.8,1.35,0),(.8,1.35,0),c); W.col(-.75,0,-.5,.75,1.2,.5)
    for a in(-.6,.6):
        for b in(-.4,.4): W.cyl('duz',a,0,b,.2,.08,n=6,col=(.08,.08,.08))
    for i in range(3): X=r.uniform(-1.2,1.2); W.cyl('plastik',X,0,-.85-r.random()*.3,.35,.24,.1,7,r.choice([(.06,.06,.07),(.1,.2,.45),(.85,.85,.85)]))
    W.pop()
def direk(x,z,yaw=0.,lamba=True):
    W.cyl('beton',x,0,z,7.6,.14,.09,7,(.8,.8,.78)); W.col(x-.14,0,z-.14,x+.14,4,z+.14); W.push(x,z,yaw); W.box('parke',-.9,7.,-.05,.9,7.12,.05,(.35,.27,.2)); [W.cyl('plastik',a,7.12,0,7.27,.035,n=5,col=(.85,.85,.8)) for a in(-.8,-.4,.4,.8)]
    if lamba: W.tube('demir',(0,6.2,0),(0,6.75,-1.5),.035,5,(.5,.5,.5)); W.box('demir',-.14,6.68,-2.05,.14,6.8,-1.4,(.55,.55,.55)); W.quad('isik',(-.11,6.67,-2.),(.11,6.67,-2.),(.11,6.67,-1.45),(-.11,6.67,-1.45),(1,.62,.25)); J['lambalar'].append(wp(0,6.6,-1.75))
    W.pop()
@det
def tel(a,b,n=8,sag=.9):
    for o in(-.8,-.4,.4,.8):
        d=(b[0]-a[0],b[1]-a[1]); L=math.hypot(*d) or 1; px,pz=-d[1]/L*o,d[0]/L*o; P=[(a[0]+d[0]*t+px,7.27-sag*4*t*(1-t),a[1]+d[1]*t+pz) for t in np.linspace(0,1,n+1)]
        for i in range(n): p,q=P[i],P[i+1]; W.quad('duz',(p[0],p[1]-.012,p[2]),(q[0],q[1]-.012,q[2]),(q[0],q[1]+.012,q[2]),(p[0],p[1]+.012,p[2]),(.05,.05,.05)); W.quad('duz',(q[0],q[1]-.012,q[2]),(p[0],p[1]-.012,p[2]),(p[0],p[1]+.012,p[2]),(q[0],q[1]+.012,q[2]),(.05,.05,.05))
def agac(x,z,tip='cinar',s=1.):
    W.col(x-.2,0,z-.2,x+.2,2.5,z+.2)
    if tip=='palmiye':
        h=6.5*s+r.random(); dx=r.uniform(-.4,.4); W.cyl('parke',x,0,z,.6,.28,.2,8,(.55,.45,.36)); [W.tube('parke',(x+dx*t*t,h*t,z),(x+dx*(t+.2)**2,h*(t+.2),z),.17,7,(.55,.46,.38)) for t in(0,.2,.4,.6,.8)]
        for i in range(15):
            a=i*2.4+r.random()*.3; e=.75-1.35*(i/15); L=2.5*s; c,q=math.cos(a),math.sin(a); p0=np.array([x+dx,h,z]); p1=p0+[c*L*.5*math.cos(e),L*.5*math.sin(e)+.1,q*L*.5*math.cos(e)]; e2=e-.8; p2=p1+[c*L*.55*math.cos(e2),L*.55*math.sin(e2),q*L*.55*math.cos(e2)]; w=.55*s; n=np.array([-q*w,0,c*w])
            for A,B,u0,u1 in((p0,p1,.5,.75),(p1,p2,.75,1.)): W.quad('yaprak',tuple(A-n),tuple(B-n),tuple(B+n),tuple(A+n),(1,1,1),[(u0,.42),(u1,.42),(u1,.08),(u0,.08)])
    elif tip=='selvi':
        h=(5+3*r.random())*s; W.cyl('parke',x,0,z,1,.12,.1,6,(.4,.3,.25))
        for i in range(4): a=i*math.pi/4; c,q=math.cos(a)*h*.17,math.sin(a)*h*.17; W.quad('yaprak',(x-c,.4,z-q),(x+c,.4,z+q),(x+c,h,z+q),(x-c,h,z-q),(1,1,1),[(.03,.99),(.47,.99),(.47,.51),(.03,.51)])
    else:
        h=(2.2 if tip=='portakal' else 3.6)*s; R_=(1.3 if tip=='portakal' else 2.7)*s; W.cyl('parke',x,0,z,h,.2*s+.05,.13*s,7,(.5,.42,.35))
        for i in range(4): a=i*1.57+.4; W.tube('parke',(x,h*.75,z),(x+math.cos(a)*R_*.55,h+R_*.45,z+math.sin(a)*R_*.55),.07*s,5,(.5,.42,.35))
        for i in range(16 if tip=='portakal' else 22):
            a=r.random()*6.28;e=r.uniform(-.5,1.3); q=R_*.62; c=np.array([x+math.cos(a)*math.cos(e)*q,h+R_*.62+math.sin(e)*q*.72,z+math.sin(a)*math.cos(e)*q]); u=np.array([r.gauss(0,1) for _ in range(3)]);u/=np.linalg.norm(u);v=np.cross(u,[r.gauss(0,1) for _ in range(3)]);v/=np.linalg.norm(v); k=R_*.62; b=.62+.5*(math.sin(e)+.5)/1.5; b=min(1.1,b); W.quad('yaprak',tuple(c-u*k-v*k),tuple(c+u*k-v*k),tuple(c+u*k+v*k),tuple(c-u*k+v*k),(b,b,b*.95),[(.02,.48),(.48,.48),(.48,.02),(.02,.02)])
        if tip=='portakal':
            for i in range(14): a=r.random()*6.28; q=R_*(.75+.2*r.random()); y=h+R_*r.uniform(.1,.9); W.cyl('plastik',x+math.cos(a)*q*.8,y,z+math.sin(a)*q*.8,y+.09,.05,.03,5,(1,.45,.05))
def cit(x0,z0,x1,z1,h=2.,m='tel',col=(.5,.5,.5)):
    L=math.hypot(x1-x0,z1-z0); W.push(x0,z0,-math.atan2(z1-z0,x1-x0))
    if m=='duvar': W.box('tugla' if r.random()<.5 else 'siva',0,0,-.1,L,h,.1,(.9,.88,.84),coll=True); W.box('beton',-.02,h,-.14,L+.02,h+.08,.14,(.8,.8,.8))
    else:
        n=max(1,int(L/2.5)); [W.cyl('demir',i*L/n,0,0,h,.035,n=5,col=col) for i in range(n+1)]; W.col(0,0,-.05,L,h,.05); l=W.lay;W.lay='detay'
        for v in np.arange(.1,h,.22): W.box('demir',0,v,-.006,L,v+.012,.006,col,'zZ')
        for v in np.arange(0,L,.22): W.box('demir',v,.05,-.006,v+.012,h,.006,col,'zZ')
        W.lay=l; W.box('demir',0,h-.04,-.02,L,h,.02,col)
    W.pop()
def kasa(x,z,yaw,y=0.,ne=None):
    W.push(x,z,yaw,y); c=(.62,.47,.3)
    for a in(0,.13): W.box('parke',-.3,a+.02,-.2,.3,a+.11,-.185,c); W.box('parke',-.3,a+.02,.185,.3,a+.11,.2,c); W.box('parke',-.3,a+.02,-.2,-.285,a+.11,.2,c); W.box('parke',.285,a+.02,-.2,.3,a+.11,.2,c)
    W.box('parke',-.3,0,-.2,.3,.02,.2,c); ne=ne or r.choice([(1,.45,.05),(.75,.08,.05),(.25,.5,.1),(.9,.75,.1),(.35,.1,.3)])
    for i in range(4):
        for j in range(3): W.cyl('plastik',-.21+i*.14,.16,-.12+j*.12,.27+r.random()*.03,.066,.03,6,tuple(q*r.uniform(.8,1.1) for q in ne))
    W.pop()
# --------------------------------------------------- YERLEŞİM
RX=[-350,-210,-70,70,210,350]; RZ=list(RX); YH=4.5; KW=2.5; HB=63.
def zemin(m,x0,z0,x1,z1,y,col=(1,1,1),coll=True):
    xs=sorted({x0,x1,*[v for v in np.arange(-10*CH-CH/2,10*CH,CH) if x0<v<x1]}); zs=sorted({z0,z1,*[v for v in np.arange(-10*CH-CH/2,10*CH,CH) if z0<v<z1]})
    for i in range(len(xs)-1):
        for j in range(len(zs)-1): W.quad(m,(xs[i],y,zs[j+1]),(xs[i+1],y,zs[j+1]),(xs[i+1],y,zs[j]),(xs[i],y,zs[j]),col); coll and W.col(xs[i],y-.5,zs[j],xs[i+1],y,zs[j+1])
def yollar():
    lim=350+YH; nehir=lambda x0,x1,z0,z1:False
    for z in RZ:
        zemin('asfalt',-lim,z-YH,lim,z+YH,0); MAP.append(('yol',[(-lim,z-YH),(lim,z-YH),(lim,z+YH),(-lim,z+YH)]))
        for i in range(5):
            x=RX[i]+YH+4
            while x<RX[i+1]-YH-6: W.quad('cizgi',(x,.012,z+.07),(x+3,.012,z+.07),(x+3,.012,z-.07),(x,.012,z-.07),(.85,.85,.8)); x+=6.5
    for x in RX:
        MAP.append(('yol',[(x-YH,-lim),(x+YH,-lim),(x+YH,lim),(x-YH,lim)]))
        for j in range(5):
            zemin('asfalt',x-YH,RZ[j]+YH,x+YH,RZ[j+1]-YH,0); z=RZ[j]+YH+4
            while z<RZ[j+1]-YH-6: W.quad('cizgi',(x-.07,.012,z+3),(x+.07,.012,z+3),(x+.07,.012,z),(x-.07,.012,z),(.85,.85,.8)); z+=6.5
    for x in RX[1:5]:
        for z in RZ[1:5]:  # yaya geçidi
            for s in(-1,1):
                for k in range(8): a=-YH+.5+k*1.08; W.quad('cizgi',(x+a,.013,z+s*6.6+1.),(x+a+.55,.013,z+s*6.6+1.),(x+a+.55,.013,z+s*6.6-1.),(x+a,.013,z+s*6.6-1.),(.9,.9,.88)); W.quad('cizgi',(x+s*6.6-1,.013,z+a+.55),(x+s*6.6+1,.013,z+a+.55),(x+s*6.6+1,.013,z+a),(x+s*6.6-1,.013,z+a),(.9,.9,.88))
def kaldirimlar(cx,cz,nehir=False):
    """blok çevresi kaldırım + ağaç + direk"""
    a=70-YH; b=HB; k=.14
    for x0,z0,x1,z1 in((-a,-a,a,-b),(-a,b,a,a),(-a,-b,-b,b),(b,-b,a,b)): zemin('kaldirim',cx+x0,cz+z0,cx+x1,cz+z1,k,coll=False); W.box('beton',cx+x0,0,cz+z0,cx+x1,k+.005,cz+z1,(.85,.85,.82),'xXzZ',coll=True)
    if not nehir:
        P=[]
        for s in range(4):
            W.push(cx,cz,s*math.pi/2); 
            for i,t in enumerate((-52,-26,0,26,52)):
                direk(t,-a+.4,0) if i%2==0 else None; 
                if i%2==0 and s in(0,1): P.append(W.W((t,0,-a+.4)))
                if i%2==1 and r.random()<.8: agac(t+3,-a+.9,r.choice(['portakal','portakal','palmiye']),.9); W.box('toprak',t+2.4,k,-a+.3,t+3.6,k+.02,-a+1.5,(1,1,1),'Y')
            if r.random()<.6: cop(r.choice([-39,-13,13,39]),-a+.9)
            W.pop()
        for i in(0,1,3,4): tel((P[i][0],P[i][2]),(P[i+1][0],P[i+1][2])) 
def sira(x0,x1,d,opts,fl=(1,3),dukkan=.0,ozel=None,tip1=.12):
    """ön yüzü -z olan bitişik ev sırası; ozel: [(fonk,genişlik)] başa"""
    x=x0
    for f,w in(ozel or []): W.push(x,0); f(); W.pop(); x+=w+.05
    while x1-x>5.5:
        w=r.uniform(7,10.5); 
        if x1-x-w<5.5: w=x1-x if x1-x<11.5 else (x1-x)/2
        n=r.randint(*fl); W.push(x,r.choice([0,0,.3,.6])); ev(w-.04,d-r.random()*1.2-.6,n,dukkan=(r.random()<dukkan),tip=int(n<3 and r.random()<tip1)); W.pop(); x+=w
def ada(x0,z0,x1,z1,d=9.5,fl=(1,3),dukkan=0.,on=None,arka=None,zeminm='beton'):
    """parsel: kuzey ve güney sırası + avlu"""
    W.box(zeminm,x0,0,z0,x1,.06,z1,(.8,.78,.74),'xXzZY',coll=True)
    if on!='bos': W.push(x0,z0); sira(0,x1-x0,d,None,fl,dukkan,on); W.pop()
    if arka!='bos': W.push(x1,z1,math.pi); sira(0,x1-x0,d,None,fl,dukkan,arka); W.pop()
    g=(z1-z0)-2*d
    if g>2 and on!='bos' and arka!='bos':
        for x,n in((x0+.1,0),(x1-.1,1)): cit(x,z0+d,x,z1-d-1.3,2.1,'duvar')
        if r.random()<.6: agac((x0+x1)/2+r.uniform(-5,5),(z0+z1)/2,r.choice(['portakal','cinar']),.75)
        for _ in range(3):
            if r.random()<.6: plastik_sandalye(r.uniform(x0+3,x1-3),(z0+z1)/2+r.uniform(-1.5,1.5),r.random()*6,.06,r.choice(PLS))
        camasir(x0+4,x1-8,2.1,(z0+z1)/2+1.5)
def izgara_blok(cx,cz,n=4,al=5.,fl=(1,3),dukkan=.05,ozel={},bos=()):
    """dar sokaklı mahalle bloğu"""
    zemin('kilittas',cx-HB,cz-HB,cx+HB,cz+HB,.02); s=(2*HB-(n-1)*al)/n
    for i in range(n):
        for j in range(n):
            if (i,j) in bos: continue
            x0=cx-HB+i*(s+al); z0=cz-HB+j*(s+al); o=ozel.get((i,j),{}); edge=j in(0,n-1); ada(x0,z0,x0+s,z0+s,9.3,fl,.45 if edge else dukkan,**o); MAP.append(('zemin',[(x0,z0),(x0+s,z0),(x0+s,z0+s),(x0,z0+s)]))
    for i in range(n-1): # ara sokak lambaları
        x=cx-HB+(i+1)*s+i*al+.35
        for z in(-40,-8,26): direk(x,cz+z,-math.pi/2)
# ---------- özel binalar (yerel: ön -z)
def kahvehane():
    w,d,H=14.,10.,3.6; kabuk(0,0,w,d,0,H,{'n':[(1,4.6,.6,2.7,'p'),(6.2,7.8,0,2.5,'k'),(9.4,13,.6,2.7,'p')],'w':[(3,5,1,2.4,'p')]},{'n':'siva','*':'tugla'},{'n':(.62,.75,.66),'*':(1,1,1)},ic='badana',icol=(.80,.78,.66),fr=(.35,.2,.12)); doseme(.02,.02,w-.02,d-.02,.03,'mozaik',coll=False); doseme(.02,.02,w-.02,d-.02,H,'beton',tav=(.9,.88,.8)); W.push(0,0,0,H); 
    kabuk(0,0,w,d,0,2.9,{'n':[(1.5,3.2,.9,2.2,'p'),(6,8,.9,2.2,'p'),(10.5,12.4,.9,2.2,'p')]},{'*':'siva'},{'*':(.9,.84,.7)}); cati(0,0,w,d,2.9,(.9,.84,.7)); W.pop(); kapi(w-6.2,.1,1.6,2.5,math.pi,0,'cam',(.35,.2,.12),0,'kahve'); tabela(0,2.6,11.4,H-.72,-.13); tente(.4,w-.4,H-.75,0,2.6,(.55,.1,.1)); isik(3.5,3.1,3.5,1.2,7); isik(10.5,3.1,3.5,1.2,7); isik(7,3.1,7.5,1,6); isik(7,2.6,-1.6,1.1,8,'dis')
    for x,z in((3,3.),(3,6.8),(7,5.),(11,3.),(11,6.4)):
        kahve_masa(x,z,.03); 
        for a in range(4): y=a*math.pi/2; X,Z=x+math.sin(y)*.72,z+math.cos(y)*.72; plastik_sandalye(X,Z,y,.03,(.45,.3,.2)); otur(X,Z,y+math.pi,.44,'kahve')
    for x,z in((2.2,-2.2),(5.,-2.4),(9.6,-2.3),(12.2,-2.2)):
        kahve_masa(x,z,.0); 
        for a in range(4): y=a*math.pi/2+.2; X,Z=x+math.sin(y)*.74,z+math.cos(y)*.74; plastik_sandalye(X,Z,y,.0,(.93,.93,.92)); otur(X,Z,y+math.pi,.44,'kahve_dis')
    W.box('parke',1.,0,8.7,6.,1.05,9.3,(.5,.35,.25),coll=True); W.box('mozaik',.9,1.05,8.6,6.1,1.1,9.4); W.cyl('demir',2,1.1,9,1.6,.2,.14,10,(.85,.8,.7)); W.cyl('demir',2,1.6,9,1.8,.09,.07,8,(.85,.8,.7)); [cay(3+.12*(i%6),1.1,8.85+.12*(i//6)) for i in range(18)]; esya('raf',6.8,9.5,math.pi); esya('tablo',.23,2,math.pi/2,1.7); esya('tablo',w-.23,5,-math.pi/2,1.7); W.box('duz',12.2,2.2,.25,13.4,2.95,.32,(.03,.03,.04)); nokta('kahve_ocak',3.5,9.55,yaw=math.pi)
    nokta('kahve_on',7,-4.8); nokta('kahve_ic',7,2.); nokta('kahve_masa',5.,-3.6); ic('Dostlar Kahvehanesi',0,0,w,d,0,H); alan('Dostlar Kahvehanesi',-1,-5,w+1,d); p=[W.W(q)for q in((0,0,0),(w,0,0),(w,0,d),(0,0,d))]; MAP.append(('ozel',[(q[0],q[2]) for q in p]))
def dukkan_ic(ad,tab,w=8.,d=8.5,col=(.9,.88,.84),doldur=None,kat=1,zem='karo',tc=(.7,.1,.1),isim=''):
    H=3.3; kabuk(0,0,w,d,0,H,{'n':[(.4,w-2.,.45,2.55,'p'),(w-1.6,w-.5,0,2.4,'k')]},{'n':'siva','*':'tugla'},{'n':col,'*':(1,1,1)},ic='badana',icol=(.92,.92,.9)); doseme(.02,.02,w-.02,d-.02,.03,zem,coll=False); doseme(.02,.02,w-.02,d-.02,H,'beton',tav=(.95,.95,.92)); kapi(1.6,.1,1.1,2.4,math.pi,0,'cam',(.75,.75,.78),0,ad); tabela(tab,.3,w-.3,H-.68,-.13); tente(.3,w-.3,H-.7,0,1.4,tc); isik(w/2,2.9,d/2,1.2,7); isik(w/2,2.5,-1.3,.9,6,'dis')
    W.push(0,0,0,H); 
    for f in range(kat): W.push(0,0,0,f*2.9); kabuk(0,0,w,d,0,2.9,{'n':[(1,2.6,.9,2.2,'p'),(w-2.8,w-1,.9,2.2,'p')]},{'*':'siva'},{'*':col}); W.pop()
    cati(0,0,w,d,kat*2.9,col); W.pop()
    if doldur: doldur(w,d)
    nokta(ad+'_on',w/2,-2.2); nokta(ad+'_ic',w/2,3.2); nokta(ad+'_tezgah',w/2+1,d-1.,yaw=math.pi); ic(isim or ad,0,0,w,d,0,H); alan(isim or ad,-.5,-3,w+.5,d); p=[W.W(q)for q in((0,0,0),(w,0,0),(w,0,d),(0,0,d))]; MAP.append(('ozel',[(q[0],q[2]) for q in p]))
def raflar(x,z,yaw,L,n=5):
    W.push(x,z,yaw); W.box('demir',0,0,-.02,L,2.,.0,(.8,.8,.8)); W.col(0,0,-.45,L,2,0)
    for k in range(n):
        y=.12+k*.4; W.box('demir',0,y,-.42,L,y+.025,0,(.85,.85,.85)); X=.05
        while X<L-.1:
            q=.07+r.random()*.09; h=.12+r.random()*.18; c=r.choice([(.8,.1,.1),(.1,.3,.7),(.95,.8,.1),(.1,.5,.25),(.9,.9,.9),(.9,.45,.1),(.5,.2,.5),(.3,.18,.1)]); W.box('plastik',X,y+.025,-.38,X+q,y+.025+h,-.12,c,'xXYz'); X+=q+.012
    W.pop()
def d_bakkal(w,d):
    raflar(w-.25,d-.22,math.pi*0,-0+.01) if False else None; raflar(.6,d-.22,0,w-1.4); W.push(.22,d-.8); W.pop(); raflar(.22,1.2,-math.pi/2,4.5) if False else None
    W.push(w-.22,6.,math.pi/2); raflar(0,0,0,4.6); W.pop(); W.push(w/2-1.2,4.6); raflar(0,0,0,2.6,4); W.pop(); W.box('parke',.8,0,2.2,1.4,1.,4.6,(.75,.7,.6),coll=True); W.box('demir',.9,1.,2.6,1.3,1.25,3.,(.2,.2,.22))
    for i in range(4): kasa(3+i*.75 if i<4 else 0,-.75,0,.35 if i%2 else .0)
def d_berber(w,d):
    W.quad('cam',(.23,2.2,1.5),(.23,2.2,7),(.23,.95,7),(.23,.95,1.5),(.0,.9,.9)) if False else W.quad('cam',(.23,.95,7),(.23,.95,1.5),(.23,2.2,1.5),(.23,2.2,7),(.0,.95,.95),[(5,1),(0,1),(0,0),(5,0)]); W.box('parke',.2,.75,1.4,.6,.85,7.1,(.5,.35,.25),coll=True)
    for z in(2.2,4.2,6.2): W.cyl('demir',1.5,0,z,.45,.3,.06,10,(.8,.8,.82)); W.box('deri',1.2,.45,z-.3,1.8,.6,z+.3,(.55,.1,.08)); W.box('deri',1.75,.6,z-.28,1.88,1.25,z+.28,(.55,.1,.08)); W.box('deri',1.3,.6,z-.34,1.8,.75,z-.28,(.15,.15,.15)); W.box('deri',1.3,.6,z+.28,1.8,.75,z+.34,(.15,.15,.15)); otur(1.55,z,-math.pi/2,.6,'berber')
    esya('koltuk2',w-.75,4,-math.pi/2); otur(w-.95,3.6,-math.pi/2,.42,'berber'); esya('bitki2',w-.7,6.5)
def d_kebap(w,d):
    W.box('tugla',.4,0,d-1.4,3.8,1.,d-.5,(1,1,1),coll=True); W.box('duz',.6,1.,d-1.3,3.6,1.05,d-.6,(.05,.05,.05)); W.box('isik',.8,1.04,d-1.15,3.4,1.06,d-.75,(1,.25,.04),'Y'); W.box('sac',.3,2.,d-1.6,3.9,2.5,d-.3,(.8,.8,.8)); [W.box('duz',.8+i*.3,1.09,d-1.45,.84+i*.3,1.12,d-.55,(.4,.2,.12)) for i in range(9)]
    for x,z in((2,2.4),(5.6,2.6),(2,4.8),(5.6,5.2)):
        kahve_masa(x,z,.03,False,(.85,.82,.75)); 
        for a in(0,2): y=a*math.pi/2; X,Z=x+math.sin(y)*.7,z+math.cos(y)*.7; plastik_sandalye(X,Z,y,.03,(.5,.12,.1)); otur(X,Z,y+math.pi,.44,'kebap')
    esya('dolap',w-1.6,d-.5,math.pi)
def oto_tamir():
    w,d,H=16.,12.,4.8; kabuk(0,0,w,d,0,H,{'n':[(1,6.5,0,3.8,'k'),(9,14.5,0,3.8,'k')]},{'*':'sac','n':'siva'},{'*':(.7,.75,.8),'n':(.75,.78,.8)},ic='beton',icol=(.85,.85,.85)); doseme(.02,.02,w-.02,d-.02,.02,'beton',(.6,.6,.6),coll=False); doseme(.02,.02,w-.02,d-.02,H,'sac',(.8,.8,.8),tav=(.6,.6,.6)); tabela(4,3.5,12.5,H-.95,-.13); isik(4,4.3,6,1.4,9); isik(12,4.3,6,1.4,9)
    raflar(5,d-.25,0,5); W.box('demir',1,.0,d-1.,4,.95,d-.4,(.6,.12,.1),coll=True); [lastik(14.6,.0+i*.22,2+ (i//5)*.8) for i in range(5)]; [lastik(14.6,i*.22,2.9) for i in range(4)]
    for x in(2.2,5.8): W.box('demir',x-.12,0,6,x+.12,2.6,6.3,(.15,.3,.6),coll=True)
    W.box('demir',1.9,1.7,4.2,2.4,1.8,8.,(.15,.3,.6)); W.box('demir',5.6,1.7,4.2,6.1,1.8,8.,(.15,.3,.6)); nokta('tamirci_on',8,-3.5); nokta('tamirci_ic',8,5); nokta('tamirci_arac',11.7,5,yaw=math.pi); ic('Nuri Usta Oto Tamir',0,0,w,d,0,H); alan('Nuri Usta Oto Tamir',-1,-6,w+1,d); p=[W.W(q)for q in((0,0,0),(w,0,0),(w,0,d),(0,0,d))]; MAP.append(('ozel',[(q[0],q[2]) for q in p]))
def lastik(x,y,z): W.cyl('duz',x,y,z,y+.2,.32,n=10,col=(.05,.05,.05)); W.cyl('duz',x,y+.2,z,y+.201,.18,n=8,col=(.15,.15,.15))
def hangar(ad,w,d,H=7.,tab=25,kutular=14,ano=None,col=(.75,.78,.8)):
    kabuk(0,0,w,d,0,H,{'n':[(w/2-2.6,w/2+2.6,0,4.4,'k'),*[(a,a+1.6,H-2.2,H-.9,'p') for a in(2,w-3.6)]],'s':[(2,3.2,0,2.3,'k')],'e':[(a,a+1.8,H-2.2,H-.9,'p') for a in np.arange(3,d-3,6)],'w':[(a,a+1.8,H-2.2,H-.9,'p') for a in np.arange(3,d-3,6)]},{'*':'sac','n':'tugla'},{'*':col,'n':(1,1,1)},ic='beton',icol=(.75,.74,.7)); doseme(.02,.02,w-.02,d-.02,.02,'beton',(.62,.6,.58),coll=False)
    k=2.2; W.quad('sac',(-.3,H,d+.3),(-.3,H,-.3),(w/2,H+k,-.3),(w/2,H+k,d+.3),(.8,.72,.66)) if False else None; W.quad('sac',(w/2,H+k,-.3),(-.3,H,-.3),(-.3,H,d+.3),(w/2,H+k,d+.3),(.8,.74,.68)); W.quad('sac',(w+.3,H,-.3),(w/2,H+k,-.3),(w/2,H+k,d+.3),(w+.3,H,d+.3),(.8,.74,.68)); W.quad('sac',(-.3,H,-.3),(w/2,H+k,-.3),(w/2,H+k,d+.3),(-.3,H,d+.3),(.45,.45,.45)); W.quad('sac',(w/2,H+k,-.3),(w+.3,H,-.3),(w+.3,H,d+.3),(w/2,H+k,d+.3),(.45,.45,.45))
    W.quad('tugla',(w,H,0),(0,H,0),(w/2,H+k,0),(w/2,H+k,0)); W.quad('tugla',(0,H,d),(w,H,d),(w/2,H+k,d),(w/2,H+k,d)); W.quad('tugla',(0,H,.2),(w,H,.2),(w/2,H+k,.2),(w/2,H+k,.2)); W.quad('tugla',(w,H,d-.2),(0,H,d-.2),(w/2,H+k,d-.2),(w/2,H+k,d-.2)); W.col(0,H,0,w,H+.3,d)
    for z in np.arange(5,d-2,5.):
        W.tube('demir',(.2,H-.1,z),(w-.2,H-.1,z),.08,4,(.35,.35,.37)); W.tube('demir',(.2,H,z),(w/2,H+k-.1,z),.07,4,(.35,.35,.37)); W.tube('demir',(w-.2,H,z),(w/2,H+k-.1,z),.07,4,(.35,.35,.37))
        for x in(.4,w-.4): W.box('demir',x-.12,0,z-.12,x+.12,H,z+.12,(.35,.35,.37),'xXzZ',coll=True)
    for i in range(kutular): x=r.uniform(2,w-3.5) ; z=r.uniform(4,d-3.5); kutu(x,z,r.choice([1.,1.2,1.4]),r.random()*.4,2 if r.random()<.35 else 1)
    tabela(tab,w/2-4.5,w/2+4.5,4.9,-.13); isik(w*.3,H-.4,d*.35,1.5,12); isik(w*.7,H-.4,d*.7,1.5,12); isik(w/2,4.6,-1.5,1.2,9,'dis'); nokta(ad+'_on',w/2,-5); nokta(ad+'_ic',w/2,d/2); nokta(ad+'_arka',w-3,d-3); ic(ad,0,0,w,d,0,H); 
    p=[W.W(q)for q in((0,0,0),(w,0,0),(w,0,d),(0,0,d))]; MAP.append(('bina',[(q[0],q[2]) for q in p]))
def kutu(x,z,s,yaw=0.,kat=1,y=0.):
    W.push(x,z,yaw,y); c=(.75,.6,.42)
    for k in range(kat):
        q=k*s; W.box('parke',0,q,0,s,q+s*.98,s,c,coll=True)
        for a in(0,s-.1): W.box('parke',a,q,-.02,a+.1,q+s*.98,0,(.55,.42,.3)); W.box('parke',0,q+a*.98,-.021,s,q+a*.98+.1,0,(.55,.42,.3))
    W.pop()
def apartman(w,d,fl,col=None,giris=True):
    col=col or r.choice(SIVA); c2=r.choice([(.55,.5,.48),(.75,.45,.35),(.5,.58,.65),(.9,.88,.84)]); H=2.9; n=max(3,int(w/3.4)); sl=w/n; bal=[i for i in range(n) if i%2==(0 if n%2 else r.randrange(2))]; fr=(.88,.88,.86)
    for f in range(fl):
        y=f*H; an=[]
        for i in range(n):
            c=(i+.5)*sl
            if f==0 and i==n//2: an.append((c-.9,c+.9,.1,2.4,'p')); continue
            if i in bal and f>0: an+= [(c-1.05,c-.05,.05,2.2,'p'),(c+.15,c+1.05,.9,2.2,'p')]
            else: an.append((c-.75,c+.75,.9,2.25,'p'))
        yn=[(q-.6,q+.6,.95,2.2,'p') for q in(d*.28,d*.72)]; kabuk(0,0,w,d,y,H,{'n':an,'s':[((i+.5)*sl-.7,(i+.5)*sl+.7,.9,2.2,'p') for i in range(n)],'e':yn,'w':yn},{'*':'siva'},{'*':col if f else c2},fr=fr)
        W.box('beton',-.05,y+H-.12,-.05,w+.05,y+H,d+.05,tuple(q*.9 for q in col),'xXzZy')
        if f:
            for i in bal: c=w-(i+.5)*sl; balkon(c-sl*.45,c+sl*.45,y,0,1.3,c2)
            for i in range(n):
                if i not in bal and r.random()<.45: klima(w-(i+.5)*sl,y+.25,0,0)
                if r.random()<.3: klima((i+.5)*sl,y+.25,d,math.pi)
    cati(0,0,w,d,fl*H,col,filiz=False,par=1.); W.box('siva',w*.4,fl*H,d*.4,w*.6,fl*H+2.4,d*.7,col,coll=True); W.box('beton',w/2-2,0,-1.6,w/2+2,.14,0,(.8,.8,.8)); W.box('beton',w/2-2,2.55,-1.6,w/2+2,2.75,0,(.8,.8,.8)); isik(w/2,2.4,-.8,.8,5,'dis')
    p=[W.W(q)for q in((0,0,0),(w,0,0),(w,0,d),(0,0,d))]; MAP.append(('bina',[(q[0],q[2]) for q in p]))
def otopark(x0,z0,x1,z1,dolu=.6):
    zemin('asfalt',x0,z0,x1,z1,.05,(1.1,1.1,1.1)); n=int((x1-x0)/2.8)
    for i in range(n+1):
        x=x0+.2+i*2.8
        for z in(z0,z1-5): W.quad('cizgi',(x-.05,.062,z+5),(x+.05,.062,z+5),(x+.05,.062,z),(x-.05,.062,z),(.9,.9,.88))
        if i<n:
            if r.random()<dolu: J['park'].append([*wp(x+1.4,.05,z0+2.6),round(W.yaw(),3),''])
            if z1-z0>15 and r.random()<dolu: J['park'].append([*wp(x+1.4,.05,z1-2.6),round(W.yaw()+math.pi,3),''])
exec(open(os.path.join(os.path.dirname(os.path.abspath(__file__)),'dunya_bloklar.py')).read())
