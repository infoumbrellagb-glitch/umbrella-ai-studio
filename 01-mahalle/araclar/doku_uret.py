"""Dünya dokuları: fotoğraf tabanlı CC0 + prosedürel PBR + Türkçe tabela/duvar yazısı atlasları"""
import numpy as np,os,random
from PIL import Image,ImageDraw,ImageFont,ImageFilter
from scipy.ndimage import gaussian_filter
F='/home/user/tools/fit/'; TT='/home/user/tools/ttf/'; O=os.path.join(os.path.dirname(os.path.abspath(__file__)),'../oyun/varliklar/dunya/doku/'); os.makedirs(O,exist_ok=True)
N=1024; R=np.random.default_rng(7)
def rd(n,sz=N): return np.asarray(Image.open(F+n).convert('RGB').resize((sz,sz),Image.LANCZOS)).astype('f4')/255
def sv(a,n,q=88):
    im=Image.fromarray((np.clip(a,0,1)*255).astype('u1')); im.save(O+n,**({'quality':q} if n.endswith('jpg') else {'optimize':True}))
def noise(s,seed,oct=5):
    r=np.random.default_rng(seed); a=np.zeros((N,N))
    for o in range(oct):
        w=r.random((N,N)); w=gaussian_filter(w,s/2**o,mode='wrap'); w=(w-w.mean())/w.std(); a+=w/2**o
    return a/a.std()
def nm(h,s):
    gx=(np.roll(h,-1,1)-np.roll(h,1,1))*s; gy=(np.roll(h,-1,0)-np.roll(h,1,0))*s; n=np.stack([-gx,gy,np.ones_like(h)],-1); return n/np.linalg.norm(n,axis=-1,keepdims=True)*.5+.5
def orm(ro,me=0,ao=1): return np.stack(np.broadcast_arrays(ao,ro,me),-1).astype('f4')*np.ones((N,N,1))
n1,n2,n3,n4=noise(90,1),noise(30,2),noise(8,3),noise(2,4,2)
S=lambda a,b,x:np.clip((x-a)/(b-a),0,1)
# tuğla (kırmızı delikli tuğla görünümü)
b=rd('wall.brick-red_0.png'); g=b.mean(-1,keepdims=True); b=b*.8+g*.2; b*=(1+.10*n2[...,None])*np.array([1.02,.93,.88]); sv(b,'tugla.jpg'); sv(rd('wall.brick-red_1.png'),'tugla_n.jpg'); sv(rd('wall.brick-red_2.png'),'tugla_r.jpg')
# sıva: açık gri, köşe rengiyle boyanır; çatlak + leke
p=rd('wall.plaster-white_0.png').mean(-1); p=(p-p.mean())/p.std(); st=.84+.035*p+.03*n2+.018*n4-.10*S(1.1,2.2,n1)[...]; 
cr=np.abs(noise(40,9,3)); crk=np.exp(-(cr/.018)**2)*S(.3,1.2,noise(80,10)); st-=crk*.32
pat=S(1.35,1.5,noise(60,11)+.25*n3); col=np.stack([st]*3,-1)*(1-pat[...,None])+pat[...,None]*np.array([.62,.59,.55])*(1+.08*n3[...,None]); sv(col,'siva.jpg')
sv(nm(-.6*crk+.05*n3+.05*n4-pat*.5,3),'siva_n.jpg'); sv(orm(.88+.05*n2),'siva_r.jpg')
# beton
c=rd('wall.concrete_0.png').mean(-1); c=(c-c.mean())/c.std(); q=.56+.05*c+.03*n2+.03*n3-.10*S(1.2,2,n1); sv(np.stack([q,q*.985,q*.95],-1),'beton.jpg'); sv(rd('wall.concrete_1.png'),'beton_n.jpg'); sv(orm(.86+.04*n3),'beton_r.jpg')
# asfalt
sp=R.random((N,N)); sp=gaussian_filter(sp,.8,mode='wrap'); sp=(sp-sp.mean())/sp.std(); a=.215+.035*sp+.022*n2+.02*n1
cr=np.abs(noise(70,21,4)); ck=np.exp(-(cr/.012)**2)*S(0,1,noise(100,22)); a-=ck*.13; pt=S(1.5,1.56,noise(80,23,3)); a=a*(1-pt)+pt*(.14+.02*sp); sv(np.stack([a*1.02,a,a*.97],-1),'asfalt.jpg'); sv(nm(.12*sp-ck*.8+pt*.1,2.2),'asfalt_n.jpg'); sv(orm(.88+.04*n3-.1*pt),'asfalt_r.jpg')
# kilit taşı (zikzak parke) 
yy,xx=np.mgrid[0:N,0:N]; U=64; h=np.zeros((N,N)); idx=np.zeros((N,N),int)
cx,cy=xx//U,yy//U; k=(cx-cy)%4  # balıksırtı
fx=(xx%U)/U; fy=(yy%U)/U; L=np.where(k==0,fx,np.where(k==3,1-fx,9)); 
edge=np.ones((N,N))*9
for kk,(l,r,t,bm) in {0:(1,0,1,1),1:(0,1,1,1),2:(1,1,1,0),3:(1,1,0,1)}.items():
    m=k==kk; e=np.full((N,N),9.); 
    if l:e=np.minimum(e,fx)
    if r:e=np.minimum(e,1-fx)
    if t:e=np.minimum(e,fy)
    if bm:e=np.minimum(e,1-fy)
    edge[m]=e[m]
base=np.where(k==0,cx*31+cy*17,np.where(k==1,(cx-1)*31+cy*17,np.where(k==2,cx*31+cy*17+7,cx*31+(cy-1)*17+7)))%97; rn=R.random(97)
j=S(.0,.09,edge); kt=.47+.09*(rn[base]-.5)+.03*n4+.03*n2-.05*S(.8,2,n1); kt=kt*(.45+.55*j); red=(rn[base]>.0)
sv(np.stack([kt*1.03,kt*.98,kt*.92],-1),'kilittas.jpg'); sv(nm(j*1.0+.05*n4,1.6),'kilittas_n.jpg'); sv(orm(.85+.03*n3),'kilittas_r.jpg')
# kaldırım karosu
U=128;e=np.minimum(np.minimum(xx%U,U-xx%U),np.minimum(yy%U,U-yy%U)); j=S(0,5,e); r2=R.random((8,8)); kk=.55+.06*(r2[yy//U,xx//U]-.5)+.04*n2+.03*n4; gr=((xx//16+yy//16)%2)*.015; kk=(kk+gr)*(.5+.5*j); sv(np.stack([kk,kk*.97,kk*.92],-1),'kaldirim.jpg'); sv(nm(j+gr*6+.04*n4,1.5),'kaldirim_n.jpg'); sv(orm(.84+.04*n3),'kaldirim_r.jpg')
for s,d in(('floor.tile','karo'),('floor.oak','parke'),('fabric.leather','deri'),('floor.terrazzo','mozaik')):
    a=rd(s+'_0.png'); 
    if d=='mozaik': a=np.clip(a*1.35,0,1)
    if d=='deri': a=np.stack([a.mean(-1)*3.2]*3,-1)
    sv(a,d+'.jpg'); sv(rd(s+'_1.png'),d+'_n.jpg'); sv(rd(s+'_2.png'),d+'_r.jpg')
# toprak / çimen
t=.36+.05*n2+.045*n3+.03*n4+.03*n1; sv(np.stack([t*1.12,t*.92,t*.70],-1),'toprak.jpg'); sv(nm(.3*n3+.12*n4,1.6),'toprak_n.jpg'); sv(orm(.95),'toprak_r.jpg')
gs=np.zeros((N,N)); r=np.random.default_rng(3); X=r.random(90000)*N;Y=r.random(90000)*N;A=r.normal(np.pi/2,.7,90000);V=r.random(90000)
for q in range(9): gs[(Y+np.sin(A)*q).astype(int)%N,(X+np.cos(A)*q).astype(int)%N]=V*(.4+.6*q/9)
g=.22+.18*gs+.04*n2+.03*n1; sv(np.stack([g*.82,g*1.0,g*.42],-1),'cimen.jpg'); sv(nm(gs*.8,1.4),'cimen_n.jpg'); sv(orm(.93),'cimen_r.jpg')
# oluklu sac / kepenk
w=np.sin(xx/N*2*np.pi*16); ru=S(.9,1.9,noise(60,31)+.4*n3); m=.62+.05*w+.03*n2; col=np.stack([m]*3,-1)*(1-ru[...,None]*.75)+ru[...,None]*.75*np.array([.36,.2,.12]); sv(col,'sac.jpg'); sv(nm(w*5,.55),'sac_n.jpg'); sv(orm(.5+.35*ru,.55*(1-ru)),'sac_r.jpg')
# boyalı demir
ru=S(1.3,2.1,noise(50,41)+.5*n3); m=.78+.03*n2; col=np.stack([m]*3,-1)*(1-ru[...,None]*.8)+ru[...,None]*.8*np.array([.38,.2,.11]); sv(col,'demir.jpg'); sv(nm(-ru*.6+.03*n4,2),'demir_n.jpg'); sv(orm(.5+.35*ru,.25*(1-ru)),'demir_r.jpg')
# kiremit
f=(xx%128)/128.; prof=np.sqrt(np.clip(1-(2*f-1)**2,0,1)); row=(yy%128)/128.; rr=R.random((8,8))[yy//128,xx//128]; h=prof*.8+row*.5; c0=(.62+.2*rr)*(.35+.65*prof)*(.55+.45*S(0,.12,row))*(1+.08*n3)*(1-.25*S(.8,2,n1)); sv(np.stack([c0,c0*.5,c0*.34],-1),'kiremit.jpg'); sv(nm(h*14,.35),'kiremit_n.jpg'); sv(orm(.85),'kiremit_r.jpg')
# yaprak kartları (alfa): 4'lü atlas: ağaç, palmiye dalı, selvi, sarmaşık
at=Image.new('RGBA',(1024,1024),(40,62,22,0)); d=ImageDraw.Draw(at); r=random.Random(5)
def leaf(x,y,a,l,w,c): 
    import math; dx,dy=math.cos(a),math.sin(a); px,py=-dy,dx; d.polygon([(x,y),(x+dx*l*.35+px*w,y+dy*l*.35+py*w),(x+dx*l*.7+px*w*.7,y+dy*l*.7+py*w*.7),(x+dx*l,y+dy*l),(x+dx*l*.7-px*w*.7,y+dy*l*.7-py*w*.7),(x+dx*l*.35-px*w,y+dy*l*.35-py*w)],fill=c); d.line([(x,y),(x+dx*l,y+dy*l)],fill=tuple(min(255,int(q*1.25)) for q in c[:3])+(255,),width=1)
import math
for i in range(900):
    a=r.random()*6.28; q=r.random()**.5*215; x,y=256+math.cos(a)*q,256+math.sin(a)*q; g=r.randint(52,118); leaf(x,y,r.random()*6.28,r.randint(24,42),r.randint(6,10),(int(g*.52),g,int(g*.28),255))
for i in range(64): # palmiye dalı: x 512..1024 boyunca
    x=520+i*7.6; yb=256-math.sin(i/64*3.1)*20; 
    for s in(-1,1):
        l=150*math.sin((i+5)/72*3.1)+15; g=r.randint(70,125); leaf(x,yb,s*(1.05-.3*i/64),l,4.5,(int(g*.62),g,int(g*.33),255))
d.line([(512,256),(1010,250)],fill=(110,105,60,255),width=7)
for i in range(2200):
    y=520+r.random()*495; wd=(y-512)/512*95+12; x=256+r.gauss(0,.45)*wd*1.7; 
    if abs(x-256)>wd*1.6: continue
    g=r.randint(28,72); leaf(x,y,-1.57+r.gauss(0,.6),r.randint(16,30),4,(int(g*.55),g,int(g*.42),255))
for i in range(700):
    x=520+r.random()*490;y=520+(r.random()**1.5)*490; g=r.randint(50,125); leaf(x,y,1.2+r.random()*.8,r.randint(20,32),9,(int(g*.55),g,int(g*.25),255))
at.save(O+'yaprak.png',optimize=True)
# tabelalar
at=Image.new('RGB',(2048,2048),(30,30,30)); d=ImageDraw.Draw(at)
T=[('DOSTLAR KAHVEHANESİ','#5b1a12','#f3dfa2','çay · tavla · okey'),('ÖZ HÜRRİYET BAKKALİYESİ','#c9191e','#ffffff','ekmek · süt · sigara'),('BERBER SELO','#0d2c54','#ffffff','erkek kuaförü'),('MEMO USTA KEBAP','#a30f0f','#ffd23f','Adana · ciğer · şalgam'),('NURİ USTA OTO TAMİR','#13315c','#ffcf33','motor · şanzıman · elektrik'),('PIRIL OTO YIKAMA','#0a7ea4','#ffffff','iç dış temizlik'),('ÇUKUROVA PETROL','#e25303','#ffffff','7/24 açık'),('ADANA DEVLET HASTANESİ','#ffffff','#b5121b','ACİL'),('POLİS MERKEZİ AMİRLİĞİ','#1c2f6b','#ffffff','Hürriyet Mahallesi'),('E TİPİ KAPALI CEZAEVİ','#3a4048','#ffffff','T.C. Adalet Bakanlığı'),
('ECZANE','#ffffff','#d0021b','nöbetçi'),('YILDIZ MOBİLYA','#4a2c0f','#f6e7c1','taksit imkanı'),('SEYHAN TEKEL','#5a0f5f','#ffffff','kuruyemiş'),('CEYHAN FIRINI','#8a4b0f','#fff3d6','sıcak ekmek'),('ÖZCAN KASAP','#8f1118','#ffffff','günlük et'),('ANADOLU EMLAK','#0c5c36','#ffffff','satılık · kiralık'),('TOROS İNŞAAT','#f0b400','#1a1a1a','taahhüt'),('BARAJ TERZİ','#344055','#ffffff','tadilat'),('CAN İLETİŞİM','#e6007e','#ffffff','kontör · tamir'),('KARATAŞ BALIKÇISI','#045d75','#ffffff','taze balık'),
('SANAYİ LASTİK','#111111','#ffd400','rot · balans'),('EGE HIRDAVAT','#254d1f','#ffffff','boya · nalbur'),('MAVİ KUAFÖR','#51208f','#ffffff','bayan'),('ŞAMPİYON LAHMACUN','#c33b0b','#fff0c0','ayran bizden'),('YENİ PAZAR YERİ','#1f6b2c','#ffffff','salı günleri'),('DEPO 7','#555b61','#ffffff','yetkisiz girilmez'),('ÇUKUROVA İPLİK FABRİKASI','#6b6256','#e8e0cf','1974'),('HÜRRİYET SPOR TESİSİ','#0a5a2a','#ffffff','halı saha'),('ASRİ MEZARLIK','#2f3b33','#ffffff',''),('KARDEŞLER OTO GALERİ','#101820','#e8b923','alım · satım · takas'),('HÜRRİYET MH. MUHTARLIĞI','#7b1113','#ffffff',''),('İTİMAT NAKLİYAT','#1b3f8b','#ffffff','şehir içi')]
f=lambda n,s:ImageFont.truetype(TT+n,s)
for i,(t,bg,fg,sub) in enumerate(T):
    x,y=i%2*1024,i//2*128; d.rectangle([x,y,x+1023,y+127],fill=bg); d.rectangle([x+5,y+5,x+1018,y+122],outline=fg,width=2); s=78
    fn=['anton-400.ttf','oswald-600.ttf','barlow-condensed-700.ttf'][i%3]
    while d.textlength(t,font=f(fn,s))>940: s-=2
    d.text((x+512,y+(52 if sub else 64)),t,font=f(fn,s),fill=fg,anchor='mm')
    if sub: d.text((x+512,y+106),sub,font=f('barlow-condensed-600.ttf',26),fill=fg,anchor='mm')
a=np.asarray(at).astype('f4')/255; a*=(1-.07*np.clip(np.tile(n2,(2,2))[...,None],-1,2)); sv(a,'tabela.jpg',90)
# duvar yazıları
G=['HÜRRİYET BURASI!','Seni unutmadım','MAHALLE UYUMAZ','Dostluk baki','ADANA 01','Anam sağ olsun','GİTME KAL','Demirspor ♥','Kaderimsin','YAK BİR ÇAY','Eyvallah be hayat','01 TAYFA','Hasretin yaktı','BURDAN GEÇİŞ YOK','Kim kaybetmiş','Yalnızım dostlar']
at=Image.new('RGBA',(2048,1024),(20,20,20,0)); r=random.Random(9)
for i,t in enumerate(G):
    x,y=i%4*512,i//4*256; im=Image.new('RGBA',(512,256),(0,0,0,0)); dd=ImageDraw.Draw(im); s=110; t=t.replace('♥','')
    while dd.textlength(t,font=f('caveat-brush-400.ttf',s))>470: s-=3
    c=r.choice([(20,20,24),(150,20,22),(16,40,120),(20,20,24),(235,235,230)]); dd.text((256,128),t,font=f('caveat-brush-400.ttf',s),fill=c+(255,),anchor='mm',stroke_width=1,stroke_fill=c+(255,))
    for _ in range(5):
        X=r.randint(90,420); dd.line([(X,140),(X,150+r.randint(10,60))],fill=c+(200,),width=3)
    im=im.rotate(r.uniform(-5,5),resample=Image.BICUBIC).filter(ImageFilter.GaussianBlur(.9)); at.paste(im,(x,y))
at.save(O+'grafiti.png',optimize=True)
print(sum(os.path.getsize(O+x) for x in os.listdir(O))//1024,'KB')
