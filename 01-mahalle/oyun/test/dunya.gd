extends SceneTree
# -- cikti.png nokta|x,y,z dx,dy,dz(kamera ofseti) bakdx,bakdy,bakdz saat hava
func _initialize(): go()
func go():
	await process_frame
	var a=OS.get_cmdline_user_args(); root.size=Vector2i(1560,720); DisplayServer.window_set_size(Vector2i(1560,720))
	for q in a[0].split(";"):
		pass
	var w=load("res://betik/dunya.gd").new(); root.add_child(w); await process_frame
	var cam=Camera3D.new(); root.add_child(cam); cam.fov=60; cam.far=600; cam.current=true
	for q in a[0].split(";"):
		var s=q.split(":"); var v=func(t): var f=t.split(","); return Vector3(float(f[0]),float(f[1]),float(f[2]))
		var p=v.call(s[1]) if "," in s[1] else w.nokta(s[1]); w.saat=float(s[4]); w.hava_ayarla(s[5],true); w.hazirla(p); cam.position=p+v.call(s[2]); cam.look_at(p+v.call(s[3])); w.guncelle_gok()
		for i in 12: await process_frame
		root.get_texture().get_image().save_png("/tmp/claude-0/s/654907253952/scratchpad/"+s[0]+".png")
		print(s[0]," draw ",Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)," tri ",Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME))
	quit()
