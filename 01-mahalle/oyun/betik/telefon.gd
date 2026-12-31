class_name Telefon extends CanvasLayer
## Oyun içi telefon: rehber, arama, mesaj, harita, kamera, galeri, banka, görev, garaj, ekip, ayar
static var ben:Telefon
var mesgul:=false
var acikmi:=false
var kap:PanelContainer
var ic:VBoxContainer
var gelen_k:PanelContainer
var _yanit:=0
var _zil:=0.0
var hoparlor:=false
signal yanit(k:bool)
func _init()->void:
	ben=self
	layer=8
func _ready()->void:
	process_mode=Node.PROCESS_MODE_PAUSABLE
	var g:=UI.guvenli(get_viewport())
	kap=PanelContainer.new()
	kap.theme=UI.tema()
	var s:=UI.kutu(Color(.045,.05,.06,.98),30,16,5,Color(.18,.18,.2))
	kap.add_theme_stylebox_override("panel",s)
	kap.set_anchors_and_offsets_preset(Control.PRESET_RIGHT_WIDE)
	kap.offset_left=-400-g.z
	kap.offset_right=-g.z-10
	kap.offset_top=24
	kap.offset_bottom=-24
	add_child(kap)
	ic=UI.vk(10)
	kap.add_child(ic)
	kap.visible=false
	gelen_k=PanelContainer.new()
	gelen_k.theme=UI.tema()
	gelen_k.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP)
	gelen_k.offset_left=-260
	gelen_k.offset_right=260
	gelen_k.offset_top=g.y+50
	gelen_k.visible=false
	add_child(gelen_k)
func ac_kapa()->void:
	acikmi=not acikmi
	kap.visible=acikmi
	Hud.ben.dokun.birak()
	Hud.ben.dokun.set_process_unhandled_input(not acikmi)
	var o:=Oyuncu.ben
	if o.arac==null and o.otur_yer==null and not mesgul:
		o.eline_al("telefon" if acikmi else "")
	if acikmi:
		Ses.arayuz("telefon_ac")
		_ana()
	else: Hud.ben._bilgi.visible=true
func _ust(m:String,geri:=true)->void:
	UI.bosalt(ic)
	var h:=UI.hk(8)
	h.add_child(UI.etiket(Dunya.ben.saat_yazi(),18,UI.SOLUK))
	h.add_child(UI.bosluk())
	h.add_child(UI.etiket("Mahalle Hat   %"+str(100-int(Dunya.ben.saat*3)),18,UI.SOLUK))
	ic.add_child(h)
	var b:=UI.hk(8)
	if geri: b.add_child(Hud.ben._kucuk("geri",_ana))
	var l:=UI.etiket(m,30,UI.KIRIK,"700")
	l.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	b.add_child(l)
	b.add_child(Hud.ben._kucuk("kapat",ac_kapa))
	ic.add_child(b)
func _ana()->void:
	_ust("Telefon",false)
	var gr:=GridContainer.new()
	gr.columns=3
	gr.add_theme_constant_override("h_separation",10)
	gr.add_theme_constant_override("v_separation",10)
	var ok=Durum.s.mesaj.filter(func(x): return not x.get("ok",false)).size()
	for q in [["Rehber","kisiler",_rehber],["Arama","arama",_aramalar],["Mesajlar"+(" (%d)"%ok if ok>0 else ""),"mesaj",_mesajlar],["Harita","harita",func(): _ekran("harita")],["Kamera","kamera",_kamera],["Galeri","galeri",_galeri],["Banka","banka",_banka],["Görevler","gorev",func(): _ekran("gorevler")],["Garaj","araba",func(): _ekran("garaj")],["Ekip","kisi",_ekip],["Ayarlar","ayar",func(): _ekran("ayarlar")]]:
		var b:=UI.dugme(q[0],q[2],17,q[1])
		b.custom_minimum_size=Vector2(108,112)
		b.vertical_icon_alignment=VERTICAL_ALIGNMENT_TOP
		b.icon_alignment=HORIZONTAL_ALIGNMENT_CENTER
		b.add_theme_constant_override("icon_max_width",46)
		b.add_theme_stylebox_override("normal",UI.kutu(Color(1,1,1,.07),16,10))
		gr.add_child(b)
	ic.add_child(gr)
func _ekran(a:String)->void:
	ac_kapa()
	Ekranlar.ben.ac(a)
func _liste()->VBoxContainer:
	var v:=UI.vk(6)
	ic.add_child(UI.kaydir(v))
	return v
func _rehber()->void:
	_ust("Rehber")
	var v:=_liste()
	for id in rehber():
		var b:=UI.dugme(Veri.ad(id)+"\n"+Veri.kisi[id].gorev,arama.bind(id),20,"arama")
		b.alignment=HORIZONTAL_ALIGNMENT_LEFT
		v.add_child(b)
static func rehber()->Array:
	var l:Array=Durum.s.sadakat.keys()+["meryem","elif","mecit","tumer","bengu","vedo","nuri","huseyin","memo","selo","zeynep","cemal"]
	for k in ["gokhan","avukat","metin","selin","riza","levent","cengo","burak","nesih","kararli"]:
		if Durum.dusman_mi(k): continue
		if Durum.s.hafiza.has(k) or Durum.s.arama.any(func(x): return x[0]==k): l.append(k)
	return l
func _aramalar()->void:
	_ust("Son Aramalar")
	var v:=_liste()
	if Durum.s.arama.is_empty(): v.add_child(UI.paragraf("Henüz arama yok."))
	var l:Array=Durum.s.arama.duplicate()
	l.reverse()
	for a in l.slice(0,30):
		var b:=UI.dugme("%s\n%s  ·  %s"%[Veri.ad(a[0]),a[1],a[2]],arama.bind(a[0]),19,"arama")
		b.alignment=HORIZONTAL_ALIGNMENT_LEFT
		if a[1]=="Cevapsız": b.add_theme_color_override("font_color",Color(1,.5,.45))
		v.add_child(b)
func _mesajlar()->void:
	_ust("Mesajlar")
	var v:=_liste()
	if Durum.s.mesaj.is_empty(): v.add_child(UI.paragraf("Henüz mesaj yok."))
	var l:Array=Durum.s.mesaj.duplicate()
	l.reverse()
	for m in l.slice(0,40):
		var p:=PanelContainer.new()
		p.add_theme_stylebox_override("panel",UI.kutu(Color(1,1,1,.07) if m.get("ok",false) else Color(.93,.64,.22,.18),10,12))
		var q:=UI.vk(2)
		q.add_child(UI.etiket("%s  ·  %s"%[Veri.ad(m.kim),m.saat],18,UI.KEHRIBAR))
		q.add_child(UI.paragraf(m.m,20,UI.KIRIK))
		p.add_child(q)
		v.add_child(p)
		m.ok=true
static func mesaj_al(kim:String,m:String)->void:
	Durum.s.mesaj.append({"kim":kim,"m":m,"saat":Dunya.ben.saat_yazi(),"ok":false})
	Ses.efekt2("mesaj",-4)
	Durum.bildir(Veri.ad(kim)+": "+m,"mesaj")
func _kamera()->void:
	ac_kapa()
	Hud.ben.visible=false
	var k:=CanvasLayer.new()
	k.layer=20
	var c:=Control.new()
	c.theme=UI.tema()
	k.add_child(UI.tam(c))
	add_child(k)
	var h:=UI.hk(14)
	h.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM)
	h.offset_top=-90
	h.offset_left=-150
	h.offset_right=150
	h.alignment=BoxContainer.ALIGNMENT_CENTER
	c.add_child(h)
	var bit:=func():
		k.queue_free()
		Hud.ben.visible=true
	h.add_child(UI.dugme("Çek",func():
		k.visible=false
		await RenderingServer.frame_post_draw
		var im:=get_viewport().get_texture().get_image()
		DirAccess.make_dir_recursive_absolute("user://Galeri")
		var y:="user://Galeri/%d.jpg"%int(Time.get_unix_time_from_system())
		im.save_jpg(y,.88)
		Durum.s.galeri.append(y)
		Ses.efekt2("deklansor",-3)
		k.visible=true,26,"kamera"))
	h.add_child(UI.dugme("Kapat",bit,26))
func _galeri()->void:
	_ust("Galeri")
	var v:=_liste()
	var l:Array=Durum.s.galeri.filter(func(x): return FileAccess.file_exists(x))
	if l.is_empty(): v.add_child(UI.paragraf("Kamera ile çektiğin kareler burada durur."))
	l.reverse()
	for y in l.slice(0,16):
		var im:=Image.load_from_file(y)
		if im==null: continue
		im.resize(340,int(340.0*im.get_height()/im.get_width()))
		var t:=TextureRect.new()
		t.texture=ImageTexture.create_from_image(im)
		v.add_child(t)
		v.add_child(UI.dugme("Sil",func():
			DirAccess.remove_absolute(y)
			Durum.s.galeri.erase(y)
			_galeri(),18))
func _banka()->void:
	_ust("Banka")
	var v:=_liste()
	v.add_child(UI.etiket("Hesap",20,UI.SOLUK))
	v.add_child(UI.etiket(Veri.para(Durum.s.banka),40,UI.KIRIK,"700"))
	v.add_child(UI.etiket("Cebindeki: "+Veri.para(Durum.s.para),20,UI.SOLUK))
	for n in [500,5000]:
		var h:=UI.hk(8)
		for q in [["Yatır",1],["Çek",-1]]:
			var b:=UI.dugme("%s %s"%[q[0],Veri.para(n)],func():
				var x:int=mini(n,int(Durum.s.para) if q[1]>0 else int(Durum.s.banka))
				Durum.s.banka+=x*q[1]
				Durum.para_ekle(-x*q[1])
				_banka(),19)
			b.size_flags_horizontal=Control.SIZE_EXPAND_FILL
			h.add_child(b)
		v.add_child(h)
	v.add_child(UI.etiket("Emlak",26,UI.KEHRIBAR,"700"))
	for m in Ekranlar.MULK:
		var var_mi:bool=m[0] in Durum.s.evler or m[0] in Durum.s.garajlar
		var b:=UI.dugme(m[1]+("\nSenin" if var_mi else "\n"+Veri.para(m[2])),func():
			if Durum.s.para+Durum.s.banka<m[2]:
				Durum.bildir("Paran yetmiyor.")
				return
			var c:=mini(Durum.s.para,m[2])
			Durum.para_ekle(-c)
			Durum.s.banka-=m[2]-c
			(Durum.s.garajlar if m[3]=="garaj" else Durum.s.evler).append(m[0])
			Durum.bildir(m[1]+" artık senin.")
			Ekranlar.isaret=Dunya.ben.nokta(m[4])
			_banka(),19,"ev")
		b.alignment=HORIZONTAL_ALIGNMENT_LEFT
		b.disabled=var_mi
		v.add_child(b)
func _ekip()->void:
	_ust("Ekip")
	var v:=_liste()
	for id in Durum.s.sadakat:
		var e:=Nufus.ben.ekip_uyesi(id)
		var h:=UI.hk(8)
		var l:=UI.etiket("%s\nSadakat %%%d"%[Veri.ad(id),Durum.s.sadakat.get(id,50)],20)
		l.size_flags_horizontal=Control.SIZE_EXPAND_FILL
		h.add_child(l)
		if e: h.add_child(UI.dugme("Eve gönder",func(): Nufus.ben.ekipten_cikar(id); _ekip(),18))
		else: h.add_child(UI.dugme("Çağır",arama.bind(id),18,"arama"))
		v.add_child(h)
# ------------------------------------------------ aramalar
func arama(id:String)->void:
	if Nufus.ben.silahsiz: Durum.bildir("Telefonun emanette. Buradan kimseyi arayamazsın."); return
	if mesgul or Diyalog.ben.aktif: return
	mesgul=true
	if acikmi: ac_kapa()
	Hud.ben.gorusme_basladi(Veri.ad(id)+" aranıyor")
	Ses.efekt2("caliyor",-10,"Telefon")
	await get_tree().create_timer(2.6).timeout
	var g:=Dunya.ben.saat
	var ac:=not(g>1.5 and g<6.0) and randf()>.08
	Durum.s.arama.append([id,"Giden" if ac else "Yanıt yok",Dunya.ben.saat_yazi()])
	if not ac:
		Hud.ben.gorusme_bitti()
		mesgul=false
		get_tree().create_timer(6).timeout.connect(func(): mesaj_al(id,"Müsait değildim, bir şey mi oldu?"))
		return
	Hud.ben.gorusme_basladi(Veri.ad(id))
	var D:=Diyalog.ben
	D.aktif=true
	Oyuncu.ben.eline_al("telefon")
	if Oyuncu.ben.arac==null: D._tel_poz(Oyuncu.ben)
	var s:=Sohbet.sec("savas","telefon")
	if s!="": await D._soyle("savas",s,"",[],"tel")
	s=Sohbet.sec(id,"telefon")
	if s=="": s=Sohbet.sec(id,"selam")
	if s!="": await D._soyle(id,s,"",[],"tel")
	while true:
		var l:=["Ne var ne yok?"]
		if Durum.s.sadakat.has(id): l.append("Yanıma gel")
		if id=="cemal": l.append("Taksi gönder")
		if id=="nuri": l.append("Aracımı getir")
		l.append("Kapat")
		Hud.ben.secenek(l)
		var c:String=l[await D.secildi]
		if c=="Ne var ne yok?":
			s=Sohbet.sec(id,"sohbet")
			if s!="": await D._soyle(id,s,"",[],"tel")
			continue
		if c=="Yanıma gel":
			var kv:=Nufus.ben.gecimsiz(id)
			if kv!="": Durum.bildir("%s, %s varken gelmez"%[Veri.ad(id),Veri.ad(kv)])
			var red:bool=int(Durum.s.sadakat[id])<25 or kv!=""
			s=Sohbet.sec(id,"red" if red else "tamam")
			if s!="": await D._soyle(id,s,"",[],"tel")
			if not red: Nufus.ben.ekibe_al(id)
		elif c=="Taksi gönder": Ekranlar.ben.ac("taksi")
		elif c=="Aracımı getir": Ekranlar.ben.ac("garaj")
		else:
			s=Sohbet.sec(id,"veda")
			if s!="": await D._soyle(id,s,"",[],"tel")
		break
	_bitir()
	D.aktif=false
func _bitir()->void:
	Ses.telefon_sus()
	Hud.ben.gorusme_bitti()
	Hud.ben.altyazi_sil()
	Oyuncu.ben.eline_al("")
	Oyuncu.ben.poz.eller.clear()
	mesgul=false
func hoparlor_degis()->void:
	hoparlor=not hoparlor
	var b:=AudioServer.get_bus_index("Telefon")
	for i in AudioServer.get_bus_effect_count(b): AudioServer.set_bus_effect_enabled(b,i,not hoparlor)
	Hud.ben.uyar("Hoparlör açık" if hoparlor else "Hoparlör kapalı")
func gelen(id:String,israr:=2)->bool:
	while Diyalog.ben.aktif or mesgul: await get_tree().process_frame
	mesgul=true
	if Diyalog.ben.hizli:
		mesgul=false
		return true
	for d in israr:
		_yanit=0
		UI.bosalt(gelen_k)
		var v:=UI.vk(12)
		var h:=UI.hk(10)
		h.add_child(UI.etiket(Veri.ad(id),34,UI.KIRIK,"700"))
		h.add_child(UI.bosluk())
		h.add_child(UI.etiket("arıyor…",22,UI.SOLUK))
		v.add_child(h)
		var b:=UI.hk(12)
		var r:=UI.dugme("Reddet",func(): _yanit=-1,24,"kapat")
		r.add_theme_stylebox_override("normal",UI.kutu(Color(.62,.14,.1),6,12))
		var k:=UI.dugme("Aç",func(): _yanit=1,24,"arama")
		k.add_theme_stylebox_override("normal",UI.kutu(Color(.18,.5,.22),6,12))
		for x in [r,k]:
			x.size_flags_horizontal=Control.SIZE_EXPAND_FILL
			b.add_child(x)
		v.add_child(b)
		gelen_k.add_child(v)
		gelen_k.visible=true
		var t:=0.0
		var z:=0.0
		while _yanit==0 and t<15.0:
			var dt:=get_process_delta_time()
			t+=dt
			z-=dt
			if z<=0:
				z=2.9
				Ses.efekt2("zil",-5)
				Hud.titret(300)
			await get_tree().process_frame
		gelen_k.visible=false
		Ses.zil_sus()
		if _yanit==1:
			Durum.s.arama.append([id,"Gelen",Dunya.ben.saat_yazi()])
			mesgul=false
			return true
		Durum.s.arama.append([id,"Reddedildi" if _yanit<0 else "Cevapsız",Dunya.ben.saat_yazi()])
		if d<israr-1: await get_tree().create_timer(7).timeout
	mesgul=false
	return false
func gorus(id:String,satir:Array)->void:
	mesgul=true
	Hud.ben.gorusme_basladi(Veri.ad(id))
	if Oyuncu.ben.otur_yer!=null: Oyuncu.ben.kalk_oturma()
	await Diyalog.ben.baslat(satir,[],id)
	mesgul=false
