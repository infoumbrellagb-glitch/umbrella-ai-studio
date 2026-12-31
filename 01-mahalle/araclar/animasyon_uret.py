"""CMU mocap BVH -> oyun iskeleti. Çıktı: varliklar/karakter/animasyon.glb"""
import sys,os,numpy as np
from scipy.spatial.transform import Rotation as Ro
import karakter_uret as KU
from glb import Glb
D='/home/user/una-dinosauria/cmu-mocap/data/'
def bvh(f):
    L=open(D+'%03d/%s.bvh'%(int(f.split('_')[0]),f)).read().split('\n'); J=[];st=[];i=0
    while not L[i].startswith('MOTION'):
        p=L[i].split()
        if p and p[0] in('ROOT','JOINT'): J.append(dict(n=p[1],p=st[-1] if st else -1,o=None,c=[]));st.append(len(J)-1)
        elif p and p[0]=='End': st.append(-2)
        elif p and p[0]=='OFFSET' and st[-1]>=0: J[st[-1]]['o']=np.array([float(x) for x in p[1:]])
        elif p and p[0]=='CHANNELS': J[st[-1]]['c']=p[2:]
        elif p and p[0]=='}': st.pop()
        i+=1
    n=int(L[i+1].split()[1]); dt=float(L[i+2].split()[2]); X=np.array([[float(x) for x in l.split()] for l in L[i+3:i+3+n]])
    k=0;G={};O={}; 
    for j in J:
        c=j['c']; ch=X[:,k:k+len(c)]; k+=len(c)
        if len(c)==6: pos=ch[:,:3]; ch=ch[:,3:]; c=c[3:]
        r=Ro.from_euler(''.join(q[0] for q in c).upper(),ch,degrees=True)
        G[j['n']]=r if j['p']<0 else G[J[j['p']]['n']]*r; O[j['n']]=j['o']
    return G,O,pos,1/dt
MAPB={'Kalca':'Hips','Bel':'LowerBack','Gogus':'Spine','UstGogus':'Spine1','Boyun':'Neck1','Kafa':'Head'}
for S,s in (('L','Left'),('R','Right')): MAPB.update({'Kopru'+S:s+'Shoulder','Kol'+S:s+'Arm','OnKol'+S:s+'ForeArm','El'+S:s+'Hand','Uyluk'+S:s+'UpLeg','Baldir'+S:s+'Leg','Ayak'+S:s+'Foot','AyakUcu'+S:s+'ToeBase'})
CHD={'Left':('LeftForeArm','LeftHand','LeftLeg','LeftFoot'),'Right':('RightForeArm','RightHand','RightLeg','RightFoot')}
def arc(a,b):
    a=a/np.linalg.norm(a);b=b/np.linalg.norm(b);c=np.cross(a,b);s=np.linalg.norm(c)
    return Ro.identity() if s<1e-6 else Ro.from_rotvec(c/s*np.arctan2(s,a@b))
IX=KU.IX;PAR=KU.PAR;BN=KU.BN
v=KU.shape(dict(yas=25,boy=.55)); y0=v[KU.REG!=255][:,1].min(); JP=(np.array([v[KU.BM['joints'][KU.bh[h]]].mean(0) for h in KU.HEAD])-[0,y0,0])*.1
td=lambda a,b:JP[IX[b]]-JP[IX[a]]
def fk(Lr,hp):
    """yerel dönüşler -> dünya konumları"""
    G=[None]*len(BN);P=[None]*len(BN)
    for i,n in enumerate(BN):
        p=PAR[i]; l=Lr.get(n,Ro.identity(len(hp)))
        if p<0: G[i]=l;P[i]=hp
        else: G[i]=G[p]*l;P[i]=P[p]+G[p].apply(np.tile(JP[i]-JP[p],(len(hp),1)))
    return G,P
def retarget(f,a=0,b=None,yaw=True):
    G,O,pos,fps=bvh(f); st=max(1,int(round(fps/30))); 
    s=np.linalg.norm(td('UylukL','BaldirL'))+np.linalg.norm(td('BaldirL','AyakL')); s/=np.linalg.norm(O['LeftLeg'])+np.linalg.norm(O['LeftFoot'])
    n=len(pos); b=n if b is None else int(b*fps); sl=slice(1+int(a*fps),b,st); T={}
    for t,q in MAPB.items():
        A=G[q][0].inv()
        S=t[-1]; sd='Left' if S=='L' else 'Right'
        if t[:-1] in('Kol','OnKol','El','Uyluk','Baldir'):
            c={'Kol':('OnKol','ForeArm'),'OnKol':('El','Hand'),'El':('El','Hand'),'Uyluk':('Baldir','Leg'),'Baldir':('Ayak','Foot')}[t[:-1]]
            src=td(t if t[:-1]!='El' else 'OnKol'+S,c[0]+S); A=arc(src,O[sd+c[1]])
            if t[:-1]in('Uyluk','Baldir'): # öne bakış yönünü koru
                pass
        if t[:-1]=='Kopru': A=Ro.identity()
        T[t]=G[q][sl]*A
    hp=pos[sl]*s
    # ilk yöne göre düzelt: gidiş yönü +Z
    F=T['Kalca'].apply([0,0,1]).mean(0)
    if yaw=='yol': d=hp[-1]-hp[0]; F=d
    y=Ro.from_euler('Y',-np.arctan2(F[0],F[2])); T={k:y*r for k,r in T.items()}; hp=y.apply(hp)
    return T,hp
def local(T):
    out={}
    for t in T:
        p=PAR[IX[t]]; out[t]=T[t] if p<0 else T[BN[p]].inv()*T[t]
    return out
def ground(L,hp):
    _,P=fk(L,hp); m=np.minimum.reduce([np.minimum(P[IX['AyakUcu'+s]][:,1]-JP[IX['AyakUcu'+s]][1],P[IX['Ayak'+s]][:,1]-JP[IX['Ayak'+s]][1]) for s in 'LR'])
    return m,P
def crop(L,hp,a,b): return {k:r[a:b] for k,r in L.items()},hp[a:b].copy()
def slerp(a,b,w): return Ro.from_rotvec((b*a.inv()).as_rotvec()*np.asarray(w)[:,None])*a
def loop(L,hp,a,n,x):
    """a..a+n döngüsü, x karelik geçiş: sonu, başın öncesine harmanla"""
    o={};w=np.linspace(0,1,x+2)[1:-1]; w=w*w*(3-2*w)
    x=min(x,a); w=np.linspace(0,1,x+2)[1:-1]; w=w*w*(3-2*w)
    for k,r in L.items():
        q=r[a:a+n].as_quat()
        if x: q[n-x:]=slerp(r[a+n-x:a+n],r[a-x:a],w).as_quat()
        o[k]=Ro.from_quat(q)
    h=hp[a:a+n].copy()
    if x: h[n-x:]=h[n-x:]*(1-w[:,None])+hp[a-x:a]*w[:,None]
    return o,h
CL={}
def gait(name,f,a=0,b=None,yaw='yol',cyc=1):
    T,hp=retarget(f,a,b,yaw)
    k=9; vv=np.zeros((len(hp),3)); vv[k:-k]=(hp[2*k:]-hp[:-2*k])*30/(2*k); vv[:,1]=0; sp=np.linalg.norm(vv,axis=1); lim=.6*np.percentile(sp,90); bl=0;br=(0,len(hp)); i=0
    while i<len(hp):
        if sp[i]<lim: i+=1;continue
        j=i; h0=np.arctan2(vv[i,0],vv[i,2])
        while j<len(hp) and sp[j]>=lim and abs((np.arctan2(vv[j,0],vv[j,2])-h0+np.pi)%(2*np.pi)-np.pi)<.5: j+=1
        if j-i>bl: bl=j-i;br=(i,j)
        i=max(i+4,j-20) if j-i<200 else j
    if br[1]-br[0]<45: br=(0,len(hp))
    T={q:r[br[0]:br[1]] for q,r in T.items()}; hp=hp[br[0]:br[1]]; F=hp[-1]-hp[0]
    if yaw=='geri': F=-F
    y=Ro.from_euler('Y',-np.arctan2(F[0],F[2])); T['Kalca']=T['Kalca']; T={q:y*r for q,r in T.items()}; hp=y.apply(hp); print('   pencere',br,end=' ')
    L=local(T); _,P=fk(L,hp); d=(P[IX['AyakL']]-P[IX['AyakR']])[:,2]; n=len(d); d=d-d.mean()
    best=min(range(12,min(60,n*2//3)),key=lambda k:np.abs(d[k:]-d[:-k]).mean()+ .0004*k); N=best*cyc
    feat=np.concatenate([P[IX[q]]-hp for q in('AyakL','AyakR','ElL','ElR','BaldirL','BaldirR')],1)
    c=[(np.linalg.norm(feat[i+N]-feat[i]),i) for i in range(4,n-N)]; i0=min(c)[1] if c else 0
    v=(hp[i0+N]-hp[i0]) if i0+N<n else hp[-1]-hp[0]
    t=(np.arange(n)-i0)/N; h=hp.copy(); h-=hp[i0]; h[:,0]-=v[0]*t; h[:,2]-=v[2]*t; h[:,1]=hp[:,1]
    L,h=loop(L,h,i0,N,min(5,i0)); h[:,0]-=h[:,0].mean(); h[:,2]-=h[:,2].mean()
    m,_=ground(L,h); h[:,1]-=np.percentile(m,8); CL[name]=(L,h,True); print(name,f,'döngü',N,'hız %.2f m/s'%(np.hypot(v[0],v[2])/N*30)); return np.hypot(v[0],v[2])/N*30
def still(name,f,a,b,lp=True,floor=True,keep=False):
    T,hp=retarget(f,max(0,a-.6),b); L=local(T); n=len(hp); k=min(18,int(min(a,.6)*30)); h=hp-hp[k:].mean(0)*[1,0,1]
    if keep: h=hp-hp[k]*[1,0,1]
    if lp: L,h=loop(L,h,k,n-k,k)
    else: L,h=crop(L,h,k,n)
    m,_=ground(L,h)
    if floor: h[:,1]-=np.percentile(m,20)
    CL[name]=(L,h,lp); print(name,f,len(h)/30)
def pose(name,rots,hy=None,secs=1.,base=None):
    """elle yazılmış duruş: {kemik:(x,y,z derece, dünya eksenlerinde ebeveyne göre)}"""
    n=2; L={k:Ro.identity(n) for k in MAPB}
    if base: L={k:Ro.concatenate([r[0:1]]*n) for k,r in CL[base][0].items()}
    for k,e in rots.items(): L[k]=Ro.concatenate([Ro.from_euler('xyz',e,degrees=True)]*n)
    h=np.tile(JP[0],(n,1)); 
    if hy is not None: h[:,1]=hy
    else: m,_=ground(L,h); h[:,1]-=m
    CL[name]=(L,h,True)
def save():
    g=Glb()
    for i,n in enumerate(BN):
        ch=[j for j in range(len(BN)) if PAR[j]==i]; r=JP[i]-(JP[PAR[i]] if PAR[i]>=0 else 0); g.node(n,translation=[float(x) for x in r],**({'children':ch} if ch else {}))
    ib=np.tile(np.eye(4,dtype='f4'),(len(BN),1,1)); ib[:,3,:3]=-JP
    g.j['skins'].append(dict(joints=list(range(len(BN))),skeleton=0,inverseBindMatrices=g.acc(ib.reshape(-1,16),'MAT4')))
    m=g.mat('b'); w=np.zeros((3,4));w[:,0]=1
    ns=g.node('Bos',mesh=g.mesh('Bos',[g.prim(np.eye(3)*.001,np.eye(3),np.zeros((3,2)),[0,1,2],m,np.zeros((3,4)),w)]),skin=0)
    for nm,(L,h,lp) in CL.items():
        n=len(h); t=np.arange(n+(1 if lp else 0),dtype='f4')/30; ti=g.acc(t,'SCALAR',mm=True); S=[];C=[]
        def add(node,path,a,ty):
            if lp: a=np.concatenate([a,a[:1]])
            S.append(dict(input=ti,output=g.acc(a.astype('f4'),ty),interpolation='LINEAR')); C.append(dict(sampler=len(S)-1,target=dict(node=node,path=path)))
        for k,r in L.items():
            q=r.as_quat(); 
            for i in range(1,n):
                if q[i]@q[i-1]<0: q[i]*=-1
            if n==2 and False: q=q[:1]
            add(IX[k],'rotation',q,'VEC4')
        add(0,'translation',h,'VEC3'); g.j['animations'].append(dict(name=nm+('-loop' if lp else ''),samplers=S,channels=C))
    g.j['scenes'][0]['nodes']=[0,ns]; p=KU.OUT+'animasyon.glb'; g.save(p); print(os.path.getsize(p)//1024,'KB',len(CL),'hareket')
if __name__=='__main__':
    for n,f in dict(yuru='91_29',yuru_rahat='91_23',yuru_agir='91_33',yuru_yorgun='91_13',yuru_topal='77_19',yuru_hizli='91_17',yuru_ikna='105_34',yuru_kadin='105_29',yuru_cekingen='91_20').items(): gait(n,f)
    gait('kos','09_01'); gait('kos_hafif','16_35'); gait('depar','09_03'); gait('yuru_geri','76_09',yaw='geri'); gait('comel_yuru','77_30')
    for n,f,a,b in [('dur','77_02',1,9),('dur_bak','77_01',1,9),('konus1','18_08',3,15),('konus2','19_08',3,15),('konus3','80_14',2,12),('tartis1','18_10',2,10),('tartis2','80_48',1,8),('gul','13_14',1,7),('uzgun','79_71',1,8),('kork','79_73',1,6),('cay','79_41',.7,7),('telefon','79_36',1.5,6),('sigara','80_28',2,11),('supur','80_61',1,8),('selam','13_26',1,5),('tokalas','79_06',.7,3.5),('boks','79_08',1,6),('dans','79_69',1,7),('soguk','79_68',1,6),('esne','79_04',1,6)]:
        try: still(n,f,a,b)
        except Exception as e: print('HATA',n,f,e)
    for n,f,a,b,lp in [('otur','14_31',4,8.5,True),('otur_konus','18_12',.8,10,True),('otur_konus2','86_15',20,31,True),('otur_yer','82_05',1,8,True),('yerde','77_18',.1,1.4,True),('kalk','77_18',.6,7,False),('yumruk','02_05',1.0,2.6,False),('tekme','10_01',2.6,4.6,False),('zipla','16_01',.55,2.0,False)]: still(n,f,a,b,lp,keep=not lp)
    R=Ro.from_euler
    def proc(name,n,fn,hy=None,lp=True):
        fr=[fn(i/n) for i in range(n)]; L={k:Ro.concatenate([R('xyz',f_.get(k,(0,0,0)),degrees=True) for f_ in fr]) for k in MAPB}; h=np.tile(JP[0],(n,1))
        m,_=ground(L,h); h[:,1]-=m
        if hy is not None: h[:,1]=hy
        CL[name]=(L,h,lp)
    si=lambda t:np.sin(2*np.pi*t)
    kol={'KolL':(0,0,-38),'KolR':(0,0,38),'OnKolL':(-25,0,0),'OnKolR':(-25,0,0)}
    proc('comel_dur',60,lambda t:{'Kalca':(8,0,0),'Bel':(8+si(t),0,0),'Kafa':(-14,0,0),'UylukL':(-98,0,8),'BaldirL':(122,0,0),'AyakL':(-32,0,0),'UylukR':(-52,0,-8),'BaldirR':(118,0,0),'AyakR':(-30,0,0),'AyakUcuR':(-25,0,0),**kol})
    proc('surucu',60,lambda t:{'Kalca':(-14,0,0),'Bel':(4,0,0),'Gogus':(4,0,0),'Kafa':(6+si(t),4*si(t),0),'UylukL':(-68,0,7),'BaldirL':(52,0,0),'AyakL':(0,0,0),'UylukR':(-70,0,-5),'BaldirR':(48,0,0),'KolL':(-42,0,-32),'KolR':(-42,0,32),'OnKolL':(-38,18,0),'OnKolR':(-38,-18,0)},hy=JP[0][1])
    proc('yolcu',60,lambda t:{'Kalca':(-14,0,0),'Bel':(4,0,0),'Gogus':(4,0,0),'Kafa':(6+si(t),10*si(t),0),'UylukL':(-74,0,7),'BaldirL':(72,0,0),'UylukR':(-74,0,-7),'BaldirR':(72,0,0),'KolL':(-12,0,-36),'KolR':(-12,0,36),'OnKolL':(-52,25,0),'OnKolR':(-52,-25,0)},hy=JP[0][1])
    proc('motor',60,lambda t:{'Kalca':(14,0,0),'Bel':(10,0,0),'Gogus':(6,0,0),'Kafa':(-22+si(t),0,0),'UylukL':(-82,0,16),'BaldirL':(88,0,-6),'UylukR':(-82,0,-16),'BaldirR':(88,0,6),'KolL':(-52,0,-20),'KolR':(-52,0,20),'OnKolL':(-22,10,0),'OnKolR':(-22,-10,0)},hy=JP[0][1])
    yat=lambda t,a:{'Kalca':(88,4*a*si(t),0),'Bel':(-8,0,0),'Gogus':(-10,0,0),'UstGogus':(-10,0,0),'Boyun':(-20,0,0),'Kafa':(-28,0,0),'UylukL':(-8-28*a*max(0,si(t)),0,10),'BaldirL':(6+60*a*max(0,si(t)),0,0),'AyakL':(55,0,0),'UylukR':(-8-28*a*max(0,-si(t)),0,-10),'BaldirR':(6+60*a*max(0,-si(t)),0,0),'AyakR':(55,0,0),'KolL':(-120+18*a*si(t),0,-10),'KolR':(-120-18*a*si(t),0,10),'OnKolL':(-60,30,0),'OnKolR':(-60,-30,0)}
    proc('yat',30,lambda t:yat(t,0),hy=.17); proc('surun',36,lambda t:yat(t,1),hy=.17)
    # düşüş
    def olum(name,keys,n):
        ts=[k[0] for k in keys]; ps=[k[1] for k in keys]; hs=np.array([k[2] for k in keys]); t=np.linspace(0,1,n); L={}
        for k in MAPB:
            q=[]
            for x in t:
                i=min(np.searchsorted(ts,x,'right')-1,len(ts)-2); w=(x-ts[i])/(ts[i+1]-ts[i]); w=w*w*(3-2*w); q.append(slerp(ps[i][k],ps[i+1][k],[w])[0])
            L[k]=Ro.concatenate(q)
        CL[name]=(L,np.stack([np.interp(t,ts,hs[:,j]) for j in range(3)],1),False)
    fr=lambda c,i=0:{k:r[i:i+1] for k,r in CL[c][0].items()}
    eu=lambda d:{k:R('xyz',[d.get(k,(0,0,0))],degrees=True) for k in MAPB}
    d0=fr('dur'); H=JP[0][1]
    diz=eu({'Kalca':(-12,12,0),'Bel':(18,0,6),'Kafa':(20,0,0),'UylukL':(-50,0,6),'BaldirL':(88,0,0),'AyakL':(20,0,0),'UylukR':(-35,0,-6),'BaldirR':(82,0,0),'AyakR':(20,0,0),'KolL':(-30,0,-20),'KolR':(-10,0,34),'OnKolL':(-60,0,0),'OnKolR':(-30,0,0)})
    sirt=eu({'Kalca':(-88,14,0),'Kafa':(-6,30,0),'UylukL':(-14,0,16),'BaldirL':(30,0,0),'AyakL':(40,0,10),'UylukR':(-2,0,-12),'BaldirR':(6,0,0),'AyakR':(38,0,-14),'KolL':(10,0,22),'KolR':(14,0,8),'OnKolL':(-30,0,10),'OnKolR':(-18,0,0)})
    yuzu=eu({'Kalca':(88,-10,0),'Kafa':(-10,60,0),'UylukL':(-4,0,14),'BaldirL':(10,0,0),'AyakL':(60,0,0),'UylukR':(-24,0,-20),'BaldirR':(38,0,0),'AyakR':(50,0,0),'KolL':(-110,0,10),'KolR':(-20,0,20),'OnKolL':(-40,40,0),'OnKolR':(-20,0,0)})
    olum('olum_arka',[(0,d0,[0,H,0]),(.38,diz,[0,H*.72,-.18]),(.8,sirt,[0,.15,-.62]),(1,sirt,[0,.13,-.65])],34)
    olum('olum_on',[(0,d0,[0,H,0]),(.42,diz,[0,H*.6,.05]),(.85,yuzu,[0,.17,.6]),(1,yuzu,[0,.14,.62])],36)
    vur=eu({'Bel':(-10,14,0),'Gogus':(-8,10,0),'Kafa':(14,-10,0),'UylukL':(-8,0,6),'BaldirL':(14,0,0),'UylukR':(4,0,-6),'BaldirR':(10,0,0),'KolL':(-20,0,-20),'KolR':(-10,0,30),'OnKolL':(-50,0,0),'OnKolR':(-40,0,0)})
    olum('vuruldu',[(0,d0,[0,H,0]),(.3,vur,[0,H*.985,-.06]),(1,d0,[0,H,0])],14)
    save()
