class_name Gorev extends Node
## Veri güdümlü görev yürütücü. Adımlar: konus, ara, git, bin, dusman, topla, bekle, saat, hava, ekip, dagit, kac, takip, koru, sur, dovus, para, silah, esya, mesaj, sinema
static var ben:Gorev
signal bitti(id:String); signal adim_basladi(i:int)
var id:=""; var g:Dictionary; var i:=-1; var a:Dictionary; var hedefler:=[]; var isaret=null; var isaretler:=[]; var dusmanlar:Array[Npc]=[]; var sayac:=0.0; var yaratilan:=[]; var dur:=false; var kontrol_nok:={}; var takip_a:Dictionary={}; var bekliyor:=false; var teklif_t:=0.0; var arama_ac:=false; var isik:MeshInstance3D
func _init()->void: ben=self
static func catisma()->bool: 
	if ben==null: return false
	for d in ben.dusmanlar: if is_instance_valid(d) and not d.olu: return true
	return false
func _ready()->void:
	isik=MeshInstance3D.new(); var c:=CylinderMesh.new(); c.top_radius=.9; c.bottom_radius=.9; c.height=5; c.cap_top=false; c.cap_bottom=false; var m:=StandardMaterial3D.new(); m.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED; m.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA; m.blend_mode=BaseMaterial3D.BLEND_MODE_ADD; m.cull_mode=BaseMaterial3D.CULL_DISABLED; m.albedo_color=Color(1,.6,.15,.55); var gt:=GradientTexture2D.new(); var gr:=Gradient.new(); gr.colors=PackedColorArray([Color(0,0,0,0),Color(1,1,1,.8)]); gt.gradient=gr; gt.fill_from=Vector2(0,0); gt.fill_to=Vector2(0,1); m.albedo_texture=gt; c.material=m; isik.mesh=c; isik.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; isik.visible=false; Dunya.ben.add_child(isik)
func siradaki()->String:
	for q in Veri.gorev_sira: if not q in Durum.s.biten: return _uygun(q)
	return ""
func _uygun(q:String)->String: return q
func yan_gorev(kim:String)->String:
	if id!="": return ""
	for q in Veri.yan_sira:
		var y=Veri.gorevler[q]
		if y.veren==kim and not q in Durum.s.biten and Durum.s.biten.size()>=int(y.get("kilit",0)) and (not y.has("once") or y.once in Durum.s.biten): return q
	return ""
func baslat(q:String,adim:=0)->void:
	if id!="": return
	id=q; g=Veri.gorevler[q]; i=adim-1; if adim>0 and Durum.s.get("mapus",false): Nufus.ben.mapus(true,false)
	else: Nufus.ben.mapus(false)
	Durum.s.gorev=q; Durum.s.adim=adim; Hud.ben.gorev_basligi(g.ad,("SEZON %d  ·  %s"%[g.sezon,g.sezon_ad]) if g.tur=="ana" else "YAN GÖREV"); kontrol_nok={"p":Oyuncu.ben.global_position}; Durum.kaydet(); ilerle()
func ilerle()->void:
	i+=1; hedefler=[]; isaret=null; bekliyor=false
	if id=="": return
	if i>=g.adim.size(): tamam(); return
	a=g.adim[i]; if a.has("kosul") and not _kosul(a.kosul): ilerle(); return
	Durum.s.adim=i; adim_basladi.emit(i); var b:Dictionary=a; sayac=float(b.get("sure",0)); var m:String=b.get("metin",""); if m!="": Hud.ben.hedef(m)
	match b.t:
		"konus":
			for k in b.kim: _cagir(k,b)
			var p=_yer(b); if p!=null: isaret=p
			if b.get("oto",0): isaret=null; bekliyor=true; await _konusma(b)
		"ara": bekliyor=true; _arama(b)
		"git": isaret=_yer(b)
		"bin": pass
		"dusman":
			dusmanlar.clear(); var p:Vector3=_yer(b); isaret=p; var n:=int(b.sayi); var Z:=_zorluk()
			for q in n:
				var u:=NavigationServer3D.map_get_closest_point(Dunya.ben.get_world_3d().navigation_map,p+Vector3(cos(q*2.4),0,sin(q*2.4))*(2.5+q*1.5)); if absf(u.y-p.y)>1.5: u=p+Vector3(cos(q*2.4),0,sin(q*2.4))*1.5
				if sl_var(b) and u.distance_to(Oyuncu.ben.global_position)<13: # silahlı düşman oyuncunun dibinde doğmasın
					for e in 12:
						var ac:=q*.5+e*TAU/12; var hd:=Oyuncu.ben.global_position+Vector3(cos(ac),0,sin(ac))*(17.0+q*1.5); var w:=NavigationServer3D.map_get_closest_point(Dunya.ben.get_world_3d().navigation_map,hd)
						if w.distance_to(hd)<1.5 and absf(w.y-u.y)<1.0: u=w; break
				var sl:Array=b.get("silah",["tabanca_9mm"]); var d:=Nufus.ben.dusman(u,b.get("tip",["dusman1","dusman2","dusman3","dusman4"])[q%b.get("tip",["dusman1","dusman2","dusman3","dusman4"]).size()],sl[q%sl.size()],float(b.get("can",70))*Z); d.mod="bekle" if q%2 else "devriye"; d.devriye=[u,p+Vector3(4,0,2),p+Vector3(-4,0,-2)]; dusmanlar.append(d); yaratilan.append(d)
			if b.has("reis"):
				var r:=dusmanlar[0]; _guclendir(r,b.reis)
			if b.get("saldir",0): for d in dusmanlar: d.saldir(Oyuncu.ben)
			Ses.muzik_cal("catisma",-7)
		"dovus":
			dusmanlar.clear(); var p:Vector3=_yer(b); isaret=p; var d:=Nufus.ben.dusman(p,b.kim,"",float(b.get("can",120))); dusmanlar.append(d); yaratilan.append(d); _guclendir(d,b.kim,float(b.get("can",0))); if b.get("saldir",1): d.saldir(Oyuncu.ben)
			Ses.muzik_cal("catisma",-7)
		"topla":
			var p:Vector3=_yer(b); isaret=p; var e:=(load("res://varliklar/silah/%s.glb"%b.get("esya","canta")) as PackedScene).instantiate() as Node3D; Dunya.ben.add_child(e); e.global_position=p+Vector3(0,float(b.get("y",.25)),0); e.add_to_group("etkilesim"); e.set_meta("ad",b.get("al","Al")); e.set_meta("gorev",1); yaratilan.append(e)
		"saat": Dunya.ben.saat=float(b.v); Dunya.ben.guncelle_gok(); if b.get("karart",1): await Hud.ben.karart(b.get("yazi",Dunya.ben.saat_yazi()))
		"hava": Dunya.ben.hava_ayarla(b.v,true)
		"ekip":
			for k in b.kim: Nufus.ben.ekibe_al(k,_yer(b) if b.has("yer") else Vector3.INF)
		"dagit": for k in b.kim: Nufus.ben.ekipten_cikar(k)
		"kac": Nufus.ben.aranma=int(b.get("v",2)); Nufus.ben.ar_t=26; Nufus.ben.son_gor=Oyuncu.ben.global_position; Nufus.ben.aranma_degisti.emit(Nufus.ben.aranma)
		"takip": _takip_kur(b)
		"arac":
			var y:=Dunya.ben.nokta(b.yer); var c:=Arac.new().kur(b.tip,Veri.renkler.get(b.get("renk",""),Color(-1,0,0))); Nufus.ben.add_child(c); c.global_position=y+Vector3(0,.1,0); c.rotation.y=Dunya.ben.nokta_yon(b.yer); c.sahip="oyuncu"; c.park()
		"para": Durum.para_ekle(int(b.v),b.get("ad","Ödeme"))
		"silah": Durum.silah_ekle(b.v); Durum.bildir(Veri.silah[b.v].ad+" aldın"); Hud.ben.yenile()
		"esya": Durum.esya_ekle(b.v,int(b.get("n",1)))
		"mesaj": Telefon.mesaj_al(b.kim,b.m)
		"isinla": await Hud.ben.karart(b.get("yazi","")); _isinla(_yer(b)); 
		"bildir": Durum.bildir(b.m)
		"iliski": Diyalog.ben._etki(b.e)
		"mapus": Nufus.ben.mapus(b.v==1)
		"katil":
			if not Durum.s.sadakat.has(b.kim): Durum.s.sadakat[b.kim]=int(b.get("sadakat",60)); Durum.bildir("%s ekibe katıldı"%Veri.ad(b.kim)); Telefon.mesaj_al(b.kim,b.get("m","Geldim kurban. Kapını çalıyorum."))
	if b.t in["saat","hava","ekip","dagit","para","silah","esya","mesaj","arac","isinla","bildir","iliski","mapus","katil"]: ilerle()
static func sl_var(b:Dictionary)->bool: return b.get("saldir",0) and b.get("silah",["x"]).any(func(x): return x!="yok" and x!="bicak")
func _kosul(k:Array)->bool:
	if k[0]=="iliski": return Durum.iliski(k[1],k[2])>=int(k[3])
	return str(Durum.s.karar.get(k[0],""))==str(k[1])
func _isinla(p:Vector3)->void:
	var o:=Oyuncu.ben; if o.arac: o.arac.indir(o)
	Dunya.ben.hazirla(p); o.global_position=p+Vector3(0,.1,0); o.velocity=Vector3.ZERO
	for k in Nufus.ben.ekip: if is_instance_valid(k) and k.arac: k.arac.indir(k)
	for k in Nufus.ben.ekip: if is_instance_valid(k): k.global_position=p+Vector3(randf_range(-2,2),.1,randf_range(-2,2))
func _guclendir(r:Npc,id:String,cn:=0.0)->void: # adı belli düşman: kendi modeli, canı, silahı
	var sv:Dictionary=Veri.kisi[id].get("sv",{}); r.kimlik=id; r.gorunen=Veri.ad(id); r.model_kur(id); r.can=cn if cn>0 else float(sv.get("can",180)); r.can_max=r.can
	var sl:=str(sv.get("silah","")); if cn<=0 and sl!="": r.esas_silah=sl; r.sarj=Veri.silah[sl].sarjor
func _zorluk()->float: return 1.0+Durum.s.biten.size()*.006
func _yer(b:Dictionary)->Variant:
	if not b.has("yer"): return null
	if b.yer is Array: return Vector3(b.yer[0],b.yer[1],b.yer[2])
	var p:=Dunya.ben.nokta(b.yer); if b.has("ofs"): p+=Vector3(b.ofs[0],0,b.ofs[1])
	return p
func _acik(p:Vector3,hp:Vector3)->Vector3: # duvar arkasına kişi koyma
	var u:=Vector3(0,1,0); var r:=PhysicsRayQueryParameters3D.create(p+u,hp+u,1); var h:=Oyuncu.ben.get_world_3d().direct_space_state.intersect_ray(r)
	return hp if h.is_empty() else p+(hp-p).normalized()*maxf(0.0,p.distance_to(Vector3(h.position.x,p.y,h.position.z))-.5)
func _cagir(k:String,b:Dictionary)->void: # kişiyi sahne yerine getir
	if k=="savas" or Nufus.ben.ekip_uyesi(k): return
	var p=_yer(b); var n:=Nufus.ben.kisi(k); if p==null: return
	var ix:int=b.kim.find(k); var hp:Vector3=p+Vector3(cos(ix*1.9+.6),0,sin(ix*1.9+.6))*(1.0+ix*.12); hp=_acik(p,hp); Nufus.ben.kapali_isim[k]=1
	if n==null: n=Nufus.ben.npc(k,hp); Nufus.ben.isimli[k]=n
	n.gorev_mi=true; var ot=null
	if b.has("otur"):
		for q in Dunya.ben.J.oturma: if q[4]==b.otur and Vector2(q[0]-p.x,q[2]-p.z).length()<6 and not Nufus.ben.dolu(q): ot=q; break
	if ot!=null: n.otur(ot,"otur_konus" if ix%2 else "otur")
	elif n.global_position.distance_to(hp)>3.5 or n.mod!="sabit":
		if n.global_position.distance_to(hp)>2.0: n.yerlestir(hp)
		n.sabit=""; n.mod="bekle"; var y=p-hp; n.yon=atan2(y.x,y.z); n.rotation.y=n.yon; n.oynat("dur")
func _konusma(b:Dictionary)->void:
	while Diyalog.ben.aktif: await get_tree().process_frame
	if b.get("muzik","")!="": Ses.muzik_cal(b.muzik,-12)
	await Diyalog.ben.baslat(b.satir,b.kim)
	for k in b.kim:
		if k in b.get("kal",[]): continue
		Nufus.ben.kapali_isim.erase(k); var n:=Nufus.ben.kisi(k)
		if n: n.gorev_mi=false
	ilerle()
func _arama(b:Dictionary)->void:
	var ac:bool=await Telefon.ben.gelen(b.kim,b.get("israr",2))
	if ac: await Telefon.ben.gorus(b.kim,b.satir)
	else: Telefon.mesaj_al(b.kim,b.get("red","Kardeşim açmadın. Müsait olunca ara, önemli."))
	if b.get("metin2","")!="": Hud.ben.hedef(b.metin2)
	ilerle()
func konus_hedefi(k:Npc)->bool: # KONUŞ düğmesi
	if id=="" or bekliyor or a.get("t","")!="konus" or not k.kimlik in a.kim: return false
	bekliyor=true; isaret=null; _konusma(a); return true
func ozel(n:Node3D)->void:
	if not n.has_meta("gorev"): return
	Ses.efekt2("al",-4); n.remove_from_group("etkilesim"); n.queue_free()
	if a.has("ver"): Diyalog.ben._etki(a.ver)
	ilerle()
func _takip_kur(b:Dictionary)->void:
	var o:=Oyuncu.ben.global_position; var N:=Nufus.ben; var en:=[]
	for q in 6:
		for w in 6:
			var u:=Vector2(N.RX[q]-o.x,N.RZ[w]-o.z).length()
			if u>35: en.append([u,q,w])
	en.sort(); var c=en[0]
	for s in [[1,0],[0,1],[-1,0],[0,-1]]:
		if N._kenar(c[1],c[2],c[1]+s[0],c[2]+s[1]): takip_a=N.trafik_ekle(b.get("tip","sedan_e60"),c[1],c[2],s[0],s[1],N._serit(c[1],c[2],s[0],s[1],.1),b.get("sur","dusman4")); break
	takip_a.vm=float(b.get("hiz",12.5)); takip_a.a.surucu().takim=2; Ses.muzik_cal("kovalama",-7)
func basarisiz(neden:String)->void:
	if id=="" or dur: return
	dur=true; Durum.s.basarisiz+=1; Ses.muzik_cal("",0,1); Hud.ben.basarisiz(neden)
func tekrar()->void: # son kontrol noktası
	_temizle(); dur=false; var o:=Oyuncu.ben; o.dirilt(100); Nufus.ben.aranma_sifirla(); var p:Vector3=kontrol_nok.p; await Hud.ben.karart(""); _isinla(p); var s:=i
	while s>0 and g.adim[s].t not in["konus","git","dusman","takip","dovus","topla","ara","kac","koru"]: s-=1
	i=s-1; if g.adim[s].t=="konus" and s>0 and a.t=="dusman": i=s
	ilerle()
func vazgec()->void: Nufus.ben.mapus(false); _temizle(); dur=false; Hud.ben.hedef(""); id=""; Durum.s.gorev=""; Oyuncu.ben.dirilt(100); teklif_t=60; Nufus.ben.aranma_sifirla(); _isinla(Dunya.ben.nokta("hastane_on")); Durum.para_ekle(-mini(200,Durum.s.para),"Hastane masrafı")
func _temizle()->void:
	for n in yaratilan: if is_instance_valid(n): n.queue_free()
	yaratilan.clear(); dusmanlar.clear(); if takip_a.size()>0 and is_instance_valid(takip_a.a): takip_a.a.queue_free()
	takip_a={}; isaret=null
func tamam()->void:
	var q:=id; Durum.s.biten.append(q); Durum.s.istatistik.gorev+=1; Durum.para_ekle(int(g.get("odul",300))); Durum.itibar(int(g.get("itibar",2)))
	var em:=Nufus.ben.ekip.filter(func(k): return is_instance_valid(k) and not k.olu)
	for k in em:
		if Durum.s.sadakat.has(k.kimlik): Durum.sadakat(k.kimlik,1)
		Durum.iliski_ekle("savas",k.kimlik,2)
		for w in em: if w.kimlik>k.kimlik: Durum.iliski_ekle(k.kimlik,w.kimlik,3) # omuz omuza savaşan yakınlaşır
	for k in em: if not Durum.s.sadakat.has(k.kimlik): Nufus.ben.ekipten_cikar(k.kimlik) # misafir yoldaşlar evine döner
	id=""; Durum.s.gorev=""; isaret=null; takip_a={}; Hud.ben.hedef(""); Hud.ben.gorev_tamam(g.ad,int(g.get("odul",300))); Ses.efekt2("gorev_tamam",-3); Ses.muzik_cal("",0,3); Durum.s.hava=Dunya.ben.hava; Durum.kaydet(); teklif_t=float(g.get("ara",25)); bitti.emit(q)
	for n in yaratilan: if is_instance_valid(n) and n is Npc: n.get_tree().create_timer(40).timeout.connect(func(): if is_instance_valid(n): n.queue_free())
	yaratilan.clear(); dusmanlar.clear()
func _process(d:float)->void:
	isik.visible=isaret!=null and Oyuncu.ben!=null and isaret.distance_to(Oyuncu.ben.global_position)<120; if isik.visible: isik.global_position=(isaret as Vector3)+Vector3(0,2.5,0); isik.rotation.y+=d
	if Oyuncu.ben==null or dur: return
	if id=="":
		if Durum.serbest: return
		teklif_t-=d
		if teklif_t<=0 and not Diyalog.ben.aktif and not Telefon.ben.mesgul and Nufus.ben.aranma==0:
			var s:=siradaki()
			if s!="": baslat(s)
		return
	var o:=Oyuncu.ben; var p:=o.global_position; if o.olu: return
	if o.is_on_floor() and not catisma() and Engine.get_process_frames()%60==0: kontrol_nok.p=p if o.arac==null else p+o.arac.global_basis.x*2.2
	if a.has("sure") and not bekliyor and a.t not in["koru","bekle"]: sayac-=d; Hud.ben.sure(sayac); if sayac<=0: Hud.ben.sure(-1); basarisiz("Süre doldu"); return
	for k in a.get("koru",[]):
		var n:=Nufus.ben.kisi(k)
		if n and n.olu: basarisiz(Veri.ad(k)+" öldü"); return
	match a.t:
		"git":
			if isaret!=null and p.distance_to(isaret)<float(a.get("r",4.0 if o.arac==null else 7.0)) and (not a.get("arac",0) or o.arac!=null):
				if a.get("inme",0) and o.arac: return
				Hud.ben.sure(-1); ilerle()
		"bin": if o.arac: ilerle()
		"konus":
			if not bekliyor and a.get("yakin",0) and isaret!=null and p.distance_to(isaret)<3.2 and o.arac==null: bekliyor=true; isaret=null; _konusma(a)
			elif not bekliyor and isaret==null:
				var n:=Nufus.ben.kisi(a.kim[0]); if n: isaret=n.global_position
		"dusman","dovus":
			var n:=0; var en=null
			for x in dusmanlar: if is_instance_valid(x) and not x.olu: n+=1; en=x
			Hud.ben.hedef_say(dusmanlar.size()-n,dusmanlar.size()); if en: isaret=en.global_position
			if n==0: Hud.ben.hedef_say(0,0); Hud.ben.sure(-1); Ses.muzik_cal("",0,4); ilerle()
		"bekle","koru":
			sayac-=d; if a.t=="koru": Hud.ben.sure(sayac)
			if sayac<=0: Hud.ben.sure(-1); ilerle()
		"kac": if Nufus.ben.aranma==0: ilerle()
		"takip":
			if takip_a.is_empty() or not is_instance_valid(takip_a.a): basarisiz("Aracı kaybettin"); return
			var c:Arac=takip_a.a; isaret=c.global_position; var u:=p.distance_to(isaret); if u>150: basarisiz("Aracı kaybettin"); return
			if u<16: sayac+=d
			var hd:=float(a.get("yakin_sure",14)); Hud.ben.ilerleme(sayac/hd)
			if sayac>=hd or c.can<45 or not c.kinematik and c.hiz()<1: Hud.ben.ilerleme(-1); takip_a.vm=0.0; var s:=c.surucu(); if s: c.indir(s)
			if sayac>=hd or c.can<45: takip_a={}; Ses.muzik_cal("",0,3); c.uyandir(); ilerle()
