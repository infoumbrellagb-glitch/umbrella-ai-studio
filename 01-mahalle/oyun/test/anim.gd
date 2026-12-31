extends SceneTree
# -- karakter cikti.png klip1,klip2..  : her klipten 3 kare
func _initialize(): go()
func go():
	var a=OS.get_cmdline_user_args(); var cl=a[2].split(","); var R=Node3D.new(); root.add_child(R); root.size=Vector2i(1600,900); DisplayServer.window_set_size(Vector2i(1600,900))
	var e=WorldEnvironment.new(); var env=Environment.new(); env.background_mode=Environment.BG_COLOR; env.background_color=Color(.6,.65,.7); env.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR; env.ambient_light_color=Color.WHITE; env.ambient_light_energy=.6; e.environment=env; R.add_child(e)
	var s=DirectionalLight3D.new(); s.rotation_degrees=Vector3(-40,35,0); R.add_child(s)
	var g=MeshInstance3D.new(); g.mesh=PlaneMesh.new(); g.mesh.size=Vector2(60,60); R.add_child(g)
	var an=(load("res://varliklar/karakter/animasyon.glb") as PackedScene).instantiate(); var lib=an.find_child("AnimationPlayer").get_animation_library("")
	if a.size()>3: print(lib.get_animation_list())
	var ps=load("res://varliklar/karakter/%s.glb"%a[0]); var cols=9
	for i in cl.size():
		for k in 3:
			var c=ps.instantiate(); R.add_child(c); var ap=AnimationPlayer.new(); c.add_child(ap); ap.add_animation_library("",lib); var idx=i*3+k
			c.position=Vector3((idx%cols-(cols-1)/2.0)*1.35,0,-(idx/cols)*2.6); c.rotation_degrees.y=40
			var l=lib.get_animation(cl[i]).length; ap.play(cl[i]); ap.seek(l*(k+.3)/3.0,true); ap.pause()
	var cam=Camera3D.new(); R.add_child(cam); cam.fov=32; cam.look_at_from_position(Vector3(0,5.2,11.5),Vector3(0,.9,-1.6))
	for i in 5: await process_frame
	root.get_texture().get_image().save_png(a[1]); quit()
