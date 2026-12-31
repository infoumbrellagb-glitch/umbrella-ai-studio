class_name Hud extends CanvasLayer
## Oyun içi ekran: dokunmatik kontroller, mini harita, bilgiler, altyazı, seçenekler
static var ben:Hud
var dokun:Dokun
var mini:Control
var pusula:Control
var ust:Control
var sinema_k:Control
var l_para:Label
var l_saat:Label
var yildizlar:HBoxContainer
var l_hedef:Label
var l_sayi:Label
var l_sure:Label
var ilerleme_c:ProgressBar
var can_c:ProgressBar
var zirh_c:ProgressBar
var yuvalar:Array[Button]=[]
var l_mermi:Label
var ekip_k:VBoxContainer
var altyazi_k:VBoxContainer
var l_ad:Label
var l_metin:Label
var sec_k:VBoxContainer
var bildirim_k:VBoxContainer
var baslik_k:Control
var l_uyar:Label
var hasar_r:ColorRect
var perde:ColorRect
var l_perde:Label
var alt_bar:Control
var gec_b:Button
var durbun_modu:=true
var durbun_c:Control
var arac_k:Control
var l_hiz:Label
var yakit_c:ProgressBar
var _alt_t:=0.0
var _uyar_t:=0.0
var _hasar:=0.0
var _yen:=0.0
var nisan_c:Control
var gorusme_k:PanelContainer
var l_gor:Label
var _gor_t:=0.0
var _bilgi:Control
var sinemada:=false

func _init()->void:
	ben=self
	layer=5
static func titret(ms:int)->void:
	if Ayar.d.titresim and OS.has_feature("mobile") and ms>5: Input.vibrate_handheld(ms,.5)
func _ready()->void:
	var g:=UI.guvenli(get_viewport())
	hasar_r=ColorRect.new()
	hasar_r.mouse_filter=Control.MOUSE_FILTER_IGNORE
	var sh:=Shader.new()
	sh.code="shader_type canvas_item; uniform float g=0.0; void fragment(){ vec2 u=UV-.5; COLOR=vec4(.55,.02,.02,smoothstep(.32,.75,length(u))*g);}"
	var sm:=ShaderMaterial.new()
	sm.shader=sh
	hasar_r.material=sm
	add_child(UI.tam(hasar_r))
	durbun_c=Control.new()
	durbun_c.mouse_filter=Control.MOUSE_FILTER_IGNORE
	durbun_c.draw.connect(_durbun_ciz)
	durbun_c.visible=false
	add_child(UI.tam(durbun_c))
	nisan_c=Control.new()
	nisan_c.mouse_filter=Control.MOUSE_FILTER_IGNORE
	nisan_c.draw.connect(_nisan_ciz)
	add_child(UI.tam(nisan_c))
	_bilgi=Control.new()
	_bilgi.theme=UI.tema()
	_bilgi.mouse_filter=Control.MOUSE_FILTER_IGNORE
	add_child(UI.tam(_bilgi))
	dokun=Dokun.new()
	dokun.pay=g
	_bilgi.add_child(UI.tam(dokun))
	# --- mini harita
	mini=Control.new()
	mini.mouse_filter=Control.MOUSE_FILTER_IGNORE
	mini.clip_contents=true
	mini.position=Vector2(g.x,g.y)
	mini.size=Vector2(184,150)
	mini.draw.connect(_mini_ciz)
	_bilgi.add_child(mini)
	var mb:=UI.dugme("",func(): Ekranlar.ben.ac("harita"))
	mb.flat=true
	mb.modulate.a=0
	mb.position=mini.position
	mb.size=mini.size
	_bilgi.add_child(mb)
	l_saat=UI.golgeli(UI.etiket("08:00",20,UI.KIRIK,"700"))
	l_saat.position=Vector2(g.x+4,g.y+152)
	_bilgi.add_child(l_saat)
	# --- görev hedefi
	var hk:=UI.vk(2)
	hk.position=Vector2(g.x,g.y+182)
	hk.size.x=300
	hk.mouse_filter=Control.MOUSE_FILTER_IGNORE
	_bilgi.add_child(hk)
	l_hedef=UI.golgeli(UI.etiket("",27,UI.KEHRIBAR,"700"))
	l_hedef.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	l_hedef.custom_minimum_size.x=300
	hk.add_child(l_hedef)
	l_sayi=UI.golgeli(UI.etiket("",22,UI.KEHRIBAR,"700"))
	hk.add_child(l_sayi)
	l_sure=UI.golgeli(UI.etiket("",26,UI.KEHRIBAR,"700"))
	hk.add_child(l_sure)
	ilerleme_c=ProgressBar.new()
	ilerleme_c.max_value=1
	ilerleme_c.show_percentage=false
	ilerleme_c.custom_minimum_size=Vector2(240,8)
	ilerleme_c.visible=false
	hk.add_child(ilerleme_c)
	# --- ekip canı
	ekip_k=UI.vk(4)
	ekip_k.position=Vector2(g.x+196,g.y+2)
	ekip_k.mouse_filter=Control.MOUSE_FILTER_IGNORE
	_bilgi.add_child(ekip_k)
	# --- pusula
	pusula=Control.new()
	pusula.mouse_filter=Control.MOUSE_FILTER_IGNORE
	pusula.clip_contents=true
	pusula.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP)
	pusula.offset_left=-190
	pusula.offset_right=190
	pusula.offset_top=g.y
	pusula.offset_bottom=g.y+40
	pusula.draw.connect(_pusula_ciz)
	_bilgi.add_child(pusula)
	# --- sağ üst
	var su:=UI.hk(10)
	su.alignment=BoxContainer.ALIGNMENT_END
	su.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
	su.offset_left=-460
	su.offset_right=-g.z
	su.offset_top=g.y
	su.mouse_filter=Control.MOUSE_FILTER_IGNORE
	_bilgi.add_child(su)
	yildizlar=UI.hk(0)
	yildizlar.mouse_filter=Control.MOUSE_FILTER_IGNORE
	for i in 5:
		var t:=TextureRect.new()
		t.texture=Ikon.al("yildiz")
		t.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
		t.custom_minimum_size=Vector2(26,26)
		t.size_flags_vertical=Control.SIZE_SHRINK_CENTER
		t.mouse_filter=Control.MOUSE_FILTER_IGNORE
		yildizlar.add_child(t)
	su.add_child(yildizlar)
	l_para=UI.golgeli(UI.etiket("",28,Color(.74,.88,.62),"700"))
	l_para.size_flags_vertical=Control.SIZE_SHRINK_CENTER
	su.add_child(l_para)
	for q in [["telefon",func(): Telefon.ben.ac_kapa()],["canta",func(): Ekranlar.ben.ac("envanter")],["dur",func(): Ekranlar.ben.ac("duraklat")]]:
		su.add_child(_kucuk(q[0],q[1]))
	# --- alt orta: can, silah yuvaları
	alt_bar=UI.vk(5)
	alt_bar.mouse_filter=Control.MOUSE_FILTER_IGNORE
	alt_bar.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM)
	alt_bar.offset_left=-205
	alt_bar.offset_right=205
	alt_bar.offset_top=-g.w-88
	alt_bar.offset_bottom=-g.w
	_bilgi.add_child(alt_bar)
	var ys:=UI.hk(6)
	ys.mouse_filter=Control.MOUSE_FILTER_IGNORE
	for i in 4:
		var b:=UI.dugme("",_yuva.bind(i),17)
		b.custom_minimum_size=Vector2(98,56)
		b.clip_text=true
		b.add_theme_stylebox_override("normal",UI.kutu(Color(0,0,0,.42),5,4,1))
		yuvalar.append(b)
		ys.add_child(b)
	alt_bar.add_child(ys)
	zirh_c=_cubuk(Color(.45,.62,.85),5)
	alt_bar.add_child(zirh_c)
	can_c=_cubuk(UI.KIRIK,12)
	alt_bar.add_child(can_c)
	l_mermi=UI.golgeli(UI.etiket("",30,UI.KIRIK,"700"))
	l_mermi.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM)
	l_mermi.offset_left=216
	l_mermi.offset_top=-g.w-60
	_bilgi.add_child(l_mermi)
	# --- araç göstergesi
	arac_k=UI.vk(0)
	arac_k.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM)
	arac_k.offset_left=-80
	arac_k.offset_right=80
	arac_k.offset_top=-g.w-88
	arac_k.offset_bottom=-g.w
	arac_k.mouse_filter=Control.MOUSE_FILTER_IGNORE
	l_hiz=UI.golgeli(UI.etiket("0",50,UI.KIRIK,"anton"))
	l_hiz.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	arac_k.add_child(l_hiz)
	yakit_c=_cubuk(UI.KEHRIBAR,6)
	arac_k.add_child(yakit_c)
	arac_k.visible=false
	_bilgi.add_child(arac_k)
	# --- bildirimler
	bildirim_k=UI.vk(6)
	bildirim_k.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
	bildirim_k.offset_left=-430-g.z
	bildirim_k.offset_right=-g.z
	bildirim_k.offset_top=g.y+66
	bildirim_k.mouse_filter=Control.MOUSE_FILTER_IGNORE
	_bilgi.add_child(bildirim_k)
	l_uyar=UI.golgeli(UI.etiket("",26,UI.KEHRIBAR,"700"))
	l_uyar.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	l_uyar.offset_left=-300
	l_uyar.offset_right=300
	l_uyar.offset_top=90
	l_uyar.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	_bilgi.add_child(l_uyar)
	# --- telefon görüşmesi şeridi
	gorusme_k=PanelContainer.new()
	gorusme_k.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP)
	gorusme_k.offset_left=-170
	gorusme_k.offset_right=170
	gorusme_k.offset_top=g.y+48
	var gh:=UI.hk(12)
	l_gor=UI.etiket("",22)
	l_gor.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	gh.add_child(l_gor)
	gh.add_child(_kucuk("hoparlor",func(): Telefon.ben.hoparlor_degis()))
	gorusme_k.add_child(gh)
	gorusme_k.visible=false
	_bilgi.add_child(gorusme_k)
	# --- sinema şeritleri, altyazı, seçenek
	sinema_k=Control.new()
	sinema_k.theme=UI.tema()
	sinema_k.mouse_filter=Control.MOUSE_FILTER_IGNORE
	add_child(UI.tam(sinema_k))
	for u in [true,false]:
		var r:=ColorRect.new()
		r.name="Ust" if u else "Alt"
		r.color=Color.BLACK
		r.mouse_filter=Control.MOUSE_FILTER_IGNORE
		r.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE if u else Control.PRESET_BOTTOM_WIDE)
		sinema_k.add_child(r)
	altyazi_k=UI.vk(0)
	altyazi_k.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	altyazi_k.offset_left=280
	altyazi_k.offset_right=-280
	altyazi_k.offset_top=-196-g.w
	altyazi_k.offset_bottom=-98-g.w
	altyazi_k.alignment=BoxContainer.ALIGNMENT_END
	altyazi_k.mouse_filter=Control.MOUSE_FILTER_IGNORE
	l_ad=UI.golgeli(UI.etiket("",22,UI.KEHRIBAR,"700"))
	l_ad.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	l_metin=UI.golgeli(UI.etiket("",28,UI.KIRIK,"500"),6)
	l_metin.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	l_metin.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	altyazi_k.add_child(l_ad)
	altyazi_k.add_child(l_metin)
	sinema_k.add_child(altyazi_k)
	sec_k=UI.vk(9)
	sec_k.set_anchors_and_offsets_preset(Control.PRESET_CENTER_RIGHT)
	sec_k.offset_left=-470-g.z
	sec_k.offset_right=-g.z-20
	sec_k.grow_vertical=Control.GROW_DIRECTION_BOTH
	sinema_k.add_child(sec_k)
	gec_b=UI.dugme("Geç",func(): Diyalog.ben.gec.emit(),20)
	gec_b.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
	gec_b.offset_left=-110-g.z
	gec_b.offset_right=-g.z
	gec_b.offset_top=g.y
	gec_b.offset_bottom=g.y+46
	gec_b.visible=false
	sinema_k.add_child(gec_b)
	baslik_k=Control.new()
	baslik_k.mouse_filter=Control.MOUSE_FILTER_IGNORE
	sinema_k.add_child(UI.tam(baslik_k))
	perde=ColorRect.new()
	perde.color=Color(0,0,0,0)
	perde.mouse_filter=Control.MOUSE_FILTER_IGNORE
	add_child(UI.tam(perde))
	l_perde=UI.etiket("",40,UI.KIRIK,"600")
	UI.tam(l_perde)
	l_perde.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	l_perde.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
	perde.add_child(l_perde)
	Durum.para_degisti.connect(yenile)
	Durum.bildirim.connect(_bildirim)
	Oyuncu.ben.silah_degisti.connect(yenile)
	Nufus.ben.aranma_degisti.connect(func(_n): yenile())
	yenile()
func _kucuk(ik:String,f:Callable)->Button:
	var b:=UI.dugme("",f,24,ik)
	b.custom_minimum_size=Vector2(56,52)
	b.icon_alignment=HORIZONTAL_ALIGNMENT_CENTER
	b.add_theme_stylebox_override("normal",UI.kutu(Color(0,0,0,.42),6,10,1))
	return b
func _cubuk(c:Color,h:float)->ProgressBar:
	var p:=ProgressBar.new()
	p.show_percentage=false
	p.custom_minimum_size=Vector2(0,h)
	p.add_theme_stylebox_override("fill",UI.kutu(c,2,0))
	p.add_theme_stylebox_override("background",UI.kutu(Color(0,0,0,.5),2,0))
	p.mouse_filter=Control.MOUSE_FILTER_IGNORE
	return p
func _yuva(i:int)->void:
	Oyuncu.ben.kusan(i)
func yenile()->void:
	var o:=Oyuncu.ben
	l_para.text=Veri.para(Durum.s.para)
	for i in 5:
		yildizlar.get_child(i).visible=Nufus.ben.aranma>0
		yildizlar.get_child(i).modulate=UI.KIRMIZI if i<Nufus.ben.aranma else Color(1,1,1,.18)
	for i in 4:
		var id:String=Durum.s.yuvalar[i]
		yuvalar[i].text=Veri.silah[id].ad if id!="" else "—"
		yuvalar[i].add_theme_stylebox_override("normal",UI.kutu(Color(.93,.64,.22,.35) if id!="" and id==o.silah_id else Color(0,0,0,.42),5,4,1))
		yuvalar[i].disabled=id==""
	var t:=o.tur()
	if t=="" or t=="yakin": l_mermi.text=""
	elif t=="bomba": l_mermi.text=str(o.yedek())
	else: l_mermi.text="%d / %d"%[o.sarjor(),o.yedek()]
	dokun.yenile()
# ------------------------------------------------ dokun köprüsü
func ates_basili()->bool:
	return dokun.basili.has("ates") or dokun.basili.has("ates2")
func gaz_deger()->float:
	if dokun.basili.has("gaz"): return 1.0
	if dokun.basili.has("fren"): return -1.0
	return 0.0
func elfreni()->bool:
	return dokun.basili.has("elfreni")
# ------------------------------------------------ yazılar
func altyazi(ad:String,m:String,sure:=0.0,_k:Node=null)->void:
	if not Ayar.d.altyazi_goster: return
	l_ad.text=ad
	l_metin.text=m
	l_metin.add_theme_font_size_override("font_size",int(28*Ayar.d.altyazi))
	l_ad.add_theme_font_size_override("font_size",int(22*Ayar.d.altyazi))
	_alt_t=sure if sure>0 else 9999.0
func altyazi_sil()->void:
	l_ad.text=""
	l_metin.text=""
func secenek_acik()->bool: return sec_k!=null and sec_k.visible and sec_k.get_child_count()>0
func secenek(l:Array)->void:
	UI.bosalt(sec_k)
	dokun.birak()
	dokun.visible=false
	gec_b.visible=false
	for i in l.size():
		var b:=UI.dugme(l[i],_sec.bind(i),24)
		b.alignment=HORIZONTAL_ALIGNMENT_LEFT
		b.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
		b.custom_minimum_size=Vector2(440,54 if l.size()<6 else 48)
		b.add_theme_stylebox_override("normal",UI.kutu(Color(.04,.04,.05,.86),5,12,1))
		sec_k.add_child(b)
	altyazi_k.offset_right=-520
	altyazi_k.offset_left=60
func _sec(i:int)->void:
	UI.bosalt(sec_k)
	dokun.visible=true
	altyazi_k.offset_right=-280
	altyazi_k.offset_left=280
	gec_b.visible=sinemada
	Diyalog.ben.secildi.emit(i)
func sinema(b:bool)->void:
	sinemada=b
	_bilgi.visible=not b
	gec_b.visible=b
	dokun.birak()
	UI.bosalt(sec_k)
	var t:=create_tween().set_parallel()
	t.tween_property(sinema_k.get_node("Ust"),"custom_minimum_size:y",62.0 if b else 0.0,.4)
	t.tween_property(sinema_k.get_node("Ust"),"offset_bottom",62.0 if b else 0.0,.4)
	t.tween_property(sinema_k.get_node("Alt"),"offset_top",-62.0 if b else 0.0,.4)
func hedef(m:String)->void:
	l_hedef.text=m
	if m!="": Ses.efekt2("hedef",-10)
	hedef_say(0,0)
	sure(-1)
	ilerleme(-1)
func hedef_say(a:int,b:int)->void:
	l_sayi.text="%d / %d"%[a,b] if b>0 else ""
	l_sayi.visible=b>0
func sure(x:float)->void:
	l_sure.visible=x>=0
	if x>=0: l_sure.text="%d:%02d"%[int(x)/60,int(x)%60]
func ilerleme(x:float)->void:
	ilerleme_c.visible=x>=0
	ilerleme_c.value=clampf(x,0,1)
func _baslik(ust_m:String,m:String,alt_m:String,renk:Color,s:float)->void:
	UI.bosalt(baslik_k)
	var v:=UI.vk(0)
	v.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	v.offset_left=-560
	v.offset_right=560
	v.offset_top=-150
	v.offset_bottom=40
	v.mouse_filter=Control.MOUSE_FILTER_IGNORE
	for q in [[ust_m,26,UI.KEHRIBAR,"700"],[m,74,renk,"anton"],[alt_m,26,UI.KIRIK,"600"]]:
		if q[0]=="": continue
		var l:=UI.golgeli(UI.etiket(q[0],q[1],q[2],q[3]),8)
		l.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
		v.add_child(l)
	baslik_k.add_child(v)
	v.modulate.a=0
	var t:=v.create_tween()
	t.tween_property(v,"modulate:a",1.0,.6)
	t.tween_interval(s)
	t.tween_property(v,"modulate:a",0.0,.8)
	t.tween_callback(v.queue_free)
func gorev_basligi(ad:String,u:String)->void:
	_baslik(u,ad.to_upper().replace("I","I"),"",UI.KIRIK,2.8)
func gorev_tamam(ad:String,odul:int)->void:
	_baslik("GÖREV TAMAMLANDI",ad,"Ödül: "+Veri.para(odul),UI.KIRIK,3.2)
func basarisiz(neden:String)->void:
	Ekranlar.ben.basarisiz(neden)
func karart(m:String)->void:
	l_perde.text=m
	if Diyalog.ben and Diyalog.ben.hizli:
		return
	var t:=create_tween()
	t.tween_property(perde,"color:a",1.0,.45)
	t.parallel().tween_property(l_perde,"modulate:a",1.0,.45).from(0.0)
	await t.finished
	await get_tree().create_timer(1.5 if m!="" else .3).timeout
	var t2:=create_tween()
	t2.tween_property(perde,"color:a",0.0,.9)
	t2.parallel().tween_property(l_perde,"modulate:a",0.0,.6)
func uyar(m:String)->void:
	l_uyar.text=m
	_uyar_t=1.6
func _bildirim(m:String,tur:String)->void:
	if bildirim_k.get_child_count()>4: bildirim_k.get_child(0).queue_free()
	var p:=PanelContainer.new()
	var st:=UI.kutu(Color(.04,.04,.05,.82),4,10)
	st.border_width_left=4
	st.border_color={"para":UI.YESIL,"uyari":UI.KIRMIZI,"mesaj":Color(.4,.65,.95)}.get(tur,UI.KEHRIBAR)
	p.add_theme_stylebox_override("panel",st)
	p.mouse_filter=Control.MOUSE_FILTER_IGNORE
	var l:=UI.etiket(m,21)
	l.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	l.custom_minimum_size.x=390
	p.add_child(l)
	bildirim_k.add_child(p)
	var t:=p.create_tween()
	t.tween_interval(3.6)
	t.tween_property(p,"modulate:a",0.0,.5)
	t.tween_callback(p.queue_free)
func hasar_goster()->void:
	_hasar=1.0
	titret(35)
func gorusme_basladi(ad:String)->void:
	gorusme_k.visible=true
	_gor_t=0
	gorusme_k.set_meta("ad",ad)
func gorusme_bitti()->void:
	gorusme_k.visible=false
# ------------------------------------------------ çizimler
func _mini_ciz()->void:
	var o:=Oyuncu.ben
	var p:=o.global_position
	var bw:=mini.size
	var ol:=.72 if o.arac else 1.15 # dünya birimi başına piksel
	var K:=2048.0/760.0
	var t:=Dunya.HARITA
	var r:=bw/ol*K
	mini.draw_rect(Rect2(Vector2.ZERO,bw),Color(.12,.14,.15))
	mini.draw_texture_rect_region(t,Rect2(Vector2.ZERO,bw),Rect2(Vector2((p.x+380)*K,(p.z+380)*K)-r/2,r),Color(1.25,1.25,1.25))
	var yer:=func(q:Vector3)->Vector2: return (Vector2(q.x-p.x,q.z-p.z)*ol+bw/2).clamp(Vector2(9,9),bw-Vector2(9,9))
	for k in get_tree().get_nodes_in_group("karakter"):
		if k==o or k.olu or k.global_position.distance_to(p)>90: continue
		if k.takim==1: mini.draw_circle(yer.call(k.global_position),4,Color(.45,.75,1))
		elif k.takim==2 and k.mod=="savas": mini.draw_circle(yer.call(k.global_position),4,UI.KIRMIZI)
		elif k.takim==3 and Nufus.ben.aranma>0: mini.draw_circle(yer.call(k.global_position),4,Color(.2,.35,1))
	if Ekranlar.isaret!=null:
		mini.draw_circle(yer.call(Ekranlar.isaret),6,Color(.5,.9,.6))
	if Gorev.ben.isaret!=null:
		var q:Vector2=yer.call(Gorev.ben.isaret)
		mini.draw_colored_polygon(PackedVector2Array([q+Vector2(0,-8),q+Vector2(8,0),q+Vector2(0,8),q+Vector2(-8,0)]),UI.KEHRIBAR)
	var y:=Kamera.ben.yaw
	var c:=bw/2
	var f:=Vector2(-sin(y),-cos(y))
	var s:=Vector2(-f.y,f.x)
	mini.draw_colored_polygon(PackedVector2Array([c+f*11,c-f*7+s*7,c-f*3,c-f*7-s*7]),Color.WHITE)
	mini.draw_rect(Rect2(Vector2.ZERO,bw),Color(1,1,1,.35),false,2)
func _pusula_ciz()->void:
	var w:=pusula.size.x
	var f:=UI.yazi("700")
	pusula.draw_rect(Rect2(0,0,w,34),Color(0,0,0,.28))
	var a0:=rad_to_deg(-Kamera.ben.yaw)
	for i in 24:
		var a:=i*15.0
		var d:=wrapf(a-a0,-180,180)
		if absf(d)>62: continue
		var x:=w/2+d*3.0
		var n:String={0:"K",45:"KD",90:"D",135:"GD",180:"G",225:"GB",270:"B",315:"KB"}.get(int(a),"")
		if n!="": pusula.draw_string(f,Vector2(x-20,25),n,HORIZONTAL_ALIGNMENT_CENTER,40,22 if n.length()==1 else 17,UI.KIRIK)
		else: pusula.draw_line(Vector2(x,12),Vector2(x,22),Color(1,1,1,.4),2)
	for q in [[Gorev.ben.isaret,UI.KEHRIBAR],[Ekranlar.isaret,Color(.5,.9,.6)]]:
		if q[0]==null: continue
		var v:Vector3=q[0]-Oyuncu.ben.global_position
		var x:=clampf(w/2+wrapf(rad_to_deg(atan2(v.x,-v.z))-a0,-180,180)*3.0,8,w-8)
		pusula.draw_colored_polygon(PackedVector2Array([Vector2(x-7,38),Vector2(x+7,38),Vector2(x,28)]),q[1])
	pusula.draw_line(Vector2(w/2,0),Vector2(w/2,8),UI.KEHRIBAR,2)
func _nisan_ciz()->void:
	var o:=Oyuncu.ben
	if o.arac or o.olu or not o.kontrol or durbun_c.visible or not _bilgi.visible: return
	var c:=nisan_c.size/2
	var t:=o.tur()
	var r:=UI.KIRMIZI if o.hedef_oldu>0 else (Color(1,1,1,.95) if o.hedef_isabet>0 else Color(1,1,1,.8))
	if t in["","yakin","bomba"]:
		nisan_c.draw_circle(c,2.0,Color(1,1,1,.5))
	else:
		var a:=5.0+Vector2(o.velocity.x,o.velocity.z).length()*2+Kamera.ben.tepme*6
		if not o.nisanli: a+=6
		for d in [Vector2.UP,Vector2.DOWN,Vector2.LEFT,Vector2.RIGHT]:
			nisan_c.draw_line(c+d*a,c+d*(a+9),Color(0,0,0,.5),4)
			nisan_c.draw_line(c+d*a,c+d*(a+9),r,2)
	if o.hedef_isabet>0:
		for d in [Vector2(1,1),Vector2(-1,1),Vector2(1,-1),Vector2(-1,-1)]: nisan_c.draw_line(c+d*7,c+d*14,r,2.5)
	if Gorev.ben.isaret!=null:
		var p:Vector3=Gorev.ben.isaret+Vector3(0,2.1,0)
		var u:=p.distance_to(o.global_position)
		if u>5 and not Kamera.ben.is_position_behind(p):
			var q:=Kamera.ben.unproject_position(p).clamp(Vector2(50,60),nisan_c.size-Vector2(50,60))
			nisan_c.draw_colored_polygon(PackedVector2Array([q+Vector2(-9,-6),q+Vector2(9,-6),q+Vector2(0,7)]),UI.KEHRIBAR)
			nisan_c.draw_string_outline(UI.yazi("700"),q+Vector2(-50,-14),"%d m"%u,HORIZONTAL_ALIGNMENT_CENTER,100,19,5,Color(0,0,0,.7))
			nisan_c.draw_string(UI.yazi("700"),q+Vector2(-50,-14),"%d m"%u,HORIZONTAL_ALIGNMENT_CENTER,100,19,UI.KIRIK)
func _durbun_ciz()->void:
	var s:=durbun_c.size
	var c:=s/2
	var r:=s.y*.46
	durbun_c.draw_rect(Rect2(0,0,c.x-r,s.y),Color.BLACK)
	durbun_c.draw_rect(Rect2(c.x+r,0,c.x-r,s.y),Color.BLACK)
	durbun_c.draw_arc(c,r+s.y*.13,0,TAU,72,Color.BLACK,s.y*.26)
	durbun_c.draw_line(c-Vector2(r,0),c+Vector2(r,0),Color(0,0,0,.85),1.5)
	durbun_c.draw_line(c-Vector2(0,r),c+Vector2(0,r),Color(0,0,0,.85),1.5)
	for i in range(1,5): durbun_c.draw_line(c+Vector2(-7,i*22),c+Vector2(7,i*22),Color(0,0,0,.85),1.5)
	durbun_c.draw_circle(c,2,UI.KIRMIZI)
func _process(d:float)->void:
	var o:=Oyuncu.ben
	if o==null: return
	can_c.value=o.can
	can_c.modulate=Color.WHITE if o.can>30 else Color(1,.35,.3)
	zirh_c.value=o.zirh
	zirh_c.visible=o.zirh>0
	_alt_t-=d
	if _alt_t<0 and l_metin.text!="": altyazi_sil()
	_uyar_t-=d
	l_uyar.modulate.a=clampf(_uyar_t*2,0,1)
	_hasar=move_toward(_hasar,0,d*1.4)
	(hasar_r.material as ShaderMaterial).set_shader_parameter("g",maxf(_hasar,(1-o.can/35.0)*.8 if o.can<35 else 0.0))
	if gorusme_k.visible:
		_gor_t+=d
		l_gor.text="%s   %d:%02d"%[gorusme_k.get_meta("ad"),int(_gor_t)/60,int(_gor_t)%60]
	durbun_c.visible=Kamera.ben.durbun
	arac_k.visible=o.arac!=null
	alt_bar.visible=o.arac==null
	l_mermi.visible=o.arac==null
	if o.arac:
		l_hiz.text="%d"%(o.arac.hiz()*3.6)
		yakit_c.value=o.arac.yakit
	mini.queue_redraw()
	pusula.queue_redraw()
	nisan_c.queue_redraw()
	_yen-=d
	if _yen<0:
		_yen=.4
		l_saat.text=Dunya.ben.saat_yazi()+"   "+Dunya.ben.bolge_adi(o.global_position)
		_ekip_yenile()
func _ekip_yenile()->void:
	var E:=Nufus.ben.ekip.filter(func(x): return is_instance_valid(x))
	while ekip_k.get_child_count()<E.size():
		var v:=UI.hk(8)
		v.mouse_filter=Control.MOUSE_FILTER_IGNORE
		var l:=UI.golgeli(UI.etiket("",19))
		l.custom_minimum_size.x=104
		v.add_child(l)
		var c:=_cubuk(Color(.45,.75,1),7)
		c.custom_minimum_size.x=80
		c.size_flags_vertical=Control.SIZE_SHRINK_CENTER
		v.add_child(c)
		ekip_k.add_child(v)
	for i in ekip_k.get_child_count():
		var v:=ekip_k.get_child(i)
		v.visible=i<E.size()
		if i<E.size():
			v.get_child(0).text=E[i].gorunen
			v.get_child(1).value=E[i].can/E[i].can_max*100
			v.modulate=Color(1,.4,.35) if E[i].yarali else Color.WHITE
