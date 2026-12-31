extends SceneTree
# -s test/portre.gd -- çıktı kip(yuz|boy) sütun ad1 ad2 …  : her karakteri ayrı çekip ızgaraya dizer
func _initialize()->void: _g.call_deferred()
func _g()->void:
	var a:=OS.get_cmdline_user_args(); var yz:=a[1]=="yuz"; var kb:=Vector2i(400,480) if yz else Vector2i(300,620); var sut:=int(a[2]); var L:=a.slice(3); root.size=kb; root.content_scale_mode=Window.CONTENT_SCALE_MODE_DISABLED
	var k:=Node3D.new(); root.add_child(k)
	var e:=WorldEnvironment.new(); var E:=Environment.new(); E.background_mode=Environment.BG_COLOR; E.background_color=Color(.30,.29,.28); E.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR; E.ambient_light_color=Color(.75,.82,.95); E.ambient_light_energy=.55; E.tonemap_mode=Environment.TONE_MAPPER_FILMIC; e.environment=E; k.add_child(e)
	var l:=DirectionalLight3D.new(); l.rotation=Vector3(-.6,.7,0); l.light_energy=1.7; l.light_color=Color(1,.93,.82); l.shadow_enabled=true; k.add_child(l)
	var l2:=DirectionalLight3D.new(); l2.rotation=Vector3(-.3,-2.4,0); l2.light_energy=.8; l2.light_color=Color(.7,.8,1); k.add_child(l2)
	var c:=Camera3D.new(); k.add_child(c); c.fov=22; c.current=true
	var r:=Image.create(kb.x*sut,kb.y*ceili(L.size()/float(sut)),false,Image.FORMAT_RGB8); var lb:=Label.new(); root.add_child(lb); lb.position=Vector2(10,6); lb.add_theme_font_size_override("font_size",22); lb.add_theme_color_override("font_outline_color",Color.BLACK); lb.add_theme_constant_override("outline_size",6)
	for i in L.size():
		var m=load("res://betik/karakter.gd").new(); k.add_child(m); m.model_kur(L[i]); m.oynat("dur"); lb.text=root.get_node("Veri").ad(L[i].get_slice("_",0) if not L[i].begins_with("kararli") else L[i]) if root.has_node("Veri") else L[i]
		for mi in m.model.find_children("*","MeshInstance3D",true,false): mi.visibility_range_end=0
		var b:float=m.olcek
		if yz: c.position=Vector3(.42,1.64*b,1.45); c.look_at(Vector3(0.0,1.63*b,.03))
		else: c.position=Vector3(.9,1.15,5.0); c.look_at(Vector3(0,.93,0))
		for q in 7: await process_frame
		if yz: var ka:Vector3=(m.sk.global_transform*m.sk.get_bone_global_pose(m.sk.find_bone("Kafa"))).origin; c.position=ka+Vector3(.40,.03,1.15); c.look_at(ka+Vector3(0,.04,0)); m.bakis(c.position)
		if yz:
			for q in 40: await process_frame
			var ka:Vector3=(m.sk.global_transform*m.sk.get_bone_global_pose(m.sk.find_bone("Kafa"))).origin; c.position=ka+Vector3(.40,.03,1.15); c.look_at(ka+Vector3(0,.045,0)); await process_frame
		if a[1]=="el": c.fov=9
		if a[1]=="el": c.look_at(Vector3(0,.86,0))
		await RenderingServer.frame_post_draw
		var g:=root.get_texture().get_image(); g.convert(Image.FORMAT_RGB8); r.blit_rect(g,Rect2i(Vector2i.ZERO,kb),Vector2i((i%sut)*kb.x,(i/sut)*kb.y)); m.queue_free(); await process_frame
	r.save_jpg(a[0],.9); quit()
