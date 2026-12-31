# dunya_uret.py içinden çalıştırılır: blokların yerleşimi ve dışa aktarım
C=[-280,-140,0,140,280]
yollar()
def blok_taban(cx,cz,m='beton',col=(.8,.78,.74),y=.06): zemin(m,cx-HB,cz-HB,cx+HB,cz+HB,y,col)
# ---- (2,2) MEYDAN: kahvehane, bakkal, berber, kebapçı, muhtarlık
def b_meydan(cx,cz):
    s=27.75;al=5.; 
    izgara_blok(cx,cz,4,al,(1,3),.1,bos=[(1,1),(2,1),(1,2),(2,2),(1,0),(2,0)])
    # kuzey sırası (meydana bakan, yüz +z)
    W.push(cx,cz); zemin_y=.03
    W.box('kaldirim',-29.9,0,-29.9,29.9,.05,29.9,(.95,.93,.9),'xXzZY',coll=True); W.box('beton',-29.9,0,-62.9,29.9,.05,-35.3,(.8,.78,.74),'xXzZY',coll=True)
    W.push(7,-19.8,math.pi); kahvehane(); W.pop() # yüz güneye(+z), x -7..7
    W.push(16.6,-19.8,math.pi); dukkan_ic('bakkal',1,doldur=d_bakkal,isim='Öz Hürriyet Bakkaliyesi',tc=(.75,.1,.1),kat=2); W.pop()
    W.push(-8.6,-19.8,math.pi); dukkan_ic('berber',2,doldur=d_berber,isim='Berber Selo',tc=(.1,.2,.5)); W.pop()
    W.push(26.8,-19.8,math.pi); ev(9,9,2,dukkan=10); W.pop(); W.push(-18.4,-19.8,math.pi); ev(9.5,9,3,dukkan=17); W.pop()
    # doğu tarafı kebapçı (yüz batıya)
    W.push(20.5,12,math.pi/2); dukkan_ic('kebap',3,w=8.,d=9.,doldur=d_kebap,isim='Memo Usta Kebap',tc=(.7,.08,.06),kat=1); W.pop()
    W.push(20.5,24,math.pi/2); ev(10,9,2,dukkan=30); W.pop(); W.push(20.5,2.6,math.pi/2); ev(9,9,3,dukkan=13); W.pop()
    # batı sırası (yüz doğuya)
    for z,k in((-9,2),(1.5,3),(12,2)): W.push(-20.5,z,-math.pi/2); ev(10,9,k,dukkan=[21,12,18][(k+int(z))%3]); W.pop()
    # güney evleri
    W.push(-19,29.5); W.pop(); 
    # çınar + park
    agac(0,8,'cinar',1.55); W.cyl('beton',0,.05,8,.55,1.9,1.9,14,(.8,.78,.74)); W.cyl('toprak',0,.5,8,.56,1.7,1.7,14); W.col(-1.7,0,6.3,1.7,.55,9.7)
    for a in(0,1.57,3.14,4.71): X,Z=math.sin(a)*3.4,8+math.cos(a)*3.4; esya('bank',X,Z,a+math.pi); otur(X,Z,a+math.pi*0,.45,'bank')
    for x,z in((-12,18),(12,20),(-13,-8),(14,-9)): agac(x,z,'portakal',1.)
    for x,z,y in((-10,-15.5,0),(10.5,-15.2,0),(-10,20,math.pi),(10,20,math.pi)): direk(x,z,y)
    # evler güney kenarı (meydana arkası dönük blok güneyi)
    W.push(-29.7,34.9); W.pop(); 
    J['park'].append([*wp(11.5,.05,-13.5),1.57,'']); J['park'].append([*wp(-14.5,.05,2),0.,'']); nokta('meydan',0,-2); nokta('meydan_park',6.5,-9.5,yaw=math.pi/2)
    W.push(-29.7,-62.7); sira(0,59.4,9.3,None,(2,3),.5); W.pop(); W.push(29.7,-35.5,math.pi); sira(0,59.4,9.3,None,(1,3),.1); W.pop()
    alan('Hürriyet Meydanı',-30,-30,30,30); W.pop()
# ---- (1,2) oyuncunun evi
def b_ev(cx,cz):
    izgara_blok(cx,cz,4,5.,(1,3),.05,ozel={(2,1):dict(on=[(lambda:girilir_ev('ev',9.,9.4,(.90,.80,.62),True),9.)]),(0,2):dict(on=[(lambda:girilir_ev('ev_tayfun',9.,9.4),9.)]),(3,3):dict(arka=[(lambda:girilir_ev('ev_kerem',9.,9.4),9.)]),(1,0):dict(arka=[(lambda:girilir_ev('ev_nine',9.,9.4),9.)])}); 
    x,z=cx-HB+2*32.75+4,cz-HB+32.75; J['noktalar']['ev_arac']=[x+3,.05,z-2.6+.2,1.571]
def b_gece(cx,cz,fl=(1,3),n=4,evler=2,ad='ev'):
    oz={}; 
    for k in range(evler): oz[(r.randrange(n),r.randrange(n))]={r.choice(['on','arka']):[(lambda k=k:girilir_ev(f'{ad}_{int(cx)}_{int(cz)}_{k}',9.,9.3),9.)]}
    izgara_blok(cx,cz,n,5.,fl,.08,ozel=oz)
def b_apt(cx,cz):
    blok_taban(cx,cz,'kilittas'); W.push(cx,cz)
    for x,z,yw,w,f in((-60,-60,0,19,6),(-30,-60,0,19,5),(4,-60,0,22,7),(36,-60,0,19,6),(60,60,math.pi,22,6),(27,60,math.pi,19,7),(-4,60,math.pi,19,5),(-34,60,math.pi,22,6)):
        W.push(x,z,yw); apartman(w,13.5,f); W.pop()
    otopark(-55,-22,0,-4); otopark(8,6,55,24); zemin('cimen',-55,4,-2,34,.09); zemin('cimen',8,-34,55,-4,.09)
    for i in range(9): agac(r.uniform(-52,-5),r.uniform(7,32),r.choice(['cinar','portakal','palmiye']),.9); agac(r.uniform(11,52),r.uniform(-31,-7),r.choice(['cinar','portakal']),.9)
    for x,z in((-30,1),(3,-10),(3,18),(32,2)): direk(x,z)
    for x,z in((-40,10),(-20,28),(20,-12),(40,-28)): esya('bank',x,z,r.random()*3); otur(x,z,0,.45,'bank')
    W.pop()
# ---- (3,2) çarşı + pazar yeri
def b_carsi(cx,cz):
    blok_taban(cx,cz,'kilittas'); W.push(cx,cz)
    W.push(-62.5,-62.5); sira(0,125,11,None,(2,4),1.); W.pop(); W.push(-62.5,20.,math.pi/2) ; sira(0,60,11,None,(2,3),1.); W.pop(); W.push(62.5,62.5,math.pi); sira(0,125,11,None,(2,4),1.); W.pop()
    # pazar
    zemin('asfalt',-40,-34,45,34,.08,(1.1,1.1,1.1)); W.push(0,0)
    for i in range(7):
        for j in range(4):
            x,z=-34+i*11,-26+j*15; c=r.choice([(.7,.12,.1),(.1,.3,.6),(.1,.45,.25),(.9,.6,.1),(.85,.85,.82)])
            for a,b in((-2,-1.4),(2,-1.4),(-2,1.4),(2,1.4)): W.tube('demir',(x+a,.08,z+b),(x+a,2.5,z+b),.03,5,(.6,.6,.6))
            W.quad('plastik',(x-2.4,2.35,z+1.9),(x+2.4,2.35,z+1.9),(x+2.4,2.9,z),(x-2.4,2.9,z),c); W.quad('plastik',(x+2.4,2.35,z-1.9),(x-2.4,2.35,z-1.9),(x-2.4,2.9,z),(x+2.4,2.9,z),c); W.quad('plastik',(x+2.4,2.34,z+1.9),(x-2.4,2.34,z+1.9),(x-2.4,2.89,z),(x+2.4,2.89,z),tuple(q*.55 for q in c)); W.quad('plastik',(x-2.4,2.34,z-1.9),(x+2.4,2.34,z-1.9),(x+2.4,2.89,z),(x-2.4,2.89,z),tuple(q*.55 for q in c))
            W.box('parke',x-1.9,.08,z-.6,x+1.9,.8,z+.6,(.6,.5,.4),coll=True); l=W.lay;W.lay='detay'; [kasa(x-1.5+k*.75,z+(.28 if q else -.28),0,.8) for k in range(5) for q in(0,1)]; W.lay=l
    W.pop(); tabela(24,-6,6,3.6,-35); [W.box('demir',x-.1,0,-35,x+.1,3.6,-34.8,(.3,.3,.3),coll=True) for x in(-6,6)]; nokta('pazar',0,-3.5); alan('Yeni Pazar Yeri',-42,-36,47,36)
    for x,z in((-43,-20),(-43,14),(48,-20),(48,14)): direk(x,z)
    W.pop()
# ---- (1,3) halı saha + park
def b_saha(cx,cz):
    blok_taban(cx,cz,'cimen',(1,1,1)); W.push(cx,cz); zemin('cimen',-45,-50,5,-14+0,.08,(.8,1.25,.8)); q=.1
    for a in((-43,-48,-42.85,-16),(2.85,-48,3,-16),(-43,-48,3,-47.85),(-43,-16.15,3,-16),(-20.1,-48,-19.95,-16)): W.quad('cizgi',(a[0],q,a[3]),(a[2],q,a[3]),(a[2],q,a[1]),(a[0],q,a[1]),(.95,.95,.95))
    for i in range(20): a,b=i*math.pi/10,(i+1)*math.pi/10; f=lambda t,k:(-20+math.cos(t)*k,q,-32+math.sin(t)*k); W.quad('cizgi',f(b,5),f(a,5),f(a,5.15),f(b,5.15),(.95,.95,.95))
    for x,s in((-43,-1),(3,1)):
        for z in(-35,-29): W.tube('demir',(x,0,z),(x,2.3,z),.06,6,(.95,.95,.95)); W.col(x-.06,0,z-.06,x+.06,2.3,z+.06); W.tube('demir',(x,2.3,z),(x+s*1.4,0,z),.03,4,(.8,.8,.8))
        W.tube('demir',(x,2.3,-35),(x,2.3,-29),.06,6,(.95,.95,.95))
    cit(-46,-51,6,-51,4.); cit(-46,-13,-23,-13,4.); cit(-19,-13,6,-13,4.); cit(-46,-51,-46,-13,4.); cit(6,-51,6,-13,4.)
    for x in(-46.6,6.6):
        for z in(-51,-13): W.cyl('demir',x,0,z,9,.12,.08,7,(.6,.6,.6)); W.box('demir',x-.7,8.8,z-.15,x+.7,9.4,z+.15,(.3,.3,.3)); W.quad('isik',(x-.6,8.9,z+.16),(x+.6,8.9,z+.16),(x+.6,9.3,z+.16),(x-.6,9.3,z+.16),(1,.95,.85)); J['lambalar'].append(wp(x,8.7,z))
    tabela(27,-28,-14,4.1,-12.8); nokta('saha',-21,-32); nokta('saha_on',-21,-9); alan('Hürriyet Spor Tesisi',-47,-52,7,-12)
    zemin('kilittas',-3,-8,3,62,.1); zemin('kilittas',-62,24,62,29,.1)
    for i in range(26): x,z=r.uniform(-60,60),r.uniform(-4,60); (abs(x)>5 and not 22<z<31) and agac(x,z,r.choice(['cinar','cinar','palmiye','portakal']),r.uniform(.8,1.2))
    for i in range(10): x=-55+i*12; esya('bank',x,22.6,0); otur(x,22.6,0,.45,'bank'); direk(x+5,30.2) if i%3==0 else None
    esya('bahce_takimi',14,-30,.3); esya('bahce_takimi',22,-36,1.3); nokta('park',0,26); alan('Hürriyet Parkı',-62,-8,62,62); W.pop()
# ---- (0,0) CEZAEVİ
def b_cezaevi(cx,cz):
    blok_taban(cx,cz,'beton',(.72,.7,.66)); W.push(cx,cz); dv=(.80,.78,.70)
    for s in range(4):
        W.push(0,0,s*math.pi/2)
        if s==2: segs=((-58,-4),(4,58))
        else: segs=((-58,58),)
        for a,b in segs: W.box('beton',a,0,-58,b,6.5,-57.4,dv,coll=True); W.box('beton',a,6.5,-58.15,b,6.7,-57.25,(.6,.58,.55)); l=W.lay;W.lay='detay'; [W.tube('demir',(a,6.9+k*.22,-57.7),(b,6.9+k*.22,-57.7),.012,3,(.3,.3,.3)) for k in range(4)]; W.lay=l
        W.pop()
        x,z=(-56.5,-56.5)[0]*(1 if s in(0,1) else -1),-56.5*(1 if s in(0,3) else -1); W.box('beton',x-2,0,z-2,x+2,8.5,z+2,dv,coll=True); W.box('cam',x-2.3,8.5,z-2.3,x+2.3,10.4,z+2.3,(.3,.6,.6),'xXzZ'); W.box('beton',x-2.7,10.4,z-2.7,x+2.7,10.7,z+2.7,(.5,.5,.5),coll=True); J['lambalar'].append(wp(x,10,z))
    W.push(0,58,math.pi); W.box('demir',-4,4.6,-.1,4,6.5,.5,(.25,.3,.35),coll=True); tabela(9,-4,4,5.2,-.25); kapi(4,.2,4.,4.6,math.pi,0,'kapi_buyuk',(.2,.26,.32),1,'cezaevi_kapi'); kapi(-4,.2,4.,4.6,0,0,'kapi_buyuk',(.2,.26,.32),1,'cezaevi_kapi2'); W.pop()
    # ana koğuş binası: koridor + hücreler
    W.push(-34,-40); w,d,H=56.,22.,3.6; k=(.70,.76,.72)
    hu=[(4+i*6.,) for i in range(8)]
    kabuk(0,0,w,d,0,H,{'n':[(a[0]+.6,a[0]+1.8,1.9,2.7,'p') for a in hu],'s':[(w/2-1.2,w/2+1.2,0,2.5,'k'),*[(a[0]+1.,a[0]+2.2,1.9,2.7,'p') for a in hu if abs(a[0]+1.6-w/2)>3]]},{'*':'siva'},{'*':(.78,.76,.66)},ic='badana',icol=k,kafes=True); doseme(.02,.02,w-.02,d-.02,.03,'mozaik',(.8,.8,.78),coll=False); doseme(.02,.02,w-.02,d-.02,H,'beton',tav=(.8,.8,.78)); cati(0,0,w,d,H,(.78,.76,.66),filiz=False,esyali=False,par=.9)
    bolme(.2,8,w-.2,8,0,H-.18,[(i*7+2.6,i*7+3.7,2.1) for i in range(8)],k); bolme(.2,14,w-.2,14,0,H-.18,[(i*7+2.6,i*7+3.7,2.1) for i in range(3)]+[(w/2-1.6,w/2+1.2,2.4)]+[(i*7+2.6,i*7+3.7,2.1) for i in range(5,8)],k)
    for i in range(1,8): bolme(i*7,.2,i*7,7.94,0,H-.18,(),k); (i not in(4,)) and bolme(i*7-(0 if i<4 else 0),14.06,i*7,d-.2,0,H-.18,(),k)
    for i in range(8):
        for z in((1.4,4.4) ): ranza(i*7+1.3,z)
        kapi(i*7+3.7+.2,8.05,1.1,2.1,math.pi,0,'parmaklik',(.25,.27,.3),0,'kogus%d'%i); isik(i*7+3.5,3.2,4,.7,5); isik(i*7+3.5,3.2,11,.9,6)
        if i==1: kahve_masa(10.5,5,.03); [ (plastik_sandalye(10.5+a,5+b,c,.03),otur(10.5+a,5+b,c+math.pi,.44,'kogus')) for a,b,c in((.72,0,math.pi/2),(-.72,0,-math.pi/2),(0,.72,0))]
    # görüş odası
    W.box('beton',1,0,17.6,13,.9,18.1,(.7,.7,.68),coll=True); W.box('cam',1,.9,17.8,13,2.4,17.86,(.1,.9,.9),'zZ'); W.col(1,.9,17.8,13,2.4,17.86); [ (plastik_sandalye(2.2+i*2.4,z,y,.03,(.3,.35,.5)),otur(2.2+i*2.4,z,y+math.pi,.44,'gorus')) for i in range(5) for z,y in((16.6,math.pi),(19.2,0))]
    nokta('kogus',10.5,3.); nokta('kogus_koridor',14,11); nokta('gorus',7,19.8); nokta('gorus_ic',7,15.6); ic('Koğuş',0,0,w,d,0,H); alan('E Tipi Kapalı Cezaevi',-24,-18,92,98); nokta('cezaevi_bina',w/2,d+2); p=[W.W(q)for q in((0,0,0),(w,0,0),(w,0,d),(0,0,d))]; MAP.append(('bina',[(q[0],q[2]) for q in p])); W.pop()
    # avlu
    zemin('asfalt',-30,-8,20,30,.08,(1.3,1.3,1.3)); nokta('avlu',-5,10); [W.quad('cizgi',(a,.1,30),(a+.12,.1,30),(a+.12,.1,-8),(a,.1,-8),(.8,.8,.8)) for a in(-5,)]; cit(-30,-8,-30,30,3.2); cit(20,-8,20,30,3.2); cit(-30,30,-8,30,3.2); cit(-2,30,20,30,3.2)
    for x in(-26,-18,10): esya('bank',x,28,math.pi); otur(x,28,math.pi,.45,'bank')
    W.push(28,40,0); apartman(20,12,2,(.75,.74,.66)); W.pop(); otopark(-50,38,-16,54,.35); nokta('cezaevi_on',0,64.5); nokta('cezaevi_giris',0,50); direk(-10,34); direk(24,20); W.pop()
def ranza(x,z):
    l=W.lay;W.lay='detay'
    for a in(-.45,.45):
        for b in(-.95,.95): W.box('demir',a-.02,0,z*0+z+b-.02,a+.02+0,1.9,z+b+.02,(.35,.38,.42)) if False else W.box('demir',x+a-.02,0,z+b-.02,x+a+.02,1.9,z+b+.02,(.35,.38,.42))
    for y in(.4,1.4): W.box('demir',x-.45,y,z-.95,x+.45,y+.05,z+.95,(.35,.38,.42)); W.box('plastik',x-.43,y+.05,z-.93,x+.43,y+.17,z+.93,(.5,.52,.5)); W.box('plastik',x-.44,y+.12,z-.3,x+.44,y+.2,z+.94,r.choice([(.35,.38,.3),(.3,.3,.4),(.45,.3,.28)])); W.box('plastik',x-.3,y+.17,z-.9,x+.3,y+.27,z-.6,(.85,.85,.8))
    W.lay=l; W.col(x-.46,0,z-.96,x+.46,1.6,z+.96)
# ---- (1,0) depolar + istasyon
def b_depo(cx,cz):
    blok_taban(cx,cz,'asfalt',(1.1,1.05,1.)); W.push(cx,cz)
    for k,(x,t) in enumerate(((-58,25),(-18,25),(22,31))): W.push(x,-24); hangar(['Depo 7','Depo 8','İtimat Nakliyat'][k],34,40,7.,t,16); W.pop()
    W.push(56,58,math.pi); [ (W.push(i*13,0),W.box('sac',0,0,0,12,2.6,2.44,r.choice([(.6,.2,.15),(.2,.35,.55),(.3,.45,.3),(.7,.55,.2)]),coll=True),r.random()<.5 and W.box('sac',.5,2.62,0,12.5,5.2,2.44,r.choice([(.6,.2,.15),(.2,.35,.55),(.75,.75,.72)]),coll=True),W.pop()) for i in range(8)]; W.pop()
    W.push(56,48,math.pi); [ (W.push(i*15,0),W.box('sac',0,0,0,12,2.6,2.44,r.choice([(.6,.2,.15),(.2,.35,.55),(.3,.45,.3),(.7,.55,.2)]),coll=True),W.pop()) for i in range(7)]; W.pop()
    for x,z in((-20,-34),(20,-34),(-20,30),(20,30)): direk(x,z)
    for i in range(16): kutu(r.uniform(-58,56),r.uniform(20,40),1.2,r.random(),r.choice([1,1,2]))
    nokta('depo',0,-32); alan('Depolar Bölgesi',-62,-62,62,62); W.pop()
# ---- (2,0) sanayi
def b_sanayi(cx,cz):
    blok_taban(cx,cz,'beton',(.62,.6,.57)); W.push(cx,cz)
    W.push(-60,20); oto_tamir(); W.pop()
    def dkn(n,tabs): 
        for i in range(n):
            W.push(i*9.6,0); c=r.choice([(.75,.78,.8),(.6,.68,.72),(.8,.75,.6)]); kabuk(0,0,9.5,12,0,4.6,{'n':[(.6,8.9,.02,3.7,'b')]},{'*':'sac','n':'siva'},{'*':c}); kepenk(.6,8.9,3.7,.12,r.choice([(.55,.6,.65),(.3,.45,.6),(.7,.3,.2),(.25,.4,.3)])); tabela(tabs[i%len(tabs)],1,8.5,3.62,-.13); W.quad('sac',(0,4.9,12),(9.5,4.9,12),(9.5,4.6,0),(0,4.6,0),(.7,.68,.64)); W.quad('sac',(9.5,4.6,0),(0,4.6,0),(0,4.9,0),(9.5,4.9,0),c); W.col(0,4.5,0,9.5,4.7,12); isik(4.7,3.4,-1,.8,6,'dis'); W.pop()
    W.push(-36,20); dkn(10,[20,21,16,4]); W.pop(); W.push(60,-22+4,math.pi); dkn(12,[21,20,16,21,31]); W.pop(); W.push(-58,-60); dkn(12,[16,20,21]); W.pop()
    for i in range(14): J['park'].append([*wp(-52+i*8+r.random(),.06,r.choice([-6,12])),r.choice([0,3.14,1.57]),'hurda' if r.random()<.3 else ''])
    for i in range(9): x,z=r.uniform(-55,55),r.uniform(-14,14); [lastik(x,.06+k*.21,z) for k in range(r.randint(2,5))]
    for x in(-40,0,40): direk(x,3)
    nokta('sanayi',0,2); alan('Sanayi Sitesi',-62,-62,62,62); W.pop()
# ---- (3,0) terk edilmiş fabrika
def b_fabrika(cx,cz):
    blok_taban(cx,cz,'toprak',(1,1,1)); W.push(cx,cz); W.push(-42,-40); hangar('Terk Edilmiş Fabrika',84,46,10.,26,34,col=(.62,.55,.48)); 
    for x in(20,42,64): 
        for z in(12,34): W.box('beton',x-.4,0,z-.4,x+.4,10,z+.4,(.7,.68,.64),coll=True)
    # asma kat
    W.box('beton',.3,4.,30,26,4.25,45.7,(.75,.73,.7),coll=True); basamak(26.,40,0,1,1,1) if False else None; basamak(26.2+5.2,31,-math.pi/2,1.6,4.25,5.2,0,'demir',(.35,.35,.36)); [W.box('demir',x-.1,0,30.2,x+.1,4,30.4,(.35,.35,.37),coll=True) for x in(4,12,20)]; W.box('demir',.3,5.15,30,26,5.2,30.05,(.7,.55,.1)); W.box('demir',.3,4.7,30,26,4.74,30.05,(.7,.55,.1)); nokta('fabrika_asma',8,38,4.25)
    for i in range(5): W.push(8+i*15,8); W.box('demir',0,0,0,4,1.7,2,(.28,.36,.3),coll=True); W.cyl('demir',1,1.7,1,2.6,.5,n=10,col=(.4,.25,.18)); W.box('demir',2.2,1.7,.3,3.6,2.3,1.6,(.45,.42,.35)); W.pop()
    W.pop(); W.cyl('tugla',50,0,-30,26,2.2,1.3,14,(1,1,1)); W.col(48,0,-32,52,26,-28)
    for i in range(18): kutu(r.uniform(-55,50),r.uniform(14,56),r.choice([1.,1.3]),r.random(),r.choice([1,2]))
    for i in range(14): bitki_k(r.uniform(-60,60),.06,r.uniform(12,60),r.uniform(.4,1.))
    [cit(a,62,b,62,2.4,'duvar') for a,b in((-62,-5),(5,62))]; grafiti(-30,.7,61.88,4,14); nokta('fabrika',0,40); alan('Terk Edilmiş Fabrika',-62,-62,62,62); J['park'].append([*wp(-30,.06,30),.7,'hurda']); J['park'].append([*wp(24,.06,24),2.,'hurda']); W.pop()
# ---- (4,0) mezarlık
def b_mezar(cx,cz):
    blok_taban(cx,cz,'cimen',(.85,.9,.75)); W.push(cx,cz); zemin('kilittas',-3,-60,3,62,.1); zemin('kilittas',-60,-2,60,2,.1)
    l=W.lay;W.lay='detay'
    for i in range(-11,12):
        for j in range(-11,12):
            x,z=i*5+(.8 if i>0 else -.8),j*5.2+(1.5 if j>0 else -1.5)
            if abs(x)<4.6 or abs(z)<4 or r.random()<.25: continue
            c=r.choice([(.9,.9,.88),(.8,.8,.78),(.65,.65,.66),(.92,.88,.8)]); W.box('mozaik',x-.55,.06,z-1.1,x+.55,.42,z+1.1,c); W.box('toprak',x-.42,.42,z-.95,x+.42,.44,z+.95,(1,1,1),'Y'); W.box('mozaik',x-.36,.42,z-1.12,x+.36,1.25+r.random()*.35,z-1.0,c); r.random()<.4 and bitki_k(x,.42,z+.2,.3); W.col(x-.55,0,z-1.1,x+.55,1.2,z+1.1)
    W.lay=l
    for i in range(60): agac(r.choice([-1,1])*r.uniform(4,60),r.choice([-1,1])*r.uniform(3,60),'selvi',r.uniform(.8,1.3))
    for a in((-62,-62,62,-62),(-62,-62,-62,62),(62,-62,62,62),(-62,62,-4,62),(4,62,62,62)): cit(*a,1.7,'duvar')
    W.push(0,62,math.pi); tabela(28,-4,4,3.2,-.1); [W.box('mozaik',x-.3,0,-.3,x+.3,3.6,.3,(.85,.83,.78),coll=True) for x in(-4.2,4.2)]; W.pop(); nokta('mezar',9,-18); nokta('mezarlik_on',0,56); direk(4,30); direk(4,-30); alan('Asri Mezarlık',-62,-62,62,62); W.pop()
# ---- (3,1) hastane
def b_hastane(cx,cz):
    blok_taban(cx,cz,'kilittas'); W.push(cx,cz); W.push(-24,-22); w,d,H=48.,20.,3.6; c=(.92,.92,.9)
    kabuk(0,0,w,d,0,H,{'n':[(3+i*5,6.4+i*5,.9,2.6,'p') for i in range(4)]+[(w/2-1.6,w/2+1.6,0,2.7,'k')]+[(29+i*5,32.4+i*5,.9,2.6,'p') for i in range(4)]},{'*':'siva'},{'*':c},ic='badana',icol=(.85,.93,.92)); doseme(.02,.02,w-.02,d-.02,.03,'mozaik',coll=False); doseme(.02,.02,w-.02,d-.02,H,'beton',tav=(.97,.97,.95)); kapi(w/2+1.6,.1,1.6,2.7,math.pi,0,'cam',(.85,.87,.9),0,'hastane'); kapi(w/2-1.6,.1,1.6,2.7,0,0,'cam',(.85,.87,.9),0,'hastane2')
    for f in range(1,5): W.push(0,0,0,f*H); kabuk(0,0,w,d,0,H,{s:[(1.6+i*3.9,4.2+i*3.9,.9,2.6,'p') for i in range(12)] for s in 'ns'}|{'e':[(3,6,.9,2.6,'p'),(12,15,.9,2.6,'p')],'w':[(3,6,.9,2.6,'p')]},{'*':'siva'},{'*':c}); W.box('siva',-.05,0,-.05,w+.05,.35,d+.05,(.2,.45,.65),'xXzZY'); W.pop()
    cati(0,0,w,d,5*H,c,filiz=False,par=1.); W.box('beton',w/2-5,3,-4.5,w/2+5,3.3,0,(.85,.85,.85),coll=True); [W.cyl('beton',x,0,-4.1,3,.18,n=8) for x in(w/2-4.6,w/2+4.6)]; tabela(7,w/2-6,w/2+6,H+.3,-.2,h=1.5)
    bolme(.2,8,w-.2,8,0,H-.18,[(6,7.4,2.2),(w/2-1.8,w/2+1.4,2.5),(38,39.4,2.2)],(.85,.93,.92)); [bolme(x,8.06,x,d-.2,0,H-.18,(),(.85,.93,.92)) for x in(16,32)]
    W.box('mozaik',w/2+4,0,3.,w/2+9,1.1,3.8,(.95,.95,.95),coll=True); nokta('hastane_danisma',w/2+6,5.2,yaw=math.pi)
    for i in range(6): W.box('plastik',4+i*1.,.42,2,4.8+i*1.,.48,2.6,(.2,.4,.6)); W.box('plastik',4+i*1.,.5,1.95,4.8+i*1.,1.,2.,(.2,.4,.6)); W.box('demir',4.1+i,0,2.2,4.7+i,.42,2.3,(.5,.5,.5)); otur(4.4+i,2.3,0,.42,'hastane')
    for x in(3,7,11,35,39,43): W.box('demir',x-.45,.5,14,x+.45,.6,16.2,(.7,.72,.75)); W.box('plastik',x-.43,.6,14.05,x+.43,.75,16.1,(.95,.95,.97)); W.box('plastik',x-.44,.7,14.6,x+.44,.8,16.2,(.45,.7,.75)); W.col(x-.45,0,14,x+.45,.8,16.2)
    [isik(x,3.2,z,1.1,8) for x in(8,24,40) for z in(4,14)]; nokta('hastane_ic',w/2,3); nokta('hastane_oda',7,12.5); nokta('hastane_on',w/2,-8); ic('Adana Devlet Hastanesi',0,0,w,d,0,H); p=[W.W(q)for q in((0,0,0),(w,0,0),(w,0,d),(0,0,d))]; MAP.append(('ozel',[(q[0],q[2]) for q in p])); W.pop()
    otopark(-52,-58,52,-40,.5); J['park'].append([*wp(-14,.06,-28),1.57,'ambulans']); J['park'].append([*wp(14,.06,-28),1.57,'ambulans']); zemin('cimen',-55,8,55,55,.09)
    for i in range(24): agac(r.uniform(-52,52),r.uniform(11,52),r.choice(['cinar','palmiye','portakal']),1.)
    [direk(x,-35) for x in(-34,34)]; [ (esya('bank',x,8.8,math.pi*0),otur(x,8.8,0,.45,'bank')) for x in(-30,-10,10,30)]; alan('Adana Devlet Hastanesi',-62,-62,62,62); W.pop()
# ---- (3,3) karakol + benzinlik
def b_karakol(cx,cz):
    blok_taban(cx,cz,'kilittas'); W.push(cx,cz); W.push(-52,-46); w,d,H=26.,16.,3.5; c=(.86,.88,.92)
    kabuk(0,0,w,d,0,H,{'n':[(2+i*3.6,4.4+i*3.6,.9,2.5,'p') for i in range(3)]+[(w/2-1.2,w/2+1.2,0,2.6,'k')]+[(15.6+i*3.4,17.8+i*3.4,.9,2.5,'p') for i in range(3)]},{'*':'siva'},{'*':c},ic='badana',icol=(.82,.85,.9),kafes=True); doseme(.02,.02,w-.02,d-.02,.03,'mozaik',coll=False); doseme(.02,.02,w-.02,d-.02,H,'beton',tav=(.95,.95,.95)); kapi(w/2+1.2,.1,2.4,2.6,math.pi,0,'cam',(.2,.3,.55),0,'karakol'); W.push(0,0,0,H); kabuk(0,0,w,d,0,H,{'n':[(2+i*4.,4.4+i*4.,.9,2.4,'p') for i in range(6)],'s':[(2+i*4.,4.4+i*4.,.9,2.4,'p') for i in range(6)]},{'*':'siva'},{'*':c}); cati(0,0,w,d,H,c,filiz=False); W.pop(); W.box('demir',0,H-.1,-.06,w,H+.25,0,(.1,.18,.45),'zYy'); tabela(8,w/2-5,w/2+5,H+.3,-.16)
    bolme(.2,9,w-.2,9,0,H-.18,[(3,4.2,2.1),(12.4,13.6,2.1),(21,22.2,2.1)],(.82,.85,.9)); [bolme(x,9.06,x,d-.2,0,H-.18,(),(.82,.85,.9)) for x in(9,17)]; W.box('parke',w/2-3,0,5,w/2+1,1.05,5.8,(.5,.38,.3),coll=True); [ (W.box('parke',x,0,2,x+1.6,.76,2.9,(.55,.4,.3),coll=True),esya('sandalye',x+.8,3.6,math.pi)) for x in(2,20)]; kapi(4.4,9.05,1.2,2.1,math.pi,0,'parmaklik',(.25,.27,.3),1,'nezaret'); [isik(x,3.1,z,1.,7) for x in(6,19) for z in(4,12)]; nokta('karakol_ic',w/2,3); nokta('nezarethane',5,12.5); nokta('karakol_on',w/2,-4); nokta('komiser_oda',13,13,yaw=math.pi); ic('Polis Merkezi',0,0,w,d,0,H); W.cyl('demir',-3,0,-3,8,.05,n=6,col=(.8,.8,.8)); W.quad('plastik',(-3,6.6,-3),(-.9,6.6,-3),(-.9,8,-3),(-3,8,-3),(.8,.03,.05)); W.quad('plastik',(-.9,6.6,-3),(-3,6.6,-3),(-3,8,-3),(-.9,8,-3),(.8,.03,.05)); p=[W.W(q)for q in((0,0,0),(w,0,0),(w,0,d),(0,0,d))]; MAP.append(('ozel',[(q[0],q[2]) for q in p])); W.pop()
    for i in range(4): J['park'].append([*wp(-20+i*3.4,.06,-50),0,'polis'])
    alan('Polis Merkezi',-62,-62,2,-20); nokta('polis_cikis',-16,-58)
    # benzinlik
    W.push(10,-58); zemin('asfalt',0,0,48,34,.08,(1.15,1.15,1.15)); W.box('demir',8,5,6,40,5.8,20,(.95,.45,.08),coll=True); W.quad('duz',(8.1,4.99,6.1),(39.9,4.99,6.1),(39.9,4.99,19.9),(8.1,4.99,19.9),(.9,.9,.9)); tabela(6,14,34,5.02,5.85,h=.78) if False else tabela(6,20,28,4.95,5.85)
    for x in(13,24,35):
        W.box('demir',x-.25,0,8,x+.25,5,8.5,(.85,.85,.85),coll=True); W.box('demir',x-.25,0,17.5,x+.25,5,18,(.85,.85,.85),coll=True); W.box('beton',x-.8,.08,10,x+.8,.25,16,(.85,.85,.82),coll=True)
        for z in(11.2,14.2): W.box('demir',x-.4,.25,z,x+.4,2.,z+.6,(.92,.92,.9),coll=True); W.box('duz',x-.42,1.2,z+.08,x+.42,1.7,z+.52,(.06,.08,.1)); W.box('demir',x-.41,.3,z-.01,x+.41,.7,z+.61,(.95,.45,.08)); W.tube('duz',(x+.42,1.,z+.3),(x+.5,.5,z+.3),.02,4,(.05,.05,.05))
    for x in(16,24,32):
        for z in(10,16): isik(x,4.8,z,1.6,10,'dis'); W.quad('isik',(x-.6,4.97,z-.15),(x+.6,4.97,z-.15),(x+.6,4.97,z+.15),(x-.6,4.97,z+.15),(1,.97,.9))
    W.push(32,33.5-9,0) ; W.pop(); W.push(14,24); kabuk(0,0,20,8.5,0,3.4,{'n':[(1,8,.3,2.6,'p'),(9,10.4,0,2.4,'k'),(11.5,19,.3,2.6,'p')]},{'*':'siva'},{'*':(.93,.93,.9)},ic='badana',icol=(.95,.95,.95)); doseme(.02,.02,19.98,8.48,.05,'karo',coll=False); doseme(.02,.02,19.98,8.48,3.4,'beton',tav=(.97,.97,.97)); kapi(11,.1,1.4,2.4,math.pi,0,'cam',(.9,.5,.1),0,'benzinlik'); raflar(1,8.2,0,8); raflar(11,8.2,0,8); raflar(3,4.8,0,4.,4); W.box('parke',14,0,3,17.5,1.05,3.8,(.9,.5,.15),coll=True); isik(5,3,4,1.1,7); isik(15,3,4,1.1,7); nokta('benzinlik_ic',9,3); nokta('benzinlik_tezgah',15.6,4.7,yaw=math.pi); ic('Çukurova Petrol Market',0,0,20,8.5,0,3.4); W.pop(); nokta('benzinlik',18,13); nokta('pompa',29.5,13); alan('Çukurova Petrol',0,0,48,34); W.pop()
    W.push(-60,62,math.pi*0) ; W.pop(); W.push(60,60,math.pi); [ (W.push(i*24,0),apartman(20,13,r.randint(4,6)),W.pop()) for i in range(5)]; W.pop(); otopark(-55,2,50,20,.5); [direk(x,-12) for x in(-40,-10,30)]; [agac(x,30+r.random()*8,r.choice(['portakal','palmiye']),1.) for x in range(-55,60,11)]; W.pop()
# ---- (0,3) villalar
def b_villa(cx,cz):
    blok_taban(cx,cz,'asfalt',(1.1,1.1,1.1)); W.push(cx,cz)
    for i,(x,z,yw) in enumerate(((-60,-60,0),(-18,-60,0),(24,-60,0),(60,60,math.pi),(18,60,math.pi),(-24,60,math.pi))):
        W.push(x,z,yw); w,d=36.,48.; zemin('cimen',W.W((0,0,0))[0],W.W((0,0,0))[2],W.W((w,0,d))[0],W.W((w,0,d))[2],.1) if yw==0 else zemin('cimen',W.W((w,0,d))[0],W.W((w,0,d))[2],W.W((0,0,0))[0],W.W((0,0,0))[2],.1)
        for a in((0,0,14,0),(19,0,w,0),(0,0,0,d),(w,0,w,d),(0,d,w,d)): cit(*a,2.3,'duvar')
        kapi(14,0,2.5,2.2,0,0,'demir',(.1,.1,.12),0,f'villa{i}'); kapi(19,0,2.5,2.2,math.pi,0,'demir',(.1,.1,.12),0,f'villa{i}b'); W.box('kilittas',14,.1,0,19,.12,18,(1.1,1.05,1.),'Y'); c=r.choice([(.95,.94,.9),(.9,.85,.75),(.85,.86,.88)])
        W.push(9,18); vw,vd=18.,14.; kabuk(0,0,vw,vd,0,3.3,{'n':[(1,5.5,.1,2.6,'p'),(7.8,9.2,0,2.4,'k'),(11.5,17,.1,2.6,'p')],'e':[(3,8,.6,2.5,'p')],'w':[(3,6,.9,2.5,'p')]},{'*':'siva'},{'*':c},ic='badana',icol=(.93,.92,.88)); doseme(.02,.02,vw-.02,vd-.02,.12,'karo',coll=True,th=.1); doseme(.02,.02,vw-.02,vd-.02,3.3,'beton',tav=(.97,.96,.94)); kapi(vw-9.2+1.4,.1,1.4,2.4,math.pi,0,'ahsap',(.3,.17,.1),0,f'villa{i}_ic'); W.push(2,2,0,3.3); kabuk(0,0,14,10,0,3.1,{'n':[(1,4.5,.1,2.4,'p'),(6,8,.9,2.3,'p'),(9.5,13,.1,2.4,'p')],'s':[(2,5,.9,2.3,'p'),(8,11,.9,2.3,'p')],'e':[(3,6,.9,2.3,'p')]},{'*':'siva'},{'*':c}); W.quad('kiremit',(14.8,3.1,-.8),(-.8,3.1,-.8),(3,5,5),(11,5,5)); W.quad('kiremit',(-.8,3.1,10.8),(14.8,3.1,10.8),(11,5,5),(3,5,5)); W.quad('kiremit',(-.8,3.1,-.8),(-.8,3.1,10.8),(3,5,5),(3,5,5)); W.quad('kiremit',(14.8,3.1,10.8),(14.8,3.1,-.8),(11,5,5),(11,5,5)); W.box('beton',-.8,3.0,-.8,14.8,3.1,10.8,(.9,.9,.9),'xXzZy'); W.pop()
        for a in((0,0,18,.15),(0,13.85,18,14),(0,0,.15,14),(17.85,0,18,14)): W.box('siva',a[0],3.3,a[1],a[2],4.1,a[3],c,coll=True,faces='xXzZY')
        esya('koltuk3',4,3,math.pi,.12); esya('koltuk2',1.3,6.5,math.pi/2,.12); esya('sehpa',4,5.5,1.57,.12); esya('bitki',.8,.9,0,.12); esya('kitaplik',9,13.6,math.pi,.12); esya('masa_yuvarlak',14,9,0,.12); [esya('sandalye_ahsap',14+math.sin(q)*.75,9+math.cos(q)*.75,q+math.pi*0,.12) for q in(0,1.57,3.14,4.71)]; hali(2,3.8,7,8,.135,(.35,.3,.26)); isik(5,2.9,5,1.1,7); isik(14,2.9,9,1.,6); isik(9,2.6,-1,1.,7,'dis'); nokta(f'villa{i}_ic',9,4,.12); nokta(f'villa{i}_on',9,-4); ic(f'Villa {i+1}',0,0,vw,vd,0,3.3); p=[W.W(q)for q in((0,0,0),(vw,0,0),(vw,0,vd),(0,0,vd))]; MAP.append(('bina',[(q[0],q[2]) for q in p])); W.pop()
        W.box('mozaik',22,.1,6,33,.35,14,(.95,.95,.95),'xXzZY',coll=True); W.quad('cam',(22.5,.37,13.5),(32.5,.37,13.5),(32.5,.37,6.5),(22.5,.37,6.5),(.0,.35,.9)); [agac(x,z,t,1.) for x,z,t in((3,5,'palmiye'),(3,14,'palmiye'),(33,20,'cinar'),(4,42,'cinar'),(30,42,'portakal'),(18,42,'portakal'))]; J['park'].append([*wp(16.5,.13,9),0,'luks']); W.pop()
    alan('Villalar',-62,-62,62,62); nokta('villa',0,0); [direk(x,0) for x in(-40,0,40)]; W.pop()
# ---- (0,4) inşaat
def b_insaat(cx,cz):
    blok_taban(cx,cz,'toprak'); W.push(cx,cz)
    for (X,Z,kat) in((-46,-40,5),(8,-40,4)):
        W.push(X,Z); w,d,H=34.,26.,3.2
        for f in range(kat+1):
            y=f*H
            if f: doseme(0,0,w,d,y,'beton',(.8,.78,.74),tav=(.7,.69,.66),delik=(1,6,2.6,12.2) if f%1==0 else None,th=.28); 
            if f<kat:
                for x in(.3,8.6,16.8,25,33.3):
                    for z in(.3,8.8,17.2,25.4): W.box('beton',x-.28,y,z-.28,x+.28,y+H,z+.28,(.8,.79,.76),'xXzZ',coll=True)
                basamak(1,6,0,1.6,H,6.2,y,'beton',kork=False)
                if f<2: [W.box('tugla',a,y,-.02,b,y+H-.3,.2,(1,1,1),coll=True) for a,b in((.6,8.3),(17.1,24.7))]
        [W.tube('duz',(x+a,kat*H,z+b),(x+a,kat*H+1.2,z+b),.012,3,(.35,.18,.1)) for x in(.3,8.6,16.8,25,33.3) for z in(.3,8.8,17.2,25.4) for a,b in((-.2,-.2),(.2,.2),(-.2,.2))]; nokta(f'insaat_{kat}',w/2,d/2,2*H); p=[W.W(q)for q in((0,0,0),(w,0,0),(w,0,d),(0,0,d))]; MAP.append(('bina',[(q[0],q[2]) for q in p])); W.pop()
    # vinç
    for a,b in((-1,-1),(1,-1),(1,1),(-1,1)): W.tube('demir',(-6+a,0,14+b),(-6+a,32,14+b),.09,4,(.95,.7,.08))
    for y in range(0,32,2): [W.tube('demir',(-6+a,y,14+b),(-6+c,y+2,14+e),.05,3,(.95,.7,.08)) for a,b,c,e in((-1,-1,1,-1),(1,-1,1,1),(1,1,-1,1),(-1,1,-1,-1))]
    W.col(-7.1,0,12.9,-4.9,30,15.1); [W.tube('demir',(-24,32+q,14+s),(34,32+q,14+s),.08,4,(.95,.7,.08)) for q,s in((0,-.8),(0,.8),(1.4,0))]; W.box('beton',-24,30.6,13,-20,32.4,15,(.7,.7,.7)); W.tube('duz',(24,32,14),(24,14,14),.03,3,(.1,.1,.1)); W.box('demir',-7.2,30,15,-5,32,16.8,(.95,.7,.08))
    for i in range(14): kutu(r.uniform(-55,55),r.uniform(0,50),1.,r.random(),r.choice([1,2])) 
    for i in range(6): W.push(-50+i*18,30,r.random()); W.box('tugla',0,0,0,1.6,1.1,1.,coll=True); W.pop()
    [cit(*a,2.2) for a in((-62,62,-6,62),(6,62,62,62),(-62,-62,-62,62),(62,-62,62,62),(-62,-62,62,-62))]; tabela(16,-14,-7,2.3,62.2) if False else None; nokta('insaat',0,46); alan('Toros İnşaat Şantiyesi',-62,-62,62,62); direk(0,50); direk(-40,8); W.pop()
# ---- (2,4) oto galeri + yıkama + garaj
def b_oto(cx,cz):
    blok_taban(cx,cz,'asfalt',(1.15,1.12,1.08)); W.push(cx,cz)
    W.push(-58,-58); w,d,H=30.,16.,4.4; kabuk(0,0,w,d,0,H,{'n':[(1,9,.1,3.4,'p'),(10,14.5,0,3.4,'k'),(15.5,29,.1,3.4,'p')],'e':[(1,14,.1,3.4,'p')]},{'*':'siva'},{'*':(.2,.22,.25)},ic='badana',icol=(.9,.9,.9)); doseme(.02,.02,w-.02,d-.02,.03,'karo',(1.2,1.2,1.2),coll=False); doseme(.02,.02,w-.02,d-.02,H,'beton',tav=(.95,.95,.95)); cati(0,0,w,d,H,(.2,.22,.25),filiz=False,esyali=False); tabela(29,9,21,H-.85+.1,-.14,h=1.); [isik(x,4,8,1.3,9) for x in(6,16,25)]; [J['park'].append([*wp(x,.05,9),2.7,'satilik']) for x in(4,8.5,18.5,23,27)]; nokta('galeri_ic',13,5); nokta('galeri_on',13,-3); nokta('galeri_satici',12.,12,yaw=math.pi); ic('Kardeşler Oto Galeri',0,0,w,d,0,H); p=[W.W(q)for q in((0,0,0),(w,0,0),(w,0,d),(0,0,d))]; MAP.append(('ozel',[(q[0],q[2]) for q in p])); alan('Kardeşler Oto Galeri',-2,-3,w,d); W.pop()
    W.push(-10,-52); 
    for i in range(3): W.push(i*7,0); kabuk(0,0,6.9,9,0,3.8,{'n':[(.5,6.4,0,3.1,'b')],'s':[(.5,6.4,0,3.1,'b')]},{'*':'siva'},{'*':(.55,.8,.9)},ic='karo',icol=(1.1,1.1,1.1)); doseme(.02,.02,6.88,8.98,3.8,'beton',tav=(.9,.9,.9)); isik(3.4,3.4,4.5,1.2,7); W.cyl('demir',.6,0,1,1.,.25,n=8,col=(.7,.15,.1)); W.pop()
    tabela(5,4,17,3.82,-.05,h=1.2); nokta('yikama',10,4.5); nokta('yikama_on',10,-4); alan('Pırıl Oto Yıkama',-1,-4,21,10); p=[W.W(q)for q in((0,0,0),(20.7,0,0),(20.7,0,9),(0,0,9))]; MAP.append(('ozel',[(q[0],q[2]) for q in p])); W.pop()
    # garajlar
    W.push(20,-56); 
    for i in range(5): W.push(i*8,0); kabuk(0,0,7.9,10,0,3.6,{'n':[(.7,7.2,0,3.,'b')]},{'*':'tugla','n':'siva'},{'*':(1,1,1),'n':(.8,.78,.7)},ic='badana',icol=(.75,.74,.7)); doseme(.02,.02,7.88,9.98,3.6,'beton',tav=(.7,.7,.68)); isik(4,3.2,5,1.,7); nokta(f'garaj{i}',4,5); nokta(f'garaj{i}_on',4,-4); W.pop()
    alan('Garajlar',0,-4,40,10); p=[W.W(q)for q in((0,0,0),(40,0,0),(40,0,10),(0,0,10))]; MAP.append(('bina',[(q[0],q[2]) for q in p])); W.pop()
    otopark(-56,-22,56,-4,.35); W.push(-60,12); [ (W.push(i*32,0),ada(0,0,27,27*1.7,9.5,(2,4),.4),W.pop()) for i in range(4)]; W.pop(); [direk(x,-28) for x in(-30,10,40)]; [direk(x,4) for x in(-30,0,34)]; nokta('oto_meydan',0,-30); W.pop()
# ---- NEHİR
def b_nehir(cz,j):
    cx=280; x0,x1=210+YH+8,350-YH-4; z0,z1=cz-70+YH,cz+70-YH; W.push(0,0)
    zemin('kilittas',210+YH,z0,x0,z1,.14); W.box('beton',210+YH,0,z0,210+YH+.02,.14,z1,(.85,.85,.82),'x'); zemin('kaldirim',x1,z0,350-YH,z1,.14)
    W.quad('beton',(x0,-4,z1),(x0,-4,z0),(x0,.14,z0),(x0,.14,z1),(.7,.68,.62)) if False else None
    W.quad('beton',(x0+3,-4,z1),(x0+3,-4,z0),(x0,.14,z0),(x0,.14,z1),(.75,.72,.66)); W.quad('beton',(x1-3,-4,z0),(x1-3,-4,z1),(x1,.14,z1),(x1,.14,z0),(.75,.72,.66)); W.quad('toprak',(x0+3,-4,z1),(x1-3,-4,z1),(x1-3,-4,z0),(x0+3,-4,z0),(.4,.45,.4))
    for i in range(0,int(z1-z0),14):
        z=z0+7+i; i%28==0 and direk(210+YH+.8,z,-math.pi/2); agac(210+YH+2.5,z+5,'palmiye',1.1); 
        if i%28: esya('bank',x0-1.2,z,-math.pi/2); otur(x0-1.2,z,-math.pi/2,.45,'bank')
    for x in(x0-.15,x1+.15): W.box('demir',x-.03,1.05,z0,x+.03,1.1,z1,(.2,.3,.35)); W.box('demir',x-.02,.6,z0,x+.02,.64,z1,(.2,.3,.35)); [W.box('demir',x-.03,.14,z,x+.03,1.05,z+.06,(.2,.3,.35),'xXzZ') for z in np.arange(z0,z1,2.)]; W.col(x-.05,0,z0,x+.05,1.4,z1)
    MAP.append(('su',[(x0,z0),(x1,z0),(x1,z1),(x0,z1)])); W.pop()
def kopru(z):
    x0,x1=210+YH,350-YH; W.box('beton',x0,-1.1,z-YH-1.6,x1,-.01,z+YH+1.6,(.8,.78,.74),'zZy'); 
    for s in(-1,1):
        a,b=sorted((z+s*YH,z+s*(YH+1.6))); W.box('kaldirim',x0,-.02,a,x1,.14,b,(1,1,1),'zZY',coll=True); e=z+s*(YH+1.5); W.box('demir',x0,1.05,e-.04,x1,1.12,e+.04,(.2,.3,.35)); W.box('demir',x0,.6,e-.03,x1,.65,e+.03,(.2,.3,.35)); [W.box('demir',x,.14,e-.03,x+.06,1.05,e+.03,(.2,.3,.35),'xXzZ') for x in np.arange(x0,x1,1.6)]; W.col(x0,0,e-.06,x1,1.5,e+.06)
        [direk(x,z+s*(YH+.8),0 if s>0 else math.pi) for x in(240,280,320)]
    for x in(245,280,315): W.box('beton',x-1.2,-4.2,z-YH-1,x+1.2,-1.1,z+YH+1,(.7,.68,.64),'xXzZ')
    J['kopru'].append([x0,z-YH-1.6,x1,z+YH+1.6]); MAP.append(('yol',[(x0,z-YH-1.6),(x1,z-YH-1.6),(x1,z+YH+1.6),(x0,z+YH+1.6)]))
PLAN={(0,0):b_cezaevi,(1,0):b_depo,(2,0):b_sanayi,(3,0):b_fabrika,(4,0):b_mezar,(0,1):lambda x,z:b_gece(x,z,(1,3),4,2,'rakip'),(1,1):lambda x,z:b_gece(x,z,(1,2)),(2,1):b_apt,(3,1):b_hastane,(0,2):b_apt,(1,2):b_ev,(2,2):b_meydan,(3,2):b_carsi,(0,3):b_villa,(1,3):b_saha,(2,3):lambda x,z:b_gece(x,z,(2,4)),(3,3):b_karakol,(0,4):b_insaat,(1,4):lambda x,z:b_gece(x,z,(1,3),4,2,'cakal'),(2,4):b_oto,(3,4):b_apt}
AD={(0,1):'Barbaros Mahallesi',(1,1):'Yukarı Hürriyet',(2,1):'Seyhan Apartmanları',(0,2):'Toros Blokları',(1,2):'Hürriyet Mahallesi',(3,2):'Çarşı',(2,3):'Aşağı Hürriyet',(1,4):'Karataş Yolu Mahallesi',(2,4):'Oto Çarşısı',(3,4):'Baraj Apartmanları',(4,1):'Seyhan Kıyısı',(4,2):'Seyhan Kıyısı',(4,3):'Seyhan Kıyısı',(4,4):'Seyhan Kıyısı'}
for (i,j),f in PLAN.items(): r.seed(1000+i*17+j*131); kaldirimlar(C[i],C[j]); f(C[i],C[j])
for (i,j),n in AD.items(): J['bolge'].append([n,C[i]-65,C[j]-65,C[i]+65,C[j]+65,'mahalle'])
for (i,j) in((0,1),(1,1),(2,1),(0,2),(2,3),(1,4),(3,4),(2,4),(3,2)): J['noktalar'][f'blok_{i}_{j}']=[C[i]+14 if (i,j) not in((3,2),(2,1),(0,2),(3,4)) else C[i],.1,C[j]+(2.5 if (i,j) not in((3,2),) else 0),0]
for j in range(1,5): b_nehir(C[j],j)
W.push(0,0); [kopru(z) for z in(-70,70,210)]; zemin('kaldirim',214.5,-65.5+0,214.6,-65.4,.0) if False else None
W.quad('beton',(214.5,-4,-65.5-9+.0),(345.5,-4,-65.5-9),(345.5,.0,-65.5-9),(214.5,.0,-65.5-9)) if False else None
# nehir uçları
for z,s in((-210+YH,1),(350-YH,-1)): 
    a=((222,-4,z),(342,-4,z),(342,0,z),(222,0,z)); W.quad('beton',*(a if s>0 else (a[1],a[0],a[3],a[2])),(.7,.68,.62))
J['nokta_su']=[222.5,-210,341.5,350,-2.6]
# demiryolu (kuzey)
zemin('toprak',-380,-378,380,-354.5,-.02,(1.,.95,.9))
for z in(-364,-369.5):
    for d in(-.75,.75): W.box('demir',-380,.12,z+d-.04,380,.26,z+d+.04,(.55,.42,.35),'xXzZY')
    W.lay='detay'; [W.box('beton',x,-.02,z-1.3,x+.28,.12,z+1.3,(.7,.68,.64),'xXzZY') for x in np.arange(-378,378,.95)]; W.lay='ana'
MAP.append(('ray',[(-380,-371),(380,-371),(380,-362.5),(-380,-362.5)])); nokta('tren',-140,-359); J['ray']=[-364,-369.5]
# sınır çeperi: arka plan binaları
r.seed(77); 
for yw,ln in((0,0),(math.pi/2,0),(-math.pi/2,0),(math.pi,0)):
    x=-372
    while x<372:
        w=r.uniform(14,24); f=r.randint(3,8); W.push(0,0,yw+math.pi); W.push(x,-(362 if yw!=math.pi else 384)*-1 if False else (362 if yw!=0 else 386)); W.pop();W.pop()
        # arka plan: yüzü merkeze dönük basit cephe
        W.push(0,0,yw); D=-(360 if yw!=0 else 384); col=r.choice(SIVA); H=f*2.9; n=max(3,int(w/3)); W.push(x+w,D,math.pi); 
        for q in range(f):
            duvar((0,q*2.9,0),(1,0,0),(0,0,-1),w-.5,2.9,[((i+.5)*(w-.5)/n-.7,(i+.5)*(w-.5)/n+.7,.9,2.2,'p') for i in range(n)],'siva',tuple(c*(.8 if q==0 else 1) for c in col))
        W.quad('siva',(0,0,0),(0,0,8),(0,H,8),(0,H,0),col); W.quad('siva',(w-.5,0,8),(w-.5,0,0),(w-.5,H,0),(w-.5,H,8),col); W.quad('beton',(0,H,8),(w-.5,H,8),(w-.5,H,0),(0,H,0)); r.random()<.6 and depo_su(w/2,H,4); W.pop(); W.pop(); x+=w
for a in((-361,-378,-359,-300),): pass
for a in((-357.5,-380,-356.5,380),(356.5,-380,357.5,380),(-380,356.5,380,357.5),(-380,-377,380,-376)):
    for q in range(12): 
        if a[2]-a[0]>5: x=a[0]+q*(a[2]-a[0])/12; W.col(x,-1,a[1],x+(a[2]-a[0])/12,12,a[3])
        else: z=a[1]+q*(a[3]-a[1])/12; W.col(a[0],-1,z,a[2],12,z+(a[3]-a[1])/12)
for z in(-1,): zemin('kaldirim',-356.5,-356.5,-354.5,356.5,.0); zemin('kaldirim',354.5,-356.5,356.5,356.5,.0); zemin('kaldirim',-354.5,354.5,354.5,356.5,.0)
W.pop()
# ganimet noktaları
for k,(n,p) in enumerate(J['noktalar'].items()):
    if any(q in n for q in('Depo','Fabrika','insaat','fabrika','İtimat')): J['ganimet'].append([p[0]+2,p[1],p[2]+1])
# ------------------------------------------------ DIŞA AKTAR
for f in glob.glob(O+'parca/*.glb'): os.remove(f)
keys=sorted({k for k,_,_ in W.d}|set(W.c)); tot=0; meta={}
for k in keys:
    c0=np.array([k[0]*CH,0,k[1]*CH]); g=Glb(); mi={}; ns=[]; tri=0
    for lay in('ana','detay'):
        ps=[]
        for m in MATS:
            D=W.d.get((k,lay,m))
            if not D or not D[4]: continue
            if m not in mi: mi[m]=g.mat(m)
            P=np.array(D[0])-c0; n=D[4]; ix=(np.arange(n)[:,None]*4+np.array([0,1,2,0,2,3])).reshape(-1,3)
            a,b,c=P[ix[:,0]],P[ix[:,1]],P[ix[:,2]]; ar=np.linalg.norm(np.cross(b-a,c-a),axis=1); ix=ix[ar>1e-7]; tri+=len(ix); ps.append(g.kaynak(P,D[1],D[2] if m not in('duz','plastik','isik','cizgi') else None,ix,mi[m],color=np.clip(np.array(D[3]),0,1.3)/1.3 if m not in('cam',) else np.array(D[3])))
        if ps: ns.append(g.node(lay,mesh=g.mesh(lay,ps)))
    if W.c.get(k):
        V=np.array(W.c[k])-c0; mm=g.mat('carp'); ns.append(g.node('zemin-colonly',mesh=g.mesh('carp',[g.kaynak(V,None,None,np.arange(len(V)),mm)])))
    g.j['scenes'][0]['nodes']=ns; n=f'p_{k[0]}_{k[1]}'.replace('-','m'); g.save(O+f'parca/{n}.glb'); meta[f'{k[0]},{k[1]}']=n; tot+=tri
J['parcalar']=meta; J['parca_boy']=CH
# yaya yolu: kaldırım köşeleri + araç yolları
J['yaya_bloklar']=[[C[i],C[j]] for i in range(5) for j in range(5) if i<4 or j==0]; J['RX']=RX; J['RZ']=RZ
json.dump(J,open(O+'dunya.json','w'),ensure_ascii=False,separators=(',',':'))
print('parça',len(keys),'üçgen',tot,'kapı',len(J['kapilar']),'eşya',len(J['esyalar']),'park',len(J['park']),'lamba',len(J['lambalar']),'oturma',len(J['oturma']),'MB',sum(os.path.getsize(f) for f in glob.glob(O+'parca/*.glb'))/1e6)
from PIL import Image,ImageDraw
SZ=2048;K=SZ/760.; im=Image.new('RGB',(SZ,SZ),(38,42,44)); d=ImageDraw.Draw(im); q=lambda P:[((x+380)*K,(z+380)*K) for x,z in P]
for t,P in MAP: t=='zemin' and d.polygon(q(P),fill=(52,56,56))
for i in range(5):
    for j in range(5):
        if (i,j) in((1,3),(4,0)): d.rectangle([*q([(C[i]-HB,C[j]-HB)])[0],*q([(C[i]+HB,C[j]+HB)])[0]],fill=(44,64,44))
for tur,c in(('su',(36,66,92)),('ray',(70,58,50)),('yol',(96,100,104)),('bina',(74,80,84)),('ozel',(176,128,54))):
    for t,P in MAP:
        if t==tur: d.polygon(q(P),fill=c,outline=(28,30,32) if tur in('bina','ozel') else None)
im.save(O+'harita.png',optimize=True)
