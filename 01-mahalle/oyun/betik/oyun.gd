class_name Oyun extends Node3D
## Oyun sahnesi: dünyayı, oyuncuyu ve tüm sistemleri kurar; kayıt ve ölüm akışını yönetir
static var ben:Oyun
var dunya:Dunya
var arac_kayit:Array=[] # Durum.s.araclar ile aynı sıra: Arac ya da null
var _t:=0.0
var _oldu:=false
var _oto:=90.0
var _ek_t:=20.0
func _init()->void: ben=self
func _ready()->void:
	Ses.muzik_cal("",0,2)
	dunya=Dunya.new()
	add_child(dunya)
	var s:Dictionary=Durum.s
	dunya.saat=float(s.saat)
	dunya.gun=int(s.gun)
	dunya.hava_ayarla(str(s.hava),true)
	var p:Vector3=dunya.nokta("ev_yatak")+Vector3(0,.1,0)
	if s.konum!=null: p=Vector3(s.konum[0],s.konum[1]+.15,s.konum[2])
	dunya.hazirla(p)
	var n:=Nufus.new()
	add_child(n)
	var o:=Oyuncu.new()
	add_child(o)
	o.global_position=p
	o.kur()
	o.yon=float(s.yon)
	o.rotation.y=o.yon
	o.iz_konum=p
	dunya.odak=o
	var k:=Kamera.new()
	add_child(k)
	k.oyuncu=o
	k.yaw=o.yon+PI
	add_child(Diyalog.new())
	add_child(Ekranlar.new())
	add_child(Hud.new())
	add_child(Telefon.new())
	add_child(SesKomut.new())
	add_child(Gorev.new())
	o.oldu.connect(_olum)
	Gorev.ben.bitti.connect(_gorev_bitti)
	for i in s.araclar.size(): arac_kayit.append(null)
	if arac_kayit.size()>0: _arac_koy(0,dunya.nokta("ev_arac"),dunya.nokta_yon("ev_arac"))
	_noktalar()
	get_tree().create_timer(1.2).timeout.connect(_basla)
func _basla()->void:
	for id in Durum.s.ekip.duplicate():
		Nufus.ben.ekibe_al(id,Oyuncu.ben.global_position+Vector3(randf_range(-1.5,1.5),.1,randf_range(-1.5,1.5)))
	if Durum.serbest: return
	if Durum.s.gorev!="" and Veri.gorevler.has(Durum.s.gorev):
		var ad:=int(Durum.s.adim)
		Gorev.ben.baslat(Durum.s.gorev,ad)
	else: Gorev.ben.teklif_t=2.0
func _arac_koy(i:int,p:Vector3,y:float)->Arac:
	if arac_kayit[i]!=null and is_instance_valid(arac_kayit[i]): arac_kayit[i].queue_free()
	var k:Dictionary=Durum.s.araclar[i]
	var a:=Arac.new().kur(k.tip,Veri.renkler[k.renk],int(k.jant))
	a.position=p+Vector3(0,.08,0)
	a.rotation.y=y
	Nufus.ben.add_child(a)
	a.sahip="oyuncu"
	a.kayit=k
	a.yakit=k.yakit
	a.can=maxf(35,k.can)
	a.cam_film(k.film)
	a.yukseklik(k.yuk)
	arac_kayit[i]=a
	a.park()
	return a
func arac_getir(i:int)->void:
	while arac_kayit.size()<Durum.s.araclar.size(): arac_kayit.append(null)
	var o:=Oyuncu.ben.global_position
	var en=null
	var m:=1e9
	for q in dunya.J.park:
		var u:=Vector2(q[0]-o.x,q[2]-o.z).length()
		var dolu:=false
		for a in get_tree().get_nodes_in_group("arac"): if Vector2(a.global_position.x-q[0],a.global_position.z-q[2]).length()<3.4: dolu=true
		if u<m and not dolu:
			m=u
			en=q
	if en==null: return
	_arac_koy(i,Vector3(en[0],en[1],en[2]),en[3])
	Ekranlar.isaret=Vector3(en[0],0,en[2])
	Durum.bildir("Aracın %d metre ileride, haritada işaretli."%m)
func araclari_guncelle()->void:
	for i in arac_kayit.size():
		var a=arac_kayit[i]
		if a==null or not is_instance_valid(a): continue
		var k:Dictionary=Durum.s.araclar[i]
		a.boya(Veri.renkler[k.renk])
		a.cam_film(k.film)
		a.jant_tak(int(k.jant))
		a.yukseklik(k.yuk)
		if k.can>a.can:
			a.can=k.can
			if a.duman:
				a.duman.queue_free()
				a.duman=null
func durumu_yaz()->void:
	var o:=Oyuncu.ben
	var s:Dictionary=Durum.s
	var p:=o.global_position
	if o.arac: p=o.arac._inis("surucu")
	s.konum=[p.x,p.y,p.z]
	s.yon=o.yon if o.arac==null else o.arac.global_rotation.y
	s.can=maxf(20,o.can)
	s.zirh=o.zirh
	s.saat=dunya.saat
	s.gun=dunya.gun
	s.hava=dunya.hava
	s.yer=dunya.bolge_adi(p)
	s.serbest=Durum.serbest
	for i in arac_kayit.size():
		var a=arac_kayit[i]
		if a!=null and is_instance_valid(a):
			s.araclar[i].yakit=a.yakit
			s.araclar[i].can=a.can
func _nokta(ad:String,yazi:String,ekran:String,kim:="",r:=1.8,ofs:=Vector3.ZERO)->void:
	var n:=Node3D.new()
	add_child(n)
	n.position=dunya.nokta(ad)+ofs
	n.add_to_group("etkilesim")
	n.set_meta("ad",yazi)
	n.set_meta("ekran",ekran)
	n.set_meta("kim",kim)
	n.set_meta("r",r)
func _noktalar()->void:
	_nokta("ev_yatak","Uyu","uyku")
	_nokta("pazar","Giyim tezgâhı","dukkan","pazar",2.6)
	_nokta("galeri_satici","Araçlara bak","dukkan","galeri",2.6)
	_nokta("benzinlik_tezgah","Alışveriş","dukkan","benzin",2.2)
	_nokta("pompa","Benzin al","dukkan","benzin",7.0)
	var i:=0
	for g in dunya.J.ganimet:
		i+=1
		if "ganimet%d"%i in Durum.s.hafiza.get("yer",[]): continue
		var n:=Node3D.new()
		add_child(n)
		n.position=Vector3(g[0],g[1],g[2])
		var m:=(load("res://varliklar/silah/%s.glb"%["mermi","ilkyardim","canta"][i%3]) as PackedScene).instantiate()
		n.add_child(m)
		n.add_to_group("etkilesim")
		n.set_meta("ad","Al")
		n.set_meta("ganimet",i)
func ganimet_al(n:Node3D)->void:
	var i:int=n.get_meta("ganimet")
	Durum.hatirla("yer","ganimet%d"%i)
	match i%3:
		0:
			var t:String=["9mm","7.62","12ga","5.56"][i%4]
			Durum.mermi_ekle(t,30)
			Durum.bildir("30 "+Veri.mermi_fiyat[t][0])
		1:
			Durum.esya_ekle("ilkyardim")
			Durum.bildir("İlk yardım çantası")
		2:
			Durum.para_ekle(150+i*40,"Bulduğun para")
	Ses.efekt2("al",-4)
	n.remove_from_group("etkilesim")
	n.queue_free()
	Hud.ben.yenile()
func _olum(_k:Karakter)->void:
	if _oldu: return
	_oldu=true
	Ses.muzik_cal("",0,2)
	await get_tree().create_timer(3.0).timeout
	_oldu=false
	Ekranlar.ben.basarisiz("Vuruldun")
func hastanede_uyan()->void:
	Oyuncu.ben.dirilt(100)
	Nufus.ben.aranma_sifirla()
	await Hud.ben.karart("Adana Devlet Hastanesi")
	Gorev.ben._isinla(dunya.nokta("hastane_on"))
	Durum.para_ekle(-mini(200,Durum.s.para),"Hastane masrafı")
func _gorev_bitti(q:String)->void:
	durumu_yaz()
	Durum.kaydet()
	if Veri.gorev_sira.size()>0 and q==Veri.gorev_sira[-1]:
		await get_tree().create_timer(5).timeout
		Durum.bildir("Hikâye bitti. Mahalle artık senin, serbestçe dolaşabilirsin.")
func _notification(w:int)->void:
	if w in[NOTIFICATION_APPLICATION_PAUSED,NOTIFICATION_WM_GO_BACK_REQUEST,NOTIFICATION_WM_CLOSE_REQUEST,NOTIFICATION_APPLICATION_FOCUS_OUT]:
		if Oyuncu.ben and is_inside_tree() and not Oyuncu.ben.olu:
			durumu_yaz()
			Durum.kaydet()
func _process(d:float)->void:
	Durum.s.sure+=d
	_oto-=d
	if _oto<0 and not Gorev.catisma() and not Oyuncu.ben.olu:
		_oto=90
		durumu_yaz()
		Durum.kaydet()
	_ek_t-=d
	if _ek_t<0:
		_ek_t=randf_range(28,60)
		_kendiliginden()
	_t-=d
	if _t<0:
		_t=.5
		_ortam()
func _kendiliginden()->void: # ekip ve mahalleli kendiliğinden laf atar
	if Diyalog.ben.aktif or Telefon.ben.mesgul or Gorev.catisma(): return
	var o:=Oyuncu.ben.global_position
	var l:=[]
	for k in get_tree().get_nodes_in_group("karakter"):
		if k is Npc and k.konusulur() and k.global_position.distance_to(o)<(9 if k.takim==1 else 5) and not k.konusuyor and Veri.kisi.get(k.kimlik,{}).get("yas",0)>0: l.append(k)
	if l.is_empty(): return
	var k:Npc=l.pick_random()
	k.soyle_gunluk("arac" if k.arac and Veri.gunluk.get(k.kimlik,{}).has("arac") else "sohbet")
func _ortam()->void:
	var g:=dunya.gece_orani()
	var ic:=dunya.iceride(Oyuncu.ben.global_position)
	var k:=-9.0 if ic else 0.0
	var ar:=Oyuncu.ben.arac!=null
	Ses.ortam_ayarla("sehir_gunduz",lerpf(-14,-60,g)+k-(6 if ar else 0))
	Ses.ortam_ayarla("sehir_gece",lerpf(-60,-15,g)+k)
	Ses.ortam_ayarla("yagmur",(-8 if not ic else -18) if dunya.yagmur>.1 else -60)
	var kh:=Oyuncu.ben.global_position.distance_to(dunya.nokta("kahve_ic"))
	Ses.ortam_ayarla("kahve",lerpf(-14,-55,clampf(kh/26,0,1)))
func _exit_tree()->void:
	Ses.ortam_sus()
	Oyuncu.ben=null
	Kamera.ben=null
	Nufus.ben=null
	Gorev.ben=null
	Hud.ben=null
	Diyalog.ben=null
	Telefon.ben=null
	Ekranlar.ben=null
	SesKomut.ben=null
	Dunya.ben=null

func tutuklandi()->void:
	var ceza:=mini(Durum.s.para,250*Nufus.ben.aranma)
	Nufus.ben.aranma_sifirla()
	var o:=Oyuncu.ben
	o.kontrol=false
	if Gorev.ben.id!="" and Gorev.ben.a.get("t","") in ["kac","dusman","takip","koru"]:
		o.kontrol=true
		Gorev.ben.basarisiz("Polis yakaladı")
		return
	await Hud.ben.karart("Gözaltına alındın")
	Gorev.ben._isinla(dunya.nokta("karakol_on"))
	Durum.para_ekle(-ceza,"Para cezası")
	o.kontrol=true
