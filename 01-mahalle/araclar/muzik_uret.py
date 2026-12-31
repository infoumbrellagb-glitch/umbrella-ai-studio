"""Özgün müzikler: bağlama (Karplus-Strong), yaylı, ney, davul/darbuka, bas. Hicaz ve Hüseyni dizileri."""
import numpy as np,soundfile as sf,os,subprocess,sys
from scipy.signal import butter,sosfilt,fftconvolve,lfilter
from multiprocessing import Pool
K=os.path.dirname(os.path.abspath(__file__)); O=K+'/../oyun/varliklar/ses/muzik/'; FS=32000; os.makedirs(O,exist_ok=True)
def sf_(x,a,tip='low',n=2): return sosfilt(butter(n,a,tip,fs=FS,output='sos'),x)
# sent cinsinden diziler (koma perdeleriyle), karar=la
HICAZ=[0,100,390,498,702,800,996]; HUSEYNI=[0,160,300,498,702,860,996]
def frek(d,dz,kok=220.): o,i=divmod(d,7); return kok*2**(o+dz[i]/1200)
class P:
    def __init__(s,sn,seed): s.L=np.zeros((int(FS*(sn+4)),2)); s.R=np.random.default_rng(seed); s.sn=sn; s.yk=np.zeros_like(s.L)
    def ek(s,o,x,g=1.,pan=0.,yk=.25):
        i=int(o*FS); 
        if i<0 or i>=len(s.L): return
        x=x[:len(s.L)-i]; st=np.stack([x*np.cos((pan+1)*np.pi/4),x*np.sin((pan+1)*np.pi/4)],1)*g; s.L[i:i+len(x)]+=st; s.yk[i:i+len(x)]+=st*yk
    def tel(s,f,sure,sert=.55,son=.9962): # üç telli bağlama, tezeneli
        n=int(FS*sure); y=np.zeros(n)
        for d,g in((1,1),(1.0025,.7),(.5,.32),(2.003,.22)):
            N=FS/(f*d); M=int(N); fr=N-M; e=np.zeros(n); b=s.R.uniform(-1,1,M); b=sf_(b,min(1500+6500*sert,FS/2-500)); b=b-np.roll(b,int(M*.13)); e[:M]=b
            a=np.zeros(M+3); a[0]=1; k=son**(220/(f*d))**.5; a[M]=-k*(1-fr)*.5; a[M+1]=-k*.5; a[M+2]=-k*fr*.5; y+=lfilter([1],a,e)*g
        c=s.R.standard_normal(n)*np.exp(-np.arange(n)/FS*300)*.25; y=y+sf_(c,1800,'high')*sert; y=y+.5*sosfilt(butter(1,[280,900],'band',fs=FS,output='sos'),y); y[-400:]*=np.linspace(1,0,400); return y
    def yay(s,f,sure,at=.5,g=1.): # yaylı grup
        n=int(FS*sure); T=np.arange(n)/FS; y=np.zeros(n)
        for k in range(5):
            v=f*(1+s.R.uniform(-.004,.004))*(1+.0045*np.sin(2*np.pi*s.R.uniform(4.6,5.6)*T+s.R.uniform(0,6))*np.minimum(1,T/1.2)); ph=np.cumsum(v)/FS+s.R.random(); y+=2*(ph%1)-1
        y=sf_(y,min(900+f*2.2,5200)); y=sf_(y,90,'high'); z=np.minimum(1,T/at)*np.minimum(1,(sure-T)/min(.9,sure*.4)); return y*z*.16*g
    def ney(s,f,sure,on=None):
        n=int(FS*sure); T=np.arange(n)/FS; v=np.full(n,f); 
        if on: v=f+(on-f)*np.exp(-T*14)
        v=v*(1+.006*np.sin(2*np.pi*5.1*T)*np.clip((T-.35)*2,0,1)); ph=2*np.pi*np.cumsum(v)/FS; y=np.sin(ph)+.42*np.sin(2*ph)+.2*np.sin(3*ph)+.06*np.sin(4*ph)
        h=sosfilt(butter(2,[f*.9,min(f*3.4,FS/2-200)],'band',fs=FS,output='sos'),s.R.standard_normal(n))*.42; z=np.minimum(1,T/.11)*np.minimum(1,(sure-T)/.22); return (y*.42+h)*z*(.86+.14*np.sin(2*np.pi*.7*T))
    def dum(s,g=1.,f=62): T=np.arange(int(FS*.7))/FS; return np.tanh(np.sin(2*np.pi*np.cumsum(f*(1+1.5*np.exp(-T*32)))/FS)*np.exp(-T*7.5)*1.7+s.R.standard_normal(len(T))*np.exp(-T*170)*.35)*g
    def tek(s,g=1.): T=np.arange(int(FS*.18))/FS; return (sosfilt(butter(2,[1400,6000],'band',fs=FS,output='sos'),s.R.standard_normal(len(T)))*np.exp(-T*42)+np.sin(2*np.pi*410*T)*np.exp(-T*55)*.5)*g
    def bas(s,f,sure): T=np.arange(int(FS*sure))/FS; ph=2*np.pi*f*T; return np.tanh((np.sin(ph)+.3*np.sin(2*ph)+.12*np.sin(3*ph))*1.3)*np.minimum(1,T/.02)*np.minimum(1,(sure-T)/.12)*np.exp(-T*.5)
    def bitir(s,ad,dongu=True,db=.86):
        ir=np.stack([s.R.standard_normal(int(FS*2.6))*np.exp(-np.arange(int(FS*2.6))/FS*2.3) for _ in(0,1)],1); ir=sf_(ir.T,4200).T; ir[:int(.012*FS)]=0; ir/=np.sqrt((ir**2).sum(0)); y=s.L+np.stack([fftconvolve(s.yk[:,c],ir[:,c])[:len(s.L)] for c in(0,1)],1)*.9
        n=int(FS*s.sn)
        if dongu: q=len(y)-n; y[:q]+=y[n:]; y=y[:n]
        y=np.tanh(y/np.percentile(np.abs(y),99.7)*.8)*db; w=f'/tmp/m_{ad}.wav'; sf.write(w,y,FS); subprocess.run(['ffmpeg','-y','-loglevel','error','-i',w,'-c:a','libvorbis','-q:a','3',O+ad+'.ogg'],check=True); os.remove(w); return ad,s.sn
def ezgi(p,o,bpm,m,dz,kok,g=.5,pan=0,yk=.35,sert=.5,sus=True):
    """m: [(derece|None, vuruş)]"""
    b=60/bpm
    for d,u in m:
        if d is not None:
            f=frek(d,dz,kok); L=min(u*b*1.9+.5,3.2)
            if sus and u>=1.5 and p.R.random()<.6: p.ek(o,p.tel(frek(d+1,dz,kok),.12,sert),g*.5,pan,yk); p.ek(o+.07,p.tel(f,L,sert),g,pan,yk)
            else: p.ek(o+p.R.uniform(-.008,.008),p.tel(f,L,sert*p.R.uniform(.8,1.15)),g*p.R.uniform(.85,1.05),pan,yk)
            if u>=2: # tezene titretmesi
                k=int((u-1)*4); [p.ek(o+b*(1+q/4),p.tel(f,.35,.3),g*.22*(1-q/k*.5),pan,yk) for q in range(k)]
        o+=u*b
    return o
def menu():
    bpm=72; b=60/bpm; p=P(b*4*36,3); D=HICAZ; k=146.83
    A=[(0,1),(1,.5),(2,.5),(3,1),(2,.5),(1,.5),(2,2),(None,1),(1,.5),(2,.5)]; B=[(4,1.5),(3,.5),(2,1),(3,.5),(2,.5),(1,2),(None,1),(0,.5),(1,.5)]; C=[(4,1),(5,.5),(4,.5),(6,1),(5,.5),(4,.5),(4,2),(3,1),(2,.5),(3,.5)]; E=[(2,1),(1,.5),(2,.5),(1,1),(0,.5),(-1,.5),(0,3),(None,1)]
    dz=[(0,A),(8,B),(16,A),(24,E)]
    for blok,(o0,g) in enumerate(((4,.55),(20,.6))):
        for o,m in((0,A),(2,B),(4,A),(6,E),(8,C),(10,B),(12,C),(14,E)): ezgi(p,(o0+o)*4*b,bpm,m,D,k*2,g,-.15,.45)
    ak=[(0,2,4),(0,2,4),(-1,1,3),(0,2,4),(3,5,7),(0,2,4),(1,3,5),(0,2,4)]
    for q in range(18):
        a=ak[q%8]; g=.5 if q<2 else(.8 if q<10 else 1.05)
        for z,d in enumerate(a): p.ek(q*8*b,p.yay(frek(d,D,k*(1 if z else .5)),8*b+.9,1.4),g*(.8 if z else 1),(-.5,.1,.5)[z],.5)
        p.ek(q*8*b,p.yay(frek(a[0],D,k*.25),8*b+.6,.8),1.1*g,0,.2)
    for bar in range(8,36):
        g=.8 if bar<20 else 1.
        for v in(0,2.5): p.ek((bar*4+v)*b,p.dum(1,54),.62*g,0,.3)
        for v in(1,1.5,3,3.5): p.ek((bar*4+v)*b+.004,p.tek(),.12*g,.35,.3)
        p.ek(bar*4*b,p.bas(frek(ak[(bar//2)%8][0],D,k*.5),3.6*b),.30*g,0,.05)
    N=[(4,3),(5,.5),(4,.5),(3,2),(2,2),(3,1.5),(2,.5),(1,2),(0,4)]
    for bs in(12,28):
        o=bs*4*b; on=None
        for d,u in N: f=frek(d,D,k*2); p.ek(o,p.ney(f,u*b*1.02,on),.34,.25,.8); on=f; o+=u*b
    return p.bitir('menu')
def bagla():
    bpm=92; b=60/bpm; p=P(b*4*16,5); D=HUSEYNI; k=146.83; A=[(4,.5),(5,.5),(4,.5),(3,.5),(2,1),(1,.5),(2,.5)]; B=[(3,.5),(2,.5),(1,.5),(0,.5),(1,1),(0,1)]; C=[(4,.5),(4,.5),(6,.5),(5,.5),(4,1),(3,.5),(2,.5)]
    for q in range(16): ezgi(p,q*4*b,bpm,(A,B,C,B)[q%4],D,k*2,.55,-.1,.3,.55); p.ek(q*4*b,p.tel(k,3,.3),.35,.2,.3); p.ek((q*4+2)*b,p.tel(k*1.5,2,.3),.25,.2,.3); p.ek(q*4*b,p.dum(1,70),.22,0,.2); p.ek((q*4+2)*b,p.tek(),.05,.3,.3)
    return p.bitir('bagla')
def dram():
    b=60/58; p=P(b*4*12,7); D=HICAZ; k=130.81; ak=[(0,2,4),(-1,1,3),(-2,0,2),(1,3,5),(0,2,4),(0,2,4)]
    for q in range(6):
        for z,d in enumerate(ak[q]): p.ek(q*8*b,p.yay(frek(d,D,k*(1 if z else .5)),8*b+1,1.8),.9,(-.5,.1,.5)[z],.6)
    o=0; on=None
    for d,u in[(4,4),(3,1),(2,3),(3,2),(1,2),(2,4),(None,2),(5,2),(4,3),(3,1),(2,2),(1,2),(2,1),(1,1),(0,6),(None,4)]:
        if d is not None: f=frek(d,D,k*2); p.ek(o,p.ney(f,u*b*1.02,on),.42,.1,.9); on=f
        o+=u*b
    ezgi(p,24*b,58,[(0,1),(1,1),(2,2),(1,1),(0,1),(0,2)],D,k*2,.3,-.3,.6,.35); return p.bitir('dram')
def gerilim():
    b=60/80; p=P(b*4*12,9); D=HICAZ; k=110.
    for q in range(6): p.ek(q*8*b,p.yay(k*.5,8*b+.5,1.),1.1,-.3,.4); p.ek(q*8*b,p.yay(frek(1 if q%2 else 0,D,k),8*b+.5,2.),.6,.4,.6); p.ek((q*8+4)*b,p.yay(frek(1,D,k*4),3*b,1.6),.16,.5,.9)
    for q in range(48): p.ek(q*b,p.dum(1,48),.5 if q%4==0 else .16,0,.4); q%2 and p.ek(q*b,p.tel(frek((0,1,0,-1)[(q//2)%4],D,k),.8,.35),.28,-.4,.6)
    return p.bitir('gerilim')
def ritim(ad,bpm,bar,seed,k,hizli):
    b=60/bpm; p=P(b*4*bar,seed); D=HICAZ; M=[[(0,.5),(0,.25),(1,.25),(2,.5),(1,.5),(0,.5),(0,.25),(-1,.25),(0,.5),(1,.5)],[(3,.5),(3,.25),(2,.25),(1,.5),(2,.5),(1,.5),(0,.25),(1,.25),(0,1)]]
    for q in range(bar):
        o=q*4*b
        for v in((0,.75,2,2.75) if hizli else(0,1.5,2,3.5)): p.ek(o+v*b,p.dum(1,58),.85,0,.15)
        for v in np.arange(.5,4,.5): p.ek(o+v*b,p.tek(),.22 if v%1 else .34,.3*(-1)**int(v*2),.2)
        for v in np.arange(0,4,.5): p.ek(o+v*b,p.bas(frek((0,0,1,-1)[(q//2)%4],D,k*.5),.42*b),.42,0,.05)
        if q%8>=2: ezgi(p,o,bpm,M[q%2],D,k*(4 if q%8>=6 else 2),.42,-.2,.25,.8,False)
        if q%2==0: [p.ek(o,p.yay(frek(d,D,k*m),8*b,.15),.55,pn,.4) for d,m,pn in((0,1,-.5),(4,1,.5),((0,1,3,1)[(q//2)%4],2,0))]
    return p.bitir(ad)
def catisma(): return ritim('catisma',118,16,11,110.,False)
def kovalama(): return ritim('kovalama',140,16,13,123.47,True)
if __name__=='__main__':
    with Pool(4) as q: print([r.get() for r in[q.apply_async(f) for f in(menu,bagla,dram,gerilim,catisma,kovalama)]])
