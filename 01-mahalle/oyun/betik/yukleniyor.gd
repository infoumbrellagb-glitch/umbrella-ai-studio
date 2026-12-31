extends Control
## Gerçek yükleme: başlangıçta gereken parça ve modeller arka planda belleğe alınır
static var tut:=[]
var l:=[]
var bar:ProgressBar
var y:Label
var _i:=0
var _ist:={}
func _ready()->void:
	theme=UI.tema()
	UI.tam(self)
	var z:=ColorRect.new()
	z.color=Color(.02,.02,.025)
	add_child(UI.tam(z))
	var g:=UI.guvenli(get_viewport())
	var v:=UI.vk(10)
	v.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	v.offset_left=g.x+40
	v.offset_right=-g.z-40
	v.offset_top=-190-g.w
	v.offset_bottom=-30-g.w
	add_child(v)
	v.add_child(UI.etiket(Durum.s.yer,54,UI.KIRIK,"anton"))
	y=UI.paragraf(["Ekibinle iyi geçin; sadakati düşen dostun çağırınca gelmez.","Siper al, sonra omuz değiştir: köşeyi görünmeden dönersin.","Polis izini kaybedene kadar gözden uzak dur.","Nuri Usta motoru dinler, derdini anlar. Aracını ona götür.","Yağmurda lastikler kayar, frene erken bas."].pick_random(),23)
	v.add_child(y)
	bar=ProgressBar.new()
	bar.show_percentage=false
	bar.custom_minimum_size.y=8
	v.add_child(bar)
	var J:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://varliklar/dunya/dunya.json"))
	var p:=Vector2(J.noktalar.ev_yatak[0],J.noktalar.ev_yatak[2])
	if Durum.s.konum!=null: p=Vector2(Durum.s.konum[0],Durum.s.konum[2])
	for k in J.parcalar:
		var q:PackedStringArray=k.split(",")
		if Vector2(float(q[0])*70,float(q[1])*70).distance_to(p)<Ayar.gorus()+50: l.append("res://varliklar/dunya/parca/%s.glb"%J.parcalar[k])
	for m in ["animasyon",Durum.s.kiyafet,"sivil1","sivil2","sivil3","sivil4","kadin1","kadin2","kadin3"]: l.append("res://varliklar/karakter/%s.glb"%m)
	for m in ["sedan_e39","klasik","sedan_e36","taksi","alman_eski","minibus","jant1","jant2"]: l.append("res://varliklar/arac/%s.glb"%m)
	bar.max_value=l.size()
func _process(_d:float)->void:
	while _ist.size()<4 and _i<l.size():
		ResourceLoader.load_threaded_request(l[_i])
		_ist[l[_i]]=1
		_i+=1
	for k in _ist.keys():
		var s:=ResourceLoader.load_threaded_get_status(k)
		if s==ResourceLoader.THREAD_LOAD_IN_PROGRESS: continue
		if s==ResourceLoader.THREAD_LOAD_LOADED: tut.append(ResourceLoader.load_threaded_get(k))
		_ist.erase(k)
		bar.value+=1
	if _i>=l.size() and _ist.is_empty():
		set_process(false)
		await get_tree().process_frame
		get_tree().change_scene_to_file("res://sahneler/oyun.tscn")
