"""Ses efektleri: CC0 kayıtlar (fastmotion-sfx) + numpy ile özgün sentez."""
import numpy as np,soundfile as sf,os,subprocess,sys
from scipy.signal import butter,sosfilt,fftconvolve
K=os.path.dirname(os.path.abspath(__file__)); O=K+'/../oyun/varliklar/ses/efekt/'; S='/home/user/tools/npm/fastmotion-sfx/sounds/'; FS=32000; os.makedirs(O,exist_ok=True); R=np.random.default_rng(1)
t=lambda s:np.arange(int(FS*s))/FS
gur=lambda s:R.standard_normal(int(FS*s))
def fl(x,a,b=None,tip=None,n=2):
    if a and b: q=butter(n,[a,min(b,FS/2-100)],'band',fs=FS,output='sos')
    elif tip=='h': q=butter(n,a,'high',fs=FS,output='sos')
    else: q=butter(n,a,'low',fs=FS,output='sos')
    return sosfilt(q,x)
ex=lambda s,k:np.exp(-t(s)*k)
def yaz(ad,x,tepe=.9,q=3,dongu=False):
    x=np.asarray(x,float)
    if dongu: # dikişsiz döngü
        n=int(FS*.4); w=np.linspace(0,1,n); x[:n]=x[:n]*np.sqrt(w)+x[-n:]*np.sqrt(1-w); x=x[:-n]
    else: k=min(len(x),int(FS*.01)); x[-k:]*=np.linspace(1,0,k)
    x=x/np.abs(x).max()*tepe; sf.write('/tmp/e_%s.wav'%ad,x,FS); subprocess.run(['ffmpeg','-y','-loglevel','error','-i','/tmp/e_%s.wav'%ad,'-c:a','libvorbis','-q:a',str(q),O+ad+'.ogg'],check=True); os.remove('/tmp/e_%s.wav'%ad)
def al(yol,h=1.0,sure=None):
    x,f=sf.read(S+yol+'.flac'); x=x.mean(1) if x.ndim>1 else x; n=int(len(x)*FS/f/h); y=np.interp(np.linspace(0,len(x)-1,n),np.arange(len(x)),x); return y[:int(FS*sure)] if sure else y
def kar(*p):
    n=max(int(o*FS)+len(x) for o,x,_ in p); y=np.zeros(n)
    for o,x,g in p: i=int(o*FS); y[i:i+len(x)]+=x*g
    return y
def yanki(x,s=1.2,g=.25,lp=3500):
    ir=fl(gur(s),lp)*ex(s,5/s); ir/=np.sqrt((ir**2).sum()); y=fftconvolve(x,ir); y[:len(x)]+=x/g; return y*g
# ---- silahlar: patlama + gövde + kuyruk + mekanizma
def silah(govde,parlak,sure,agir,mek=True):
    s=sure; p=gur(s)*ex(s,90/agir); b=fl(gur(s),govde*4)*ex(s,26/agir); f=govde*(1+1.6*ex(s,38)); l=np.sin(2*np.pi*np.cumsum(f)/FS)*ex(s,17/agir); x=np.tanh((fl(p,parlak)*1.7+b*2.4+l*1.5)*2.2)
    y=yanki(x,.9*agir**.4,.5,2600)
    if mek: y=kar((0,y,1),(.055,al('mechanical/mechanical-switch-light',1.5),.10))
    return y
for ad,a in dict(tabanca=(105,9000,.42,1.0),tabanca_agir=(78,8000,.5,1.35),makineli=(120,9500,.36,.85),tufek=(82,10500,.5,1.3),tufek_hafif=(98,12000,.45,1.15),pompali=(58,6500,.7,1.9),keskin=(62,11000,.8,2.1)).items():
    for v in(1,2): yaz(f'{ad}{v}',silah(a[0]*R.uniform(.94,1.06),*a[1:]),.95)
yaz('susturucu',kar((0,fl(gur(.16)*ex(.16,48),350,4200),1),(.03,al('mechanical/mechanical-switch-light',1.4),.5)))
yaz('patlama',yanki(np.tanh((fl(gur(2.4),900)*ex(2.4,2.6)*2.5+np.sin(2*np.pi*np.cumsum(42*(1+2*ex(2.4,9)))/FS)*ex(2.4,2.2)*1.8+gur(2.4)*ex(2.4,22))*1.8),2.2,.5,1500))
yaz('doldur',kar((0,al('mechanical/mechanical-latch-light'),.8),(.45,al('foley/foley-plastic-touch'),.7),(.95,al('mechanical/mechanical-latch-heavy'),.9),(1.3,al('mechanical/mechanical-ratchet-light',1.3),.6)))
yaz('bos',al('mechanical/mechanical-switch-light',1.2)); yaz('kusan',kar((0,al('foley/foley-fabric-slide'),.7),(.12,al('mechanical/mechanical-latch-light',1.2),.8))); yaz('pim',al('mechanical/mechanical-lock-light',1.5))
yaz('savur1',fl(gur(.26)*np.sin(np.pi*np.linspace(0,1,int(FS*.26)))**2,400,2600)); yaz('savur2',fl(gur(.22)*np.sin(np.pi*np.linspace(0,1,int(FS*.22)))**2,600,3400))
for v,q in((1,'impacts/impact-medium-firm'),(2,'impacts/impact-heavy-firm'),(3,'impacts/impact-medium-hard')): yaz(f'yumruk{v}',kar((0,al(q),1),(0,fl(gur(.12)*ex(.12,45),200,1800),.8)))
yaz('vurus',kar((0,al('impacts/impact-light-firm',.9),1),(0,al('foley/foley-fabric-touch'),.6))); yaz('isabet_et',kar((0,fl(gur(.14)*ex(.14,40),150,1100),1),(0,al('impacts/impact-light-soft'),.6)))
for v in(1,2): yaz(f'isabet_metal{v}',sum(np.sin(2*np.pi*f*R.uniform(.95,1.05)*t(.5))*ex(.5,k)*g for f,k,g in((1850,14,.6),(3120,18,.5),(4770,25,.35),(760,20,.5)))+fl(gur(.5)*ex(.5,70),3000,tip='h')*.8)
for v in(1,2): yaz(f'isabet_duvar{v}',kar((0,fl(gur(.2)*ex(.2,40),300,3500),1),(.05,fl(gur(.35)*(R.random(int(FS*.35))>.985)*ex(.35,9),900,6000),2)))
yaz('sis',fl(gur(3.2),1200,9000)*np.minimum(1,t(3.2)*6)*ex(3.2,.9))
# ---- adım
for v in range(1,5):
    s=.17; h=gur(s)*ex(s,60); yaz(f'adim{v}',fl(h,90,700)*2.2+np.roll(fl(gur(s)*ex(s,42),1200,5200)*.35,int(FS*.03*R.uniform(.7,1.3))),.7)
# ---- araç
def motor():
    s=4.0; T=t(s); f=27.0; y=np.zeros(len(T)); w=1+.012*np.sin(2*np.pi*.5*T)+.008*np.sin(2*np.pi*1.25*T); ph=2*np.pi*np.cumsum(f*w)/FS
    for k,g in((1,.5),(2,1),(3,.35),(4,.75),(5,.22),(6,.5),(8,.36),(10,.18),(12,.2),(16,.12)): y+=np.sin(ph*k+R.uniform(0,6))*g
    p=(.5+.5*np.sin(ph*2))**4; y=np.tanh(y*.7)+fl(gur(s),180,1500)*p*.55+fl(gur(s),2000,5000)*p*.08; return fl(y,3800)
yaz('motor',motor(),.8,dongu=True)
yaz('mars',kar((0,sum(np.sin(2*np.pi*np.cumsum(f*(1+.10*np.sin(2*np.pi*9*t(.75))))/FS)*g for f,g in((95,.6),(190,.8),(410,.3)))*.5+fl(gur(.75),300,2200)*(.5+.5*np.sin(2*np.pi*9*t(.75)))*.4,.7),(.72,motor()[:int(FS*.8)]*ex(.8,2.2),1.0)))
def lastik():
    s=2.4; T=t(s); f=880*(1+.03*np.sin(2*np.pi*5*T)+np.cumsum(fl(gur(s),30))*4e-5); ph=2*np.pi*np.cumsum(f)/FS; return (np.sin(ph)+.5*np.sin(2.01*ph)+.3*np.sin(3.02*ph))*.35*(1+.4*fl(gur(s),60)*6)+fl(gur(s),700,3500)*.55
yaz('lastik',lastik(),.7,dongu=True)
yaz('korna',np.tanh(sum(np.sign(np.sin(2*np.pi*f*t(1.6)))*.4+np.sin(2*np.pi*f*2*t(1.6))*.4 for f in(415,523))),.7,dongu=True)
def siren():
    T=t(3.2); f=700+520*(.5-.5*np.cos(2*np.pi*T/1.6)); ph=2*np.pi*np.cumsum(f)/FS; return np.tanh(np.sin(ph)*1.4+.4*np.sin(2*ph)+.25*np.sin(3*ph))
yaz('siren',siren(),.7,dongu=True)
for v in(1,2): yaz(f'carpma{v}',kar((0,al('cinematic-hits/cinematic-metal-big',1.3*R.uniform(.9,1.1),1.4),.8),(0,al('impacts/impact-heavy-hard'),1),(.09,fl(gur(1.1)*(R.random(int(FS*1.1))>.97)*ex(1.1,5),3500,tip='h'),2.0)))
yaz('arac_kapi',kar((0,al('mechanical/mechanical-latch-heavy',1.2),.9),(.08,fl(gur(.3)*ex(.3,14),200,900),.25))); yaz('arac_kapi2',kar((0,al('impacts/impact-deep-firm',1.4),1),(.01,al('mechanical/mechanical-latch-heavy',1.1),.7)))
yaz('tamir',kar(*[(i*.19,al('mechanical/mechanical-ratchet-heavy',1+.05*i),.8) for i in range(4)],(.95,al('impacts/impact-light-hard',1.5),.6))); yaz('sprey',kar((0,fl(gur(1.6),2500,11000)*np.minimum(1,t(1.6)*30)*np.minimum(1,(1.6-t(1.6))*12),1)))
# ---- kapı, gündelik
yaz('kapi_ac',kar((0,al('mechanical/mechanical-latch-heavy'),.9),(.12,fl(np.sin(2*np.pi*np.cumsum(260+90*np.sin(2*np.pi*3*t(.6))+40*fl(gur(.6),25)*20)/FS)*np.sin(np.pi*t(.6)/.6),1800),.10))); yaz('kapi_kapa',kar((0,al('impacts/impact-deep-soft',1.3),1),(.02,al('mechanical/mechanical-latch-heavy'),.6))); yaz('kapi_kilit',kar((0,al('mechanical/mechanical-lock-heavy'),1),(.25,al('mechanical/mechanical-lock-heavy',1.1),.8)))
for a,b in dict(al='foley/foley-fabric-touch',bandaj='everyday-props/props-tape',bardak='foley/foley-glass-touch',para='money/money-notes',pul='foley/foley-wood-touch',tik='interface/click-tap-soft',hata='notifications/notification-error-soft',hedef='notifications/notification-attention-soft',telefon_ac='interface/click-toggle-on-soft',deklansor='mechanical/mechanical-shutter-light',mesaj='notifications/notification-alert-soft').items(): yaz(a,al(b))
yaz('pul_kir',kar((0,al('foley/foley-wood-touch'),1),(.05,al('impacts/impact-light-firm',1.4),.6)))
yaz('zar',kar(*[(max(0,x),al('foley/foley-wood-touch',1.5*R.uniform(.9,1.3)),g) for x,g in((0,.9),(.09,.7),(.16,.6),(.22,.8),(.27,.5),(.31,.4),(.34,.3))])); yaz('ye',kar(*[(i*.28,fl(gur(.13)*ex(.13,30),500,3800),R.uniform(.6,1)) for i in range(4)]))
T=t(1.9); yaz('zil',(np.sin(2*np.pi*np.select([T%.4<.1,T%.4<.2,T%.4<.3],[880,1108.7,1318.5],1108.7)*T)*.6+np.sin(2*np.pi*np.select([T%.4<.1,T%.4<.2,T%.4<.3],[1760,2217,2637],2217)*T)*.2)*(T<1.6)*(.6+.4*np.exp(-(T%.1)*22)),.7)
yaz('caliyor',kar((0,(np.sin(2*np.pi*440*t(1.0))+np.sin(2*np.pi*450*t(1.0)))*.5,1),(2.2,np.zeros(10),1)),.5)
yaz('gorev_tamam',al('logo-stings/sting-warm-long')); yaz('gok_gurultusu',al('cinematic-hits/cinematic-thunder-massive',.75)); yaz('telsiz',kar((0,fl(gur(.12),900,3500),.8),(.12,al('digital/digital-radio',1,1.4),1)))
# ---- ortam döngüleri
def titresim(s,f,n): # yumuşak rastgele zarf
    x=np.interp(np.linspace(0,n,int(FS*s)),np.arange(n+1),R.random(n+1)); return x**f
def serce(s):
    y=np.zeros(int(FS*s))
    for _ in range(int(s*1.6)):
        o=R.uniform(0,s-.5); b=R.uniform(3000,5200)
        for k in range(R.integers(2,6)):
            d=.06; T=t(d); c=np.sin(2*np.pi*np.cumsum(b*(1+R.uniform(-.2,.3)*T/d))/FS)*np.sin(np.pi*T/d)**2*R.uniform(.02,.09); i=int((o+k*.085)*FS); y[i:i+len(c)]+=c
    return y
def uzak(s,n,uret,gm):
    y=np.zeros(int(FS*s))
    for _ in range(n):
        x=uret(); i=R.integers(0,len(y)-len(x)); y[i:i+len(x)]+=x*R.uniform(*gm)
    return y
def gecen(): s=R.uniform(3.5,6); e=np.exp(-((t(s)-s/2)/(s*.17))**2); return fl(gur(s),90,900)*e+fl(gur(s),900,2600)*e**2*.3
def havla(): return np.concatenate([np.concatenate([fl(np.sign(np.sin(2*np.pi*np.cumsum(420*(1+.5*np.sin(np.pi*t(.14)/.14)))/FS))*np.sin(np.pi*t(.14)/.14),500,1600),np.zeros(int(FS*R.uniform(.18,.4)))]) for _ in range(R.integers(2,5))])
def cekirge(s): T=t(s); return fl(gur(s),4200,5400)*(np.sin(2*np.pi*17*T)>.2)*(.5+.5*titresim(s,1,12))
s=24; G=fl(gur(s),220)*.55*(.6+.4*titresim(s,1,10)); yaz('sehir_gunduz',G+serce(s)*.9+uzak(s,7,gecen,(.25,.6))+uzak(s,2,lambda:fl(np.sign(np.sin(2*np.pi*430*t(.25))),900)*np.minimum(1,(.25-t(.25))*40),(.03,.06)),.6,2,True)
yaz('sehir_gece',fl(gur(s),160)*.45+cekirge(s)*.10+uzak(s,3,gecen,(.12,.3))+uzak(s,3,lambda:yanki(havla(),1,.5,1500),(.02,.05)),.6,2,True)
yaz('yagmur',fl(gur(10),700,8000)*.5*(.8+.2*titresim(10,1,20))+fl(gur(10)*(R.random(FS*10)>.997),1200,6000)*2.2+fl(gur(10),200)*.3,.6,2,True)
import glob,json
def ugultu(s): # kahvehane uğultusu: kendi seslendirmelerimizden katmanlı, anlaşılmaz
    F=sorted(glob.glob(K+'/../oyun/varliklar/ses/replik/gn_*.ogg'))[::5][:60]; y=np.zeros(int(FS*s))
    for f in F:
        x,g=sf.read(f); x=np.interp(np.arange(0,len(x),g/FS*.96),np.arange(len(x)),x)[::1]; x=x[:len(y)//2]; i=R.integers(0,len(y)-len(x)); y[i:i+len(x)]+=fl(x[::-1],250,1900)*R.uniform(.3,.8)
    return y if len(F) else fl(gur(s),200,900)*.2
def kasik(): return sum(np.sin(2*np.pi*f*t(.35))*ex(.35,16)*g for f,g in((2900*R.uniform(.9,1.1),.5),(5200,.3),(7300,.2)))
s=18; yaz('kahve',yanki(ugultu(s)+uzak(s,14,kasik,(.05,.16))+uzak(s,8,lambda:al('foley/foley-wood-touch',1.3),(.2,.5)),.7,.6,3000)[:FS*s],.6,2,True)
print(len(os.listdir(O)),'dosya')
