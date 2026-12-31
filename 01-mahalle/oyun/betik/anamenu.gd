extends Node3D
## Ana menü: gece Adana sokağı, kahvehane önü, sinematik kamera
var dunya:Dunya
var kam:Camera3D
var t:=0.0
var plan:=0
var kisiler:=[]
var arayuz:CanvasLayer
var ekran:Ekranlar
var karartma:ColorRect
# kamera planları: [başlangıç, bitiş, bakış başlangıç, bakış bitiş, süre, fov]
const PLAN:=[[Vector3(-15,1.7,-6),Vector3(-7,1.9,-7.5),Vector3(4,1.6,-19),Vector3(3,1.4,-19),20.0,42.0],[Vector3(9,1.25,-9.5),Vector3(5.5,1.35,-10),Vector3(-1,1.2,-17.5),Vector3(0,1.2,-18),17.0,34.0],[Vector3(26,1.5,-3),Vector3(15,1.7,-4.5),Vector3(-4,2.2,-17),Vector3(-6,1.8,-17),19.0,36.0]]
func _ready()->void:
	var y:=Durum.son_yuva()
	if y>=0: Durum.s.merge(Durum.oku(y),true)
	dunya=Dunya.new()
	add_child(dunya)
	dunya.saat=22.4
	dunya.hiz=0.0
	dunya.hava_ayarla("acik",true)
	dunya.islak=.8
	dunya.hazirla(Vector3(0,0,-10))
	dunya.guncelle_gok()
	kam=Camera3D.new()
	kam.far=330
	add_child(kam)
	kam.current=true
	var o=dunya.J.oturma.filter(func(q): return q[4]=="kahve_dis")
	var M:=["dursun","huseyin","sivil2","tayfun","kerem","sivil1","haydar","sivil3"]
	for i in mini(M.size(),o.size()):
		var k:=_kisi(M[i],Vector3(o[i][0],o[i][1],o[i][2]),o[i][3])
		k.position.y=o[i][1]-.47*k.olcek
		k.sabit=["otur_konus","otur","otur_konus2"][i%3]
		k.oynat(k.sabit,0)
		if i%2==0: k.eline_al("cay")
	for q in [["baran",Vector3(-4.6,0,-13.2),1.3,"sigara"],["poyraz",Vector3(-3.4,0,-12.8),-1.6,"konus1"]]: 
		var k:=_kisi(q[0],q[1],q[2])
		k.sabit=q[3]
		k.oynat(q[3],0)
	for q in dunya.J.park:
		if Vector2(q[0],q[2]+10).length()<62:
			var rs:=RandomNumberGenerator.new()
			rs.seed=int(q[0]*7+q[2]*13)
			var a:=Arac.new().kur(["klasik","sedan_e36","sedan_e39","alman_eski","klasik","sedan_e60"][rs.randi()%6],Veri.renkler.values()[rs.randi()%7],1+rs.randi()%4)
			a.position=Vector3(q[0],q[1],q[2])
			a.rotation.y=q[3]
			add_child(a)
			a.park()
	_arayuz()
	Ses.muzik_cal("menu",-5,3)
	Ses.ortam_ayarla("sehir_gece",-16)
	Ses.ortam_ayarla("kahve",-24)
func _kisi(id:String,p:Vector3,y:float)->Karakter:
	var k:=Karakter.new()
	k.kimlik=id
	add_child(k)
	k.model_kur(id)
	k.position=p
	k.yon=y
	k.rotation.y=y
	kisiler.append(k)
	return k
func _arayuz()->void:
	arayuz=CanvasLayer.new()
	add_child(arayuz)
	var c:=Control.new()
	c.theme=UI.tema()
	arayuz.add_child(UI.tam(c))
	karartma=ColorRect.new()
	karartma.color=Color.BLACK
	karartma.mouse_filter=Control.MOUSE_FILTER_IGNORE
	c.add_child(UI.tam(karartma))
	var gd:=TextureRect.new()
	var gt:=GradientTexture2D.new()
	var gr:=Gradient.new()
	gr.colors=PackedColorArray([Color(0,0,0,.86),Color(0,0,0,.45),Color(0,0,0,0)])
	gr.offsets=PackedFloat32Array([0,.45,1])
	gt.gradient=gr
	gd.texture=gt
	gd.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	gd.mouse_filter=Control.MOUSE_FILTER_IGNORE
	gd.set_anchors_and_offsets_preset(Control.PRESET_LEFT_WIDE)
	gd.offset_right=760
	c.add_child(gd)
	var g:=UI.guvenli(get_viewport())
	var v:=UI.vk(5)
	v.set_anchors_and_offsets_preset(Control.PRESET_LEFT_WIDE)
	v.offset_left=g.x+44
	v.offset_right=g.x+430
	v.offset_top=14
	v.offset_bottom=-14
	v.alignment=BoxContainer.ALIGNMENT_CENTER
	c.add_child(v)
	var b:=UI.hk(16)
	b.add_child(UI.etiket("01",112,UI.KEHRIBAR,"anton"))
	var b2:=UI.etiket("Mahalle",74,UI.KIRIK,"anton")
	b2.size_flags_vertical=Control.SIZE_SHRINK_CENTER
	b.add_child(b2)
	v.add_child(b)
	var var_:=Durum.son_yuva()>=0
	var L:=[]
	if var_: L.append(["Devam et",_devam])
	L+=[["Hikâyeye başla",_basla],["Serbest dolaşım",_serbest],["Karakterler",_ac.bind("karakterler")],["Garaj",_ac.bind("garaj")],["Envanter",_ac.bind("envanter")],["Harita",_ac.bind("harita")],["Kayıtlar",_ac.bind("kayitlar")],["Ayarlar",_ac.bind("ayarlar")]]
	for i in L.size():
		var d:=UI.dugme(L[i][0],L[i][1],28 if i<1 else 24)
		d.alignment=HORIZONTAL_ALIGNMENT_LEFT
		d.custom_minimum_size.y=58 if i<1 else 46
		d.add_theme_stylebox_override("normal",UI.kutu(Color(.93,.64,.22,.92),4,14) if i==0 else StyleBoxEmpty.new())
		if i==0: d.add_theme_color_override("font_color",Color(.08,.06,.03))
		if i==0: d.add_theme_color_override("font_hover_color",Color(.08,.06,.03))
		v.add_child(d)
	ekran=Ekranlar.new()
	ekran.menu_kipi=true
	add_child(ekran)
	add_child(SesKomut.new())
	ekran.menu_don.connect(func(): arayuz.visible=true)
	Durum.bildirim.connect(_bildir)
func _bildir(m:String,_t:String)->void:
	var l:=UI.golgeli(UI.etiket(m,24,UI.KEHRIBAR))
	l.position=Vector2(480,30)
	ekran.add_child(l)
	get_tree().create_timer(3).timeout.connect(l.queue_free)
func _ac(a:String)->void:
	arayuz.visible=false
	ekran.ac(a)
func _devam()->void:
	if Durum.yukle(Durum.son_yuva()): _git()
func _bos()->int:
	for i in 4: if Durum.oku(i).is_empty(): return i
	return -1
func _basla()->void:
	_yeni(false)
func _serbest()->void:
	_yeni(true)
func _yeni(sb:bool)->void:
	var y:=_bos()
	if y<0:
		Durum.bildir("Tüm kayıt yuvaları dolu. Yeni oyun için birini sil.")
		_ac("kayitlar")
		return
	Durum.sifirla()
	Durum.yuva=y
	Durum.serbest=sb
	Durum.s.serbest=sb
	if sb:
		Durum.s.para=25000
		Durum.silah_ekle("tabanca_9mm")
	_git()
func _git()->void:
	Ses.muzik_cal("",0,1.5)
	var c:=ColorRect.new()
	c.color=Color(0,0,0,0)
	ekran.add_child(UI.tam(c))
	var tw:=create_tween()
	tw.tween_property(c,"color:a",1.0,.6)
	await tw.finished
	get_tree().change_scene_to_file("res://sahneler/yukleniyor.tscn")
func _process(d:float)->void:
	t+=d
	var p:Array=PLAN[plan]
	var x:=clampf(t/p[4],0,1)
	var e:=x*x*(3-2*x)
	kam.position=(p[0] as Vector3).lerp(p[1],lerpf(x,e,.5))+Vector3(sin(t*.7),cos(t*.9),0)*.012
	kam.look_at((p[2] as Vector3).lerp(p[3],e))
	kam.fov=p[5]
	karartma.color.a=maxf(clampf(1-t/1.4,0,1),clampf((t-p[4]+1.0),0,1))
	if t>p[4]:
		t=0
		plan=(plan+1)%PLAN.size()
	for k in kisiler: k.temel(d)
func _exit_tree()->void:
	Durum.bildirim.disconnect(_bildir)
	Ses.ortam_sus()
	Dunya.ben=null
	Ekranlar.ben=null
	SesKomut.ben=null
