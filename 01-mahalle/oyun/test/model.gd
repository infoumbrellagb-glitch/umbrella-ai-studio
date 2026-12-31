extends SceneTree
# -- cikti.png yol1,yol2.. aralik kameraX,kameraY,kameraZ fov hedefY
func _initialize(): go()
func go():
	var a=OS.get_cmdline_user_args(); var R=Node3D.new(); root.add_child(R); root.size=Vector2i(1600,900); DisplayServer.window_set_size(Vector2i(1600,900))
	var e=WorldEnvironment.new(); var env=Environment.new(); env.background_mode=Environment.BG_SKY; env.sky=Sky.new(); env.sky.sky_material=ProceduralSkyMaterial.new(); env.tonemap_mode=Environment.TONE_MAPPER_FILMIC; e.environment=env; R.add_child(e)
	var s=DirectionalLight3D.new(); s.rotation_degrees=Vector3(-45,50,0); s.shadow_enabled=true; R.add_child(s)
	var g=MeshInstance3D.new(); g.mesh=PlaneMesh.new(); g.mesh.size=Vector2(60,60); var m=StandardMaterial3D.new(); m.albedo_color=Color(.35,.35,.36); g.material_override=m; R.add_child(g)
	var ns=a[1].split(","); var sp=float(a[2]); var col=[Color(.05,.07,.12),Color(.6,.6,.62),Color(.35,.03,.04),Color(.85,.83,.75),Color(.1,.2,.15),Color(.95,.65,.02),Color(.9,.9,.92)]
	var per=int(a[6]) if a.size()>6 else 99
	for i in ns.size():
		var c=(load("res://varliklar/"+ns[i]) as PackedScene).instantiate(); R.add_child(c); c.position=Vector3((i%per-(min(per,ns.size())-1)/2.0)*sp,0,-(i/per)*sp*0.55)
		c.rotation_degrees.y=float(a[7]) if a.size()>7 else 0.0
		if a.size()>8: c.position.y=float(a[8])
		for mi in c.find_children("*","MeshInstance3D"):
			for k in mi.mesh.get_surface_count():
				var q=mi.mesh.surface_get_material(k)
				if q and q.resource_name=="Boya": q=q.duplicate(); q.albedo_color=col[i%7]; q.metallic=.4; q.clearcoat_enabled=true; mi.set_surface_override_material(k,q)
	var p=a[3].split(","); var cam=Camera3D.new(); R.add_child(cam); cam.fov=float(a[4]); cam.look_at_from_position(Vector3(float(p[0]),float(p[1]),float(p[2])),Vector3(0,float(a[5]),0))
	for i in 5: await process_frame
	root.get_texture().get_image().save_png(a[0]); quit()
