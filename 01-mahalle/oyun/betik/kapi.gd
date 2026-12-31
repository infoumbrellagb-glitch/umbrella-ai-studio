class_name Kapi extends Node3D
## Açılır kapı. veri: [x,y,z,yaw,w,h,tur,renk,kilit,ad]
var ad:=""; var kilit:=false; var acik:=false; var w:=1.0; var h:=2.1; var kanat:AnimatableBody3D; var hedef:=0.0; var _oto:=0.0; var tur:=""
func kur(k:Array,mal:Dictionary)->void:
	position=Vector3(k[0],k[1],k[2]); rotation.y=k[3]; w=k[4]; h=k[5]; tur=k[6]; kilit=int(k[8])==1; ad=k[9]
	kanat=AnimatableBody3D.new(); kanat.sync_to_physics=false; kanat.collision_layer=1; kanat.collision_mask=0; add_child(kanat)
	var c:=CollisionShape3D.new(); var b:=BoxShape3D.new(); b.size=Vector3(w,h,.08); c.shape=b; c.position=Vector3(w/2,h/2,0); kanat.add_child(c)
	var r:=Color(k[7][0],k[7][1],k[7][2]); var m:=StandardMaterial3D.new(); m.albedo_color=r; m.roughness=.45; m.metallic=.4 if tur in ["demir","kapi_buyuk","parmaklik"] else 0.0
	if tur=="parmaklik":
		for i in int(w/.13)+1: _k(Vector3(i*.13+.02,h/2,0),Vector3(.028,h,.028),m)
		for y in [.05,h/2,h-.05]: _k(Vector3(w/2,y,0),Vector3(w,.06,.04),m)
	elif tur=="cam":
		for x in [.04,w-.04]: _k(Vector3(x,h/2,0),Vector3(.08,h,.05),m)
		for y in [.05,h-.05]: _k(Vector3(w/2,y,0),Vector3(w,.1,.05),m)
		var g:=StandardMaterial3D.new(); g.albedo_color=Color(.55,.65,.7,.22); g.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA; g.roughness=.05; _k(Vector3(w/2,h/2,0),Vector3(w-.14,h-.18,.015),g)
	else:
		if tur=="ahsap": m.albedo_texture=load("res://varliklar/dunya/doku/parke.jpg"); m.uv1_scale=Vector3(.5,1,1)
		else: m.albedo_texture=load("res://varliklar/dunya/doku/demir.jpg")
		_k(Vector3(w/2,h/2,0),Vector3(w,h,.05),m); var d:=m.duplicate() as StandardMaterial3D; d.albedo_color=r*.8
		for z in [-.032,.032]:
			for q in [[.12,.42],[.5,.95]]: _k(Vector3(w/2,h*(q[0]+q[1])/2,z),Vector3(w*.74,h*(q[1]-q[0])-.06,.018),d)
	var t:=StandardMaterial3D.new(); t.albedo_color=Color(.7,.62,.4); t.metallic=.9; t.roughness=.3
	for z in [-.055,.055]: _k(Vector3(w-.09,1.02,z),Vector3(.12,.025,.03),t)
func _k(p:Vector3,s:Vector3,m:Material)->void: var i:=MeshInstance3D.new(); var b:=BoxMesh.new(); b.size=s; i.mesh=b; i.position=p; i.material_override=m; i.visibility_range_end=70; kanat.add_child(i)
func merkez()->Vector3: return global_transform*Vector3(w/2,1.0,0)
func ac_kapa(kim:=Vector3.ZERO,zorla:=-1)->bool:
	if kilit and zorla<0: Ses.efekt("kapi_kilit",merkez()); return false
	acik=(not acik) if zorla<0 else zorla==1
	if acik: var y:=to_local(kim).z if kim!=Vector3.ZERO else 1.0; hedef=(1.0 if y>0 else -1.0)*1.75; _oto=9.0
	else: hedef=0.0
	Ses.efekt("kapi_ac" if acik else "kapi_kapa",merkez()); return true
func _physics_process(d:float)->void:
	if absf(kanat.rotation.y-hedef)>.002: kanat.rotation.y=lerp_angle(kanat.rotation.y,hedef,1.0-exp(-6.0*d)); if absf(kanat.rotation.y-hedef)<.004: kanat.rotation.y=hedef
	if acik and _oto>0: _oto-=d; if _oto<=0 and tur!="kapi_buyuk": ac_kapa(Vector3.ZERO,0)
