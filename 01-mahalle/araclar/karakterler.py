"""Özgün oyuncu kadrosu. Hiçbiri gerçek bir kişiye benzetilmemiştir; yüzler tohumla/elle üretilir."""
import random,json,os
SIY,KOY,GRI=(.035,.03,.028),(.07,.045,.03),(.42,.41,.40)
Kr=lambda *a:tuple(a)
AY=[('shoes01','hepsi',None),('shoes02','hepsi',None),('shoes03','hepsi',None),('shoes04','hepsi',None),('shoes05','hepsi',None),('shoes06','hepsi',None)]
KOT=(.10,.13,.20);KOTK=(.045,.05,.07);SIYAH=(.035,.035,.04);BEJ=(.42,.36,.27);LAC=(.05,.07,.14);HAKI=(.17,.19,.11);BEY=(.78,.77,.74)
def yuz(s,g=1.,kad=False):
    r=random.Random(s*77+5); d={}
    for n,a in dict([('nose/nose-hump-incr',.45),('nose/nose-scale-horiz-incr',.4),('nose/nose-scale-vert-incr',.35),('nose/nose-point-width-incr',.4),('nose/nose-width2-incr',.4),('nose/nose-volume-incr',.35),('nose/nose-septumangle-incr',.4),('mouth/mouth-scale-horiz-incr',.35),('mouth/mouth-upperlip-volume-incr',.4),('mouth/mouth-lowerlip-volume-incr',.4),('chin/chin-width-incr',.45),('chin/chin-height-incr',.35),('chin/chin-prominent-incr',.4),('head/head-fat-incr',.35),('head/head-scale-horiz-incr',.3),('head/head-scale-vert-incr',.3),('forehead/forehead-scale-vert-incr',.3),('eyes/eye-scale-incr',.35),('eyes/eye-corner2-up',.4),('eyes/eye-height2-incr',.3),('cheek/cheek-bones-incr',.5),('cheek/cheek-volume-incr',.35),('ears/ear-scale-incr',.4),('ears/ear-wing-incr',.4)]).items(): d[n]=round(max(-1,min(1,r.gauss(0,a)))*g*(.7 if kad else 1),3)
    d[r.choice(['head/head-square','head/head-oval','head/head-rectangular','head/head-round','head/head-diamond','head/head-triangular'])]=round(r.uniform(.2,.6)*(.6 if kad else 1),2)
    if not kad: d['nose/nose-hump-incr']=abs(d['nose/nose-hump-incr'])
    return d
def giy(ust,ayak,ustR=None,altR=None,**k):
    d={}
    if ustR: d['ust']=ustR
    if altR: d['alt']=altR
    d.update(k); return [(ust,'hepsi',d or None),AY[ayak]]
G='male_casualsuit0'
K={};B={}
def ekle(id,s,bilgi,**k):
    k.setdefault('yuz',{}); y=yuz(s,1.,k.get('kadin',False)); y.update(k['yuz']); k['yuz']=y; K[id]=k; b=dict(zip(('ad','lakap','yas','gorev','kisilik','gecmis'),bilgi[:6])); b.update(bilgi[6]); B[id]=b
def varyant(id,no,**k): d=dict(K[id]);d.update(k);K[f'{id}_{no}']=d;B[id].setdefault('kiyafetler',[id]).append(f'{id}_{no}')
def b(**k): return k
# ---------------- ANA EKİP
ekle('baran',1,('Baran Karahan','Baran',26,'Oyuncu karakteri','Sabırlı, az konuşur, lafının arkasında durur.','Babasını küçük yaşta kaybetti; iki yıl gurbette çalışıp mahalleye döndü. Annesi Meryem ile Hürriyet Mahallesi’nde oturur.',b(yetenek=['Liderlik','Nişancılık','Sürüş'],ses=['fettah',.94,1.0],iliski={'tayfun':'Çocukluk arkadaşı','meryem':'Annesi','elif':'Kız kardeşi','cevdet':'Hasım'})),
 yas=27,kas=.68,kilo=.42,boy=.62,oran=.75,kiyafet=giy(G+'5',2,(.05,.045,.045),KOTK,rough=.42),sac='short02',sac_renk=SIY,sakal=.62,biyik=.62,golge=.5,kas_tip='006',ton=(.93,.85,.78),yuz={'nose/nose-hump-incr':.3,'chin/chin-prominent-incr':.3,'head/head-rectangular':.4,'eyes/eye-scale-incr':-.1,'cheek/cheek-bones-incr':.35,'nose/nose-scale-horiz-incr':-.1,'ears/ear-wing-incr':-.2,'head/head-fat-incr':-.2})
varyant('baran',2,kiyafet=giy(G+'1',2,(.72,.72,.74),KOT)); varyant('baran',3,kiyafet=giy('male_elegantsuit01',0,SIYAH,SIYAH)); varyant('baran',4,kiyafet=giy(G+'2',3,(.09,.10,.12),(.13,.13,.14),duz=True))
ekle('tayfun',2,('Tayfun Yıldırım','Tayfun',27,'Ekibin şoförü','Neşeli, lafını esirgemez, arabaya canı gibi bakar.','Baran’la aynı sokakta büyüdü. Sanayide Nuri Usta’nın yanında yetişti, direksiyonda ondan iyisi yok.',b(yetenek=['Usta sürücü','Tamir'],ses=['fahrettin',1.04,1.06],iliski={'baran':'Kardeş gibi','nuri':'Ustası','kerem':'Takılır durur'})),
 yas=27,kas=.55,kilo=.5,boy=.5,oran=.6,kiyafet=giy(G+'3',3,None,KOT),sac='short01',sac_renk=KOY,sakal=.25,biyik=.3,golge=.4,kas_tip='002')
varyant('tayfun',2,kiyafet=giy(G+'5',1,(.13,.17,.12),KOTK)); varyant('tayfun',3,kiyafet=giy('male_worksuit01',4,None,None))
ekle('kerem',3,('Kerem Aslan','Deli Kerem',24,'Ön saf','Çabuk parlar, çabuk söner; ekibi için gözünü kırpmaz.','Üç kardeşin en küçüğü. Okulu yarım bıraktı, boks salonunda büyüdü. Öfkesi başına çok iş açtı.',b(yetenek=['Yakın dövüş','Dayanıklılık'],ses=['fettah',1.1,1.1],iliski={'baran':'Abisi sayar','cakal':'Eski kavgalı','haydar':'Antrenman arkadaşı'})),
 yas=24,kas=.78,kilo=.36,boy=.55,oran=.7,kiyafet=giy(G+'6',5,(.38,.04,.05),SIYAH,duz=True),sac='short04',sac_renk=SIY,sakal=.12,biyik=.12,golge=.55,kas_tip='008')
varyant('kerem',2,kiyafet=giy(G+'5',5,(.20,.05,.04),KOTK)); varyant('kerem',3,kiyafet=giy(G+'4',3,(.06,.06,.07),HAKI,duz=True))
ekle('haydar',4,('Haydar Demirci','Haydar Abi',34,'Ekibin ağır abisi','Sakin, babacan; kızarsa duvar yıkar.','Hamallıktan gelme. İki çocuk babası. Mahallede kimin başı sıkışsa kapısını ona çalar.',b(yetenek=['Güç','Ağır silah','Kapı kırma'],ses=['fettah',.84,.94],iliski={'baran':'Koruyup kollar','dursun':'Kayınpederi'})),
 yas=36,kas=.85,kilo=.82,boy=.85,oran=.5,kiyafet=giy(G+'2',4,(.10,.12,.10),SIYAH,duz=True),sac='short04',sac_renk=SIY,sakal=1.,biyik=1.,golge=.4,kas_tip='010',cilt='middleage_caucasian_male')
varyant('haydar',2,kiyafet=giy(G+'1',4,(.25,.12,.09),KOTK,desen='kare'))
ekle('volkan',5,('Volkan Sarı','Sessiz Volkan',30,'Keskin nişancı','Konuşmayı sevmez, konuşunca da doğruyu söyler.','Komando olarak askerliğini yaptı, döndüğünde nişanlısı gitmişti. O günden beri geceleri uyumaz.',b(yetenek=['Keskin nişancı','Sessiz hareket'],ses=['dfki',.92,.96],iliski={'baran':'Güvenir','poyraz':'Usta-çırak'})),
 yas=31,kas=.6,kilo=.35,boy=.7,oran=.7,kiyafet=giy(G+'5',1,HAKI,(.08,.08,.07)),sac='short02',sac_renk=(.10,.07,.045),sakal=.4,biyik=.4,golge=.45,goz='green',kas_tip='004')
varyant('volkan',2,kiyafet=giy(G+'2',1,SIYAH,HAKI,duz=True))
ekle('poyraz',6,('Poyraz Ateş','Çırak',19,'İlk yardımcı','Meraklı, saf, cesur olmaya çalışır.','Yetiştirme yurdunda büyüdü. Zeynep hemşireden ilk yardım öğrendi, ekibin en genci.',b(yetenek=['İlk yardım','Çeviklik'],ses=['fahrettin',1.16,1.1],iliski={'baran':'Örnek alır','zeynep':'Ablası sayar'})),
 yas=20,kas=.42,kilo=.35,boy=.42,oran=.6,kiyafet=giy(G+'4',5,(.72,.42,.06),KOT,duz=True),sac='culturalibre_hair_05',sac_renk=KOY,sakal=0,biyik=0,golge=.12,kas_tip='002')
varyant('poyraz',2,kiyafet=giy(G+'2',5,(.10,.18,.33),SIYAH,duz=True))
# ---------------- MAHALLELİ
ekle('dursun',7,('Dursun Kaya','Dursun Dayı',64,'Kahveci','Nüktedan, herkesin sırrını bilir, kimseye söylemez.','Kırk yıldır Dostlar Kahvehanesi’ni işletir. Baran’ın babasının en yakın arkadaşıydı.',b(yetenek=['Mahalle bilgisi'],ses=['dfki',.86,.92],iliski={'baran':'Babasının emaneti'})),
 yas=70,kas=.4,kilo=.62,boy=.4,oran=.4,kiyafet=giy(G+'1',0,(.55,.50,.40),(.14,.12,.10)),sac='short04',sac_renk=(.55,.54,.52),sakal=.15,biyik=1.,golge=.3,cilt='old_caucasian_male',kas_renk=(.35,.34,.33))
ekle('meryem',8,('Meryem Karahan','Meryem Ana',56,'Baran’ın annesi','Dertli ama dik duran bir ana.','Eşini genç yaşta kaybetti, iki çocuğunu evlere temizliğe giderek büyüttü.',b(yetenek=[],ses=['kadin',.94,.94],iliski={'baran':'Oğlu','elif':'Kızı'})),
 yas=62,kadin=True,kas=.4,kilo=.66,boy=.35,cilt='middleage_caucasian_female',kiyafet=giy('female_casualsuit01',1,(.28,.16,.24),(.10,.09,.12),duz=True),sac='ponytail01',sac_renk=(.30,.27,.25))
ekle('elif',9,('Elif Karahan','Elif',21,'Baran’ın kız kardeşi','Zeki, inatçı; ağabeyinin yolundan korkar.','Hukuk okuyor. Baran’ın bu hayattan çıkmasını istiyor.',b(yetenek=['Hukuk'],ses=['kadin',1.08,1.02],iliski={'baran':'Ağabeyi'})),
 yas=22,kadin=True,kas=.45,kilo=.4,boy=.5,cilt='young_caucasian_female',kiyafet=giy('female_casualsuit01',5,(.07,.34,.33),KOTK,duz=True),sac='long01',sac_renk=(.10,.06,.04))
ekle('zeynep',10,('Zeynep Aksoy','Zeynep Hemşire',28,'Hemşire','Merhametli, sözünü sakınmaz.','Devlet Hastanesi’nde acil hemşiresi. Baran’la yarım kalmış bir hikâyesi var.',b(yetenek=['Tedavi'],ses=['kadin',1.0,1.0],iliski={'baran':'Yarım kalan sevda','poyraz':'Kardeşi gibi'})),
 yas=28,kadin=True,kas=.5,kilo=.42,boy=.55,cilt='young_caucasian_female2',kiyafet=giy('female_casualsuit01',5,(.70,.80,.82),(.55,.68,.72),duz=True),sac='ponytail01',sac_renk=(.13,.075,.04))
ekle('riza',11,('Rıza Tekin','Komiser Rıza',48,'Komiser','Yorgun, dürüst, tecrübeli.','Yirmi beş yıllık polis. Baran’ın babasının dosyasını hâlâ kapatmadı.',b(yetenek=['Soruşturma'],ses=['dfki',.95,1.0],iliski={'baran':'Göz hapsinde tutar'})),
 yas=50,kas=.55,kilo=.6,boy=.6,kiyafet=giy('toigo_male_double-breasted_suit',0,(.22,.20,.17),(.16,.15,.14)),sac='short01',sac_renk=(.24,.22,.20),sakal=.1,biyik=.85,golge=.5,cilt='middleage_caucasian_male')
ekle('okan',12,('Okan Er','Polis Okan',29,'Devriye polisi','Kuralcı, hevesli.','Tayini yeni çıktı; mahalleyi tanımaya çalışıyor.',b(yetenek=['Silah'],ses=['fettah',1.02,1.04],iliski={})),
 yas=29,kas=.65,kilo=.45,boy=.62,kiyafet=giy('male_worksuit01',4,(.045,.06,.11),(.03,.035,.06)),sac='short04',sac_renk=SIY,golge=.4,kas_tip='005')
ekle('polis2',13,('Murat Sezer','Polis Murat',35,'Devriye polisi','Soğukkanlı.','On yıllık ekip arabası şoförü.',b(yetenek=['Sürüş'],ses=['fahrettin',.92,1.0],iliski={})),
 yas=36,kas=.6,kilo=.6,boy=.55,kiyafet=giy('male_worksuit01',4,(.045,.06,.11),(.03,.035,.06)),sac='short02',sac_renk=KOY,biyik=.8,golge=.4,cilt='middleage_caucasian_male')
ekle('memo',14,('Mehmet Usta','Memo Usta',52,'Kebapçı','Gür sesli, cömert.','Ocağın başında otuz yıl. Veresiye defterini hiç açmadı.',b(yetenek=['Yemek'],ses=['fettah',.88,1.02],iliski={'baran':'Severek besler'})),
 yas=54,kas=.6,kilo=.88,boy=.5,kiyafet=giy(G+'6',4,(.75,.75,.73),(.10,.10,.12),duz=True),sac='short04',sac_renk=(.2,.18,.17),biyik=1.,sakal=.1,golge=.4,cilt='middleage_caucasian_male')
ekle('selo',15,('Selahattin Berber','Berber Selo',38,'Berber','Durmadan konuşur, dedikodunun merkezidir.','Dükkânı dedesinden kaldı.',b(yetenek=['Dedikodu'],ses=['fahrettin',1.1,1.14],iliski={'dursun':'Komşu'})),
 yas=39,kas=.45,kilo=.5,boy=.45,kiyafet=giy(G+'1',0,(.45,.55,.66),SIYAH),sac='culturalibre_hair_02',sac_renk=SIY,biyik=.9,golge=.35)
ekle('huseyin',16,('Hüseyin Çelik','Bakkal Hüseyin',58,'Bakkal','Titiz, hesabını bilir, gönlü geniş.','Mahallenin ilk bakkalı.',b(yetenek=['Erzak'],ses=['dfki',.98,1.06],iliski={'dursun':'Tavla rakibi'})),
 yas=62,kas=.35,kilo=.72,boy=.38,kiyafet=giy(G+'2',1,(.35,.24,.16),(.18,.16,.13),duz=True),sac='short01',sac_renk=GRI,sakal=.4,biyik=.7,cilt='old_caucasian_male',kas_renk=(.3,.29,.28))
ekle('nuri',17,('Nuri Öztürk','Nuri Usta',55,'Oto tamircisi','Aksi ama altın kalpli.','Tayfun’un ustası. Sesinden motorun derdini anlar.',b(yetenek=['Tamir','Modifiye'],ses=['fettah',.86,.98],iliski={'tayfun':'Çırağı'})),
 yas=57,kas=.6,kilo=.6,boy=.45,kiyafet=giy('male_worksuit01',4),sac='short02',sac_renk=(.33,.32,.31),biyik=.9,sakal=.5,cilt='middleage_caucasian_male')
ekle('suat',18,('Suat Erdem','Avukat Suat',44,'Avukat','Kurnaz, şık, hazırcevap.','Mahallenin çocuklarını savunur; bedelini de alır.',b(yetenek=['Hukuk'],ses=['dfki',1.02,1.06],iliski={'elif':'Stajyeri'})),
 yas=45,kas=.45,kilo=.5,boy=.6,kiyafet=giy('male_elegantsuit01',0),sac='short01',sac_renk=(.17,.15,.14),golge=.25)
ekle('halil',19,('Halil Güneş','Gardiyan Halil',46,'Gardiyan','Sert görünür, vicdanı ağır basar.','E Tipi’nde yirmi yıldır çalışır.',b(yetenek=[],ses=['fettah',.9,.96],iliski={})),
 yas=47,kas=.6,kilo=.7,boy=.6,kiyafet=giy('male_worksuit01',4,(.16,.17,.18),(.08,.085,.10)),sac='short04',sac_renk=(.2,.18,.17),biyik=.9,golge=.5,cilt='middleage_caucasian_male')
# ---------------- KARŞI TARAF
ekle('cevdet',20,('Cevdet Kurtoğlu','Kurt Cevdet',45,'Barbaros Mahallesi’nin reisi','Soğuk, hesapçı, kibirli.','Yirmi yıl önce Baran’ın babasıyla ortaktı. Ortaklık kanla bitti.',b(yetenek=['Nüfuz'],ses=['dfki',.86,.9],iliski={'baran':'Hasım','cakal':'Sağ kolu'})),
 yas=47,kas=.6,kilo=.55,boy=.7,kiyafet=giy('toigo_suit_with_dinner_jacket',0),sac='rehmanpolanski_hair_bun_brown',sac_renk=(.2,.18,.17),sakal=.85,biyik=.85,goz='grey',cilt='middleage_caucasian_male',kas_tip='009')
ekle('cakal',21,('Rıfat Boz','Çakal Rıfat',33,'Cevdet’in sağ kolu','Alaycı, kalleş.','Karataş Yolu Mahallesi’nde çete topladı.',b(yetenek=['Pusu'],ses=['fahrettin',.98,1.12],iliski={'cevdet':'Patronu','kerem':'Kan davalısı'})),
 yas=33,kas=.55,kilo=.35,boy=.6,kiyafet=giy(G+'5',3,(.33,.27,.20),SIYAH),sac='culturalibre_hair_05',sac_renk=KOY,sakal=.3,biyik=.5,golge=.4,kas_tip='011')
ekle('sansar',22,('Sinan Kara','Sansar',28,'Tetikçi','Sessiz, tekinsiz.','Geçmişi kimse tarafından bilinmez.',b(yetenek=['Takip'],ses=['dfki',1.06,.94],iliski={'cevdet':'Tetikçisi'})),
 yas=29,kas=.5,kilo=.28,boy=.6,kiyafet=giy(G+'2',5,(.05,.05,.055),SIYAH,duz=True),sac='short02',sac_renk=SIY,golge=.6,goz='lightblue',sakal=.15,biyik=.1)
ekle('metin',23,('Metin Tilki','Tilki Metin',40,'Kaçakçı','Tatlı dilli, güvenilmez.','Kıyıdan mal indirir; kime satacağı parasına bağlı.',b(yetenek=['Silah temini'],ses=['fahrettin',.9,1.02],iliski={})),
 yas=41,kas=.45,kilo=.55,boy=.4,kiyafet=giy(G+'3',1,(.42,.20,.10),BEJ),sac='afro01',sac_renk=KOY,biyik=1.,sakal=.2)
ekle('dozer',24,('Kadir Dağ','Dozer',37,'Cevdet’in koruması','Kaba kuvvet.','Eski güreşçi.',b(yetenek=['Güç'],ses=['fettah',.78,.92],iliski={'cevdet':'Koruması'})),
 yas=38,kas=.95,kilo=.95,boy=.95,kiyafet=giy('male_elegantsuit01',0,(.06,.06,.07),(.05,.05,.06)),sac=None,sakal=.7,biyik=.5,golge=.6,cilt='middleage_caucasian_male')
ekle('nizam',25,('Nizam Soylu','Nizam Bey',61,'İş insanı, perde arkasındaki isim','Kibar, acımasız.','Şehrin yarısı onun; diğer yarısı da borçlu.',b(yetenek=['Para'],ses=['dfki',.9,.98],iliski={'cevdet':'Kuklası'})),
 yas=66,kas=.4,kilo=.55,boy=.6,kiyafet=giy('toigo_male_double-breasted_suit',0,(.10,.11,.14),(.09,.10,.13)),sac='short01',sac_renk=(.62,.61,.6),cilt='old_caucasian_male',kas_renk=(.42,.41,.4),goz='grey')
ekle('ercan',26,('Ercan Polat','Ercan',28,'Eski dost','Güler yüzlü, gözü yükseklerde.','Ekibin eski üyesi. Borçları onu yanlış insanlara götürdü.',b(yetenek=['İkna'],ses=['fahrettin',1.0,1.02],iliski={'baran':'Eski dost'})),
 yas=28,kas=.5,kilo=.45,boy=.6,kiyafet=giy(G+'1',1,(.16,.20,.30),BEJ),sac='culturalibre_hair_02',sac_renk=(.16,.1,.06),sakal=.35,biyik=.35)
# ---------------- YARDIMCI
ekle('ufuk',27,('Ufuk Can','Ufuk',17,'Mahallenin genci','Hayalperest.','Futbolcu olmak istiyor, sokağa heves ediyor.',b(yetenek=['Koşu'],ses=['fahrettin',1.2,1.14],iliski={'poyraz':'Arkadaşı'})),
 yas=20,kas=.35,kilo=.3,boy=.4,kiyafet=giy(G+'4',5,(.05,.22,.45),SIYAH,duz=True),sac='afro01',sac_renk=KOY)
ekle('yusuf',28,('Yusuf Hoca','İmam Yusuf',50,'İmam','Yumuşak huylu, ferasetli.','Mahallenin barışını yıllardır o sağlar.',b(yetenek=['Arabuluculuk'],ses=['dfki',.94,1.0],iliski={'dursun':'Dostu'})),
 yas=52,kas=.4,kilo=.55,boy=.5,kiyafet=giy(G+'1',0,BEY,(.2,.19,.18)),sac='short04',sac_renk=(.25,.23,.22),sakal=1.,biyik=.8,cilt='middleage_caucasian_male')
ekle('cemal',29,('Cemal Şen','Taksici Cemal',43,'Taksici','Geveze, pratik.','Adana’nın bütün sokaklarını ezbere bilir.',b(yetenek=['Yol bilgisi'],ses=['fettah',1.0,1.12],iliski={})),
 yas=44,kas=.4,kilo=.68,boy=.42,kiyafet=giy(G+'3',1,(.30,.34,.38),(.12,.12,.15)),sac='short02',sac_renk=(.13,.11,.1),biyik=.8,golge=.5,cilt='middleage_caucasian_male')
ekle('sukru',30,('Şükrü Muhtar','Muhtar Şükrü',60,'Muhtar','Uzlaştırıcı, biraz evhamlı.','Dört dönemdir muhtar.',b(yetenek=['Resmî işler'],ses=['dfki',1.0,1.02],iliski={'huseyin':'Bacanağı'})),
 yas=64,kas=.4,kilo=.6,boy=.42,kiyafet=giy('male_elegantsuit01',0,(.30,.27,.22),(.26,.23,.19)),sac='short04',sac_renk=(.5,.49,.48),biyik=.8,cilt='old_caucasian_male',kas_renk=(.35,.34,.33))
ekle('selin',31,('Selin Aydın','Gazeteci Selin',30,'Gazeteci','Cesur, ısrarcı.','Nizam Bey’in peşinde bir haber kovalıyor.',b(yetenek=['Araştırma'],ses=['kadin',1.04,1.06],iliski={'riza':'Haber kaynağı'})),
 yas=30,kadin=True,kas=.5,kilo=.4,boy=.6,cilt='young_caucasian_female',kiyafet=giy('female_elegantsuit01',0),sac='ponytail01',sac_renk=(.17,.09,.045),goz='green')
ekle('battal',32,('Battal Ağa','Battal',51,'Koğuş ağası','Otoriter, adil.','On sekiz yıldır içeride. Koğuşta onun sözü geçer.',b(yetenek=['Koruma'],ses=['fettah',.82,.9],iliski={'baran':'Babasını tanır'})),
 yas=53,kas=.7,kilo=.78,boy=.65,kiyafet=giy(G+'2',4,(.22,.20,.18),(.10,.10,.11),duz=True),sac='short02',sac_renk=(.3,.28,.27),sakal=.9,biyik=1.,cilt='middleage_caucasian_male')
ekle('levent',33,('Levent Arı','Doktor Levent',42,'Doktor','Titiz, sır tutar.','Soru sormadan tedavi eder.',b(yetenek=['Ameliyat'],ses=['dfki',1.04,1.02],iliski={'zeynep':'İş arkadaşı'})),
 yas=43,kas=.45,kilo=.45,boy=.6,kiyafet=giy('male_worksuit01',0,(.80,.82,.83),(.35,.45,.48)),sac='short01',sac_renk=(.16,.13,.11),golge=.3)
# ---------------- SİVİL + DÜŞMAN TİPLERİ (genel)
SAKIN={'sivil1':('Hasan Koç','Hasan',34),'sivil2':('Ramazan Yavuz','Ramazan',45),'sivil3':('Emre Doğan','Emre',23),'sivil4':('İsmail Tan','İsmail',52),'kadin1':('Hatice Korkmaz','Hatice',31),'kadin2':('Derya Uslu','Derya',24),'kadin3':('Fadime Yılmaz','Fadime Teyze',66)}
def siv(id,s,**k): ekle(id,s,((*SAKIN[id],'Mahalle sakini') if id in SAKIN else ('Haraççı','Haraççı',0,'Rakip çete üyesi'))+('','',b(ses=k.pop('ses',['fahrettin',1.,1.]))),**k)
siv('sivil1',41,yas=33,kas=.5,kilo=.55,boy=.5,kiyafet=giy(G+'1',1,(.48,.28,.22),KOT,desen='kare'),sac='short02',sac_renk=KOY,biyik=.6,golge=.4)
siv('sivil2',42,yas=66,kas=.35,kilo=.6,boy=.35,kiyafet=giy(G+'2',0,(.26,.28,.30),(.17,.15,.13),duz=True),sac='short04',sac_renk=(.55,.54,.53),biyik=.9,cilt='old_caucasian_male',kas_renk=(.4,.39,.38),ses=['dfki',.92,.96])
siv('sivil3',43,yas=24,kas=.5,kilo=.4,boy=.6,kiyafet=giy(G+'4',5,(.14,.36,.28),SIYAH,duz=True),sac='culturalibre_hair_05',sac_renk=(.17,.1,.05),sakal=.2,ses=['fettah',1.08,1.04])
siv('sivil4',44,yas=45,kas=.45,kilo=.75,boy=.45,kiyafet=giy(G+'3',4,(.36,.38,.22),BEJ),sac='short01',sac_renk=(.2,.18,.16),biyik=.9,golge=.5,cilt='middleage_caucasian_male')
siv('kadin1',45,kadin=True,yas=35,kas=.45,kilo=.55,boy=.45,cilt='middleage_caucasian_female',kiyafet=giy('female_casualsuit01',1,(.30,.34,.44),(.12,.11,.12),duz=True),sac='long01',sac_renk=(.12,.07,.04),ses=['kadin',1.,1.04])
siv('kadin2',46,kadin=True,yas=24,kas=.45,kilo=.4,boy=.5,cilt='young_caucasian_female2',kiyafet=giy('female_casualsuit01',5,(.40,.12,.16),KOT,duz=True),sac='braid01',sac_renk=(.10,.06,.035),ses=['kadin',1.1,1.06])
siv('kadin3',47,kadin=True,yas=66,kas=.35,kilo=.7,boy=.3,cilt='old_caucasian_female',kiyafet=giy('female_casualsuit01',0,(.18,.22,.20),(.12,.10,.10),duz=True),sac='ponytail01',sac_renk=(.5,.48,.46),ses=['kadin',.9,.92])
siv('dusman1',51,yas=27,kas=.65,kilo=.45,boy=.55,kiyafet=giy(G+'5',3,(.07,.07,.09),KOTK),sac='short02',sac_renk=SIY,sakal=.7,biyik=.6,golge=.5,ses=['fettah',.98,1.06])
siv('dusman2',52,yas=31,kas=.7,kilo=.6,boy=.65,kiyafet=giy(G+'2',4,(.14,.11,.09),HAKI,duz=True),sac=None,sakal=.9,biyik=.8,golge=.6,ses=['fahrettin',.92,1.06])
siv('dusman3',53,yas=25,kas=.5,kilo=.35,boy=.5,kiyafet=giy(G+'6',5,(.30,.30,.32),SIYAH,duz=True),sac='short04',sac_renk=KOY,golge=.4,sakal=.2,ses=['fahrettin',1.08,1.12])
siv('dusman4',54,yas=35,kas=.8,kilo=.7,boy=.75,kiyafet=giy('male_elegantsuit01',0,(.10,.10,.11),(.09,.09,.10)),sac='short01',sac_renk=SIY,sakal=.5,biyik=.5,golge=.5,ses=['dfki',.94,1.])
if __name__=='__main__':
    for i in B: B[i].setdefault('kiyafetler',[i]); B[i]['kadin']=bool(K[i].get('kadin'))
    json.dump(B,open(os.path.join(os.path.dirname(os.path.abspath(__file__)),'../oyun/varliklar/veri/karakterler.json'),'w'),ensure_ascii=False,indent=0); print(len(K),'model',len([x for x in B if B[x]['gorev']]),'hikâye karakteri')
