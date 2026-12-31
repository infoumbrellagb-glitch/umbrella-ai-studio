class_name Karakter extends CharacterBody3D
## Oyuncu ve NPC'lerin ortak gövdesi: model, animasyon, konuşma/dudak, can, silah
signal oldu(k:Karakter); signal vuruldum(k:Karakter,kim:Node); signal konusma_bitti
static var kutuphane:AnimationLibrary; static var hazir_malzeme:={}
var kimlik:=""; var gorunen:=""; var model_ad:=""; var model:Node3D; var sk:Skeleton3D; var ap:AnimationPlayer; var poz:Poz; var olcek:=1.0
var can:=100.0; var can_max:=100.0; var zirh:=0.0; var yarali:=false; var olu:=false; var takim:=0 # 0 sivil 1 ekip 2 düşman 3 polis
var yon:=0.0; var klip:=""; var sabit:=""; var tek:=0.0; var yurume:="yuru"; var kafa_m:Array[MeshInstance3D]=[]; var hiz_v:=Vector3.ZERO; var sesci:AudioStreamPlayer3D; var agiz:PackedByteArray; var agiz_t:=0.0; var konusuyor:=false; var gozkirp:=2.0; var duygu:=""; var duygu_g:=0.0
var silah_id:=""; var silah_d:Node3D; var el_r:BoneAttachment3D; var silah_mod:Node3D; var kapsul:CollisionShape3D; var arac=null; var koltuk:=""; var comel:=0; var adim_t:=0.0; var yuzey:=0
var kemik_ek:={}; var esya_el:Node3D
const YER:=9.8*1.9
func model_kur(m:String)->void:
	if kutuphane==null: var a:=(load("res://varliklar/karakter/animasyon.glb") as PackedScene).instantiate(); kutuphane=(a.find_child("AnimationPlayer") as AnimationPlayer).get_animation_library(""); a.free()
	var eski_silah:=silah_id; if model: silah_tak(""); model.queue_free(); kafa_m.clear()
	model_ad=m; model=(load("res://varliklar/karakter/%s.glb"%m) as PackedScene).instantiate(); add_child(model); sk=model.find_child("Skeleton3D",true,false); ap=AnimationPlayer.new(); model.add_child(ap); ap.add_animation_library("",kutuphane); ap.playback_default_blend_time=.22
	olcek=sk.get_bone_rest(sk.find_bone("Kalca")).origin.y/.975; sk.motion_scale=olcek; poz=Poz.new(); sk.add_child(poz); poz.kur(sk); var ky=Veri.kisi.get(kimlik,Veri.kisi.get(m,{})).get("yur"); if ky is Array: poz.yur=ky; yurume=ky[0]
	for mi in model.find_children("*","MeshInstance3D",true,false):
		mi.visibility_range_end=95; mi.lod_bias=.8; mi.layers=3
		if mi.mesh.get_blend_shape_count()>0: kafa_m.append(mi)
		if mi.name in ["Goz","Dis","Kas","Kirpik"]: mi.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; mi.visibility_range_end=28
		for i in mi.mesh.get_surface_count(): _mal(mi.mesh.surface_get_material(i))
	el_r=BoneAttachment3D.new(); el_r.bone_name="ElR"; sk.add_child(el_r); klip=""; oynat("dur",0)
	if eski_silah!="": silah_tak(eski_silah)
func _mal(m:Material)->void:
	if m==null or hazir_malzeme.has(m): return
	hazir_malzeme[m]=1; var s:=m as StandardMaterial3D; if s==null: return
	match s.resource_name:
		"Cilt": s.metallic_specular=.22; s.roughness=.62; s.rim_enabled=true; s.rim=.12; s.rim_tint=.8
		"Sac": s.metallic_specular=.3; s.roughness=.6
		"Goz": s.metallic_specular=.8
		_: if s.resource_name.begins_with("K_"): s.metallic_specular=.3
func _ready()->void:
	if kapsul==null:
		kapsul=CollisionShape3D.new(); var c:=CapsuleShape3D.new(); c.radius=.27; c.height=1.72; kapsul.shape=c; kapsul.position.y=.87; add_child(kapsul)
	collision_layer=2; collision_mask=1|4; floor_max_angle=deg_to_rad(52); floor_snap_length=.35; floor_stop_on_slope=true
	sesci=AudioStreamPlayer3D.new(); sesci.bus="Karakter"; sesci.unit_size=5.0; sesci.max_distance=40; sesci.position.y=1.6; sesci.finished.connect(_ses_bitti); add_child(sesci)
func oynat(k:String,gecis:=.22,hz:=1.0)->void:
	if ap==null: return
	if klip!=k: klip=k; ap.play(k,gecis,hz); poz.yg_h=1.0 if k.begins_with("yuru") else (.45 if k.begins_with("kos") else (.7 if k in["dur","dur_bak","konus1","konus2","konus3","tartis1","tartis2","telefon","sigara"] else 0.0))
	else: ap.speed_scale=1.0; if ap.is_playing(): ap.play(k,-1,hz)
func bir_kez(k:String,hz:=1.0,kes:=1.0)->float: var u:=kutuphane.get_animation(k).length/hz*kes; tek=u; klip=k; ap.play(k,.12,hz); ap.seek(0,false); return u
func yon_ver(y:float,dt:float,h:=10.0)->void: yon=lerp_angle(yon,y,1-exp(-h*dt)); rotation.y=yon
func ileri()->Vector3: return Vector3(sin(yon),0,cos(yon))
func bas()->Vector3: return global_position+Vector3(0,1.62*olcek if comel==0 else 1.05,0)
# yerel hız -> yürüyüş klibi
func hareket_klip(v:Vector3,nisanli:bool)->void:
	if tek>0 or sabit!="" or olu: return
	var h:=Vector2(v.x,v.z).length(); poz.alt_h=0.0
	if h<.12: oynat(["dur","comel_dur","yat"][comel] if not yarali else "yerde",.25); return
	var g:=1.0; var fark:=wrapf(atan2(v.x,v.z)-yon,-PI,PI)
	if nisanli or absf(fark)>.6:
		if absf(fark)>1.9: g=-1.0; fark=wrapf(fark+PI,-PI,PI)
		poz.alt_h=clampf(fark,-1.2,1.2)
	if comel==2: oynat("surun",.2,g*h/.8); return
	if comel==1: oynat("comel_yuru",.2,g*h/1.1/olcek); return
	if h<1.45: oynat(yurume,.25,g*h/(1.03 if yurume!="yuru_agir" else .7)/olcek)
	elif h<2.6: oynat("yuru_hizli",.22,g*h/1.95/olcek)
	elif h<4.6: oynat("kos_hafif" if h<3.5 else "kos",.2,g*h/(3.1 if h<3.5 else 3.8)/olcek)
	else: oynat("kos",.2,g*h/3.8/olcek)
func _adim(dt:float,h:float)->void:
	adim_t-=dt*h; if adim_t<0 and is_on_floor(): adim_t=.78 if h<2.5 else 1.35; Ses.adim(global_position,h,kimlik=="savas")
# ------------------------------------------------------------------ yüz
func konus(id:String,telefon:=false)->float:
	var s:=Ses.replik(id); if s==null: konusma_bitti.emit.call_deferred(); return 0.0
	agiz=Ses.agiz_verisi(id); agiz_t=0; konusuyor=true
	if telefon: Ses.telefonda(s)
	else: sesci.stream=s; sesci.pitch_scale=1; sesci.play()
	if telefon: get_tree().create_timer(s.get_length()).timeout.connect(_ses_bitti)
	return s.get_length()
func sus()->void: sesci.stop(); if konusuyor: _ses_bitti()
func _ses_bitti()->void: konusuyor=false; agiz=PackedByteArray(); konusma_bitti.emit()
func bakis(p:Variant)->void: poz.bak_nokta=p
func _yuz(dt:float)->void:
	if kafa_m.is_empty(): return
	var a:=0.0; var gn:=0.0; var yv:=0.0
	if konusuyor:
		agiz_t+=dt; var i:=int(agiz_t*25)*3; if i+5<agiz.size(): var f:=fmod(agiz_t*25,1.0); a=lerpf(agiz[i],agiz[i+3],f)/255.0; gn=lerpf(agiz[i+1],agiz[i+4],f)/255.0; yv=lerpf(agiz[i+2],agiz[i+5],f)/255.0
	gozkirp-=dt; var kp:=0.0; if gozkirp<.16: kp=sin(clampf(gozkirp/.16,0,1)*PI); if gozkirp<0: gozkirp=randf_range(1.8,5.0)
	if olu: kp=.9
	duygu_g=move_toward(duygu_g,1.0 if duygu!="" else 0.0,dt*2)
	for m in kafa_m:
		_bs(m,"AgizAc",a*.75); _bs(m,"Genis",gn*.45); _bs(m,"Yuvarlak",yv*.6); _bs(m,"Kirp",kp)
		_bs(m,"Gulumse",duygu_g*(.55 if duygu=="mutlu" else 0.0)); _bs(m,"Uzgun",duygu_g*(.5 if duygu in["uzgun","yorgun"] else 0.0)); _bs(m,"KasCat",duygu_g*(.8 if duygu in["kizgin","supheli"] else 0.0)); _bs(m,"KasKaldir",maxf(duygu_g*(.6 if duygu in["korkmus","heyecan"] else 0.0),a*.18))
static func _bs(m:MeshInstance3D,n:String,v:float)->void: var i:=m.find_blend_shape_by_name(n); if i>=0: m.set_blend_shape_value(i,v)
# ------------------------------------------------------------------ silah
func silah_tak(id:String)->void:
	if silah_mod: silah_mod.queue_free(); silah_mod=null
	silah_id=id; poz.silah=null; poz.tur=""; poz.sol_nokta=null; poz.kivrim_h[1]=.35; poz.nisan_h=0; poz.doldur=0
	if id=="": return
	var v:Dictionary=Veri.silah[id]; var u:Dictionary=Veri.silah_uc.get(id,{}); silah_mod=(load("res://varliklar/silah/%s.glb"%id) as PackedScene).instantiate(); el_r.add_child(silah_mod); poz.kivrim_h[1]=.85
	poz.silah=silah_mod; poz.tur={"tabanca":"tabanca","altipatlar":"tabanca","yakin":"yakin","bomba":"yakin"}.get(v.tur,"tufek"); var s=u.get("sol"); poz.sol_nokta=Vector3(s[0],s[1],s[2]) if s!=null and poz.tur!="yakin" else null
	if poz.sol_nokta!=null: poz.kivrim_h[0]=.7
	if poz.tur=="yakin": var e=poz.el_yapi["R"]; silah_mod.transform=Transform3D(poz.el_taban("R",Vector3(0,0,1),Vector3(0,1,0)).inverse()*Basis(Vector3.RIGHT,-1.1),e.f*.075+e.p*.03)
	for m in silah_mod.find_children("*","MeshInstance3D",true,false): m.visibility_range_end=45
func eline_al(esya:String,sol:=false)->void:
	if esya_el: esya_el.queue_free(); esya_el=null
	if esya=="": poz.kivrim_h[1]=.35; return
	esya_el=(load("res://varliklar/silah/%s.glb"%esya) as PackedScene).instantiate(); el_r.add_child(esya_el); var e=poz.el_yapi["R"]; poz.kivrim_h[1]=.55
	esya_el.transform=Transform3D(poz.el_taban("R",Vector3(0,0,1),Vector3(0,1,0)).inverse() if esya!="telefon" else Basis(e.k,e.f,(e.k as Vector3).cross(e.f)),e.f*.085+e.p*.04)
func namlu()->Vector3:
	if silah_mod==null: return bas()
	var n=Veri.silah_uc[silah_id].namlu; return silah_mod.global_transform*Vector3(n[0],n[1],n[2])
# ------------------------------------------------------------------ hasar
func hasar(m:float,kim:Node=null,itme:=Vector3.ZERO,kafadan:=false)->void:
	if olu or (takim==1 and Diyalog.ben and Diyalog.ben.aktif): return # konuşma sahnesinde ekip zarar görmez
	if zirh>0: var z:=minf(zirh,m*.6); zirh-=z; m-=z
	can-=m; vuruldum.emit(self,kim); Ses.efekt("vurus",bas(),-4)
	if can<=0: can=0; ol(kim,itme)
	elif m>14 and tek<=0 and sabit=="" and arac==null: bir_kez("vuruldu",1.1)
func ol(_kim:Node,itme:Vector3)->void:
	olu=true; sus(); sabit=""; poz.nisan_h=0; poz.bak_nokta=null; duygu=""; kapsul.set_deferred("disabled",true); collision_layer=0
	if arac: return
	var arka:=ileri().dot(itme)<=0 if itme!=Vector3.ZERO else randf()<.5; bir_kez("olum_arka" if arka else "olum_on",1.15); tek=99999; hiz_v=itme.limit_length(1.5); oldu.emit(self)
func dirilt(c:=100.0)->void: olu=false; yarali=false; can=c; tek=0; kapsul.set_deferred("disabled",false); collision_layer=2; oynat("kalk",.3)
func temel(dt:float)->void:
	if tek>0: tek-=dt
	_yuz(dt)
	if olu: velocity=velocity.move_toward(Vector3(0,velocity.y,0),dt*6)
func yercekimi(dt:float)->void:
	if kapsul.disabled: velocity.y=0; return
	if not is_on_floor(): velocity.y-=YER*dt
	else: velocity.y=minf(velocity.y,0)
func kay()->void: # move_and_slide + kaldırım / eşik basamağını çıkma (en çok 32 cm)
	var v:=Vector3(velocity.x,0,velocity.z)
	if v.length()>.05 and is_on_floor():
		var il:=v.normalized()*.14; var g:=global_transform
		if test_move(g,il,null,.001,true) and not test_move(g,Vector3(0,.32,0)):
			var y:=g.translated(Vector3(0,.32,0))
			if not test_move(y,il):
				var c:=KinematicCollision3D.new(); y=y.translated(il)
				if test_move(y,Vector3(0,-.34,0),c) and c.get_normal().y>.6:
					var h:=.32+c.get_travel().y
					if h>.02: global_position+=Vector3(0,h+.01,0)+il*.35
	move_and_slide()
