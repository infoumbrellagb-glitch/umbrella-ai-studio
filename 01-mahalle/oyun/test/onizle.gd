extends SceneTree
# godot --path . -s test/onizle.gd -- ad1,ad2 cikti.png [yakin]
func _initialize(): go()
func go():
	var a=OS.get_cmdline_user_args(); var names=a[0].split(","); var root3=Node3D.new(); root.add_child(root3)
	root.size=Vector2i(1600,800); DisplayServer.window_set_size(Vector2i(1600,800))
	var e=WorldEnvironment.new(); var env=Environment.new(); env.background_mode=Environment.BG_SKY; env.sky=Sky.new(); env.sky.sky_material=ProceduralSkyMaterial.new(); env.tonemap_mode=Environment.TONE_MAPPER_FILMIC; env.ambient_light_energy=.8; e.environment=env; root3.add_child(e)
	var s=DirectionalLight3D.new(); s.rotation_degrees=Vector3(-35,35,0); s.light_energy=1.3; s.shadow_enabled=true; root3.add_child(s)
	var close=a.size()>2 and a[2]=="yakin"; var n=names.size(); var sp=.3 if close else .95
	for i in n:
		var c=(load("res://varliklar/karakter/%s.glb"%names[i]) as PackedScene).instantiate(); root3.add_child(c); c.position.x=(i-(n-1)/2.0)*sp
		if a.size()>3 and a[3]=="ac":
			for m in c.find_children("*","MeshInstance3D"):
				if m.mesh.get_blend_shape_count()>0: m.set("blend_shapes/AgizAc",.5); m.set("blend_shapes/Gulumse",.5)
	var cam=Camera3D.new(); root3.add_child(cam); cam.fov=30
	var w=n*sp; cam.look_at_from_position(Vector3(0,1.6 if close else .95,(w/2.0/tan(deg_to_rad(15))/2.0+.25) if close else max(w/2.0/tan(deg_to_rad(15))/2.0,3.6)+.4),Vector3(0,1.58 if close else .88,0))
	for i in 6: await process_frame
	root.get_texture().get_image().save_png(a[1]); quit()
