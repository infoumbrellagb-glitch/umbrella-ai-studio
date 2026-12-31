class_name Dokun extends Control
## Çoklu dokunmatik katman: joystick, kamera sürükleme ve özelleştirilebilir düğmeler
# id: [taraf 0 sol/1 sağ, x, y(alttan), yarıçap, simge]
const YAYA:={"ates":[1,158,205,58,"ates"],"nisan":[1,292,212,42,"nisan"],"zipla":[1,56,300,37,"zipla"],"comel":[1,56,205,37,"comel"],"yat":[1,56,110,35,"yat"],"doldur":[1,152,92,37,"doldur"],"yumruk":[1,246,112,35,"yumruk"],"omuz":[1,56,390,29,"omuz"],"siper":[1,150,318,32,"siper"],"bak":[1,240,318,29,"bak"],"ates2":[0,64,420,37,"ates"],"kos":[0,305,300,30,"kos"],"saglik":[0,366,70,31,"saglik"],"mik":[0,305,390,29,"mik"]}
const SUR:={"gaz":[1,120,190,58,"gaz"],"fren":[1,262,130,48,"fren"],"elfreni":[1,125,65,37,"elfreni"],"korna":[1,52,330,31,"korna"],"far":[1,130,330,31,"far"],"kam":[1,208,330,31,"kamera"],"siren":[1,286,330,31,"siren"],"in":[1,52,418,31,"in"],"mik":[0,305,390,29,"mik"],"sol":[0,110,150,56,"sol"],"sag":[0,270,150,56,"sag"]}
const JOY:=[0,170,185,92]
var pay:=Vector4(20,14,20,14)
var basili:={} # düğme -> parmak
var joy_p:=-1
var joy_o:=Vector2.ZERO
var joy_v:=Vector2.ZERO
var kam_p:=-1
var kam_s:=Vector2.ZERO
var bak_yaw:=Vector2.ZERO
var duzen:=false
var sec:=""
var surukle:=-1
var et_kutu:Array=[]
var _et_eski:=""
static func liste(arac:bool)->Dictionary:
	return SUR if arac else YAYA
func _ready()->void:
	mouse_filter=Control.MOUSE_FILTER_IGNORE
	if Oyuncu.ben and not duzen: Oyuncu.ben.etkilesim_degisti.connect(_et_yenile)
func yenile()->void: queue_redraw()
func aracta()->bool: return Oyuncu.ben!=null and Oyuncu.ben.arac!=null and not duzen
func gorunur(id:String)->bool:
	if duzen: return true
	var o:=Oyuncu.ben
	var t:=o.tur()
	match id:
		"doldur": return t not in["","yakin","bomba"]
		"nisan": return t not in["","yakin","bomba"]
		"ates2": return t not in["","yakin"]
		"yumruk": return t not in["","yakin"]
		"mik": return Ayar.d.mikrofon
		"siren": return o.arac and o.arac.siren!=null
		"sol","sag": return Ayar.d.get("direksiyon",0)==1
		"gaz","fren","elfreni","far","korna": return o.koltuk=="surucu"
	return true
func yer(id:String,tn:Dictionary)->Array: # [merkez, yarıçap, alfa]
	var q:Array=JOY if id=="joy" else tn[id]
	var a:Array=Ayar.d.tuslar.get(("a_" if tn==SUR and id!="joy" else "")+id,[0.0,0.0,1.0,1.0])
	var x:float=(pay.x+q[1]) if q[0]==0 else (size.x-pay.z-q[1])
	return [Vector2(x+a[0],size.y-pay.w-q[2]+a[1]),q[3]*a[2],a[3]]
func _draw()->void:
	var tn:=liste(aracta())
	var joyv=not aracta() or Ayar.d.get("direksiyon",0)==0
	if joyv:
		var j:=yer("joy",tn)
		var c:Vector2=joy_o if joy_p>=0 else j[0]
		draw_circle(c,j[1],Color(0,0,0,.20*j[2]))
		draw_arc(c,j[1],0,TAU,48,Color(1,1,1,.32*j[2]),2,true)
		draw_circle(c+joy_v*j[1]*.72,j[1]*.40,Color(1,1,1,(.62 if joy_p>=0 else .30)*j[2]))
		if sec=="joy": draw_arc(c,j[1]+8,0,TAU,48,UI.KEHRIBAR,3,true)
	for id in tn:
		if not gorunur(id): continue
		var y:=yer(id,tn)
		var bas:=basili.has(id) or _acik(id)
		var a:float=y[2]
		draw_circle(y[0],y[1],Color(.93,.64,.22,.55*a) if bas else Color(0,0,0,.32*a))
		draw_arc(y[0],y[1],0,TAU,40,Color(1,1,1,.42*a),2,true)
		var s:float=y[1]*1.05
		draw_texture_rect(Ikon.al(tn[id][4]),Rect2(y[0]-Vector2(s,s)/2,Vector2(s,s)),false,Color(1,1,1,.92*a))
		if sec==id: draw_arc(y[0],y[1]+7,0,TAU,40,UI.KEHRIBAR,3,true)
	if duzen: return
	# bağlama göre etkileşim düğmeleri
	et_kutu.clear()
	if not Oyuncu.ben.kontrol: return
	var i:=0
	var f:=UI.yazi("600")
	for e in Oyuncu.ben.etkilesim.slice(0,4):
		if e[0]=="in": continue
		var w:=f.get_string_size(e[1],HORIZONTAL_ALIGNMENT_LEFT,-1,23).x+74
		var r:=Rect2(size.x-pay.z-360-w,size.y-pay.w-215-i*62,w,52)
		var ilk:bool=i==0
		draw_style_box(UI.kutu(Color(.93,.64,.22,.92) if ilk else Color(.04,.04,.05,.78),26,0,0 if ilk else 1),r)
		var ik:Texture2D=Ikon.al({"konus":"konus","kapi":"kapi","bin":"araba","ara":"ara","kaldir":"kaldir","otur":"otur","kalk":"zipla","ozel":"al"}.get(e[0],"al"))
		var rn:=Color(.08,.06,.03) if ilk else UI.KIRIK
		draw_texture_rect(ik,Rect2(r.position+Vector2(15,11),Vector2(30,30)),false,rn)
		draw_string(f,r.position+Vector2(54,34),e[1],HORIZONTAL_ALIGNMENT_LEFT,-1,23,rn)
		et_kutu.append([r,e])
		i+=1
func _acik(id:String)->bool:
	if duzen: return false
	var o:=Oyuncu.ben
	match id:
		"nisan": return o.nisanli
		"comel": return o.comel==1
		"yat": return o.comel==2
		"siper": return o.siper
		"kos": return o.oto_kos
		"far": return o.arac and o.arac.farlar
		"siren": return o.arac and o.arac.siren_acik
	return false
func _et_yenile()->void:
	var s:=""
	for e in Oyuncu.ben.etkilesim: s+=e[1]+str(e[2])
	if s!=_et_eski:
		_et_eski=s
		queue_redraw()
func birak()->void:
	basili.clear()
	joy_p=-1
	joy_v=Vector2.ZERO
	kam_p=-1
	if Oyuncu.ben:
		Oyuncu.ben.girdi=Vector2.ZERO
		Oyuncu.ben.ates=false
		if Oyuncu.ben.arac: Oyuncu.ben.arac.korna(false)
	SesKomut.birak()
	queue_redraw()
func _unhandled_input(e:InputEvent)->void:
	if duzen:
		_duzen_girdi(e)
		return
	if not is_visible_in_tree() or Oyuncu.ben==null: return
	if e is InputEventScreenTouch:
		if e.pressed: _bas(e.index,e.position)
		else: _kaldir(e.index)
	elif e is InputEventScreenDrag: _surukle(e)
func _yerel(p:Vector2)->Vector2: return p
func _bas(ix:int,p:Vector2)->void:
	for k in et_kutu:
		if (k[0] as Rect2).grow(6).has_point(p):
			_etkilesim(k[1])
			return
	var tn:=liste(aracta())
	for id in tn:
		if not gorunur(id): continue
		var y:=yer(id,tn)
		if p.distance_to(y[0])<y[1]*1.15:
			basili[id]=ix
			_dugme(id)
			if id in["ates","ates2","bak"] and kam_p<0:
				kam_p=ix
				kam_s=p
			queue_redraw()
			return
	if p.x<size.x*.42 and joy_p<0 and (not aracta() or Ayar.d.get("direksiyon",0)==0):
		joy_p=ix
		joy_o=p
		var j:=yer("joy",tn)
		if p.distance_to(j[0])<j[1]*1.5: joy_o=j[0]
		_joy(p)
	elif kam_p<0:
		kam_p=ix
		kam_s=p
func _joy(p:Vector2)->void:
	var j:=yer("joy",liste(aracta()))
	joy_v=((p-joy_o)/j[1]).limit_length(1.0)
	var o:=Oyuncu.ben
	o.girdi=joy_v if joy_v.length()>.12 else Vector2.ZERO
	o.kos=joy_v.y<-.92
	if o.oto_kos and joy_v.y>.3: o.oto_kos=false
	queue_redraw()
func _surukle(e:InputEventScreenDrag)->void:
	if e.index==joy_p: _joy(e.position)
	elif e.index==kam_p:
		var d:=e.position-kam_s
		kam_s=e.position
		Kamera.ben.dondur(d.x*.0042,d.y*.0036)
func _kaldir(ix:int)->void:
	if ix==joy_p:
		joy_p=-1
		joy_v=Vector2.ZERO
		Oyuncu.ben.girdi=Vector2.ZERO
		Oyuncu.ben.kos=false
	if ix==kam_p: kam_p=-1
	for id in basili.keys():
		if basili[id]==ix:
			basili.erase(id)
			_birakildi(id)
	queue_redraw()
func _birakildi(id:String)->void:
	var o:=Oyuncu.ben
	match id:
		"ates","ates2": o.ates=false
		"korna": if o.arac: o.arac.korna(false)
		"bak": Kamera.ben.yaw=bak_yaw.x; Kamera.ben.pitch=bak_yaw.y; Kamera.ben.serbest_bak=false
		"mik": SesKomut.birak()
		"sol","sag": o.girdi.x=0
func _dugme(id:String)->void:
	var o:=Oyuncu.ben
	Hud.titret(8)
	match id:
		"ates","ates2": o.ates=true
		"nisan": o.nisanli=not o.nisanli
		"zipla": o.zipla()
		"comel": o.egil(1)
		"yat": o.egil(2)
		"doldur": o.doldur()
		"yumruk": o.dipcik()
		"omuz": Kamera.ben.omuz*=-1
		"siper": o.siper_al()
		"bak": bak_yaw=Vector2(Kamera.ben.yaw,Kamera.ben.pitch); Kamera.ben.serbest_bak=true
		"kos": o.oto_kos=not o.oto_kos
		"saglik": _iyiles()
		"mik": SesKomut.bas()
		"korna": o.arac.korna(true); Nufus.ben.korna(o.global_position)
		"far": o.arac.far(not o.arac.farlar)
		"kam": Kamera.ben.arac_kam=(Kamera.ben.arac_kam+1)%3
		"siren": o.arac.siren_yak(not o.arac.siren_acik)
		"in": o.bin_in()
		"sol": o.girdi.x=-1
		"sag": o.girdi.x=1
func _iyiles()->void:
	var e:Dictionary=Durum.s.esya
	var s:="ilkyardim" if Oyuncu.ben.can<45 and int(e.get("ilkyardim",0))>0 else "bandaj"
	if int(e.get(s,0))<=0: s="ilkyardim"
	if int(e.get(s,0))<=0: Hud.ben.uyar("Sağlık malzemesi yok")
	else: Oyuncu.ben.esya_kullan(s)
func _etkilesim(e:Array)->void:
	var o:=Oyuncu.ben
	Hud.titret(10)
	if e[2]!=null and e[2] is Object and not is_instance_valid(e[2]): return
	match e[0]:
		"konus": if not Gorev.ben.konus_hedefi(e[2]): Diyalog.ben.serbest(e[2])
		"bin": o.bin_in()
		"kapi": (e[2] as Kapi).ac_kapa(o.global_position)
		"ara": Durum.bildir((e[2] as Npc).ustunu_ara()); o.bir_kez("kalk",3.0,.3); Hud.ben.yenile()
		"kaldir": o.bir_kez("kalk",2.0,.4); (e[2] as Npc).kaldir()
		"otur": o.otur(e[2])
		"kalk": o.kalk_oturma()
		"ozel": Ekranlar.ben.ozel(e[2])
# ------------------------------------------------ düzenleme kipi
func _duzen_girdi(e:InputEvent)->void:
	if e is InputEventScreenTouch and e.pressed:
		for id in ["joy"]+YAYA.keys():
			var y:=yer(id,YAYA)
			if e.position.distance_to(y[0])<y[1]*1.1:
				sec=id
				surukle=e.index
				secim.emit(id)
				queue_redraw()
				return
	elif e is InputEventScreenTouch: surukle=-1
	elif e is InputEventScreenDrag and e.index==surukle and sec!="":
		var a:Array=Ayar.d.tuslar.get(sec,[0.0,0.0,1.0,1.0]).duplicate()
		a[0]+=e.relative.x
		a[1]+=e.relative.y
		Ayar.d.tuslar[sec]=a
		queue_redraw()
signal secim(id:String)
