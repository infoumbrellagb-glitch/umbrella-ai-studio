extends SceneTree
# -- cikti.png ad1,ad2.. aralik kx,ky,kz fov hedefY sira yaw
func _initialize(): go()
func go():
	var a=OS.get_cmdline_user_args(); var R=Node3D.new(); root.add_child(R); DisplayServer.window_set_size(Vector2i(1600,900)); root.size=Vector2i(1600,900)
	var J=JSON.parse_string(FileAccess.get_file_as_string("res://varliklar/arac/araclar.json"))
	var e=WorldEnvironment.new(); var env=Environment.new(); env.background_mode=Environment.BG_SKY; env.sky=Sky.new(); var sm=ProceduralSkyMaterial.new(); sm.sky_top_color=Color(.25,.45,.8); sm.sky_horizon_color=Color(.8,.85,.9); sm.ground_horizon_color=Color(.5,.5,.48); sm.sky_energy_multiplier=1.3; env.sky.sky_material=sm; env.tonemap_mode=Environment.TONE_MAPPER_ACES; e.environment=env; R.add_child(e)
	var s=DirectionalLight3D.new(); s.rotation_degrees=Vector3(-50,40,0); s.light_energy=2.0; s.shadow_enabled=true; R.add_child(s)
	var g=MeshInstance3D.new(); g.mesh=PlaneMesh.new(); g.mesh.size=Vector2(60,60); var m=StandardMaterial3D.new(); m.albedo_color=Color(.4,.4,.4); g.material_override=m; R.add_child(g)
	var ns=a[1].split(","); var sp=float(a[2]); var col=[Color(.02,.025,.04),Color(.6,.6,.62),Color(.4,.02,.03),Color(.85,.83,.75),Color(.05,.14,.1),Color(.95,.55,.02),Color(.85,.85,.88)]; var per=int(a[6])
	for i in ns.size():
		var c=(load("res://varliklar/arac/"+ns[i]+".glb") as PackedScene).instantiate(); R.add_child(c); c.position=Vector3((i%per-(min(per,ns.size())-1)/2.0)*sp,0,-(i/per)*6.0); c.rotation_degrees.y=float(a[7])
		var b=J[ns[i]]; var mt=ns[i]=="motosiklet"
		for z in [b.zf,b.zb]:
			for sx in ([1] if mt else [1,-1]):
				var w=(load("res://varliklar/arac/"+("jant_motor" if mt else "jant%d"%(i%5+1))+".glb") as PackedScene).instantiate(); c.add_child(w); w.position=Vector3(sx*b.iz,b.r,z); if sx<0: w.rotation.y=PI
				w.scale=Vector3.ONE*(1.0 if mt else b.r/.325)
		for mi in c.find_children("*","MeshInstance3D",true,false):
			for k in mi.mesh.get_surface_count():
				var q=mi.mesh.surface_get_material(k)
				if q and q.resource_name=="Boya": q=q.duplicate(); q.albedo_color=col[i%7]; q.metallic=.3; q.roughness=.35; q.clearcoat_enabled=true; q.clearcoat_roughness=.05; mi.set_surface_override_material(k,q)
	var p=a[3].split(","); var cam=Camera3D.new(); R.add_child(cam); cam.fov=float(a[4]); cam.look_at_from_position(Vector3(float(p[0]),float(p[1]),float(p[2])),Vector3(0,float(a[5]),-3 if ns.size()>per else 0))
	for i in 6: await process_frame
	root.get_texture().get_image().save_png(a[0]); quit()
