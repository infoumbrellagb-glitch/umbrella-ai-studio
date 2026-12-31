class_name Arac extends VehicleBody3D
## Sürülebilir araç: süspansiyonlu fizik, hasar, yakıt, ışık, kapı, modifiye
signal patladi
static var orm:={}; static var jant_s:={}
var tip:=""; var v:Dictionary; var model:Node3D; var tekerler:Array[VehicleWheel3D]=[]; var kisiler:={} # koltuk->Karakter
var can:=100.0; var yakit:=70.0; var kilitli:=false; var farlar:=false; var el_freni:=false; var gaz:=0.0; var yon_g:=0.0; var fren:=0.0; var renk:=Color.BLACK; var kayit=null; var sahip:=""
var m_far:StandardMaterial3D; var m_stop:StandardMaterial3D; var m_boya:StandardMaterial3D; var m_cam:StandardMaterial3D; var far_i:SpotLight3D; var motor_ses:AudioStreamPlayer3D; var kay_ses:AudioStreamPlayer3D; var korna_ses:AudioStreamPlayer3D; var duman:CPUParticles3D; var siren:AudioStreamPlayer3D; var siren_acik:=false; var tepe:Array=[]
var _hiz_o:=Vector3.ZERO; var devir:=.2; var vites:=1; var kapi_t:={}; var motor_mu:=false; var guc:=1.0; var uyuma:=0.0; var yaniyor:=0.0; var patlak:=false; var yatis:=0.0; var kinematik:=false; var kin_hiz:=0.0; var direk:Node3D; var gorsel:Array[Node3D]=[]
func kur(t:String,r:Color=Color(-1,0,0),jant:=0)->Arac:
	tip=t; v=Veri.arac[t]; motor_mu=t=="motosiklet"; mass=1350.0 if not motor_mu else 260.0; if t in["suv","minibus","panelvan","ambulans","kamyonet"]: mass=1900
	collision_layer=4; collision_mask=1|2|4; center_of_mass_mode=RigidBody3D.CENTER_OF_MASS_MODE_CUSTOM; center_of_mass=Vector3(0,v.alt+.12,.05); guc=Veri.arac_ad[t][2]; linear_damp=.05; angular_damp=.6; continuous_cd=true
	model=(load("res://varliklar/arac/%s.glb"%t) as PackedScene).instantiate(); add_child(model); direk=model.find_child("Direksiyon",true,false)
	if r.r<0: r=Veri.renkler.values().pick_random()
	if t=="taksi": r=Color(.85,.5,.02)
	elif t in["polis","ambulans"]: r=Color(.8,.81,.82)
	m_boya=StandardMaterial3D.new(); m_boya.metallic=.35; m_boya.roughness=.32; m_boya.clearcoat_enabled=true; m_boya.clearcoat=1.0; m_boya.clearcoat_roughness=.06; m_boya.cull_mode=BaseMaterial3D.CULL_DISABLED; boya(r)
	m_far=StandardMaterial3D.new(); m_far.albedo_color=Color(.9,.92,.95); m_far.roughness=.08; m_far.emission_enabled=true; m_far.emission=Color(1,.95,.82); m_far.emission_energy_multiplier=0; m_far.cull_mode=BaseMaterial3D.CULL_DISABLED
	m_stop=StandardMaterial3D.new(); m_stop.albedo_color=Color(.5,.02,.02); m_stop.roughness=.12; m_stop.emission_enabled=true; m_stop.emission=Color(1,.03,.02); m_stop.emission_energy_multiplier=0; m_stop.cull_mode=BaseMaterial3D.CULL_DISABLED
	m_cam=StandardMaterial3D.new(); m_cam.albedo_color=Color(.02,.03,.035,.45); m_cam.roughness=.03; m_cam.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA; m_cam.metallic_specular=.8
	for mi in model.find_children("*","MeshInstance3D",true,false):
		mi.visibility_range_end=170; mi.lod_bias=.7; mi.layers=3
		for i in mi.mesh.get_surface_count():
			var q=mi.mesh.surface_get_material(i); if q==null: continue
			match q.resource_name:
				"Boya": mi.set_surface_override_material(i,m_boya)
				"Far": mi.set_surface_override_material(i,m_far)
				"Stop": mi.set_surface_override_material(i,m_stop)
				"Cam": mi.set_surface_override_material(i,m_cam)
				"TepeMavi","TepeKirmizi": var k:=q.duplicate() as StandardMaterial3D; k.emission_enabled=true; k.emission=k.albedo_color; k.emission_energy_multiplier=0; mi.set_surface_override_material(i,k); tepe.append(k)
	var c:=CollisionShape3D.new(); var b:=BoxShape3D.new(); var h:float=v.bel-v.alt; b.size=Vector3(v.W*.94,h,v.L*.98); c.shape=b; c.position=Vector3(0,v.alt+h/2+.03,0); add_child(c)
	if not motor_mu: var c2:=CollisionShape3D.new(); var b2:=BoxShape3D.new(); var h2:float=v.H-v.bel; var uz:float=.42 if t not in["minibus","panelvan","ambulans","suv"] else .72; b2.size=Vector3(v.W*.78,h2,v.L*uz); c2.shape=b2; c2.position=Vector3(0,v.bel+h2/2,-v.L*(.07 if uz<.5 else .1)); add_child(c2)
	for z in [v.zf,v.zb]:
		for sx in [1,-1]:
			var w:=VehicleWheel3D.new(); add_child(w); w.position=Vector3(sx*(v.iz if not motor_mu else .16),v.r+.16,z); w.wheel_radius=v.r; w.wheel_rest_length=.16; w.suspension_travel=.16; w.suspension_stiffness=38 if not motor_mu else 55; w.damping_compression=.55; w.damping_relaxation=.75; w.suspension_max_force=mass*14; w.wheel_friction_slip=2.6; w.wheel_roll_influence=.12; w.use_as_steering=z>0; w.use_as_traction=z<0; tekerler.append(w)
			if motor_mu and sx<0: gorsel.append(null); continue
			var n:=Node3D.new(); w.add_child(n); gorsel.append(n); if motor_mu: n.position.x=-.16
	jant_tak(jant if jant>0 else (1 if t in["klasik","taksi","kamyonet","panelvan"] else 2+randi()%4))
	can=100; return self
func boya(r:Color)->void: renk=r; m_boya.albedo_color=r
func cam_film(x:float)->void: m_cam.albedo_color=Color(.015,.02,.022,clampf(x,.2,.95))
func jant_tak(n:int)->void:
	var ad:="jant_motor" if motor_mu else "jant%d"%clampi(n,1,5)
	if not jant_s.has(ad): jant_s[ad]=load("res://varliklar/arac/%s.glb"%ad)
	for i in gorsel.size():
		var g:=gorsel[i]; if g==null: continue
		for c in g.get_children(): c.queue_free()
		var k:=(jant_s[ad] as PackedScene).instantiate() as Node3D; g.add_child(k); k.scale=Vector3.ONE*(v.r/.325 if not motor_mu else 1.0); if i%2==1: k.rotation.y=PI
		for m in k.find_children("*","MeshInstance3D",true,false): m.visibility_range_end=90; m.layers=3
func yukseklik(x:float)->void: for w in tekerler: w.wheel_rest_length=clampf(.16-x,.04,.3)
func _ready()->void:
	add_to_group("arac"); contact_monitor=true; max_contacts_reported=3
	motor_ses=_sesp("motor",9); kay_ses=_sesp("lastik",6); korna_ses=_sesp("korna",14); if tip in["polis","ambulans"]: siren=_sesp("siren",22)
func _sesp(a:String,u:float)->AudioStreamPlayer3D:
	var p:=AudioStreamPlayer3D.new(); p.bus="Arac"; p.unit_size=u; p.max_distance=110; var s:=Ses.yukle(a); if s is AudioStreamOggVorbis: s.loop=true
	p.stream=s; add_child(p); return p
func park()->void: freeze_mode=RigidBody3D.FREEZE_MODE_STATIC; freeze=true; uyuma=0
func uyandir()->void: freeze=false; kinematik=false; sleeping=false; uyuma=0
func kinematik_yap()->void: freeze_mode=RigidBody3D.FREEZE_MODE_KINEMATIC; freeze=true; kinematik=true
func hiz()->float: return kin_hiz if kinematik else linear_velocity.length()
func ileri_hiz()->float: return kin_hiz if kinematik else linear_velocity.dot(global_basis.z)
func surucu()->Karakter: return kisiler.get("surucu")
func koltuk_yer(k:String)->Vector3:
	var a:=[]
	match k:
		"surucu": a=v.surucu
		"yolcu": a=v.yolcu
		_: var n:=int(k.trim_prefix("arka")); a=v.arka[n] if n<v.arka.size() else v.yolcu
	return Vector3(a[0],a[1],a[2])
func bos_koltuk(surucu_da:=false)->String:
	var l:=["yolcu"]
	for i in v.arka.size(): l.append("arka%d"%i)
	if surucu_da: l.push_front("surucu")
	for k in l: if not kisiler.has(k): return k
	return ""
func kapi_yeri(k:String)->Vector3: var y:=koltuk_yer(k); var s:=signf(y.x) if absf(y.x)>.05 else 1.0; return global_transform*Vector3(s*(v.W/2+.55),0.1,y.z+.15)
func kapi_ac(k:String)->void:
	if motor_mu: return
	var y:=koltuk_yer(k); var ad:=("Kapi2" if k.begins_with("arka") else "Kapi1")+("L" if y.x>0 else "R"); var n:=model.find_child(ad,true,false) as Node3D; if n==null: return
	Ses.efekt("arac_kapi",global_position,-3,"Arac"); var h:=-1.05 if y.x>0 else 1.05; var t:=create_tween(); t.tween_property(n,"rotation:y",h,.35).set_trans(Tween.TRANS_SINE); t.tween_interval(.55); t.tween_property(n,"rotation:y",0.0,.3).set_trans(Tween.TRANS_SINE); t.tween_callback(func(): Ses.efekt("arac_kapi2",global_position,-2,"Arac"))
func bindir(k:Karakter,koltuk:String,kapi:=true)->bool:
	if koltuk=="" or kisiler.has(koltuk): return false
	if kapi: kapi_ac(koltuk)
	kisiler[koltuk]=k; k.arac=self; k.koltuk=koltuk; k.kapsul.set_deferred("disabled",true); k.velocity=Vector3.ZERO; k.comel=0; k.tek=0; if k.silah_mod: k.silah_mod.visible=false
	k.reparent(self,false); var y:=koltuk_yer(koltuk); k.position=y-Vector3(0,.975*k.olcek,-.06); k.rotation=Vector3.ZERO; k.yon=0; k.sabit="motor" if motor_mu and koltuk=="surucu" else ("surucu" if koltuk=="surucu" else "yolcu"); k.oynat(k.sabit,.3); k.poz.nisan_h=0; k.poz.tur=""; k.poz.alt_h=0
	if koltuk=="surucu": uyandir(); Ses.efekt("mars",global_position,-3,"Arac"); motor_ses.play()
	return true
func indir(k:Karakter)->void:
	var kt:=k.koltuk; kisiler.erase(kt); kapi_ac(kt); var p:=_inis(kt); k.reparent(get_parent()); k.arac=null; k.koltuk=""; k.sabit=""; k.poz.eller.clear(); k.global_position=p; k.rotation=Vector3(0,global_rotation.y,0); k.yon=global_rotation.y; k.kapsul.set_deferred("disabled",false); k.velocity=Vector3.ZERO; if k.silah_mod: k.silah_mod.visible=true; var s:=k.silah_id; k.silah_tak(s)
	k.oynat("dur",.3)
	if kt=="surucu": gaz=0; yon_g=0; fren=1; motor_ses.stop()
func _inis(kt:String)->Vector3:
	var sp:=get_world_3d().direct_space_state; var y:=koltuk_yer(kt); var s:=signf(y.x) if absf(y.x)>.05 else 1.0
	for q in [Vector3(s*(v.W/2+.6),.3,y.z),Vector3(-s*(v.W/2+.6),.3,y.z),Vector3(0,.3,-v.L/2-.7),Vector3(0,.3,v.L/2+.7),Vector3(0,v.H+.3,0)]:
		var p:=global_transform*(q as Vector3); var sh:=PhysicsShapeQueryParameters3D.new(); var c:=CapsuleShape3D.new(); c.radius=.26; c.height=1.6; sh.shape=c; sh.transform=Transform3D(Basis(),p+Vector3(0,.95,0)); sh.collision_mask=1; if sp.intersect_shape(sh,1).is_empty(): return p
	return global_transform*Vector3(0,v.H+.4,0)
func korna(b:bool)->void:
	if b and not korna_ses.playing: korna_ses.play()
	elif not b: korna_ses.stop()
func siren_yak(b:bool)->void:
	siren_acik=b
	if siren==null: return
	if b and not siren.playing: siren.play()
	elif not b: siren.stop()
func _physics_process(d:float)->void:
	if kinematik: return
	if freeze: return
	var iv:=ileri_hiz(); var h:=linear_velocity.length(); var sur:=surucu()!=null and can>0 and yakit>0
	var mg:float=(5200.0 if not motor_mu else 1300.0)*guc*(1.0+(float(kayit.motor)*.12 if kayit else 0.0)); var mh:float=lerpf(38,58,clampf(guc-.6,0,1))
	if sur:
		var it:=gaz*mg*clampf(1.15-absf(iv)/mh,0,1)*(1.0 if can>30 else .55)
		if gaz<0: it=gaz*mg*.75*clampf(1.0-(-iv)/9.0,0,1) if iv<1.0 else 0.0
		engine_force=it; brake=(70.0 if gaz<0 and iv>=1.0 else 0.0)+fren*70.0; yakit-=d*(.006+absf(gaz)*.022)
	else: engine_force=0; brake=12.0 if surucu()!=null else 45.0
	var ms:=lerpf(.62,.16,clampf(h/32,0,1)); steering=lerpf(steering,yon_g*ms,1-exp(-7*d))
	for i in 4: var arka:=i>1; tekerler[i].wheel_friction_slip=(.95 if el_freni and arka else 2.6)*(.72 if Dunya.ben and Dunya.ben.islak>.5 else 1.0)
	if el_freni: brake=maxf(brake,28.0); 
	apply_central_force(-global_basis.y*h*h*1.1)
	if motor_mu: # dik tut
		var e:=rotation; angular_velocity.z*=.8; apply_torque(global_basis.z*(-e.z*2600-angular_velocity.dot(global_basis.z)*260)); yatis=lerpf(yatis,-steering*clampf(h/9,0,1)*1.1,1-exp(-5*d)); model.rotation.z=yatis
		for k in kisiler.values(): k.rotation.z=yatis
	elif global_basis.y.y<.25 and h<1.5 and sur: uyuma+=d; if uyuma>2.0: global_transform.basis=Basis(Vector3.UP,global_rotation.y); global_position.y+=.8; linear_velocity=Vector3.ZERO; angular_velocity=Vector3.ZERO; uyuma=0
	# çarpma hasarı
	var dv:=(linear_velocity-_hiz_o).length(); if dv>4.2 and get_contact_count()>0: carp(dv)
	_hiz_o=linear_velocity
	if surucu()==null and kisiler.is_empty() and h<.15: uyuma+=d; if uyuma>2.5: park()
	if global_position.y<-1.9 and Dunya.ben: hasar(d*30)
func carp(dv:float)->void:
	hasar((dv-3.5)*2.4); Ses.efekt("carpma",global_position,clampf(dv-10,-8,4),"Arac",1.0,12.0)
	for k in kisiler.values(): if dv>9: k.hasar((dv-8)*2.2)
func hasar(x:float,kim:Node=null)->void:
	if patlak: return
	can=maxf(0,can-x)
	if can<45 and duman==null:
		duman=CPUParticles3D.new(); duman.amount=22; duman.lifetime=1.6; duman.direction=Vector3.UP; duman.spread=14; duman.initial_velocity_min=.8; duman.initial_velocity_max=1.8; duman.gravity=Vector3(0,.6,0); duman.scale_amount_min=.5; duman.scale_amount_max=1.5; var q:=QuadMesh.new(); q.size=Vector2(.6,.6); q.material=Efekt.duman_mal(Color(.18,.18,.18,.4)); duman.mesh=q; add_child(duman); duman.position=Vector3(0,v.bel+.05,v.L*.36)
	if can<=0 and yaniyor<=0: yaniyor=4.0; Efekt.ates(self,Vector3(0,v.bel,v.L*.36)); if kim: set_meta("kim",kim)
func patla()->void:
	patlak=true; Efekt.patlama(global_position+Vector3(0,.6,0),9.0,120.0,self); boya(Color(.02,.018,.016)); m_boya.clearcoat_enabled=false; m_boya.roughness=.95; m_cam.albedo_color.a=.05; far(false); motor_ses.stop()
	for k in kisiler.values().duplicate(): var o:=k as Karakter; indir(o); o.hasar(200)
	uyandir(); apply_central_impulse(Vector3(0,mass*4,0)); apply_torque_impulse(Vector3(randf()-.5,0,randf()-.5)*mass*2); patladi.emit()
func far(b:bool)->void:
	farlar=b; if b and far_i==null: far_i=SpotLight3D.new(); far_i.position=Vector3(0,v.bel*.75,v.L/2+.1); far_i.rotation=Vector3(-.09,PI,0); far_i.spot_range=34; far_i.spot_angle=34; far_i.spot_attenuation=1.1; far_i.light_energy=5.5; far_i.light_color=Color(1,.94,.82); add_child(far_i)
	if far_i: far_i.visible=b and Kamera.uzaklik(global_position)<70
	m_far.emission_energy_multiplier=3.0 if b else 0.0
func _process(d:float)->void:
	if yaniyor>0 and not patlak: yaniyor-=d; if yaniyor<=0: patla()
	m_stop.emission_energy_multiplier=lerpf(m_stop.emission_energy_multiplier,3.0 if (fren>.1 or (gaz<0 and ileri_hiz()>1) or el_freni) and surucu() else (.8 if farlar else 0.0),.3)
	if direk and surucu(): direk.rotation.z=0; direk.basis=Basis(Vector3(0,sin(1.12),-cos(1.12)).normalized() if not motor_mu else Vector3.UP,(steering if not kinematik else yon_g*.5)*(3.2 if not motor_mu else .8)); _eller()
	if siren_acik:
		var t:=Time.get_ticks_msec()/160
		for i in tepe.size(): tepe[i].emission_energy_multiplier=6.0 if (t+i)%2==0 else .2
	var h:=hiz()
	if motor_ses.playing:
		var o:=[0,8,15,23,32,60]; vites=1
		for i in range(1,5): if h>o[i]: vites=i+1
		var hd:float=clampf((h-o[vites-1])/(o[vites]-o[vites-1]),0,1); devir=lerpf(devir,maxf(.18+absf(gaz)*.18,.32+hd*.6) if h>1 else .2+absf(gaz)*.5,1-exp(-6*d)); motor_ses.pitch_scale=clampf(.55+devir*1.35,.4,2.4)*(1.0 if not motor_mu else 1.5); motor_ses.volume_db=lerpf(-13,-3,clampf(absf(gaz)*.7+devir*.4,0,1))
	elif surucu() and not kinematik: motor_ses.play()
	elif kinematik and kin_hiz>.5 and Kamera.uzaklik(global_position)<45: motor_ses.play()
	if not kinematik:
		var kay:=0.0
		for w in tekerler: if w.is_in_contact(): kay=maxf(kay,1.0-w.get_skidinfo())
		if kay>.5 and h>4:
			if not kay_ses.playing: kay_ses.play()
			kay_ses.volume_db=linear_to_db(clampf(kay,.05,1))-4
		elif kay_ses.playing: kay_ses.stop()
	if kinematik:
		for g in gorsel: if g: g.rotate_object_local(Vector3.RIGHT,kin_hiz*d/v.r)
func _eller()->void:
	var k:=surucu(); if k==null or k.sk==null or Kamera.uzaklik(global_position)>30: return
	var ters:=k.sk.global_transform.affine_inverse(); var dg:=direk.global_transform; var hz:=ters.basis*global_basis
	for s in ["L","R"]:
		var sx:=1.0 if s=="L" else -1.0; var pr:Vector3
		if motor_mu: pr=dg*Vector3(sx*.33,.06,-.10)
		else: pr=dg.origin+(global_basis*Vector3(sx*.18*cos(steering*1.2),.05+sx*.12*sin(steering*2.0),-.03))
		var f:Vector3=(hz*Vector3(-sx*.25,.35,.9)).normalized(); var kk:Vector3=(hz*Vector3(-sx*.2,.9,-.35)).normalized(); var e=k.poz.el_yapi[s]; var b:=k.poz.el_taban(s,f,kk); var o=ters*pr-b*(e.f*.075+e.p*.03); k.poz.eller[s]=[Transform3D(b,o),Vector3(sx*.8,-1,-.2)]
	k.poz.kivrim_h=[.75,.75]
