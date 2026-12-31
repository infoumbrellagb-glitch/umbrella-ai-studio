class_name Oyuncu extends Karakter
static var ben:Oyuncu
signal silah_degisti; signal etkilesim_degisti
var kontrol:=true; var girdi:=Vector2.ZERO; var kos:=false; var oto_kos:=false; var ates:=false; var nisanli:=false; var siper:=false; var siper_n:=Vector3.ZERO; var ates_t:=0.0; var doldur_t:=0.0; var mermi_i:=0; var kullan_t:=0.0; var kullan_id:=""; var duruyor:=0.0; var etkilesim:Array=[]; var et_sayac:=0.0; var saglik_t:=0.0; var son_hasar:=0.0; var dus_hiz:=0.0; var yarali_t:=0.0; var iz_konum:=Vector3.ZERO; var komb:=0; var otur_yer=null; var hedef_isabet:=0.0; var hedef_oldu:=0.0
func _init()->void: ben=self; kimlik="savas"; takim=1; gorunen="Savaş"
func _ready()->void: super(); add_to_group("karakter"); add_to_group("oyuncu"); collision_mask=1|2|4; vuruldum.connect(func(_a,_b): son_hasar=6.0; Kamera.ben.sars(.25); Hud.ben.hasar_goster())
func kur()->void: model_kur(Durum.s.kiyafet); can=Durum.s.can; zirh=Durum.s.zirh; can_max=100; _esya_goster()
func _esya_goster()->void:
	for k in kemik_ek.values(): k.queue_free()
	kemik_ek.clear()
	for q in [["kask",Durum.s.kask,"Kafa",Vector3(0,.13,.02)],["yelek",zirh>0,"UstGogus",Vector3(0,.10,.045)],["canta",Durum.s.canta,"UstGogus",Vector3(0,.12,-.17)]]:
		if q[1]: var b:=BoneAttachment3D.new(); b.bone_name=q[2]; sk.add_child(b); var m:=(load("res://varliklar/silah/%s.glb"%q[0]) as PackedScene).instantiate() as Node3D; b.add_child(m); m.position=(q[3] as Vector3)*olcek; if q[0]=="canta": m.rotation.y=PI; m.scale=Vector3.ONE*.8
		if q[1]: kemik_ek[q[0]]=sk.get_child(sk.get_child_count()-1)
func tur()->String: return Veri.silah[silah_id].tur if silah_id!="" else ""
func kusan(y:int)->void: # yuva seç; aynıysa bırak
	if arac or doldur_t>0 or not kontrol: return
	if Nufus.ben.silahsiz: Durum.bildir("Silahın emanette. Cezaevinde yumruğunla varsın."); return
	var id:String=Durum.s.yuvalar[y]; if id==silah_id: id=""
	silah_tak(id); Ses.efekt2("kusan",-8); silah_degisti.emit()
func sarjor()->int: return int(Durum.s.silahlar.get(silah_id,0))
func yedek()->int: return int(Durum.s.mermi.get(Veri.silah[silah_id].mermi,0)) if silah_id!="" else 0
func doldur()->void:
	if silah_id=="" or doldur_t>0: return
	var v=Veri.silah[silah_id]; if v.sarjor==0 or v.tur=="bomba" or sarjor()>=v.sarjor or yedek()<=0: return
	doldur_t=v.doldur; Ses.efekt("doldur",global_position,0,"Silah"); silah_degisti.emit()
func _doldur_bitti()->void: var v=Veri.silah[silah_id]; var n:=mini(v.sarjor-sarjor(),yedek()); Durum.s.silahlar[silah_id]=sarjor()+n; Durum.mermi_ekle(v.mermi,-n); silah_degisti.emit()
func esya_kullan(id:String)->void:
	if kullan_t>0 or int(Durum.s.esya.get(id,0))<=0 or olu: return
	if id in["yelek","kask","canta"]:
		Durum.esya_ekle(id,-1); if id=="yelek": zirh=100
		else: Durum.s[id]=true
		_esya_goster(); Ses.efekt2("kusan",-6); return
	if Veri.esya[id][1]>0 and can>=can_max and id in["bandaj","ilkyardim"]: Durum.bildir("Canın zaten tam."); return
	kullan_id=id; kullan_t={"bandaj":2.2,"ilkyardim":4.5}.get(id,1.2); Ses.efekt("bandaj" if id in["bandaj","ilkyardim"] else "ye",global_position)
func zipla()->void: 
	if siper: siper_birak(); return
	if comel>0: comel=0; _kaps(); return
	if is_on_floor() and arac==null and not yarali and otur_yer==null: velocity.y=5.6; bir_kez("zipla",2.0,.62)
	elif otur_yer!=null: kalk_oturma()
func egil(n:int)->void:
	if arac or yarali or otur_yer!=null: return
	comel=0 if comel==n else n; _kaps()
func _kaps()->void: var h:float=[1.72,1.15,.62][comel]; (kapsul.shape as CapsuleShape3D).height=h; kapsul.position.y=h/2+.01
func siper_al()->void:
	if siper: siper_birak(); return
	var sp:=get_world_3d().direct_space_state
	for i in 8:
		var y:=Vector3(sin(yon+i*PI/4*(1 if i%2 else -1)),0,cos(yon+i*PI/4*(1 if i%2 else -1))); var q:=PhysicsRayQueryParameters3D.create(global_position+Vector3(0,.6,0),global_position+Vector3(0,.6,0)+y*1.5,1|4); q.exclude=[get_rid()]; var r:=sp.intersect_ray(q)
		if r: siper=true; siper_n=Vector3(r.normal.x,0,r.normal.z).normalized(); global_position+=(r.position+siper_n*.38-global_position)*Vector3(1,0,1); var u:=PhysicsRayQueryParameters3D.create(global_position+Vector3(0,1.45,0),global_position+Vector3(0,1.45,0)-siper_n*1.2,1|4); comel=1 if sp.intersect_ray(u).is_empty() else 0; _kaps(); return
	Durum.bildir("Yakında siper yok.")
func siper_birak()->void: siper=false; comel=0; _kaps()
func bin_in()->void:
	if arac: 
		if arac.hiz()>6: Durum.bildir("Önce yavaşla."); return
		(arac as Arac).indir(self); Kamera.ben.uzak=3.1; silah_degisti.emit(); return
	var a:=yakin_arac(); if a==null: return
	if a.kilitli and a.sahip!="oyuncu": Durum.bildir("Araç kilitli."); Ses.efekt("kapi_kilit",a.global_position); return
	bin(a)
func bin(a:Arac)->void:
	silah_tak(""); var s:=a.surucu(); if s and s!=self and s.takim!=1: a.indir(s); if s.has_method("kac"): s.kac(self); Nufus.suc(1,global_position)
	elif s and s!=self: a.indir(s)
	elif a.sahip=="" and a.kisiler.is_empty() and Nufus.taniklar(global_position)>0: Nufus.suc(1,global_position)
	if a.kinematik: Nufus.ben.trafikten_al(a)
	siper=false; a.bindir(self,"surucu"); a.far(Dunya.ben.gece_orani()>.4); Kamera.ben.girdi_t=0; silah_degisti.emit(); Durum.hatirla("arac",a.tip)
func yakin_arac()->Arac:
	var en:Arac=null; var m:=3.4
	for a in get_tree().get_nodes_in_group("arac"):
		if a.patlak: continue
		var l:Vector3=(a as Node3D).to_local(global_position); var d:=Vector2(maxf(absf(l.x)-a.v.W/2,0),maxf(absf(l.z)-a.v.L/2,0)).length(); if d<m and absf(l.y)<2.5: m=d; en=a
	return en if m<1.9 else null
func otur(o:Array)->void: otur_yer=o; kontrol=true; velocity=Vector3.ZERO; global_position=Vector3(o[0],o[1]-.47*olcek,o[2]); yon=o[3]; rotation.y=yon; sabit="otur"; oynat("otur",.35); silah_tak("")
func kalk_oturma()->void: var o=otur_yer; otur_yer=null; sabit=""; global_position=Vector3(o[0],o[1]-.40,o[2])+Vector3(sin(o[3]),0,cos(o[3]))*.55
func _physics_process(dt:float)->void:
	temel(dt); son_hasar-=dt; hedef_isabet-=dt; hedef_oldu-=dt; et_sayac-=dt; if et_sayac<0: et_sayac=.15; _etkilesim_tara()
	if olu: yercekimi(dt); move_and_slide(); return
	if son_hasar<=0 and can<45 and not yarali: can=minf(45,can+dt*3)
	if kullan_t>0: kullan_t-=dt; if kullan_t<=0: can=minf(can_max,can+Veri.esya[kullan_id][1]); Durum.esya_ekle(kullan_id,-1); Hud.ben.yenile()
	if arac: _arac_kontrol(dt); poz.bak_nokta=null; return
	if otur_yer!=null:
		if girdi.length()>.6 and kontrol: kalk_oturma()
		return
	if yarali: yarali_t-=dt; if yarali_t<=0: ol(null,Vector3.ZERO); return
	var g:=girdi if kontrol else Vector2.ZERO; if oto_kos and kontrol and g.length()<.2: g=Vector2(0,-1)
	var kam:=Kamera.ben; var ny:=nisanli and kontrol and silah_id!="" and tur()!="yakin" or (ates and kontrol and tur() not in["","yakin","bomba"]); if ates and not nisanli: duruyor=1.2
	duruyor-=dt; if duruyor>0 and kontrol and tur() not in["","yakin","bomba"]: ny=true
	kam.nisan=nisanli and kontrol; kam.durbun=kam.nisan and (tur()=="keskin" or "durbun" in Durum.s.ek.get(silah_id,[])) and Hud.ben.durbun_modu
	var yn:=(Basis(Vector3.UP,kam.yaw)*Vector3(g.x,0,g.y)); var gb:=minf(g.length(),1.0); if gb<.12: gb=0
	var hz:=0.0
	if gb>0: hz=lerpf(.8,2.0,clampf(gb/.7,0,1)); if gb>.86 or oto_kos: hz=4.3; if kos: hz=5.7
	if ny: hz=minf(hz,2.3)
	if comel==1: hz=minf(hz,1.7)
	elif comel==2: hz=minf(hz,.8)
	if yarali: hz=minf(hz,.5)
	if kullan_t>0: hz=minf(hz,1.4)
	if siper: yn-=siper_n*yn.dot(siper_n); hz=minf(hz,1.5); if g.length()>.5 and (Basis(Vector3.UP,kam.yaw)*Vector3(g.x,0,g.y)).dot(siper_n)>.75: siper_birak()
	var hv:=yn.normalized()*hz if gb>0 else Vector3.ZERO; if tek>0 and klip in["yumruk","tekme"]: hv*=.25
	var iv:=1-exp(-(9.0 if is_on_floor() else 2.0)*dt); velocity.x=lerpf(velocity.x,hv.x,iv); velocity.z=lerpf(velocity.z,hv.z,iv); yercekimi(dt)
	if ny: yon_ver(kam.yaw+PI,dt,18)
	elif siper and hz<.2: yon_ver(atan2(siper_n.x,siper_n.z),dt)
	elif hv.length()>.2: yon_ver(atan2(hv.x,hv.z),dt,11)
	poz.nisan_h=1.0 if ny and doldur_t<=0 else 0.0; poz.egim=kam.pitch+.02; poz.alt_h=0
	var oy:=velocity.y; kay(); if hv.length()>.3: _omuz(hv,dt)
	if is_on_floor() and oy<-9.5: hasar((-oy-9)*11); 
	var y2:=Vector2(velocity.x,velocity.z).length(); hareket_klip(velocity,ny); if y2>.4 and comel<2: _adim(dt,y2)
	if y2>.5: Durum.s.istatistik.km+=y2*dt/1000
	poz.bak_nokta=null if ny or gb>0 else kam.global_position+kam.ileri()*20
	ates_t-=dt
	if doldur_t>0: var v=Veri.silah[silah_id]; doldur_t-=dt; poz.doldur=clampf(doldur_t/v.doldur,0.001,1); if doldur_t<=0: poz.doldur=0; _doldur_bitti()
	if ates and kontrol and ates_t<=0 and doldur_t<=0 and tek<=0 or (ates and kontrol and ates_t<=0 and doldur_t<=0 and tur() not in["","yakin"]): _ates(ny)
	if global_position.y<-3: global_position=iz_konum; velocity=Vector3.ZERO; hasar(15)
	elif is_on_floor() and Engine.get_physics_frames()%40==0 and global_position.y>-1: iz_konum=global_position
func nisan_noktasi()->Vector3:
	var k:=Kamera.ben; var a:=k.global_position; var q:=PhysicsRayQueryParameters3D.create(a-k.global_basis.z*(k._u*.8 if not k.durbun else 0.0),a+k.ileri()*300,1|2|4); q.exclude=[get_rid()]; var r:=get_world_3d().direct_space_state.intersect_ray(q); return r.position if r else a+k.ileri()*200
func _ates(ny:bool)->void:
	var t:=tur()
	if t=="" or t=="yakin":
		var tk:="yumruk" if komb%3<2 or t=="yakin" else "tekme"; komb+=1; ates_t=.62 if t=="" else 60.0/Veri.silah[silah_id].rpm; _hedefe_don(); bir_kez(tk,2.1 if tk=="yumruk" else 2.3,.8); Ses.efekt("savur",bas(),-6)
		var h=17.0 if t=="" else Veri.silah[silah_id].hasar; get_tree().create_timer(.26).timeout.connect(func(): if not olu: var k:=Silahli.yakin(self,1.75 if t=="" else Veri.silah[silah_id].menzil,h) if silah_id!="" or t=="" else null; if k: hedef_isabet=.25; if k.takim==0: Nufus.suc(1,global_position))
		ates=Hud.ben.ates_basili(); return
	if t=="bomba":
		if yedek()<=0: silah_tak(""); return
		ates_t=1.1; bir_kez("yumruk",1.9,.8); Ses.efekt("pim",bas()); Durum.mermi_ekle(Veri.silah[silah_id].mermi,-1); var id:=silah_id; var yy:=(Kamera.ben.ileri()+Vector3(0,.18,0)).normalized(); get_tree().create_timer(.35).timeout.connect(func(): Silahli.firlat(self,id,yy)); ates=false
		if yedek()<=0: Durum.s.yuvalar[3]=""; Durum.s.silahlar.erase(id); get_tree().create_timer(.6).timeout.connect(func(): if silah_id==id: silah_tak(""))
		silah_degisti.emit(); return
	var v=Veri.silah[silah_id]
	if sarjor()<=0:
		ates_t=.35; if yedek()>0: doldur()
		else: Ses.efekt("bos",bas(),0,"Silah"); Hud.ben.uyar("Mermi yok")
		return
	if poz.nisan<.7 and ny: return
	Durum.s.silahlar[silah_id]=sarjor()-1; ates_t=60.0/v.rpm; mermi_i+=1; var hr:=Vector2(velocity.x,velocity.z).length(); var dag:float=v.dagilim*(.35 if nisanli else 1.0)*(1+hr*.25)*(.6 if comel>0 else 1.0); var hd:=nisan_noktasi()
	if Ayar.d.nisan_yardim: var y=_yardim(hd); if y!=null: hd=y
	var r:=Silahli.ates_et(self,hd,dag); if r.has("k"): hedef_isabet=.2; if r.oldu: hedef_oldu=.5; 
	Kamera.ben.tepme+=v.tepme*1.6; Kamera.ben.pitch=minf(1.1,Kamera.ben.pitch+v.tepme*.008); Kamera.ben.yaw+=randf_range(-1,1)*v.tepme*.004; Kamera.ben.sarsinti=maxf(Kamera.ben.sarsinti,.08*v.tepme); Hud.titret(12); silah_degisti.emit(); if not v.oto: ates=false
func _yardim(hd:Vector3)->Variant:
	var k:=Kamera.ben; var a:=k.global_position; var en=null; var m:=.045
	for q in get_tree().get_nodes_in_group("karakter"):
		if q==self or q.olu or q.takim==1 or q.takim==0: continue
		var p:Vector3=q.global_position+Vector3(0,(1.15 if q.comel==0 else .7)*q.olcek,0); var f:=k.ileri().angle_to(p-a); if f<m and a.distance_to(p)<60: m=f; en=p
	return hd.lerp(en,.75) if en!=null else null
func _hedefe_don()->void:
	var en=null; var m:=3.0
	for q in get_tree().get_nodes_in_group("karakter"): if q!=self and not q.olu and q.takim!=1 and q.arac==null: var d:float=q.global_position.distance_to(global_position); if d<m and (q.takim==2 or q.takim==3 or ileri().dot((q.global_position-global_position).normalized())>.5): m=d; en=q
	if en: var d:Vector3=en.global_position-global_position; yon=atan2(d.x,d.z); rotation.y=yon
func _arac_kontrol(dt:float)->void:
	var a:=arac as Arac; if koltuk!="surucu": a.gaz=a.gaz; return
	if not kontrol: a.gaz=0; a.fren=1; a.yon_g=0; return
	a.yon_g=lerpf(a.yon_g,-clampf(girdi.x*1.25,-1,1),1-exp(-9*dt)); a.gaz=lerpf(a.gaz,Hud.ben.gaz_deger(),1-exp(-8*dt)); a.el_freni=Hud.ben.elfreni(); a.fren=1.0 if a.el_freni and a.hiz()<2 else 0.0
	Durum.s.istatistik.km+=a.hiz()*dt/1000
	if a.hiz()>5:
		for q in get_tree().get_nodes_in_group("karakter"):
			if q==self or q.olu or q.arac: continue
			var l:Vector3=a.to_local(q.global_position); if absf(l.x)<a.v.W/2+.25 and absf(l.z)<a.v.L/2+.5 and absf(l.y)<1.2: q.hasar(a.hiz()*6,self,a.linear_velocity*.7); a.linear_velocity*=.9; if q.takim==0: Nufus.suc(2,global_position)
func _etkilesim_tara()->void:
	var e:=[]; var p:=global_position
	if arac: e.append(["in","Araçtan in",arac])
	elif not olu and not yarali and kontrol:
		var kk:Karakter=null; var m:=3.2
		for k in get_tree().get_nodes_in_group("karakter"):
			if k==self or k.arac or absf(k.global_position.y-p.y)>1.7: continue
			var d:float=k.global_position.distance_to(p); if d<m and (k as Node).has_method("konusulur"):
				if k.yarali and k.takim==1: e.push_front(["kaldir","Kaldır: "+k.gorunen,k])
				elif k.konusulur() and ileri().dot((k.global_position-p).normalized())>-.4: m=d; kk=k
				elif k.olu and not k.arandi and d<1.8: e.append(["ara","Üstünü ara",k])
		if kk: e.append(["konus","Konuş: "+kk.gorunen,kk])
		var a:=yakin_arac(); if a: e.append(["bin","Araca bin",a])
		var kp:=Dunya.ben.yakin_kapi(p); if kp: e.append(["kapi","Kapıyı kapat" if kp.acik else "Kapıyı aç",kp])
		for g in get_tree().get_nodes_in_group("etkilesim"): if g.global_position.distance_to(p)<g.get_meta("r",1.8): e.append(["ozel",g.get_meta("ad","Kullan"),g])
		if otur_yer==null:
			for o in Dunya.ben.J.oturma:
				var ov:=Vector3(o[0],p.y,o[2]); if absf(o[1]-p.y)<1.2 and ov.distance_to(p)<.95: e.append(["otur","Otur",o]); break
		else: e=[["kalk","Kalk",null]]
	etkilesim=e; etkilesim_degisti.emit()
func dipcik()->void: # silah eldeyken yakın dövüş
	if tek>0 or arac or not kontrol: return
	_hedefe_don()
	bir_kez("tekme",2.3,.8)
	Ses.efekt("savur",bas(),-6)
	await get_tree().create_timer(.26).timeout
	if olu: return
	var k:=Silahli.yakin(self,1.8,22)
	if k and k.takim==0: Nufus.suc(1,global_position)
func kur_kiyafet()->void:
	if arac or otur_yer!=null:
		Durum.bildir("Üstün araçtan inince değişecek.")
		return
	kemik_ek.clear()
	model_kur(Durum.s.kiyafet)
	_esya_goster()
func _omuz(hv:Vector3,dt:float)->void: # kimse oyuncuyu kilitleyemesin: ekip ve yerdekiler engel değil, diğerleri kenara itilir
	for i in get_slide_collision_count():
		var k=get_slide_collision(i).get_collider()
		if not k is Npc: continue
		if k.olu or k.takim==1: add_collision_exception_with(k); continue
		var y:Vector3=k.global_position-global_position; y.y=0; var yn:=hv.normalized().cross(Vector3.UP); if yn.dot(y)<0: yn=-yn
		k.move_and_collide((yn*1.4+hv.normalized()*.5)*dt)
