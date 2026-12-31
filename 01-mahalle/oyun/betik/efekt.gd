class_name Efekt
## Parçacık ve çarpma efektleri (CPU tabanlı, kısa ömürlü)
static var _d:={}
static func duman_mal(c:Color)->StandardMaterial3D:
	if _d.has(c): return _d[c]
	var m:=StandardMaterial3D.new(); m.albedo_color=c; m.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA; m.billboard_mode=BaseMaterial3D.BILLBOARD_PARTICLES; m.vertex_color_use_as_albedo=true; m.albedo_texture=_yumusak(); m.shading_mode=BaseMaterial3D.SHADING_MODE_PER_VERTEX; m.cull_mode=BaseMaterial3D.CULL_DISABLED; _d[c]=m; return m
static var _yt:Texture2D
static func _yumusak()->Texture2D:
	if _yt==null: var g:=Gradient.new(); g.colors=PackedColorArray([Color(1,1,1,1),Color(1,1,1,.5),Color(1,1,1,0)]); g.offsets=PackedFloat32Array([0,.45,1]); var t:=GradientTexture2D.new(); t.gradient=g; t.fill=GradientTexture2D.FILL_RADIAL; t.fill_from=Vector2(.5,.5); t.fill_to=Vector2(1,.5); t.width=64; t.height=64; _yt=t
	return _yt
static func kok()->Node3D: return Dunya.ben
static func parca(p:Vector3,n:Vector3,renk:Color,adet:=10,hz:=3.5,boy:=.03,sure:=.6,isik:=false)->CPUParticles3D:
	var c:=CPUParticles3D.new(); c.one_shot=true; c.explosiveness=.95; c.amount=adet; c.lifetime=sure; c.direction=n; c.spread=38; c.initial_velocity_min=hz*.4; c.initial_velocity_max=hz; c.gravity=Vector3(0,-9,0); var b:=BoxMesh.new(); b.size=Vector3.ONE*boy; var m:=StandardMaterial3D.new(); m.albedo_color=renk
	if isik: m.emission_enabled=true; m.emission=renk; m.emission_energy_multiplier=4
	b.material=m; c.mesh=b; c.scale_amount_min=.4; c.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; kok().add_child(c); c.global_position=p; c.emitting=true; _sil(c,sure+.4); return c
static func toz(p:Vector3,renk:Color,boy:=.5,adet:=6,sure:=1.0,hz:=.8)->void:
	var c:=CPUParticles3D.new(); c.one_shot=true; c.explosiveness=.8; c.amount=adet; c.lifetime=sure; c.direction=Vector3.UP; c.spread=70; c.initial_velocity_min=hz*.3; c.initial_velocity_max=hz; c.gravity=Vector3(0,.25,0); var q:=QuadMesh.new(); q.size=Vector2(boy,boy); q.material=duman_mal(renk); c.mesh=q; c.scale_amount_min=.6; c.scale_amount_max=1.5; var g:=Gradient.new(); g.colors=PackedColorArray([Color(1,1,1,.9),Color(1,1,1,0)]); c.color_ramp=g; kok().add_child(c); c.global_position=p; c.emitting=true; _sil(c,sure+.5)
static func _sil(n:Node,t:float)->void: n.get_tree().create_timer(t).timeout.connect(func(): if is_instance_valid(n): n.queue_free())
static func namlu(p:Vector3,y:Vector3,g:=1.0)->void:
	var l:=OmniLight3D.new(); l.light_color=Color(1,.75,.4); l.light_energy=3.5*g; l.omni_range=6; kok().add_child(l); l.global_position=p; _sil(l,.05)
	var m:=MeshInstance3D.new(); var q:=QuadMesh.new(); q.size=Vector2(.28,.28)*g; var k:=StandardMaterial3D.new(); k.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED; k.albedo_color=Color(1,.8,.45); k.albedo_texture=_yumusak(); k.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA; k.blend_mode=BaseMaterial3D.BLEND_MODE_ADD; k.billboard_mode=BaseMaterial3D.BILLBOARD_ENABLED; q.material=k; m.mesh=q; kok().add_child(m); m.global_position=p+y*.08; _sil(m,.045)
static func iz(a:Vector3,b:Vector3)->void:
	var u:=a.distance_to(b); if u<3: return
	var m:=MeshInstance3D.new(); var x:=BoxMesh.new(); x.size=Vector3(.012,.012,minf(u,7)); var k:=StandardMaterial3D.new(); k.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED; k.albedo_color=Color(1,.85,.5,.55); k.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA; x.material=k; m.mesh=x; m.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; kok().add_child(m); m.look_at_from_position(a,b,Vector3.UP if absf((b-a).normalized().y)<.98 else Vector3.RIGHT); var t:=m.create_tween(); t.tween_property(m,"global_position",b,u/260.0); t.tween_callback(m.queue_free)
static func isabet(p:Vector3,n:Vector3,hedef:Object)->void:
	if hedef is Karakter: parca(p,n,Color(.35,.01,.01),9,2.6,.022,.5); Ses.efekt("isabet_et",p,-6,"Silah")
	elif hedef is Arac: parca(p,n,Color(1,.7,.3),8,5,.014,.3,true); Ses.efekt("isabet_metal",p,-5,"Silah")
	else:
		parca(p,n,Color(.5,.46,.4),6,3,.025,.5); toz(p,Color(.6,.56,.5,.5),.25,3,.7,.5); Ses.efekt("isabet_duvar",p,-9,"Silah")
		var d:=MeshInstance3D.new(); var q:=QuadMesh.new(); q.size=Vector2(.09,.09); var k:=duman_mal(Color(.03,.03,.03,.95)).duplicate() as StandardMaterial3D; k.billboard_mode=BaseMaterial3D.BILLBOARD_DISABLED; q.material=k; d.mesh=q; kok().add_child(d); d.global_position=p+n*.012; d.look_at(p+n*2,Vector3.UP if absf(n.y)<.95 else Vector3.RIGHT); d.rotate_object_local(Vector3.UP,PI); _sil(d,14)
static func ates(ust:Node3D,p:Vector3)->void:
	var c:=CPUParticles3D.new(); c.amount=30; c.lifetime=.7; c.direction=Vector3.UP; c.spread=22; c.initial_velocity_min=1; c.initial_velocity_max=2.4; c.gravity=Vector3(0,2,0); var q:=QuadMesh.new(); q.size=Vector2(.5,.6); var k:=duman_mal(Color(1,.45,.1,.9)).duplicate() as StandardMaterial3D; k.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED; k.blend_mode=BaseMaterial3D.BLEND_MODE_ADD; q.material=k; c.mesh=q; ust.add_child(c); c.position=p; Ses.efekt("ates",ust.global_position,0,"Ortam"); _sil(c,16)
static func patlama(p:Vector3,yc:float,h:float,kim:Node)->void:
	Ses.efekt("patlama",p,8,"Silah",1.0,30.0); parca(p,Vector3.UP,Color(1,.55,.12),40,13,.09,1.1,true); toz(p,Color(.12,.11,.1,.75),2.6,16,2.6,3.5); toz(p,Color(1,.5,.12,.9),2.0,8,.5,4.0)
	var l:=OmniLight3D.new(); l.light_color=Color(1,.6,.25); l.light_energy=14; l.omni_range=22; kok().add_child(l); l.global_position=p+Vector3(0,1,0); var t:=l.create_tween(); t.tween_property(l,"light_energy",0.0,.6); t.tween_callback(l.queue_free)
	if Kamera.ben: Kamera.ben.sars(clampf(1.4-Kamera.uzaklik(p)/30,0,1.2))
	var tr:=kok().get_tree()
	for k in tr.get_nodes_in_group("karakter"):
		var u:float=(k as Node3D).global_position.distance_to(p); if u<yc and k!=kim: k.hasar(h*(1-u/yc),kim,(k.global_position-p).normalized()*6)
	for a in tr.get_nodes_in_group("arac"):
		var u:float=(a as Node3D).global_position.distance_to(p); if u<yc and a!=kim: a.hasar(h*.7*(1-u/yc)); if not a.kinematik: a.uyandir(); a.apply_central_impulse((a.global_position-p).normalized()*a.mass*5*(1-u/yc)+Vector3.UP*a.mass*2)
static func sis(p:Vector3)->void:
	Ses.efekt("sis",p,0); var c:=CPUParticles3D.new(); c.amount=46; c.lifetime=7; c.direction=Vector3.UP; c.spread=80; c.initial_velocity_min=.4; c.initial_velocity_max=1.5; c.gravity=Vector3(0,.03,0); c.damping_min=.3; c.damping_max=.5; var q:=QuadMesh.new(); q.size=Vector2(3,3); q.material=duman_mal(Color(.72,.72,.74,.62)); c.mesh=q; c.scale_amount_min=.8; c.scale_amount_max=1.6; c.emission_shape=CPUParticles3D.EMISSION_SHAPE_SPHERE; c.emission_sphere_radius=1.0; c.preprocess=.5; kok().add_child(c); c.global_position=p; c.add_to_group("sis"); _sil(c,17)
