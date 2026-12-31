"""Silah modelleri (genel tipler, marka yok). Namlu +Z, kabza orijinde (el), üst +Y."""
import arac_uret as A,os,math,json,numpy as np
A.O=os.path.join(os.path.dirname(os.path.abspath(__file__)),'../oyun/varliklar/silah/'); os.makedirs(A.O,exist_ok=True)
A.MT.update({'Metal':((.045,.047,.05,1),.38,.75),'Polimer':((.03,.03,.032,1),.6,0),'Ahsap':((.23,.10,.04,1),.42,0),'Nikel':((.62,.62,.64,1),.25,.95),'Yesil':((.12,.15,.07,1),.55,.1),'Pirinc':((.7,.5,.18,1),.3,.9),'Mercek':((.05,.12,.3,1),.05,.4),'Kan':((.7,.03,.03,1),.4,0),'Bez':((.85,.82,.75,1),.9,0),'Kahve':((.25,.13,.05,1),.4,0)})
U={}
def yeni(): return A.B()
def boru(s,z0,z1,y,r,m='Metal',x=0,node='Govde',n=12): s.lathe(node,m,(x,y,0),[(z0,.0),(z0,r),(z1,r),(z1,r*.55),(z1-.02,r*.5)],n,'z')
def kabza(s,m='Polimer',y=-.04,z=-.01,h=.11,a=.28,w=.032,d=.05): s.rbox('Govde',m,(0,y,z),(w,h,d),.013,3,a)
def tetik(s,z=.045,y=.0): s.tube('Govde','Metal',[(0,y+.005,z-.022),(0,y-.026,z-.018),(0,y-.03,z+.012),(0,y+.004,z+.02)],.0025,6); s.tube('Govde','Metal',[(0,y+.005,z),(0,y-.02,z+.002)],.003,6)
def kaydet(s,ad,namlu,sol,**k): s.save(ad,k.pop('piv',{})); U[ad]=dict(namlu=namlu,sol=sol,**k)
def tabanca(ad,m,L=.19,uz=0,kb='Polimer'):
    s=yeni(); s.rbox('Govde',m,(0,.030,.045),(.026,.022,L*.92),.005,2); s.rbox('Surgu',m,(0,.052,.045),(.027,.028,L),.006,2); boru(s,L/2+.04,L/2+.05+uz,.053,.0075); [s.box('Surgu','Siyah',(0,.052,-.028+i*.007),(.0285,.02,.003)) for i in range(5)]; s.box('Surgu','Siyah',(0,.069,L/2+.035),(.003,.006,.006)); s.box('Surgu','Siyah',(0,.069,-L/2+.052),(.014,.006,.006)); kabza(s,kb); tetik(s); s.rbox('Sarjor','Metal',(0,-.10,-.030),(.026,.012,.046),.004,2,.28); s.box('Govde','Metal',(0,.055,-.052),(.008,.016,.01))
    kaydet(s,ad,[0,.053,L/2+.055+uz],[0,-.045,.0])
tabanca('tabanca_9mm','Metal'); tabanca('tabanca_nikel','Nikel',.205,0,'Ahsap'); tabanca('tabanca_45','Metal',.215,.0,'Kahve')
# altıpatlar
s=yeni(); s.rbox('Govde','Nikel',(0,.035,.03),(.022,.05,.09),.008,3); s.lathe('Surgu','Nikel',(0,.045,0),[(.005,0),(.005,.021),(.048,.021),(.048,0)],12,'z'); boru(s,.05,.19,.056,.009,'Nikel'); s.box('Govde','Nikel',(0,.04,.115),(.012,.012,.12)); kabza(s,'Ahsap',-.03,-.02,.1,.35); tetik(s,.035); s.box('Govde','Nikel',(0,.072,-.025),(.007,.025,.01)); kaydet(s,'altipatlar',[0,.056,.19],[0,-.04,0])
def tufek(ad,ah,kisa=0,krm=0,dur=1,durbun=0):
    s=yeni(); m='Ahsap' if ah else 'Polimer'
    s.rbox('Govde','Metal',(0,.045,.08),(.036,.06,.27),.007,2); s.rbox('Govde','Metal',(0,.083,.06),(.03,.025,.22),.011,3); s.rbox('Govde',m,(0,.052,.31-kisa*.03),(.042,.05,.19-kisa*.05),.016,4); boru(s,.40-kisa*.08,.62-kisa*.16,.055,.0085); boru(s,.62-kisa*.16,.66-kisa*.16,.055,.0125); boru(s,.24,.46-kisa*.08,.083,.0085); s.box('Govde','Metal',(0,.085,.57-kisa*.16),(.006,.05,.012)); s.box('Govde','Metal',(0,.098,.185),(.012,.012,.03)); s.box('Surgu','Metal',(-.026,.078,.10),(.022,.01,.012)); kabza(s,m,-.035,-.015); tetik(s,.055,.012)
    p=[(0,.03,-.05),(0,.012,-.30)] 
    if dur: s.grid('Govde',m,np.array([[ (math.cos(a)*.018,y+math.sin(a)*h,z) for a in np.linspace(0,2*np.pi,13)] for z,y,h in((-.05,.045,.022),(-.12,.035,.022),(-.24,.012,.045),(-.31,.0,.058))])); s.rbox('Govde','Siyah',(0,.0,-.313),(.038,.122,.014),.006,2)
    else: s.tube('Govde','Metal',[(0,.045,-.05),(0,.04,-.27)],.009); s.tube('Govde','Metal',[(0,.045,-.27),(0,-.05,-.29)],.012)
    pts=np.linspace(0,1,8); G=[]; 
    for t in pts: y=.02-.19*t; z=.118+.075*t**1.8; G.append([(x*.013,y,z+q*.029) for x,q in((-1,-1),(1,-1),(1,1),(-1,1),(-1,-1))])
    s.grid('Sarjor','Metal' if not krm else 'Polimer',np.array(G)); s.box('Sarjor','Metal',(0,-.172,.193),(.03,.008,.062))
    if durbun: durb(s,.125)
    kaydet(s,ad,[0,.055,.67-kisa*.16],[0,.03,.30-kisa*.03])
def durb(s,y,z=.06,L=.26): 
    s.lathe('Durbun','Metal',(0,y,z),[(-L/2,0),(-L/2,.019),(-L/2+.05,.019),(-L/2+.07,.013),(L/2-.09,.013),(L/2-.06,.024),(L/2,.024),(L/2,0)],16,'z'); s.lathe('Durbun','Mercek',(0,y,z),[(L/2+.001,0),(L/2+.001,.021)],16,'z'); s.lathe('Durbun','Mercek',(0,y,z),[(-L/2-.001,0),(-L/2-.001,.016)],16,'z'); [s.box('Durbun','Metal',(0,y-.02,z+o),(.012,.03,.018)) for o in(-.05,.04)]; s.tube('Durbun','Metal',[(0,y,z),(0,y+.026,z)],.008)
tufek('tufek_762',1); tufek('tufek_kisa',0,1,1,0)
def m4(ad,uz=0,durbun=0):
    s=yeni(); s.rbox('Govde','Metal',(0,.055,.06),(.036,.055,.2),.007,2); s.rbox('Govde','Metal',(0,.09,.055),(.032,.03,.21),.009,3); s.rbox('Govde','Polimer',(0,.08,.27+uz/2),(.046,.052,.22+uz),.016,4); [s.box('Govde','Metal',(0,.108,-.03+i*.014),(.02,.008,.008)) for i in range(28)]; boru(s,.38+uz,.52+uz*1.4,.082,.0085); boru(s,.52+uz*1.4,.56+uz*1.4,.082,.012); kabza(s,'Polimer',-.028,-.02); tetik(s,.05,.022); s.lathe('Govde','Metal',(0,.08,0),[(-.05,.0),(-.05,.013),(-.23,.013)],10,'z'); s.rbox('Govde','Polimer',(0,.05,-.24),(.034,.10,.13),.012,3); s.rbox('Govde','Siyah',(0,.04,-.308),(.034,.13,.012),.005,2); s.rbox('Sarjor','Metal',(0,-.055,.115),(.024,.17,.058),.006,2,-.16); s.box('Surgu','Metal',(.02,.09,.02),(.006,.012,.05))
    if durbun: durb(s,.145,.04,.3 if uz else .14)
    else: s.box('Govde','Metal',(0,.125,.355),(.005,.03,.008)); s.box('Govde','Metal',(0,.122,-.02),(.018,.024,.012))
    kaydet(s,ad,[0,.082,.57+uz*1.4],[0,.05,.26])
m4('tufek_556')
# hafif makineli
s=yeni(); s.rbox('Govde','Polimer',(0,.045,.06),(.04,.06,.25),.012,3); s.rbox('Surgu','Metal',(0,.08,.05),(.034,.022,.22),.008,3); boru(s,.18,.27,.055,.009); kabza(s,'Polimer',-.04,.0,.12,.12); tetik(s,.055,.012); s.rbox('Sarjor','Metal',(0,-.14,-.012),(.022,.12,.036),.005,2,.12); s.tube('Govde','Metal',[(0,.05,-.06),(0,.05,-.22),(0,-.03,-.235)],.008); s.rbox('Govde','Polimer',(0,-.02,.16),(.03,.08,.03),.01,3); s.box('Surgu','Metal',(0,.098,.14),(.004,.014,.006)); kaydet(s,'makineli',[0,.055,.28],[0,-.015,.16])
s=yeni(); s.lathe('Govde','Metal',(0,.06,0),[(-.16,0),(-.16,.022),(.20,.022),(.20,.012),(.30,.012),(.30,0)],14,'z'); s.rbox('Govde','Metal',(0,.03,.03),(.034,.04,.16),.008,2); kabza(s,'Ahsap',-.03,-.01,.1,.2); tetik(s,.045,.01); s.rbox('Sarjor','Metal',(0,-.055,.12),(.022,.2,.034),.005,2); s.tube('Govde','Metal',[(0,.05,-.16),(0,.04,-.33),(0,-.04,-.34)],.008); kaydet(s,'makineli_eski',[0,.06,.31],[0,-.02,.12])
# pompalı / çifte
s=yeni(); s.rbox('Govde','Metal',(0,.05,.05),(.036,.062,.21),.012,3); boru(s,.14,.62,.066,.0115); boru(s,.14,.52,.038,.0125); s.rbox('Surgu','Ahsap',(0,.04,.32),(.046,.046,.17),.018,4); s.grid('Govde','Ahsap',np.array([[ (math.cos(a)*w,y+math.sin(a)*h,z) for a in np.linspace(0,2*np.pi,13)] for z,y,h,w in((-.045,.045,.026,.016),(-.10,.02,.024,.017),(-.20,.005,.04,.018),(-.34,-.01,.062,.018))])); s.rbox('Govde','Siyah',(0,-.01,-.343),(.038,.13,.014),.006,2); tetik(s,.045,.018); s.lathe('Govde','Pirinc',(0,.082,.61),[(0,0),(0,.004),(.004,.004)],8,'z'); kaydet(s,'pompali',[0,.066,.63],[0,.03,.32],kabza='tufek')
s=yeni(); s.rbox('Govde','Nikel',(0,.05,.04),(.042,.055,.12),.012,3); [boru(s,.09,.66,.062,.0115,'Metal',x) for x in(-.0125,.0125)]; s.rbox('Govde','Ahsap',(0,.042,.22),(.046,.034,.22),.014,4); s.grid('Govde','Ahsap',np.array([[ (math.cos(a)*w,y+math.sin(a)*h,z) for a in np.linspace(0,2*np.pi,13)] for z,y,h,w in((-.015,.048,.026,.018),(-.08,.022,.022,.016),(-.18,.008,.038,.018),(-.32,-.008,.062,.018))])); tetik(s,.035,.018); kaydet(s,'cifte',[0,.062,.67],[0,.025,.24],kabza='tufek')
# keskin nişancı
s=yeni(); s.rbox('Govde','Ahsap',(0,.035,.15),(.046,.05,.50),.018,4); s.lathe('Govde','Metal',(0,.068,0),[(-.05,0),(-.05,.017),(.20,.017),(.24,.012),(.86,.0095),(.86,0)],14,'z'); s.grid('Govde','Ahsap',np.array([[ (math.cos(a)*w,y+math.sin(a)*h,z) for a in np.linspace(0,2*np.pi,13)] for z,y,h,w in((-.08,.035,.026,.019),(-.12,.0,.034,.018),(-.19,.012,.046,.02),(-.36,-.005,.066,.02))])); s.rbox('Govde','Siyah',(0,-.005,-.363),(.04,.138,.014),.006,2); tetik(s,.045,.012); s.rbox('Sarjor','Metal',(0,.0,.13),(.024,.06,.07),.005,2); s.tube('Surgu','Nikel',[(0,.068,-.03),(-.045,.052,-.035)],.006); durb(s,.125,.07,.34); boru(s,.86,.93,.068,.014); [s.tube('Govde','Metal',[(0,.03,.38),(sx*.035,-.03,.56)],.006) for sx in(1,-1)]; kaydet(s,'keskin',[0,.068,.94],[0,.02,.28],kabza='tufek')
m4('keskin_yari',.16,1)
# yakın dövüş
s=yeni(); s.rbox('Govde','Ahsap',(0,0,0),(.022,.032,.12),.01,3); G=np.array([[(x*w,y0+.016*q,z) for x,q in((0,-1),(1,0),(0,1),(-1,0),(0,-1))] for z,w,y0 in((.065,.002,0),(.16,.002,.002),(.20,.0015,.006),(.235,.0002,.014))]); s.grid('Govde','Nikel',G); s.box('Govde','Metal',(0,0,.062),(.026,.045,.006)); kaydet(s,'bicak',[0,0,.23],None)
s=yeni(); s.lathe('Govde','Ahsap',(0,0,0),[(-.12,0),(-.12,.019),(-.10,.013),(.15,.015),(.40,.028),(.66,.033),(.70,.026),(.71,0)],16,'z'); s.lathe('Govde','Siyah',(0,0,0),[(-.1,.0145),(.12,.016)],14,'z'); kaydet(s,'sopa',[0,0,.65],[0,0,-.08])
s=yeni(); s.tube('Govde','Nikel',[(0,0,-.10),(0,0,.42),(0,.03,.47)],.011,10); s.lathe('Govde','Nikel',(0,.0,.0),[(.42,0),(.42,.022),(.46,.022),(.46,0)],8,'z'); kaydet(s,'demir',[0,0,.45],None)
# atılanlar
s=yeni(); s.lathe('Govde','Yesil',(0,0,0),[(-.045,0),(-.043,.016),(-.02,.029),(.012,.029),(.034,.018),(.038,.0)],16,'y'); s.lathe('Govde','Metal',(0,0,0),[(.034,.012),(.058,.012),(.06,0)],10,'y'); s.tube('Govde','Metal',[(0,.055,.0),(.014,.055,.02),(.032,.0,.022)],.003); s.tube('Pim','Nikel',[(-.012,.05,0),(-.028,.05,.008),(-.034,.045,0),(-.028,.05,-.008),(-.012,.05,0)],.0016,6); kaydet(s,'el_bombasi',[0,0,0],None)
s=yeni(); s.lathe('Govde','Metal',(0,0,0),[(-.07,0),(-.07,.028),(.05,.028),(.055,.02),(.06,0)],16,'y'); s.lathe('Govde','Beyaz',(0,0,0),[(.0,.0285),(.02,.0285)],16,'y'); s.tube('Govde','Nikel',[(0,.062,0),(.02,.06,.01),(.034,.0,.012)],.003); kaydet(s,'sis',[0,0,0],None)
# eşya
s=yeni(); s.rbox('Govde','Siyah',(0,0,0),(.075,.155,.009),.008,4); s.box('Ekran','Far',(0,0,-.0048),(.068,.145,.0008)); kaydet(s,'telefon',[0,0,0],None)
s=yeni(); s.lathe('Govde','Mercek',(0,0,0),[(0,.0),(0,.02),(.03,.017),(.05,.023),(.052,.022),(.04,.017),(.04,0)],16,'y'); s.lathe('Govde','Kahve',(0,0,0),[(.003,.0),(.003,.0185),(.03,.0155),(.044,.0188),(.044,0)],16,'y'); s.lathe('Govde','Beyaz',(0,-.004,0),[(0,0),(0,.03),(.008,.045),(.009,.044),(.003,.03),(.003,0)],20,'y'); kaydet(s,'cay',[0,0,0],None)
s=yeni(); s.rbox('Govde','Beyaz',(0,.09,0),(.30,.18,.11),.02,3); s.box('Govde','Kan',(0,.09,.056),(.09,.028,.004)); s.box('Govde','Kan',(0,.09,.056),(.028,.09,.004)); s.tube('Govde','Siyah',[(-.05,.18,0),(-.04,.21,0),(.04,.21,0),(.05,.18,0)],.007); kaydet(s,'ilkyardim',[0,0,0],None)
s=yeni(); s.lathe('Govde','Bez',(0,.03,0),[(-.03,0),(-.03,.035),(.03,.035),(.03,.012)],16,'y'); kaydet(s,'bandaj',[0,0,0],None)
s=yeni(); s.rbox('Govde','Yesil',(0,.05,0),(.16,.10,.09),.008,2); s.box('Govde','Pirinc',(0,.102,0),(.10,.004,.05)); kaydet(s,'mermi',[0,0,0],None)
s=yeni(); s.rbox('Govde','Polimer',(0,.02,.0),(.34,.46,.13),.06,5); s.rbox('Govde','Polimer',(0,-.05,-.08),(.24,.22,.08),.03,4); [s.tube('Govde','Siyah',[(x,.22,.05),(x,.24,.12),(x,.05,.17),(x,-.16,.06)],.018) for x in(-.1,.1)]; kaydet(s,'canta',[0,0,0],None)
s=yeni(); [s.rbox('Govde','Siyah',(0,.0,z),(.36,.46,.05),.03,4) for z in(-.13,.13)]; [s.box('Govde','Polimer',(0,-.1+i*.08,.158),(.3,.02,.008)) for i in range(4)]; [s.rbox('Govde','Siyah',(x,.21,0),(.07,.05,.26),.02,2) for x in(-.12,.12)]; [s.rbox('Govde','Siyah',(x,-.1,0),(.03,.16,.26),.01,2) for x in(-.18,.18)]; kaydet(s,'yelek',[0,0,0],None)
s=yeni(); a=np.linspace(0,2*np.pi,21); G=np.array([[(.125*math.sin(v)*math.cos(q),.135*math.cos(v),.145*math.sin(v)*math.sin(q)) for q in a] for v in np.linspace(.02,1.75,10)]); s.grid('Govde','Polimer',G,True); kaydet(s,'kask',[0,0,0],None)
s=yeni(); s.rbox('Govde','Siyah',(0,0,0),(.04,.03,.09),.01,2); boru(s,-.07,.07,0,.018); kaydet(s,'susturucu',[0,0,.07],None)
json.dump(U,open(A.O+'silahlar.json','w'),indent=0)
