class_name Ekranlar extends CanvasLayer
## Tam ekran menüler: duraklat, harita, envanter, karakterler, garaj, ayarlar, kayıtlar, görevler, dükkânlar
static var ben:Ekranlar
static var isaret=null # oyuncunun haritada koyduğu işaret
const MULK:=[["ev_tayfun_ust","Yukarı Hürriyet'te Daire",85000,"ev","ev_0_140_1_kapi"],["villa2","Villa",650000,"ev","villa2_on"],["garaj0","Tek Araçlık Garaj",18000,"garaj","garaj0_on"],["garaj1","Köşe Garaj",24000,"garaj","garaj1_on"],["garaj2","Geniş Garaj",38000,"garaj","garaj2_on"]]
const HIKAYE:=["savas","cio","ozgur","cihat","cengo","burak","tumer","anafor","berto","vedo","bilo","garip","nesih","cabbar","cemo","azad","ozi","zahit","sero","salih","gokhan","irfo","yildirim","kararli","sami","avukat","mecit","bengu","necip","emre","meryem","elif","zeynep","riza","okan","polis2","memo","selo","huseyin","nuri","yusuf","cemal","sukru","selin","levent","battal","cevdet","cakal","sansar","metin","dozer"]
var kok:Control
var govde:Control
var acik:=""
var geri_yigin:=[]
var menu_kipi:=false # ana menüden açıldı
var v3:SubViewport
var v3_model:Node3D
var v3_kam:Camera3D
var v3_aci:=0.0
var v3_uz:=2.6
var v3_y:=1.0
var _don:=false
func _init()->void:
	ben=self
	layer=10
func _ready()->void:
	process_mode=Node.PROCESS_MODE_ALWAYS
	kok=Control.new()
	kok.theme=UI.tema()
	add_child(UI.tam(kok))
	kok.visible=false
func ac(a:String,geri:=false)->void:
	if not geri and acik!="" and acik!=a: geri_yigin.append(acik)
	if acik=="" and not menu_kipi:
		Hud.ben.dokun.birak()
		get_tree().paused=true
	acik=a
	_v3_kapat()
	UI.bosalt(kok)
	kok.visible=true
	var z:=ColorRect.new()
	z.color=Color(.035,.037,.045,.97 if a in["harita","garaj","karakterler"] else .9)
	kok.add_child(UI.tam(z))
	call("_"+a)
func kapat()->void:
	_v3_kapat()
	if geri_yigin.size()>0:
		ac(geri_yigin.pop_back(),true)
		return
	acik=""
	kok.visible=false
	UI.bosalt(kok)
	get_tree().paused=false
	if menu_kipi:
		menu_don.emit()
	else: Hud.ben.yenile()
signal menu_don
func kapat_hepsi()->void:
	geri_yigin.clear()
	kapat()
func _cerceve(b:String,ek:Array=[])->Control:
	var g:=UI.guvenli(get_viewport())
	var v:=UI.vk(12)
	UI.tam(v)
	v.offset_left=g.x+14
	v.offset_right=-g.z-14
	v.offset_top=g.y+4
	v.offset_bottom=-g.w
	kok.add_child(v)
	var h:=UI.hk(14)
	var gb:=UI.dugme("",kapat,26,"geri")
	gb.custom_minimum_size=Vector2(58,54)
	h.add_child(gb)
	h.add_child(UI.etiket(b,40,UI.KIRIK,"anton"))
	h.add_child(UI.bosluk())
	for e in ek: h.add_child(e)
	if not menu_kipi: h.add_child(UI.etiket(Veri.para(Durum.s.para),28,Color(.74,.88,.62),"700"))
	v.add_child(h)
	govde=UI.hk(22)
	govde.size_flags_vertical=Control.SIZE_EXPAND_FILL
	v.add_child(govde)
	return govde
func _sutun(gen:=0.0)->VBoxContainer:
	var v:=UI.vk(9)
	var s:=UI.kaydir(v)
	if gen>0:
		s.custom_minimum_size.x=gen
		s.size_flags_horizontal=Control.SIZE_FILL
	govde.add_child(s)
	return v
# ------------------------------------------------ duraklat
func _duraklat()->void:
	var g:=UI.guvenli(get_viewport())
	var v:=UI.vk(8)
	v.set_anchors_and_offsets_preset(Control.PRESET_LEFT_WIDE)
	v.offset_left=g.x+50
	v.offset_right=g.x+430
	v.offset_top=26
	v.offset_bottom=-20
	v.alignment=BoxContainer.ALIGNMENT_CENTER
	kok.add_child(v)
	v.add_child(UI.etiket("Mola",60,UI.KIRIK,"anton"))
	for q in [["Devam et",kapat_hepsi],["Harita",ac.bind("harita")],["Envanter",ac.bind("envanter")],["Karakterler",ac.bind("karakterler")],["Görevler",ac.bind("gorevler")],["Garaj",ac.bind("garaj")],["Kayıtlar",ac.bind("kayitlar")],["Ayarlar",ac.bind("ayarlar")],["Ana menü",_ana_menu]]:
		var b:=UI.dugme(q[0],q[1],25)
		b.alignment=HORIZONTAL_ALIGNMENT_LEFT
		b.custom_minimum_size.y=52
		v.add_child(b)
	var r:=UI.vk(10)
	r.set_anchors_and_offsets_preset(Control.PRESET_CENTER_RIGHT)
	r.offset_left=-560-g.z
	r.offset_right=-50-g.z
	r.offset_top=-150
	kok.add_child(r)
	r.add_child(UI.etiket(Durum.s.yer+"  ·  "+Dunya.ben.saat_yazi()+"  ·  %d. gün"%Dunya.ben.gun,24,UI.KEHRIBAR))
	r.add_child(UI.etiket(Gorev.ben.g.get("ad","Serbest dolaşım") if Gorev.ben.id!="" else "Aktif görev yok",44,UI.KIRIK,"700"))
	r.add_child(UI.paragraf(Hud.ben.l_hedef.text,24))
	var b:Array=Durum.s.biten
	r.add_child(UI.paragraf("Ana görev %d / %d    Yan görev %d / %d\nMahalledeki itibarın: %d    Yol: %.1f km"%[b.filter(func(x): return x in Veri.gorev_sira).size(),Veri.gorev_sira.size(),b.filter(func(x): return x in Veri.yan_sira).size(),Veri.yan_sira.size(),Durum.s.itibar,Durum.s.istatistik.km],22))
	if Gorev.ben.id!="" and Gorev.ben.g.get("tur","")=="yan": r.add_child(UI.dugme("Görevden vazgeç",func():
		kapat_hepsi()
		Gorev.ben.vazgec(),20))
func _ana_menu()->void:
	Oyun.ben.durumu_yaz()
	Durum.kaydet()
	get_tree().paused=false
	get_tree().change_scene_to_file("res://sahneler/anamenu.tscn")
# ------------------------------------------------ harita
var h_ol:=.62
var h_kay:=Vector2.ZERO
var h_c:Control
func _harita()->void:
	var oyunda:=not menu_kipi
	_cerceve("Harita",[UI.dugme("İşareti kaldır",func():
		isaret=null
		h_c.queue_redraw(),20)])
	h_c=Control.new()
	h_c.clip_contents=true
	h_c.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	govde.add_child(h_c)
	var K:=2048.0/760.0
	var p:Vector3=Oyuncu.ben.global_position if oyunda else Vector3(-60,0,-20)
	h_kay=Vector2((p.x+380)*K,(p.z+380)*K)
	h_c.draw.connect(_harita_ciz)
	h_c.gui_input.connect(_harita_girdi)
	var s:=HSlider.new()
	s.min_value=.3
	s.max_value=1.6
	s.step=.01
	s.value=h_ol
	s.custom_minimum_size=Vector2(260,46)
	s.position=Vector2(20,14)
	s.value_changed.connect(func(x):
		h_ol=x
		h_c.queue_redraw())
	h_c.add_child(s)
	var v:=_sutun(330)
	v.add_child(UI.paragraf("Bir noktaya dokun, işaret koy. Sürükleyerek gez."))
	for q in [["Ev","ev_arac"],["Dostlar Kahvehanesi","kahve_on"],["Nuri Usta Oto Tamir","tamirci_on"],["Memo Usta Kebap","kebap_on"],["Bakkal","bakkal_on"],["Berber Selo","berber_on"],["Pazar (Giyim)","pazar"],["Hastane","hastane_on"],["Polis Merkezi","karakol_on"],["Benzinlik","benzinlik"],["Oto Galeri","galeri_on"],["Garajlar","garaj0_on"],["Depolar (Metin)","Depo 8_on"],["Spor Tesisi","saha_on"]]:
		var b:=UI.dugme(q[0],func():
			isaret=_nk(q[1])
			h_kay=Vector2((isaret.x+380)*K,(isaret.z+380)*K)
			h_c.queue_redraw(),21)
		b.alignment=HORIZONTAL_ALIGNMENT_LEFT
		v.add_child(b)
func _nk(a:String)->Vector3:
	return Dunya.ben.nokta(a)
func _harita_girdi(e:InputEvent)->void:
	if e is InputEventScreenDrag or (e is InputEventMouseMotion and e.button_mask>0 and not DisplayServer.is_touchscreen_available()):
		h_kay=(h_kay-e.relative/h_ol).clamp(Vector2.ZERO,Vector2(2048,2048))
		h_c.set_meta("s",h_c.get_meta("s",0.0)+e.relative.length())
		h_c.queue_redraw()
	elif e is InputEventMouseButton:
		if e.pressed: h_c.set_meta("s",0.0)
		elif h_c.get_meta("s",0.0)<14:
			var q:Vector2=(e.position-h_c.size/2)/h_ol+h_kay
			var K:=2048.0/760.0
			isaret=Vector3(q.x/K-380,0,q.y/K-380)
			Ses.arayuz()
			h_c.queue_redraw()
func _harita_ciz()->void:
	var t:=Dunya.HARITA
	var K:=2048.0/760.0
	var c:=h_c.size/2
	h_c.draw_rect(Rect2(Vector2.ZERO,h_c.size),Color(.10,.115,.12))
	h_c.draw_texture_rect(t,Rect2(c-h_kay*h_ol,Vector2(2048,2048)*h_ol),false)
	var yer:=func(x:float,z:float)->Vector2: return c+(Vector2((x+380)*K,(z+380)*K)-h_kay)*h_ol
	var f:=UI.yazi("600")
	var gor:={}
	for b in Dunya.ben.J.bolge:
		if b[0] in gor: continue
		gor[b[0]]=1
		var q:Vector2=yer.call((b[1]+b[3])/2.0,(b[2]+b[4])/2.0)
		h_c.draw_string_outline(f,q-Vector2(150,0),b[0],HORIZONTAL_ALIGNMENT_CENTER,300,19,5,Color(0,0,0,.75))
		h_c.draw_string(f,q-Vector2(150,0),b[0],HORIZONTAL_ALIGNMENT_CENTER,300,19,UI.KIRIK)
	if isaret!=null:
		var q:Vector2=yer.call(isaret.x,isaret.z)
		h_c.draw_circle(q,9,Color(.5,.9,.6))
		h_c.draw_arc(q,14,0,TAU,24,Color(.5,.9,.6),2)
	if menu_kipi: return
	if Gorev.ben.isaret!=null:
		var q:Vector2=yer.call(Gorev.ben.isaret.x,Gorev.ben.isaret.z)
		h_c.draw_colored_polygon(PackedVector2Array([q+Vector2(0,-13),q+Vector2(13,0),q+Vector2(0,13),q+Vector2(-13,0)]),UI.KEHRIBAR)
	var o:=Oyuncu.ben.global_position
	var q:Vector2=yer.call(o.x,o.z)
	var y=Oyuncu.ben.yon if Oyuncu.ben.arac==null else Oyuncu.ben.arac.global_rotation.y
	var d:=Vector2(sin(y),cos(y))
	var s:=Vector2(-d.y,d.x)
	h_c.draw_colored_polygon(PackedVector2Array([q+d*18,q-d*11+s*11,q-d*5,q-d*11-s*11]),Color.WHITE)
# ------------------------------------------------ envanter
func _envanter()->void:
	_cerceve("Envanter")
	var a:=_sutun()
	a.add_child(UI.etiket("Silahlar",28,UI.KEHRIBAR,"700"))
	if Durum.s.silahlar.is_empty(): a.add_child(UI.paragraf("Üzerinde silah yok."))
	for id in Durum.s.silahlar:
		var v:Dictionary=Veri.silah[id]
		var h:=UI.hk(8)
		var l:=UI.etiket(v.ad+("   %d / %d"%[Durum.s.silahlar[id],Durum.s.mermi.get(v.mermi,0)] if v.mermi!="" else ""),23)
		l.size_flags_horizontal=Control.SIZE_EXPAND_FILL
		h.add_child(l)
		var y:=Durum.yuva_no(v.tur)
		if menu_kipi:
			a.add_child(h)
			continue
		if Durum.s.yuvalar[y]!=id: h.add_child(UI.dugme("Kuşan",func():
			if Oyuncu.ben.silah_id==Durum.s.yuvalar[y]: Oyuncu.ben.silah_tak("")
			Durum.s.yuvalar[y]=id
			ac("envanter",true),19))
		else: h.add_child(UI.etiket("Kuşanıldı",19,UI.YESIL))
		for e in ["susturucu","durbun"]:
			if v.tur in["yakin","bomba","pompali"] or (e=="durbun" and v.tur in["tabanca","altipatlar"]): continue
			var tk:Array=Durum.s.ek.get(id,[])
			if e in tk: h.add_child(UI.dugme("− "+Veri.esya[e][0],func():
				tk.erase(e)
				Durum.s.ek[id]=tk
				Durum.esya_ekle(e)
				ac("envanter",true),18))
			elif int(Durum.s.esya.get(e,0))>0: h.add_child(UI.dugme("+ "+Veri.esya[e][0],func():
				tk.append(e)
				Durum.s.ek[id]=tk
				Durum.esya_ekle(e,-1)
				ac("envanter",true),18))
		h.add_child(UI.dugme("Bırak",func():
			if Oyuncu.ben.silah_id==id: Oyuncu.ben.silah_tak("")
			Durum.s.silahlar.erase(id)
			for i in 4: if Durum.s.yuvalar[i]==id: Durum.s.yuvalar[i]=""
			ac("envanter",true),18))
		a.add_child(h)
	var b:=_sutun(520)
	b.add_child(UI.etiket("Eşyalar",28,UI.KEHRIBAR,"700"))
	b.add_child(UI.paragraf("Çanta: %s    Kask: %s    Yelek: %%%d"%["var" if Durum.s.canta else "yok","var" if Durum.s.kask else "yok",int(Durum.s.zirh if menu_kipi else Oyuncu.ben.zirh)]))
	var n:=0
	for id in Durum.s.esya:
		if int(Durum.s.esya[id])<=0: continue
		n+=1
		var h:=UI.hk(8)
		var l:=UI.etiket("%s  ×%d"%[Veri.esya[id][0],Durum.s.esya[id]],23)
		l.size_flags_horizontal=Control.SIZE_EXPAND_FILL
		h.add_child(l)
		if id not in["susturucu","durbun","benzin"] and not menu_kipi: h.add_child(UI.dugme("Giy" if id in["yelek","kask","canta"] else "Kullan",func():
			Oyuncu.ben.esya_kullan(id)
			ac("envanter",true),19))
		b.add_child(h)
	if n==0: b.add_child(UI.paragraf("Çantan boş."))
	b.add_child(UI.etiket("Mermi",28,UI.KEHRIBAR,"700"))
	for m in Durum.s.mermi: if int(Durum.s.mermi[m])>0 and Veri.mermi_fiyat.has(m): b.add_child(UI.etiket("%s  ×%d"%[Veri.mermi_fiyat[m][0],Durum.s.mermi[m]],22,UI.SOLUK))
# ------------------------------------------------ 3B vitrin
func _v3_kapat()->void:
	if v3 and is_instance_valid(v3): v3.queue_free()
	v3=null
	v3_model=null
func _vitrin(tur:String)->Control:
	var sc:=SubViewportContainer.new()
	sc.stretch=true
	sc.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	sc.size_flags_vertical=Control.SIZE_EXPAND_FILL
	var zg:=TextureRect.new()
	var gt:=GradientTexture2D.new()
	var gr:=Gradient.new()
	gr.colors=PackedColorArray([Color(.33,.32,.33),Color(.06,.062,.07)])
	gt.gradient=gr
	gt.fill=GradientTexture2D.FILL_RADIAL
	gt.fill_from=Vector2(.5,.55)
	gt.fill_to=Vector2(1.05,.55)
	zg.texture=gt
	zg.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	zg.show_behind_parent=true
	zg.mouse_filter=Control.MOUSE_FILTER_IGNORE
	sc.add_child(UI.tam(zg))
	v3=SubViewport.new()
	v3.own_world_3d=true
	v3.msaa_3d=Viewport.MSAA_4X
	v3.transparent_bg=true
	sc.add_child(v3)
	var we:=WorldEnvironment.new()
	var e:=Environment.new()
	e.background_mode=Environment.BG_COLOR
	e.background_color=Color(0,0,0,0)
	e.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	e.ambient_light_color=Color(.62,.66,.75)
	e.ambient_light_energy=1.5
	e.tonemap_mode=Environment.TONE_MAPPER_FILMIC
	we.environment=e
	v3.add_child(we)
	for q in [[Vector3(-.5,-.6,0),Color(1,.9,.76),2.6],[Vector3(-.25,2.5,0),Color(.6,.75,1),3.2]]:
		var l:=DirectionalLight3D.new()
		l.rotation=q[0]
		l.light_color=q[1]
		l.light_energy=q[2]
		v3.add_child(l)
	v3_kam=Camera3D.new()
	v3_kam.fov=32
	v3.add_child(v3_kam)
	v3_aci=.35 if tur=="arac" else 0.0
	v3_uz=9.0 if tur=="arac" else 3.6
	v3_y=.75 if tur=="arac" else .95
	sc.gui_input.connect(func(ev:InputEvent):
		if ev is InputEventMouseMotion and ev.button_mask>0: v3_aci+=ev.relative.x*.01)
	return sc
func _process(d:float)->void:
	if v3_kam and is_instance_valid(v3_kam) and v3:
		var m:=Vector3(0,v3_y,0)
		v3_kam.position=m+Vector3(sin(-v3_aci),.10 if v3_uz<6 else .26,cos(-v3_aci))*v3_uz
		v3_kam.look_at(m)
		if v3_model is Karakter: v3_model._yuz(d)
# ------------------------------------------------ karakterler
var k_sec:="savas"
var k_sekme:="Bilgi"
func _karakterler()->void:
	_cerceve("Karakterler")
	var l:=_sutun(270)
	for id in HIKAYE:
		var b:=UI.dugme(Veri.ad(id),func():
			k_sec=id
			ac("karakterler",true),21)
		b.alignment=HORIZONTAL_ALIGNMENT_LEFT
		if id==k_sec: b.add_theme_stylebox_override("normal",UI.kutu(Color(.93,.64,.22,.32),5,12))
		l.add_child(b)
	_kaydir_sec.call_deferred(l)
	var orta:=UI.vk(6)
	orta.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	govde.add_child(orta)
	orta.add_child(_vitrin("kisi"))
	var K:Dictionary=Veri.kisi[k_sec]
	var kiy:Array=K.kiyafetler
	var gy:String=str(Durum.s.kiyafet if k_sec=="savas" else Durum.s.kisi_kiyafet.get(k_sec,k_sec))
	var m:=Karakter.new()
	m.kimlik=k_sec
	v3.add_child(m)
	m.model_kur(gy)
	m.oynat("dur_bak" if k_sec!="savas" else "dur",0)
	v3_model=m
	for mi in m.model.find_children("*","MeshInstance3D",true,false): mi.visibility_range_end=0
	var z:=HSlider.new()
	z.min_value=0
	z.max_value=1
	z.step=.01
	z.custom_minimum_size=Vector2(0,40)
	z.value_changed.connect(func(x):
		v3_uz=lerpf(3.6,1.05,x)
		v3_y=lerpf(.95,1.58,x))
	orta.add_child(z)
	var r:=_sutun(440)
	r.add_child(UI.etiket(K.ad,38,UI.KIRIK,"700"))
	r.add_child(UI.etiket("%s, %d yaşında"%[K.gorev,K.yas],22,UI.KEHRIBAR))
	var sk:=UI.hk(6)
	for s in ["Bilgi","Geçmiş","İlişkiler"]:
		var b:=UI.dugme(s,func():
			k_sekme=s
			ac("karakterler",true),20)
		if s==k_sekme: b.add_theme_stylebox_override("normal",UI.kutu(Color(.93,.64,.22,.32),5,12))
		sk.add_child(b)
	r.add_child(sk)
	match k_sekme:
		"Bilgi":
			r.add_child(UI.paragraf(K.kisilik,23,UI.KIRIK))
			if str(K.get("kaynak","o"))=="o": r.add_child(UI.paragraf("Bu kişinin hikâyesi oyuna özgüdür.",17))
			if str(K.get("tarz",""))!="": r.add_child(UI.paragraf("Konuşması: "+K.tarz,20))
			if K.yetenek.size()>0: r.add_child(UI.paragraf("Yetenekler: "+", ".join(K.yetenek)))
			var e:=Nufus.ben.ekip_uyesi(k_sec) if Nufus.ben and is_instance_valid(Nufus.ben) else null
			var c:=Oyuncu.ben.can if k_sec=="savas" and not menu_kipi else (e.can if e else 100.0)
			_olcu(r,"Sağlık",c)
			if k_sec!="savas": _olcu(r,"İlişki",(Durum.iliski("savas",k_sec)+100)/2.0)
			if Durum.s.sadakat.has(k_sec): _olcu(r,"Sadakat",Durum.s.sadakat[k_sec])
			if k_sec=="savas": _olcu(r,"İtibar",clampf((Durum.s.itibar+100)/2.0,0,100))
		"Geçmiş":
			r.add_child(UI.paragraf(K.gecmis,23,UI.KIRIK))
			for h in Durum.s.hafiza.get(k_sec,[]): r.add_child(UI.paragraf("• "+{"kaldirdin":"Yaralıyken onu yerden kaldırdın.","karar_iyi":"Verdiğin bir kararı takdir etti.","karar_kotu":"Verdiğin bir karara gücendi."}.get(h,h)))
		"İlişkiler":
			var il=K.iliski
			if il==null or il.is_empty(): r.add_child(UI.paragraf("Bilinen bir yakını yok."))
			else:
				var ids:Array=il.keys()
				ids.sort_custom(func(x,y): return absi(Durum.iliski(k_sec,x))>absi(Durum.iliski(k_sec,y)))
				for q in ids:
					var p:=Durum.iliski(k_sec,q)
					var hb:=UI.hk(8)
					var e1:=UI.etiket(Veri.ad(q),21,UI.KIRIK)
					e1.size_flags_horizontal=Control.SIZE_EXPAND_FILL
					hb.add_child(e1)
					hb.add_child(UI.etiket(Durum.iliski_adi(p),20,Color(.95,.42,.36) if p<=-15 else (Color(.55,.85,.5) if p>=40 else UI.KEHRIBAR)))
					r.add_child(hb)
					if p==int(il[q][0]): r.add_child(UI.paragraf(il[q][1],18))
	r.add_child(UI.etiket("Kıyafet",26,UI.KEHRIBAR,"700"))
	var gr:=GridContainer.new()
	gr.columns=2
	gr.add_theme_constant_override("h_separation",8)
	gr.add_theme_constant_override("v_separation",8)
	for i in kiy.size():
		var sahip:bool=k_sec!="savas" or kiy[i] in Durum.s.kiyafetler
		var ad:String=["Günlük","Sokak","Ağır","Eski günler"][i] if kiy.size()>1 else "Günlük"
		var b:=UI.dugme(ad if sahip else ad+" (Pazar)",func():
			if k_sec=="savas":
				Durum.s.kiyafet=kiy[i]
				if not menu_kipi: Oyuncu.ben.kur_kiyafet()
			else:
				Durum.s.kisi_kiyafet[k_sec]=kiy[i]
				var n:=Nufus.ben.kisi(k_sec) if not menu_kipi else null
				if n and n.arac==null: n.model_kur(kiy[i])
			if menu_kipi and Durum.s.has("zaman"): Durum.kaydet()
			ac("karakterler",true),20)
		b.disabled=not sahip
		if kiy[i]==gy: b.add_theme_stylebox_override("normal",UI.kutu(Color(.93,.64,.22,.32),5,12))
		gr.add_child(b)
	r.add_child(gr)
func _kaydir_sec(l:VBoxContainer)->void:
	await get_tree().process_frame
	if not is_instance_valid(l): return
	(l.get_parent() as ScrollContainer).scroll_vertical=maxi(0,HIKAYE.find(k_sec)*59-200)
func _olcu(r:Control,ad:String,x:float)->void:
	var h:=UI.hk(12)
	var l:=UI.etiket(ad,21)
	l.custom_minimum_size.x=96
	h.add_child(l)
	var p:=ProgressBar.new()
	p.value=x
	p.show_percentage=false
	p.custom_minimum_size=Vector2(200,10)
	p.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	p.size_flags_vertical=Control.SIZE_SHRINK_CENTER
	h.add_child(p)
	h.add_child(UI.etiket(str(int(x)),21))
	r.add_child(h)
# ------------------------------------------------ garaj
var g_sec:=0
func _garaj()->void:
	_cerceve("Garaj")
	var A:Array=Durum.s.araclar
	var l:=_sutun(300)
	for i in A.size():
		var b:=UI.dugme(Veri.arac_ad[A[i].tip][0],func():
			g_sec=i
			ac("garaj",true),22)
		b.alignment=HORIZONTAL_ALIGNMENT_LEFT
		if i==g_sec: b.add_theme_stylebox_override("normal",UI.kutu(Color(.93,.64,.22,.32),5,12))
		l.add_child(b)
	l.add_child(UI.paragraf("Araç kapasitesi: %d / %d\nYeni araçlar Kardeşler Oto Galeri'de, yeni garajlar telefondaki Banka uygulamasında."%[A.size(),kapasite()]))
	if A.is_empty(): return
	g_sec=clampi(g_sec,0,A.size()-1)
	var k:Dictionary=A[g_sec]
	govde.add_child(_vitrin("arac"))
	var a:=Arac.new().kur(k.tip,Veri.renkler[k.renk],int(k.jant))
	a.freeze=true
	a.process_mode=Node.PROCESS_MODE_DISABLED
	a.cam_film(k.film)
	a.yukseklik(k.yuk)
	v3.add_child(a)
	for i in a.tekerler.size(): a.tekerler[i].position.y=a.v.r
	v3_model=a
	var r:=_sutun(420)
	r.add_child(UI.etiket(Veri.arac_ad[k.tip][0],36,UI.KIRIK,"700"))
	r.add_child(UI.etiket("Yakıt %d L    Durum %%%d    Motor %d. kademe"%[k.yakit,k.can,k.motor],21,UI.SOLUK))
	if not menu_kipi:
		r.add_child(UI.dugme("Buraya getir  (₺100)",func():
			if not _ode(100): return
			kapat_hepsi()
			Oyun.ben.arac_getir(g_sec),22,"araba"))
	var us:=menu_kipi==false and Oyuncu.ben.global_position.distance_to(Dunya.ben.nokta("tamirci_on"))<45
	r.add_child(UI.paragraf("Nuri Usta’nın dükkânındasın, işler hemen yapılır." if us else "Tamir ve modifiye için Nuri Usta’ya uğra (Sanayi Sitesi)."))
	if not us: return
	var is_:=func(ad:String,f:int,uy:Callable,ap:=false):
		var b:=UI.dugme(ad+("   "+Veri.para(f) if not ap else "   (var)"),func():
			if _ode(f):
				uy.call()
				Ses.efekt2("tamir",-4)
				Oyun.ben.araclari_guncelle()
				ac("garaj",true),20)
		b.alignment=HORIZONTAL_ALIGNMENT_LEFT
		b.disabled=ap
		r.add_child(b)
	is_.call("Komple tamir",int((100-k.can)*28)+50,func(): k.can=100.0,k.can>99)
	is_.call("Motor geliştir",9000*(int(k.motor)+1),func(): k.motor=int(k.motor)+1,int(k.motor)>=3)
	is_.call("Yere yaklaştır",2200,func(): k.yuk=minf(.09,k.yuk+.03),k.yuk>=.09)
	is_.call("Yükselt",1200,func(): k.yuk=maxf(-.06,k.yuk-.03),k.yuk<=-.06)
	r.add_child(UI.etiket("Boya",24,UI.KEHRIBAR,"700"))
	var gr:=GridContainer.new()
	gr.columns=5
	gr.add_theme_constant_override("h_separation",8)
	gr.add_theme_constant_override("v_separation",8)
	for n in Veri.renkler:
		var b:=Button.new()
		b.custom_minimum_size=Vector2(66,48)
		b.focus_mode=Control.FOCUS_NONE
		b.add_theme_stylebox_override("normal",UI.kutu(Veri.renkler[n].linear_to_srgb(),6,4,3 if k.renk==n else 1,UI.KEHRIBAR if k.renk==n else Color(1,1,1,.2)))
		b.pressed.connect(func():
			if k.renk!=n and _ode(1500):
				k.renk=n
				Ses.efekt2("sprey",-4)
				Oyun.ben.araclari_guncelle()
				ac("garaj",true))
		gr.add_child(b)
	r.add_child(gr)
	r.add_child(UI.etiket("Jant",24,UI.KEHRIBAR,"700"))
	var h:=UI.hk(8)
	for n in range(1,6):
		var b:=UI.dugme(str(n),func():
			if int(k.jant)!=n and _ode(2800):
				k.jant=n
				Oyun.ben.araclari_guncelle()
				ac("garaj",true),22)
		if int(k.jant)==n: b.add_theme_stylebox_override("normal",UI.kutu(Color(.93,.64,.22,.32),5,12))
		h.add_child(b)
	r.add_child(h)
	r.add_child(UI.etiket("Cam filmi",24,UI.KEHRIBAR,"700"))
	var h2:=UI.hk(8)
	for q in [["Açık",.35],["Orta",.62],["Koyu",.9]]:
		h2.add_child(UI.dugme(q[0],func():
			if k.film!=q[1] and _ode(900):
				k.film=q[1]
				Oyun.ben.araclari_guncelle()
				ac("garaj",true),20))
	r.add_child(h2)
static func kapasite()->int:
	return 2+Durum.s.garajlar.size()*2+(Durum.s.evler.size()-1)*2
func _ode(x:int)->bool:
	if Durum.s.para<x:
		Durum.bildir("Paran yetmiyor: "+Veri.para(x))
		Ses.arayuz("hata")
		return false
	Durum.para_ekle(-x)
	return true
# ------------------------------------------------ görevler
func _gorevler()->void:
	_cerceve("Görevler")
	var l:=_sutun()
	l.add_child(UI.etiket("Hikâye",28,UI.KEHRIBAR,"700"))
	var sz:=0
	for q in Veri.gorev_sira:
		var g:Dictionary=Veri.gorevler[q]
		if g.sezon!=sz:
			sz=g.sezon
			l.add_child(UI.etiket("Sezon %d: %s"%[sz,g.sezon_ad],24,UI.SOLUK))
		var bit:bool=q in Durum.s.biten
		var su=q==Durum.s.gorev or (Durum.s.gorev=="" and _ilk_acik()==q)
		l.add_child(UI.etiket(("✓  " if bit else ("›  " if su else "    "))+(g.ad if bit or su else "Kilitli"),23,UI.YESIL if bit else (UI.KEHRIBAR if su else Color(1,1,1,.32))))
	var r:=_sutun()
	r.add_child(UI.etiket("Yan görevler",28,UI.KEHRIBAR,"700"))
	r.add_child(UI.paragraf("Görev veren kişiyle konuşup “İş var mı?” de. Dokununca yeri haritada işaretlenir."))
	var n:Dictionary={}
	for q in Veri.yan_sira:
		var g:Dictionary=Veri.gorevler[q]
		if q in Durum.s.biten or n.has(g.veren) or Durum.s.biten.size()<int(g.get("kilit",0)) or (g.has("once") and not g.once in Durum.s.biten): continue
		n[g.veren]=1
		var b:=UI.dugme("%s\n%s"%[g.ad,Veri.ad(g.veren)],func():
			var p=_kisi_yeri(g.veren)
			if p!=null and not menu_kipi:
				isaret=p
				Ses.arayuz("hedef"),20,"kisi")
		b.alignment=HORIZONTAL_ALIGNMENT_LEFT
		r.add_child(b)
	r.add_child(UI.paragraf("Biten yan görev: %d / %d"%[Durum.s.biten.filter(func(x): return x in Veri.yan_sira).size(),Veri.yan_sira.size()]))
func _ilk_acik()->String:
	for q in Veri.gorev_sira: if not q in Durum.s.biten: return q
	return ""
func _kisi_yeri(id:String)->Variant:
	if Nufus.ben==null: return null
	var k:=Nufus.ben.kisi(id)
	if k: return k.global_position
	if Nufus.ben.RUT.has(id): return Dunya.ben.nokta(Nufus.ben.RUT[id][0][2])
	return null
# ------------------------------------------------ kayıtlar
func _kayitlar()->void:
	_cerceve("Kayıtlar")
	var l:=_sutun()
	for i in 4:
		var j:=Durum.oku(i)
		var h:=UI.hk(10)
		var t:=UI.etiket("Yuva %d   "%(i+1)+("Boş" if j.is_empty() else "%s   ·   %s   ·   %d görev   ·   %s"%[str(j.get("zaman","")).left(16),j.get("yer",""),j.biten.size(),Veri.para(int(j.para))]),23)
		t.size_flags_horizontal=Control.SIZE_EXPAND_FILL
		h.add_child(t)
		if not menu_kipi: h.add_child(UI.dugme("Buraya kaydet",func():
			Oyun.ben.durumu_yaz()
			Durum.kaydet(i)
			Durum.bildir("Oyun kaydedildi.")
			ac("kayitlar",true),20))
		if not j.is_empty():
			h.add_child(UI.dugme("Yükle",func():
				if Durum.yukle(i):
					get_tree().paused=false
					get_tree().change_scene_to_file("res://sahneler/yukleniyor.tscn"),20))
			var sb:=UI.dugme("Sil",Callable(),20)
			sb.pressed.connect(func():
				if sb.text=="Sil": sb.text="Emin misin?"
				else:
					Durum.sil(i)
					ac("kayitlar",true))
			h.add_child(sb)
		var p:=PanelContainer.new()
		p.add_theme_stylebox_override("panel",UI.kutu(Color(1,1,1,.05),6,14))
		p.add_child(h)
		l.add_child(p)
	l.add_child(UI.paragraf("Oyun; görev bitince, uyuyunca ve ana menüye dönünce kendiliğinden kaydedilir. Uygulamadan çıktığında da son durum saklanır."))
# ------------------------------------------------ ayarlar
var a_sekme:="Görüntü"
func _ayarlar()->void:
	_cerceve("Ayarlar")
	var s:=_sutun(240)
	for q in ["Görüntü","Ses","Kontroller","Sesli komut","Hakkında"]:
		var b:=UI.dugme(q,func():
			a_sekme=q
			ac("ayarlar",true),23)
		b.alignment=HORIZONTAL_ALIGNMENT_LEFT
		if q==a_sekme: b.add_theme_stylebox_override("normal",UI.kutu(Color(.93,.64,.22,.32),5,12))
		s.add_child(b)
	var v:=_sutun()
	match a_sekme:
		"Görüntü":
			_secim(v,"Grafik kalitesi","grafik",[["Otomatik",0],["Düşük",1],["Orta",2],["Yüksek",3],["Ultra",4]])
			_secim(v,"Kare hızı","fps",[["30 FPS",30],["60 FPS",60]])
			_secim(v,"Altyazı","altyazi_goster",[["Açık",true],["Kapalı",false]])
			_ayar_kaydir(v,"Altyazı boyutu","altyazi",.7,1.6)
		"Ses":
			for q in [["Genel ses","genel"],["Karakter sesleri","karakter"],["Ortam sesleri","ortam"],["Araç sesleri","arac"],["Silah sesleri","silah"],["Müzik","muzik"],["Telefon sesleri","telefon"],["Mikrofon seviyesi","mikrofon"]]: _ayar_kaydir(v,q[0],"ses_"+q[1],0,1 if q[1]!="mikrofon" else 2)
			v.add_child(UI.paragraf("Ana menüde kendi müziğini çalmak için: Dosyalar uygulaması > iPhone'umda > 01 Mahalle > Muzik klasörüne MP3 koy."))
		"Kontroller":
			_ayar_kaydir(v,"Kamera hassasiyeti","hassas",.2,3)
			_ayar_kaydir(v,"Nişan hassasiyeti","nisan_hassas",.1,1.5)
			_secim(v,"Jiroskopla nişan","jiroskop",[["Açık",true],["Kapalı",false]])
			_secim(v,"Nişan yardımı","nisan_yardim",[["Açık",true],["Kapalı",false]])
			_secim(v,"Titreşim","titresim",[["Açık",true],["Kapalı",false]])
			_secim(v,"Direksiyon","direksiyon",[["Joystick",0],["Yön tuşları",1]])
			v.add_child(UI.dugme("Düğme yerleşimini düzenle",ac.bind("tus_duzen"),23,"ayar"))
		"Sesli komut":
			_secim(v,"Bas-konuş düğmesi","mikrofon",[["Açık",true],["Kapalı",false]])
			v.add_child(UI.paragraf("Mikrofon yalnızca düğmeye basılı tuttuğun sürece açılır. Ses cihazdan çıkmaz ve kaydedilmez. İzin vermesen de oyun aynen çalışır.\nTanımayı kendi sesine alıştırmak için bir komuta basılı tut, söyle ve bırak. İki üç kez tekrarlamak iyi sonuç verir."))
			var gr:=GridContainer.new()
			gr.columns=2
			gr.add_theme_constant_override("h_separation",10)
			gr.add_theme_constant_override("v_separation",8)
			for k in SesKomut.KOMUT:
				var n:int=SesKomut.ben.kendi.get(k,[]).size() if SesKomut.ben else 0
				var b:=UI.dugme("%s   (%d örnek)"%[SesKomut.KOMUT[k],n],Callable(),21,"mik")
				b.size_flags_horizontal=Control.SIZE_EXPAND_FILL
				b.button_down.connect(func():
					SesKomut.ben.ogret=k
					SesKomut.bas())
				b.button_up.connect(func():
					SesKomut.birak()
					await SesKomut.ben.sonuc
					SesKomut.ben.ogret=""
					if acik=="ayarlar": ac("ayarlar",true))
				gr.add_child(b)
			v.add_child(gr)
			v.add_child(UI.dugme("Öğrettiklerimi sil",func():
				SesKomut.ben.kendi={}
				if FileAccess.file_exists("user://komutlar.json"): DirAccess.remove_absolute("user://komutlar.json")
				ac("ayarlar",true),20))
		"Hakkında":
			v.add_child(UI.paragraf(FileAccess.get_file_as_string("res://varliklar/veri/hakkinda.txt"),21,UI.KIRIK))
func _satir(v:Control,ad:String)->HBoxContainer:
	var h:=UI.hk(10)
	var l:=UI.etiket(ad,23)
	l.custom_minimum_size.x=230
	h.add_child(l)
	v.add_child(h)
	return h
func _secim(v:Control,ad:String,k:String,sec:Array)->void:
	var h:=_satir(v,ad)
	for q in sec:
		var b:=UI.dugme(q[0],func():
			Ayar.ayarla(k,q[1])
			ac("ayarlar",true),21)
		if Ayar.d.get(k,0)==q[1]: b.add_theme_stylebox_override("normal",UI.kutu(Color(.93,.64,.22,.38),5,12))
		h.add_child(b)
func _ayar_kaydir(v:Control,ad:String,k:String,a:float,b:float)->void:
	var h:=_satir(v,ad)
	var s:=HSlider.new()
	s.min_value=a
	s.max_value=b
	s.step=.01
	s.value=Ayar.d[k]
	s.custom_minimum_size=Vector2(300,50)
	s.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	var l:=UI.etiket("%d"%(Ayar.d[k]*100),21,UI.SOLUK)
	l.custom_minimum_size.x=60
	s.value_changed.connect(func(x):
		Ayar.d[k]=x
		Ayar.uygula()
		l.text="%d"%(x*100))
	s.drag_ended.connect(func(_x): Ayar.kaydet())
	h.add_child(s)
	h.add_child(l)
func _tus_duzen()->void:
	var d:=Dokun.new()
	d.duzen=true
	d.pay=UI.guvenli(get_viewport())
	d.process_mode=Node.PROCESS_MODE_ALWAYS
	kok.get_child(0).mouse_filter=Control.MOUSE_FILTER_IGNORE
	kok.mouse_filter=Control.MOUSE_FILTER_IGNORE
	kok.add_child(UI.tam(d))
	var p:=PanelContainer.new()
	p.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP)
	p.offset_left=-250
	p.offset_right=250
	p.offset_top=16
	kok.add_child(p)
	var v:=UI.vk(6)
	p.add_child(v)
	var l:=UI.etiket("Bir düğmeyi sürükle",24)
	v.add_child(l)
	var bs:=[]
	for q in [["Boyut",2,.6,1.7],["Saydamlık",3,.15,1.5]]:
		var h:=UI.hk(10)
		var e:=UI.etiket(q[0],20)
		e.custom_minimum_size.x=110
		h.add_child(e)
		var s:=HSlider.new()
		s.min_value=q[2]
		s.max_value=q[3]
		s.step=.02
		s.value=1
		s.custom_minimum_size=Vector2(300,44)
		s.value_changed.connect(func(x):
			if d.sec=="": return
			var a:Array=Ayar.d.tuslar.get(d.sec,[0.0,0.0,1.0,1.0]).duplicate()
			a[q[1]]=x
			Ayar.d.tuslar[d.sec]=a
			d.queue_redraw())
		bs.append(s)
		h.add_child(s)
		v.add_child(h)
	d.secim.connect(func(id):
		var a:Array=Ayar.d.tuslar.get(id,[0.0,0.0,1.0,1.0])
		l.text="Seçili düğme"
		bs[0].set_value_no_signal(a[2])
		bs[1].set_value_no_signal(a[3]))
	var h:=UI.hk(10)
	h.add_child(UI.dugme("Sıfırla",func():
		Ayar.d.tuslar={}
		d.queue_redraw(),20))
	h.add_child(UI.bosluk())
	h.add_child(UI.dugme("Kaydet",func():
		Ayar.kaydet()
		kok.mouse_filter=Control.MOUSE_FILTER_STOP
		kapat(),20))
	v.add_child(h)
# ------------------------------------------------ başarısız
var _neden:=""
func basarisiz(n:String)->void:
	_neden=n
	Hud.ben.dokun.birak()
	ac("basarisizlik")
func _basarisizlik()->void:
	var v:=UI.vk(12)
	v.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	v.offset_left=-260
	v.offset_right=260
	v.offset_top=-150
	kok.add_child(v)
	var a:=UI.etiket("Olmadı",80,UI.KIRMIZI,"anton")
	a.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(a)
	var b:=UI.etiket(_neden,28)
	b.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(b)
	v.add_child(UI.dugme("Kontrol noktasından dene",func():
		kapat_hepsi()
		if Gorev.ben.id!="": Gorev.ben.tekrar()
		else: Oyun.ben.hastanede_uyan(),25))
	if Gorev.ben.id!="": v.add_child(UI.dugme("Görevi bırak",func():
		kapat_hepsi()
		Gorev.ben.vazgec(),23))
# ------------------------------------------------ dükkânlar
static func dukkan(id:String)->String:
	return {"huseyin":"Alışveriş yap","memo":"Yemek söyle","mecit":"Bir şeyler iste","selo":"Tıraş ol","nuri":"Garaja bak","levent":"Muayene ol","zeynep":"Muayene ol","selin":"","metin":"Mallara bak","cemal":"Taksiye bin"}.get(id,"")
var d_kim:=""
func dukkan_ac(id:String)->void:
	d_kim=id
	ac({"nuri":"garaj","cemal":"taksi"}.get(id,"dukkan"))
func _dukkan()->void:
	_cerceve({"huseyin":"Öz Hürriyet Bakkaliyesi","memo":"Memo Usta Kebap","mecit":"Dostlar Kahvehanesi","selo":"Berber Selo","levent":"Muayene","zeynep":"Muayene","metin":"Metin'in Deposu","pazar":"Pazar: Giyim","galeri":"Kardeşler Oto Galeri","benzin":"Çukurova Petrol"}.get(d_kim,"Dükkân"))
	var l:=_sutun()
	var al:=func(ad:String,f:int,uy:Callable,kapali:=false):
		var b:=UI.dugme("%s    %s"%[ad,Veri.para(f)],func():
			if _ode(f):
				Ses.efekt2("para",-4)
				uy.call()
				ac("dukkan",true),23)
		b.alignment=HORIZONTAL_ALIGNMENT_LEFT
		b.disabled=kapali
		l.add_child(b)
	var o:=Oyuncu.ben
	match d_kim:
		"huseyin":
			for id in ["simit","bandaj","ilkyardim","benzin"]: al.call(Veri.esya[id][0],Veri.esya[id][2],func(): Durum.esya_ekle(id))
		"memo":
			al.call("Adana kebap, burada",Veri.esya.kebap[2],func(): o.can=minf(o.can_max,o.can+45); Ses.efekt2("ye",-4),o.can>=o.can_max)
			al.call("Paket yaptır",Veri.esya.kebap[2]+20,func(): Durum.esya_ekle("kebap"))
		"mecit":
			al.call("Çay",10,func(): o.can=minf(o.can_max,o.can+4); Ses.efekt2("bardak",-4))
			al.call("Ekibe çay ısmarla",60,func():
				for e in Nufus.ben.ekip: if is_instance_valid(e): Durum.sadakat(e.kimlik,1)
				Durum.bildir("Ekibin keyfi yerine geldi."))
			l.add_child(UI.dugme("Tavla oyna",ac.bind("tavla"),23))
			l.add_child(UI.dugme("Oturup iki saat geçir",_zaman.bind(2.0),23))
		"selo":
			al.call("Sakal tıraşı",150,func(): Durum.itibar(1); Durum.bildir("Sıhhatler olsun."))
			al.call("Saç sakal, komple",300,func():
				var k:Array=Veri.kisi.savas.kiyafetler
				Durum.itibar(2)
				for q in k: if q in Durum.s.kiyafetler and q!=Durum.s.kiyafet: Durum.s.kiyafet=q; break
				o.kur_kiyafet())
			l.add_child(UI.paragraf("Komple bakım, sahip olduğun bir sonraki görünüşe geçirir."))
		"levent","zeynep": al.call("Tedavi",int((o.can_max-o.can)*8)+50,func(): o.can=o.can_max,o.can>=o.can_max)
		"metin":
			for id in Veri.silah: if not Durum.s.silahlar.has(id): al.call(Veri.silah[id].ad,Veri.silah[id].fiyat,func(): Durum.silah_ekle(id))
			for m in Veri.mermi_fiyat: al.call("%s ×%d"%[Veri.mermi_fiyat[m][0],Veri.mermi_fiyat[m][1]],Veri.mermi_fiyat[m][2],func(): Durum.mermi_ekle(m,Veri.mermi_fiyat[m][1]))
			for id in ["yelek","kask","canta","susturucu","durbun"]: al.call(Veri.esya[id][0],Veri.esya[id][2],func(): Durum.esya_ekle(id))
		"pazar":
			var k:Array=Veri.kisi.savas.kiyafetler
			for i in range(1,k.size()): al.call(["","Sokak takımı","Ağır takım","Eski günler"][i],[0,1200,3500,900][i],func():
				Durum.s.kiyafetler.append(k[i])
				Durum.s.kiyafet=k[i]
				o.kur_kiyafet(),k[i] in Durum.s.kiyafetler)
		"galeri":
			for t in Veri.arac_ad: if Veri.arac_ad[t][1]>0: al.call(Veri.arac_ad[t][0],Veri.arac_ad[t][1],func():
				Durum.s.araclar.append({"tip":t,"renk":Veri.renkler.keys().pick_random(),"jant":2,"film":.35,"yuk":0.0,"motor":0,"yakit":70.0,"can":100.0,"garaj":-1})
				Durum.bildir("Araç garajına eklendi. Garaj menüsünden çağırabilirsin."),Durum.s.araclar.size()>=kapasite())
		"benzin":
			if o.arac: al.call("Depoyu doldur",int((70-o.arac.yakit)*42)+10,func(): o.arac.yakit=70.0,o.arac.yakit>=69)
			else: l.add_child(UI.paragraf("Aracınla pompaya yanaş."))
			al.call("Bidon benzin",350,func(): Durum.esya_ekle("benzin"))
	var r:=_sutun(420)
	r.add_child(UI.paragraf("Cebindeki para: "+Veri.para(Durum.s.para),25,UI.KIRIK))
	r.add_child(UI.paragraf("Para kazanmanın yolu: hikâye ve yan görevler, taksi ve kurye işleri, tavla."))
func _taksi()->void:
	_cerceve("Taksi")
	var l:=_sutun()
	for q in [["Ev","ev_arac"],["Kahvehane","kahve_on"],["Sanayi","tamirci_on"],["Hastane","hastane_on"],["Galeri","galeri_on"],["Pazar","pazar"],["Depolar","Depo 8_on"],["Benzinlik","benzinlik"]]:
		var f:=int(Oyuncu.ben.global_position.distance_to(Dunya.ben.nokta(q[1]))*.5)+60
		var b:=UI.dugme("%s    %s"%[q[0],Veri.para(f)],func():
			if Gorev.catisma() or Nufus.ben.aranma>0:
				Durum.bildir("Şimdi olmaz.")
				return
			if _ode(f):
				kapat_hepsi()
				await Hud.ben.karart(q[0])
				Gorev.ben._isinla(Dunya.ben.nokta(q[1]))
				Dunya.ben.saat=fmod(Dunya.ben.saat+.3,24),23)
		b.alignment=HORIZONTAL_ALIGNMENT_LEFT
		l.add_child(b)
func _zaman(s:float)->void:
	kapat_hepsi()
	if Gorev.catisma() or Nufus.ben.aranma>0:
		Durum.bildir("Şimdi olmaz.")
		return
	var y:=Dunya.ben.saat+s
	if y>=24: Dunya.ben.gun+=1
	Dunya.ben.saat=fmod(y,24)
	Dunya.ben.guncelle_gok()
	await Hud.ben.karart(Dunya.ben.saat_yazi())
	Oyuncu.ben.can=minf(Oyuncu.ben.can_max,Oyuncu.ben.can+s*12)
	Oyun.ben.durumu_yaz()
	Durum.kaydet()
func _uyku()->void:
	_cerceve("Yatak")
	var l:=_sutun()
	for q in [["Sabaha kadar uyu",8.0],["Akşama kadar uyu",19.0],["Gece yarısına kadar uyu",0.0]]: l.add_child(UI.dugme(q[0],func(): _zaman(fposmod(q[1]-Dunya.ben.saat,24)),24))
	l.add_child(UI.dugme("Üstünü değiştir",ac.bind("karakterler"),24))
func _tavla()->void:
	_cerceve("Tavla")
	var t:=Tavla.new()
	t.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	govde.add_child(t)
func ozel(n:Node3D)->void:
	if n.has_meta("gorev"): Gorev.ben.ozel(n)
	elif n.has_meta("ekran"):
		d_kim=n.get_meta("kim","")
		ac(n.get_meta("ekran"))
	elif n.has_meta("ganimet"): Oyun.ben.ganimet_al(n)
