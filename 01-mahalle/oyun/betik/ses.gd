extends Node
## Ses yönetimi: 3B efekt havuzu, replikler, müzik, ortam, telefon
const EF:="res://varliklar/ses/efekt/"; var havuz:Array[AudioStreamPlayer3D]=[]; var duz:Array[AudioStreamPlayer]=[]; var bellek:={}; var muzik:AudioStreamPlayer; var muzik2:AudioStreamPlayer; var tel:AudioStreamPlayer; var ortam:={}; var agiz_ix:={}; var agiz_bin:PackedByteArray; var caliyor:=""; var kendi_muzik:Array=[]; var kendi_i:=0
func _ready()->void:
	process_mode=Node.PROCESS_MODE_ALWAYS
	for i in 28: var p:=AudioStreamPlayer3D.new(); p.max_distance=140; add_child(p); havuz.append(p)
	for i in 8: var p:=AudioStreamPlayer.new(); add_child(p); duz.append(p)
	muzik=AudioStreamPlayer.new(); muzik.bus="Muzik"; add_child(muzik); muzik2=AudioStreamPlayer.new(); muzik2.bus="Muzik"; add_child(muzik2); tel=AudioStreamPlayer.new(); tel.bus="Telefon"; add_child(tel); muzik.finished.connect(_muzik_bitti)
	agiz_ix=JSON.parse_string(FileAccess.get_file_as_string("res://varliklar/ses/agiz.json")) if FileAccess.file_exists("res://varliklar/ses/agiz.json") else {}
	agiz_bin=FileAccess.get_file_as_bytes("res://varliklar/ses/agiz.bin") if FileAccess.file_exists("res://varliklar/ses/agiz.bin") else PackedByteArray()
	DirAccess.make_dir_recursive_absolute("user://Muzik"); var n:="user://Muzik/BENIOKU.txt"
	if not FileAccess.file_exists(n): var f:=FileAccess.open(n,FileAccess.WRITE); f.store_string("Ana menüde çalmasını istediğin .mp3 dosyalarını bu klasöre koy.\nDosyalar uygulaması > iPhone'umda > 01 Mahalle > Muzik\n"); f.close()
func yukle(a:String)->AudioStream:
	if bellek.has(a): return bellek[a]
	var y:=EF+a+".ogg"; var s:AudioStream=load(y) if ResourceLoader.exists(y) else null; bellek[a]=s; return s
func _cesit(a:String)->AudioStream: # a, a1, a2...
	var l:=[]
	for i in range(1,5): if ResourceLoader.exists(EF+a+str(i)+".ogg"): l.append(a+str(i))
	return yukle(l.pick_random() if l.size()>0 else a)
func efekt(a:String,p:Vector3,db:=0.0,bus:="Ortam",perde:=1.0,mes:=6.0)->void:
	var s:=_cesit(a); if s==null: return
	var b:AudioStreamPlayer3D=null
	for q in havuz: if not q.playing: b=q; break
	if b==null: b=havuz.pick_random()
	var kap:=kapali(p); b.stream=s; b.bus=bus; b.unit_size=mes; b.volume_db=db-(7 if kap else 0); b.pitch_scale=perde*randf_range(.96,1.04); b.attenuation_filter_cutoff_hz=1100 if kap else 7000; b.global_position=p; b.play()
func kapali(p:Vector3)->bool: # duvar arkası duyum
	var k:=get_viewport().get_camera_3d(); if k==null or k.global_position.distance_to(p)<2.5: return false
	var q:=PhysicsRayQueryParameters3D.create(k.global_position,p+Vector3(0,.4,0),1); var w:=k.get_world_3d(); return not w.direct_space_state.intersect_ray(q).is_empty() if w and Engine.is_in_physics_frame() else false
func efekt2(a:String,db:=0.0,bus:="Master",perde:=1.0)->void:
	var s:=_cesit(a); if s==null: return
	for q in duz: if not q.playing: q.stream=s; q.bus=bus; q.volume_db=db; q.pitch_scale=perde; q.play(); return
func adim(p:Vector3,h:float,oyuncu:bool)->void: efekt("adim",p,(-16 if h<2 else -10)-(0 if oyuncu else 5),"Ortam",1.0,3.0)
func arayuz(a:="tik")->void: efekt2(a,-8)
func replik(id:String)->AudioStream: var y:="res://varliklar/ses/replik/"+id+".ogg"; return load(y) if ResourceLoader.exists(y) else null
func agiz_verisi(id:String)->PackedByteArray: var a=agiz_ix.get(id); return agiz_bin.slice(int(a[0]),int(a[0])+int(a[1])) if a!=null else PackedByteArray()
func telefonda(s:AudioStream)->void: tel.stream=s; tel.play()
func telefon_sus()->void: tel.stop()
func muzik_cal(a:String,db:=-6.0,sure:=2.0)->void:
	if caliyor==a: return
	caliyor=a; var t:=create_tween(); t.set_parallel(); t.tween_property(muzik,"volume_db",-50.0,sure*.6)
	if a=="": t.chain().tween_callback(muzik.stop); return
	var e:=muzik; muzik=muzik2; muzik2=e; if not muzik.finished.is_connected(_muzik_bitti): muzik.finished.connect(_muzik_bitti)
	var s:AudioStream=null
	if a=="menu": kendi_tara(); if kendi_muzik.size()>0: s=_mp3(kendi_muzik[kendi_i%kendi_muzik.size()])
	if s==null and ResourceLoader.exists("res://varliklar/ses/muzik/"+a+".ogg"): s=load("res://varliklar/ses/muzik/"+a+".ogg")
	if s==null: return
	muzik.stream=s; muzik.volume_db=-40; muzik.play(); t.tween_property(muzik,"volume_db",db,sure)
func _muzik_bitti()->void:
	if caliyor=="": return
	if caliyor=="menu" and kendi_muzik.size()>0: kendi_i+=1; var s:=_mp3(kendi_muzik[kendi_i%kendi_muzik.size()]); if s: muzik.stream=s
	muzik.play()
func kendi_tara()->void:
	kendi_muzik.clear(); var d:=DirAccess.open("user://Muzik")
	if d:
		for f in d.get_files(): if f.to_lower().ends_with(".mp3"): kendi_muzik.append("user://Muzik/"+f)
func _mp3(y:String)->AudioStream:
	var b:=FileAccess.get_file_as_bytes(y); if b.size()<1000: return null
	return AudioStreamMP3.load_from_buffer(b)
func ortam_ayarla(a:String,db:float)->void:
	if not ortam.has(a):
		var s:=yukle(a); if s==null: return
		if s is AudioStreamOggVorbis: s.loop=true
		var p:=AudioStreamPlayer.new(); p.bus="Ortam"; p.stream=s; p.volume_db=-60; add_child(p); ortam[a]=[p,-60.0]
	ortam[a][1]=db
func ortam_sus()->void: for a in ortam: ortam[a][1]=-60.0
func _process(d:float)->void:
	for a in ortam:
		var p:AudioStreamPlayer=ortam[a][0]; p.volume_db=move_toward(p.volume_db,ortam[a][1],d*25)
		if p.volume_db>-55 and not p.playing: p.play()
		elif p.volume_db<=-58 and p.playing: p.stop()
func zil_sus()->void:
	var z:=[yukle("zil"),yukle("zil1")]
	for q in duz: if q.playing and q.stream!=null and q.stream in z: q.stop()
