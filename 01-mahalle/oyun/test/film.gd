extends "res://test/gercek.gd"
# Oynanış kaydı: -s test/oyna.gd -- film <klasör> <sahne>  (--write-movie ile). Oyuncu gerçek girdi değişkenleriyle sürülür.
func bek(s:float)->void: await d.create_timer(s).timeout
func film(sah:String)->void:
	Durum.serbest=true; cizimli=true; var o:=Oyuncu.ben; var N:=Nufus.ben; var G:=Gorev.ben
	Hud.ben.hedef("")
	match sah:
		"yuruyus":
			saat(10.0); isinla("meydan"); for k in ["cio","cihat","azad"]: N.ekibe_al(k,o.global_position+Vector3(randf_range(-2.5,2.5),0,-2))
			await bek(2); print("BASLA ",Engine.get_process_frames()); await yuru(Dunya.ben.nokta("kahve_on"),2.0,11)
		"konusma":
			saat(8.6); G.id="g101"; G.g=Veri.gorevler.g101; Durum.s.gorev="g101"; isinla("kahve_masa"); G.i=7; G.ilerle(); await bek(2.5)
			print("BASLA ",Engine.get_process_frames()); G.konus_hedefi(N.kisi("cio")); await bek(15)
		"surus":
			saat(17.2); isinla("ev_arac"); o.can=100; var c:=Arac.new().kur("sedan_e39"); N.add_child(c); c.global_position=Dunya.ben.nokta("ev_arac")+Vector3(0,.2,0); c.rotation.y=Dunya.ben.nokta_yon("ev_arac"); c.sahip="oyuncu"; await bek(.6); c.bindir(o,"surucu",false); await bek(1.5); print("BASLA ",Engine.get_process_frames())
			await sur([Vector2(-70,-32.7),Vector2(-36,-32.7),Vector2(-32.7,-27),Vector2(-32.7,-19),Vector2(-28,-14.5),Vector2(-9,-13.5)],12)
		"cezaevi":
			saat(12.5); N.mapus(true); isinla("avlu"); G.g=Veri.gorevler.g111; G.id="g111"; Durum.s.gorev="g111"; N.ekibe_al("azad",o.global_position+Vector3(1.5,0,0))
			var ix:=0; for q in G.g.adim.size(): if G.g.adim[q].t=="dusman": ix=q
			G.i=ix-1; G.ilerle(); await bek(1.2); print("BASLA ",Engine.get_process_frames()); await _vurus(11,1.25,false)
		"catisma":
			saat(18.4); isinla("park"); Durum.silah_ekle("tabanca_9mm"); Durum.s.mermi[Veri.silah.tabanca_9mm.mermi]=90; G.g=Veri.gorevler.y102; G.id="y102"; Durum.s.gorev="y102"; N.ekibe_al("cengo",o.global_position+Vector3(2,0,0)); N.ekibe_al("burak",o.global_position+Vector3(-2,0,0))
			var ix:=0; for q in G.g.adim.size(): if G.g.adim[q].has("reis"): ix=q
			G.i=ix-1; G.ilerle(); await bek(.6); for y in 4: if Durum.s.yuvalar[y]=="tabanca_9mm": o.kusan(y); break
			await bek(1.0); print("BASLA ",Engine.get_process_frames()); await _vurus(11,9.0,true)
	print("SON ",Engine.get_process_frames())
func _vurus(sn:float,men:float,nis:bool)->void:
	var o:=Oyuncu.ben; var t0:=Time.get_ticks_msec(); var kare0:=Engine.get_physics_frames(); t0=0
	while Engine.get_physics_frames()-kare0<int(sn*60):
		o.can=maxf(o.can,60); var h:Npc=null; var en:=99.0
		for e in Gorev.ben.dusmanlar: if is_instance_valid(e) and not e.olu and e.global_position.distance_to(o.global_position)<en: en=e.global_position.distance_to(o.global_position); h=e
		if h==null: dur(); await d.physics_frame; continue
		var v:=h.global_position-o.global_position; Kamera.ben.yaw=lerp_angle(Kamera.ben.yaw,atan2(v.x,v.z)+PI,.2)
		if en>men: await yuru(h.global_position,men,1.0); continue
		if nis: o.nisanli=true
		o.ates=true; for q in 14: await d.physics_frame
		o.ates=false; for q in 6: await d.physics_frame
	o.nisanli=false; dur()
