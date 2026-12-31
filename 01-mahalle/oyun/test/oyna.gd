extends SceneTree
# Senaryolu deneme: -s test/oyna.gd -- <senaryo> <çıktı klasörü>
var i:=0
var t:=0.0
var out:=""
var sen:=""
func _initialize()->void:
	var a:=OS.get_cmdline_user_args()
	sen=a[0]
	out=a[1]
	DirAccess.make_dir_recursive_absolute(out)
	root.size=Vector2i(1560,720)
	_git.call_deferred()
func cek(ad:String)->void:
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_jpg(out+"/"+ad+".jpg",.88)
	print("KARE ",ad)
func bekle(s:float)->void: await create_timer(s).timeout
func kare(n:int)->void:
	for k in n: await process_frame
func bas(p:Vector2,ix:=0,s:=.1)->void:
	var e:=InputEventScreenTouch.new()
	e.index=ix; e.position=p; e.pressed=true
	Input.parse_input_event(e)
	await bekle(s)
	e=InputEventScreenTouch.new()
	e.index=ix; e.position=p; e.pressed=false
	Input.parse_input_event(e)
	await kare(2)
var sn:Node
func S(f:String,a=null)->Variant:
	if sn==null:
		sn=load("res://test/senaryo.gd").new(); sn.d=self; root.add_child(sn)
	return await sn.call(f,a) if a!=null else await sn.call(f)
func _git()->void:
	await process_frame
	await call("_"+sen)
	print("BITTI ",sen)
	quit()
func _menu()->void:
	change_scene_to_file("res://sahneler/anamenu.tscn")
	await bekle(3)
	var m=current_scene
	m.t=4; await kare(3); await cek("menu1")
	m.t=9; await kare(3); await cek("menu2")
	m.plan=1; m.t=6; await kare(3); await cek("menu3")
	m.plan=2; m.t=6; await kare(3); await cek("menu4")
func _menu2()->void:
	change_scene_to_file("res://sahneler/anamenu.tscn")
	await bekle(2)
	var m=current_scene
	for e in ["karakterler","garaj","harita","kayitlar","ayarlar","gorevler"]:
		m._ac(e); await kare(12); await cek("menu_"+e); m.ekran.kapat_hepsi()
func _oyun()->void:
	root.get_node("Durum").serbest=true
	change_scene_to_file("res://sahneler/oyun.tscn")
	await bekle(6)
	await cek("oyun1")
	for n in ["kahve_on","meydan","ev_arac"]:
		await S("isinla",n); await bekle(4); await cek("oyun_"+n)
func _gorevler()->void: # -- gorevler <çıktı> <bas> <son>
	var a:=OS.get_cmdline_user_args()
	root.get_node("Durum").serbest=true
	change_scene_to_file("res://sahneler/oyun.tscn")
	await bekle(4)
	var l:Array=await S("gorevler")
	for k in range(int(a[2]),mini(int(a[3]),l.size())): await S("gorev",l[k])
func _ilk()->void:
	var D=root.get_node("Durum"); D.sifirla(); D.serbest=false
	root.disable_3d=true
	change_scene_to_file("res://sahneler/oyun.tscn")
	await kare(10)
	sn=load("res://test/gercek.gd").new(); sn.d=self; root.add_child(sn)
	await sn.ilk(out)
func _hiz()->void: # işlem süresi ölçümü (çizim yok)
	root.get_node("Durum").serbest=true
	RenderingServer.render_loop_enabled=false
	change_scene_to_file("res://sahneler/oyun.tscn")
	await kare(200)
	for k in 5:
		var t0:=Time.get_ticks_usec()
		await kare(60)
		print("HIZ kare=%.2f ms  process=%.2f physics=%.2f nav=%.2f"%[(Time.get_ticks_usec()-t0)/60000.0,Performance.get_monitor(Performance.TIME_PROCESS)*1000,Performance.get_monitor(Performance.TIME_PHYSICS_PROCESS)*1000,Performance.get_monitor(Performance.TIME_NAVIGATION_PROCESS)*1000])
	for t in ["_nufus","karakter","arac"]: print(t,get_nodes_in_group(t).size())
func _film()->void: # -- film <klasör> <sahne>
	var D=root.get_node("Durum"); D.sifirla(); D.serbest=true
	change_scene_to_file("res://sahneler/oyun.tscn")
	await kare(12)
	sn=load("res://test/film.gd").new(); sn.d=self; root.add_child(sn)
	await sn.film(OS.get_cmdline_user_args()[2])
