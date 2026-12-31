class_name Silahli
## Ortak ateş hesapları
static func ates_et(k:Karakter,hedef:Vector3,dag:float)->Dictionary:
	var v:Dictionary=Veri.silah[k.silah_id]; var n:=k.namlu(); var sp:=k.get_world_3d().direct_space_state; var son:={}; var sus:bool=k.kimlik=="savas" and "susturucu" in Durum.s.ek.get(k.silah_id,[])
	Efekt.namlu(n,(hedef-n).normalized(),.35 if sus else 1.0); Ses.efekt(v.ses if not sus else "susturucu",n,2 if not sus else -8,"Silah",1.0,26.0 if not sus else 6.0); k.poz.geri_tep=v.tepme
	var y0:=(hedef-n).normalized(); var kat:=k.bas()-Vector3(0,.25,0)
	for i in v.sacma:
		var sg:=deg_to_rad(dag if v.sacma==1 else v.dagilim); var a:=randf()*TAU; var r:=sqrt(randf())*sg; var sx:=y0.cross(Vector3.UP).normalized(); var sy:=sx.cross(y0); var y:=(y0+sx*cos(a)*tan(r)+sy*sin(a)*tan(r)).normalized()
		var q:=PhysicsRayQueryParameters3D.create(kat,kat+(n+y*v.menzil-kat),1|2|4); q.exclude=[k.get_rid()]+([k.arac.get_rid()] if k.arac else []); q.collide_with_areas=false; q.hit_from_inside=false; var h:=sp.intersect_ray(q); var u:Vector3=h.position if h else n+y*v.menzil
		if i%3==0: Efekt.iz(n,u)
		if h:
			Efekt.isabet(h.position,h.normal,h.collider); var w:float=v.hasar*clampf(1.25-n.distance_to(u)/v.menzil,.45,1.0)
			if h.collider is Karakter: var kf:bool=h.position.y>h.collider.global_position.y+1.44*h.collider.olcek and h.collider.comel==0; if not(h.collider.takim==k.takim and k.takim==1): h.collider.hasar(w*(2.2 if kf else 1.0),k,y*3,kf); son={"k":h.collider,"kafa":kf,"oldu":h.collider.olu}
			elif h.collider is Arac: h.collider.hasar(w*.16,k); son={"a":h.collider}
	Nufus.gurultu(n,18.0 if sus else 65.0,k); return son
static func yakin(k:Karakter,men:float,h:float)->Karakter:
	var en:Karakter=null; var m:=men
	for q in k.get_tree().get_nodes_in_group("karakter"):
		if q==k or q.olu or q.arac or (q.takim==k.takim and k.takim!=0): continue
		var d:Vector3=q.global_position-k.global_position; d.y=0; if d.length()<m and k.ileri().dot(d.normalized())>.35: m=d.length(); en=q
	if en: en.hasar(h,k,k.ileri()*3); Ses.efekt("yumruk",en.bas(),0,"Silah")
	return en
static func firlat(k:Karakter,id:String,y:Vector3)->void:
	var b:=RigidBody3D.new(); b.mass=.45; b.collision_layer=0; b.collision_mask=1|4; var c:=CollisionShape3D.new(); var s:=SphereShape3D.new(); s.radius=.05; c.shape=s; b.add_child(c); b.add_child((load("res://varliklar/silah/%s.glb"%id) as PackedScene).instantiate()); Dunya.ben.add_child(b); b.global_position=k.bas()+k.ileri()*.5; b.linear_velocity=y*15+Vector3(0,4,0); b.angular_velocity=Vector3(8,3,5); b.linear_damp=.2; b.angular_damp=1.5
	b.get_tree().create_timer(2.6 if id=="el_bombasi" else 1.6).timeout.connect(func():
		if not is_instance_valid(b): return
		if id=="el_bombasi": Efekt.patlama(b.global_position,8.5,150,k); Nufus.gurultu(b.global_position,120,k); b.queue_free()
		else: Efekt.sis(b.global_position); b.get_tree().create_timer(15).timeout.connect(b.queue_free))
