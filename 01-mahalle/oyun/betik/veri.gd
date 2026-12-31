extends Node
## Oyun verileri
var kisi:Dictionary; var arac:Dictionary; var silah_uc:Dictionary; var diyalog:Dictionary; var gorevler:Dictionary; var gorev_sira:Array; var yan_sira:Array; var gunluk:Dictionary; var replikler:Dictionary
# ad, tür, hasar, dakikada atış, şarjör, mermi, menzil, dağılım(derece), tepme, doldurma, ses, otomatik, saçma, fiyat
var silah:={
"tabanca_9mm":_s("9 mm Tabanca","tabanca",24,320,15,"9mm",70,1.4,1.0,1.6,"tabanca",0,1,2500),
"tabanca_nikel":_s("Nikelajlı 9 mm","tabanca",27,300,13,"9mm",75,1.2,1.1,1.6,"tabanca",0,1,4200),
"tabanca_45":_s(".45 Tabanca","tabanca",36,250,8,".45",70,1.5,1.5,1.7,"tabanca_agir",0,1,5200),
"altipatlar":_s("Altıpatlar",  "altipatlar",48,150,6,".38",65,1.3,2.1,2.6,"tabanca_agir",0,1,3800),
"makineli":_s("Hafif Makineli","makineli",19,780,30,"9mm",80,2.4,.75,2.0,"makineli",1,1,9500),
"makineli_eski":_s("Eski Makineli","makineli",22,560,32,"9mm",75,2.8,.9,2.3,"makineli",1,1,6800),
"tufek_762":_s("7.62 Piyade Tüfeği","tufek",38,600,30,"7.62",180,1.8,1.45,2.4,"tufek",1,1,18000),
"tufek_kisa":_s("Kısa Tüfek","tufek",33,680,30,"7.62",130,2.3,1.35,2.3,"tufek",1,1,16500),
"tufek_556":_s("5.56 Tüfek","tufek",31,740,30,"5.56",200,1.3,1.0,2.2,"tufek_hafif",1,1,21000),
"pompali":_s("Pompalı Tüfek","pompali",15,72,6,"12ga",35,5.0,2.8,3.0,"pompali",0,8,8000),
"cifte":_s("Çifte","pompali",19,150,2,"12ga",30,6.5,3.2,2.4,"pompali",0,8,4500),
"keskin":_s("Sürgülü Keskin Nişancı","keskin",118,42,5,"7.62",400,.12,3.2,3.0,"keskin",0,1,28000),
"keskin_yari":_s("Yarı Otomatik Nişancı","keskin",62,180,10,"7.62",350,.35,2.0,2.6,"keskin",0,1,34000),
"bicak":_s("Bıçak","yakin",38,90,0,"",1.7,0,0,0,"savur",0,1,300),"sopa":_s("Beyzbol Sopası","yakin",30,75,0,"",2.0,0,0,0,"savur",0,1,250),"demir":_s("Demir Boru","yakin",34,70,0,"",1.9,0,0,0,"savur",0,1,150),
"el_bombasi":_s("El Bombası","bomba",140,40,1,"el_bombasi",25,0,0,.8,"pim",0,1,900),"sis":_s("Sis Bombası","bomba",0,40,1,"sis",25,0,0,.8,"pim",0,1,450)}
var esya:={"bandaj":["Bandaj",25,120],"ilkyardim":["İlk Yardım Çantası",75,450],"yelek":["Çelik Yelek",0,2600],"kask":["Kask",0,1400],"canta":["Sırt Çantası",0,800],"susturucu":["Susturucu",0,3200],"durbun":["Dürbün",0,2800],"simit":["Simit",8,15],"kebap":["Adana Kebap",45,220],"cay":["Çay",4,10],"benzin":["Benzin Bidonu",0,350]}
var mermi_fiyat:={"9mm":["9 mm mermi",30,180],".45":[".45 mermi",24,220],".38":[".38 mermi",24,190],"7.62":["7.62 mermi",30,420],"5.56":["5.56 mermi",30,380],"12ga":["12 kalibre fişek",12,240]}
var arac_ad:={"sedan_e39":["Karayel 528",185000,1.0],"sedan_e60":["Karayel 530 Yeni Kasa",310000,1.18],"sedan_e36":["Karayel 325",140000,1.05],"klasik":["Şahin Klasik",65000,.78],"alman_eski":["Pusula 200",92000,.82],"taksi":["Taksi",80000,.8],"polis":["Ekip Otosu",0,1.05],"suv":["Dağcı 4x4",265000,.95],"minibus":["Yolcu Minibüsü",120000,.68],"panelvan":["Panelvan",98000,.66],"ambulans":["Ambulans",0,.8],"kamyonet":["Kamyonet",88000,.75],"motosiklet":["Çakı 250",42000,1.25]}
var renkler:={"Gece Siyahı":Color(.012,.012,.016),"Kar Beyazı":Color(.82,.82,.8),"Gümüş":Color(.45,.46,.48),"Bordo":Color(.22,.01,.02),"Gece Mavisi":Color(.015,.03,.12),"Kırmızı":Color(.5,.015,.015),"Koyu Yeşil":Color(.02,.09,.05),"Bej":Color(.5,.42,.3),"Turuncu":Color(.75,.22,.02),"Mor":Color(.14,.03,.2)}
func _s(ad,tur,h,rpm,sj,m,mz,dg,tp,dl,ses,oto,sc,f)->Dictionary: return {"ad":ad,"tur":tur,"hasar":float(h),"rpm":float(rpm),"sarjor":sj,"mermi":m,"menzil":float(mz),"dagilim":float(dg),"tepme":float(tp),"doldur":float(dl),"ses":ses,"oto":oto==1,"sacma":sc,"fiyat":f}
func _oku(y:String)->Variant: return JSON.parse_string(FileAccess.get_file_as_string("res://varliklar/"+y)) if FileAccess.file_exists("res://varliklar/"+y) else {}
func _init()->void:
	kisi=_oku("veri/karakterler.json"); arac=_oku("arac/araclar.json"); silah_uc=_oku("silah/silahlar.json"); replikler=_oku("veri/replikler.json"); gunluk=_oku("veri/gunluk.json"); diyalog=_oku("veri/diyaloglar.json")
	var g:Dictionary=_oku("veri/gorevler.json"); gorevler=g.get("gorevler",{}); gorev_sira=g.get("ana",[]); yan_sira=g.get("yan",[])
func ad(id:String)->String: var k=kisi.get(id); return k.lakap if k and k.lakap!="" else ("Mahalleli" if id.begins_with("sivil") or id.begins_with("kadin") else ("Haraççı" if id.begins_with("dusman") else "Mahalleli"))
const ERKEK_AD:=["Hasan","Ramazan","Emre","İsmail","Mustafa","Osman","Recep","Yaşar","Kemal","Serkan","Tuncay","Bekir","Adem","Hakan","Veysel","Musa"]
const KADIN_AD:=["Hatice","Derya","Fadime","Ayşe","Emine","Gülsüm","Sevgi","Nurcan","Songül","Leyla","Hacer","Filiz"]
func sakin_adi(id:String)->String: # aynı model birden çok kişide kullanıldığından her sakine ayrı ad
	if id.begins_with("sivil"): return ERKEK_AD.pick_random()
	if id.begins_with("kadin"): return KADIN_AD.pick_random()
	return ad(id)
func metin(id:String)->String: return replikler.get(id,{}).get("m","")
func para(x:int)->String:
	var s:=str(absi(x)); var o:=""
	for i in s.length():
		o+=s[i]
		if (s.length()-1-i)%3==0 and i<s.length()-1: o+="."
	return ("-" if x<0 else "")+"₺"+o
