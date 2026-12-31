extends SceneTree
# Karakterleri yan yana çizer: -s test/kadro.gd -- çıktı ad1 ad2 …
func _initialize()->void: _g.call_deferred()
func _g()->void:
	var a:=OS.get_cmdline_user_args()
	root.size=Vector2i(1600,900)
	var k:=Node3D.new(); root.add_child(k)
	var e:=WorldEnvironment.new(); e.environment=Environment.new(); e.environment.background_mode=Environment.BG_COLOR; e.environment.background_color=Color(.35,.37,.4); e.environment.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR; e.environment.ambient_light_color=Color(.8,.85,.9); e.environment.ambient_light_energy=.7; k.add_child(e)
	var l:=DirectionalLight3D.new(); l.rotation=Vector3(-.7,.5,0); l.light_energy=1.4; k.add_child(l)
	var n:=a.size()-1
	for i in n:
		var m=load("res://betik/karakter.gd").new(); k.add_child(m); m.model_kur(a[i+1]); m.position=Vector3((i-(n-1)/2.0)*.95,0,0); m.oynat("dur")
		var lb:=Label3D.new(); lb.text=a[i+1]; lb.font_size=30; lb.position=m.position+Vector3(0,2.0,0); k.add_child(lb)
	var c:=Camera3D.new(); k.add_child(c); c.fov=30; c.position=Vector3(0,1.1,n*1.05+.6); c.look_at(Vector3(0,.98,0)); c.current=true
	for i in 20: await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_jpg(a[0],.9)
	quit()
