extends "res://test/senaryo.gd"
# İlk görevi gerçek girdilerle oynar: yol bulma ile yürür, direksiyonla sürer, yumrukla dövüşür, düğmelere basar.
var yol:PackedVector3Array
var yi:=0
var cik:=""
var sayi:=0
var cizimli:=DisplayServer.get_name()!="headless"
var yanlis:=0
var ekle:=""
func not_al(m:String)->void: print("[%5.1f] "%(Engine.get_physics_frames()/60.0),m)
func ciz(b:bool)->void: # kareler arası 3B çizimi kapat (hız için; --fixed-fps ile)
	d.root.disable_3d=not b
func cek(ad:String)->void:
	sayi+=1
	if DisplayServer.get_name()=="headless": return
	ciz(true)
	for k in 6: await d.process_frame
	await RenderingServer.frame_post_draw
	d.root.get_texture().get_image().save_jpg("%s/%02d_%s.jpg"%[cik,sayi,ad],.88)
	ciz(false)
func dur()->void:
	Oyuncu.ben.girdi=Vector2.ZERO
	Oyuncu.ben.kos=false
func yuru(h:Vector3,r:float,sn:=60.0,kosul:=Callable())->bool:
	var o:=Oyuncu.ben
	var t:=0.0
	var yt:=0.0
	var sik:=0.0
	while t<sn:
		await d.physics_frame
		var dt:=1.0/60
		t+=dt
		yt-=dt
		if kosul.is_valid() and kosul.call(): dur(); return true
		if Diyalog.ben.aktif: dur(); continue
		if Vector2(h.x-o.global_position.x,h.z-o.global_position.z).length()<r and absf(h.y-o.global_position.y)<2: dur(); return true
		if yt<=0:
			yt=.7
			yol=NavigationServer3D.map_get_path(o.get_world_3d().navigation_map,o.global_position,h,true)
			yi=1
		if yol.size()<2: continue
		while yi<yol.size()-1 and Vector2(yol[yi].x-o.global_position.x,yol[yi].z-o.global_position.z).length()<.45: yi+=1
		var v:=yol[yi]-o.global_position
		v.y=0
		v=v.normalized()
		Kamera.ben.yaw=lerp_angle(Kamera.ben.yaw,atan2(v.x,v.z)+PI,.08)
		var l:=Basis(Vector3.UP,-Kamera.ben.yaw)*v
		o.girdi=Vector2(l.x,l.z)
		var k:=Dunya.ben.yakin_kapi(o.global_position,1.6)
		if k and not k.acik and Vector2(o.velocity.x,o.velocity.z).length()<.4:
			sik+=dt
			if sik>.4:
				k.ac_kapa(o.global_position)
				sik=0
	dur()
	yanlis+=1
	if yanlis>3: d.quit()
	not_al("YURUYUS SURESI DOLDU hedef=%s konum=%s"%[h,o.global_position])
	return false
func sur(nok:Array,sn:=90.0)->bool:
	var o:=Oyuncu.ben
	var b:Dictionary=Hud.ben.dokun.basili
	var i:=0
	var t:=0.0
	var tak:=0.0
	var geri:=0.0
	while i<nok.size() and t<sn:
		await d.physics_frame
		t+=1.0/60
		if o.arac==null: return false
		var a:Arac=o.arac
		var l:=a.to_local(Vector3(nok[i].x,a.global_position.y,nok[i].y))
		if Vector2(l.x,l.z).length()<4.5: i+=1; continue
		var ac:=atan2(l.x,l.z)
		b.erase("gaz"); b.erase("fren")
		if geri>0:
			geri-=1.0/60
			b["fren"]=99
			o.girdi=Vector2(signf(ac),0)
			continue
		o.girdi=Vector2(clampf(-ac*2.2,-1,1),0)
		var hm:=9.0 if absf(ac)<.25 else 4.5
		if Vector2(l.x,l.z).length()<12: hm=minf(hm,5)
		if a.ileri_hiz()<hm: b["gaz"]=99
		elif a.ileri_hiz()>hm+2: b["fren"]=99
		if a.hiz()<.6: tak+=1.0/60
		else: tak=0
		if tak>2.5:
			tak=0
			geri=1.6
			not_al("araç takıldı, geri %s"%a.global_position)
	b.erase("gaz"); b.erase("fren")
	b["elfreni"]=99
	for k in 60: await d.physics_frame
	b.erase("elfreni")
	o.girdi=Vector2.ZERO
	not_al("sürüş bitti %.0f sn, nokta %d/%d, hasar %.0f"%[t,i,nok.size(),100-(o.arac.can if o.arac else 0.0)])
	return i>=nok.size()
func _telefon()->void: # gelen aramayı dokunarak aç
	while true:
		await d.process_frame
		if Telefon.ben and Telefon.ben.gelen_k.visible and Telefon.ben._yanit==0:
			await cek("arama")
			not_al("arama açıldı")
			Telefon.ben._yanit=1
func _sohbet()->void: # seçenekte ilkini seç
	var s:=0
	while true:
		await d.create_timer(.3).timeout
		if cizimli and Diyalog.ben and Diyalog.ben.aktif:
			await d.create_timer(1.3).timeout
			if not Hud.ben.secenek_acik(): Diyalog.ben.gec.emit()
		if Diyalog.ben and Hud.ben and Hud.ben.secenek_acik():
			s+=1
			if s<5: await cek("secenek")
			await d.create_timer(.6).timeout
			Hud.ben._sec(0)
func _izle()->void:
	var y:=0.0
	while true:
		await d.physics_frame
		var o:=Oyuncu.ben
		if o==null or o.arac: continue
		if absf(o.global_position.y-y)>.6:
			y=o.global_position.y
			not_al("  yukseklik %.2f konum=%s zemin=%s kaps=%s maske=%d olu=%s otur=%s"%[y,o.global_position,o.is_on_floor(),o.kapsul.disabled,o.collision_mask,o.olu,o.otur_yer])
			if y<-9: d.quit()
func ilk(kls:String)->void:
	_izle()
	Oyuncu.ben.vuruldum.connect(func(a,b): not_al("VURULDU %s %s can=%.0f"%[a,b,Oyuncu.ben.can]); print_stack())
	cik=kls
	DirAccess.make_dir_recursive_absolute(kls)
	var G:=Gorev.ben
	var o:=Oyuncu.ben
	_telefon()
	_sohbet()
	var son:=-1
	var t0:=0
	await d.create_timer(3).timeout
	while G.id=="" and t0<600: t0+=1; await d.process_frame
	not_al("görev: "+G.id)
	while G.id=="g101":
		await d.process_frame
		if G.id=="" or G.i<0 or G.i>=G.g.adim.size(): continue
		if G.dur: not_al("GÖREV BAŞARISIZ"); await cek("basarisiz"); return
		var a:Dictionary=G.a
		if G.i!=son:
			son=G.i
			not_al("adım %d %s %s konum=%s"%[son,a.t,a.get("metin",""),o.global_position])
			await d.create_timer(.6).timeout
			await cek("adim%d_%s"%[son,a.t])
			continue
		if G.bekliyor:
			if Diyalog.ben.aktif and Engine.get_process_frames()%240==0: await cek("konusma")
			continue
		match a.t:
			"konus":
				var n:=Nufus.ben.kisi(a.kim[0])
				if o.arac: o.bin_in(); await d.create_timer(1.5).timeout
				if await yuru(n.global_position,1.7,70): 
					await cek("konus_dugme")
					for q in 10: await d.physics_frame
					if not G.konus_hedefi(n): not_al("konuşma başlamadı")
			"git":
				if a.yer=="kahve_on":
					await cek("surus_bas")
					_ara_kare()
					await sur([Vector2(-70,-32.7),Vector2(-36,-32.7),Vector2(-32.7,-27),Vector2(-32.7,-19),Vector2(-28,-14.5),Vector2(-9,-13.5)])
				else: await yuru(G.isaret,1.5,150,func(): return G.i!=son)
			"bin":
				var c:=o.yakin_arac()
				if c==null: await yuru(Dunya.ben.nokta("ev_arac")+Vector3(0,0,2),1.0,20,func(): return o.yakin_arac()!=null)
				o.bin_in()
				await d.create_timer(1.5).timeout
				not_al("araçta=%s"%(o.arac!=null))
			"dusman":
				for e in G.dusmanlar:
					if not is_instance_valid(e) or e.olu: continue
					await yuru(e.global_position,1.3,3)
					var v:Vector3=e.global_position-o.global_position
					Kamera.ben.yaw=atan2(v.x,v.z)+PI
					o.ates=true
					for q in 50: await d.physics_frame
					o.ates=false
					if randf()<.25: await cek("dovus")
					break
	await d.create_timer(1.0).timeout
	await cek("bitti")
	not_al("GÖREV SONUÇ biten=%s para=%s can=%.0f ekip=%s"%[Durum.s.biten,Durum.s.para,o.can,Durum.s.ekip])
func _ara_kare()->void:
	await d.create_timer(5).timeout
	await cek("surus")
	await d.create_timer(5).timeout
	await cek("surus")
