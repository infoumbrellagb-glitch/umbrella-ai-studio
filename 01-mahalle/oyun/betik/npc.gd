class_name Npc extends Karakter
## Yapay zekâ: günlük rutin, ekip, düşman, polis, sivil
var mod:="bekle"; var hedef_p:=Vector3.ZERO; var hedef_k:Karakter; var yol:PackedVector3Array=[]; var yi:=0; var yol_t:=0.0; var hiz_k:=1.25; var varinca:Callable; var arandi:=false; var gorev_mi:=false; var rutin:=[]; var takili:=0.0; var son_p:=Vector3.ZERO
var gorus_t:=0.0; var ates_t:=1.0; var seri:=0; var strafe:=0.0; var sarj:=0; var dold_t:=0.0; var son_gorulen:=Vector3.ZERO; var gordu:=false; var uyari:=0.0; var siper_p=null; var isabet_o:=.3; var kork_t:=0.0; var otur_y=null; var sohbet_t:=0.0; var ruh:="sakin"; var bas_t:=0.0; var uzak_a:=false; var esas_silah:=""; var bolge_yc:=999.0; var ev_p:=Vector3.ZERO; var konusmada:=false; var gan:=[]; var arac_hedef:Arac; var ilgi:Karakter; var kaldir_t:=0.0; var devriye:Array=[]
func kur(id:String,m:String="")->Npc: kimlik=id; gorunen=Veri.sakin_adi(id); model_ad=m if m!="" else str(Durum.s.kisi_kiyafet.get(id,id)); return self
func _ready()->void:
	super(); add_to_group("karakter"); model_kur(model_ad); collision_mask=1|2|4; ap.seek(randf()*3); vuruldum.connect(_vuruldu)
func konusulur()->bool: return not olu and not yarali and takim!=2 and not konusmada and mod not in["kac","savas"]
func yerlestir(p:Vector3,y:=0.0)->Npc: global_position=p; yon=y; rotation.y=y; ev_p=p; velocity=Vector3.ZERO; return self
func otur(o:Array,k:="")->void: mod="sabit"; otur_y=o; global_position=Vector3(o[0],o[1]-.47*olcek,o[2]); yon=o[3]; rotation.y=yon; sabit=k if k!="" else ["otur","otur_konus","otur_konus2" if false else "otur"].pick_random(); oynat(sabit,.4); kapsul.set_deferred("disabled",true)
func kalk()->void:
	if otur_y!=null: global_position=Vector3(otur_y[0],otur_y[1]-.42,otur_y[2])+Vector3(sin(yon),0,cos(yon))*.6
	otur_y=null; sabit=""; kapsul.set_deferred("disabled",false); eline_al(""); mod="bekle"
func klip_sabit(k:String,esya:="")->void: mod="sabit"; sabit=k; oynat(k,.4); eline_al(esya)
func git(p:Vector3,h:=1.25,cb:=Callable())->void:
	if otur_y!=null or sabit!="": kalk()
	mod="git"; hiz_k=h; varinca=cb; _yol(p)
func takip(k:Karakter)->void:
	if otur_y!=null or sabit!="" and arac==null: kalk()
	mod="takip"; hedef_k=k
func bekle()->void: mod="bekle"; velocity=Vector3.ZERO; yol=[]
func saldir(k:Karakter)->void:
	if otur_y!=null or sabit!="" and arac==null: kalk()
	hedef_k=k; mod="savas"; son_gorulen=k.global_position; if silah_id=="" and esas_silah!="": silah_tak(esas_silah); sarj=Veri.silah[esas_silah].sarjor
	konusmada=false; ates_t=randf_range(.5,1.4)
func kac(k:Node)->void:
	if takim!=0 or olu or arac: return
	if otur_y!=null or sabit!="": kalk()
	mod="kac"; kork_t=randf_range(9,16); duygu="korkmus"; hiz_k=randf_range(3.6,4.6); var d:Vector3=(global_position-(k as Node3D).global_position); d.y=0; _yol(global_position+d.normalized().rotated(Vector3.UP,randf_range(-.6,.6))*35)
	if randf()<.35 and Kamera.uzaklik(global_position)<25: soyle_gunluk("kork")
func soyle_gunluk(tur:String)->void: var id:=Sohbet.sec(kimlik,tur); if id!="": konus(id); Hud.ben.altyazi(gorunen,Veri.metin(id),2.8,self)
func _yol(p:Vector3)->void: hedef_p=p; yol=NavigationServer3D.map_get_path(get_world_3d().navigation_map,global_position,p,true); yi=1; yol_t=randf_range(.8,1.3); if yol.size()<2: yol=PackedVector3Array([global_position,p])
func _vuruldu(_k:Karakter,kim:Node)->void:
	if kim==null or olu: return
	if takim==0: kac(kim)
	elif takim==1 and kim is Karakter and kim.takim!=1: saldir(kim)
	elif takim==2:
		saldir(kim)
		for q in get_tree().get_nodes_in_group("karakter"): if q!=self and q is Npc and q.takim==2 and q.mod!="savas" and q.global_position.distance_to(global_position)<30: q.saldir(kim)
	elif takim==3 and kim==Oyuncu.ben: Nufus.suc(2,global_position); saldir(kim)
func ol(kim:Node,itme:Vector3)->void:
	if takim==1 and not yarali and not gorev_mi_oldur: # ekip yaralanır, kaldırılabilir
		yarali=true; can=1; mod="yarali"; velocity=Vector3.ZERO; silah_tak(""); oynat("yerde",.3); kaldir_t=45; soyle_gunluk("yarali"); Durum.bildir(gorunen+" yaralandı! Yanına gidip kaldır.","uyari"); return
	if arac: (arac as Arac).indir(self)
	super(kim,itme); if silah_id!="": gan.append(["silah",silah_id]); gan.append(["mermi",Veri.silah[silah_id].mermi,randi_range(5,20)]); silah_tak("")
	if takim in[2,0] and randf()<.7: gan.append(["para",randi_range(20,220)])
	if randf()<.25: gan.append(["esya",["bandaj","simit","ilkyardim"].pick_random()])
	if kim==Oyuncu.ben:
		Durum.s.istatistik.oldurme+=1
		if takim==0: Nufus.suc(3,global_position); Durum.itibar(-6)
		elif takim==3: Nufus.suc(4,global_position)
	remove_from_group("ekip")
var gorev_mi_oldur:=false
func kaldir()->void: yarali=false; can=60; mod="takip"; tek=0; bir_kez("kalk",2.6,.8); soyle_gunluk("tesekkur"); Durum.sadakat(kimlik,3); Durum.hatirla(kimlik,"kaldirdin")
func ustunu_ara()->String:
	arandi=true; var y:=[]
	for g in gan:
		match g[0]:
			"para": Durum.para_ekle(g[1]); y.append(Veri.para(g[1]))
			"silah": Durum.silah_ekle(g[1]); y.append(Veri.silah[g[1]].ad)
			"mermi": Durum.mermi_ekle(g[1],g[2]); y.append("%d mermi"%g[2])
			"esya": Durum.esya_ekle(g[1]); y.append(Veri.esya[g[1]][0])
	return ", ".join(y) if y.size()>0 else "Bir şey yok"
func _physics_process(dt:float)->void:
	var u:=Kamera.uzaklik(global_position); uzak_a=u>48
	ap.active=not(u>95 and mod in["sabit","bekle"])
	if u<30 or konusuyor: temel(dt)
	elif tek>0: tek-=dt
	if olu: yercekimi(dt); velocity.x*=.9; velocity.z*=.9; if tek>99990: move_and_slide()
	if olu or arac!=null: if arac and mod=="takip" and hedef_k and hedef_k.arac!=arac and arac.hiz()<1.5 and arac.surucu()!=self: arac.indir(self)
	if olu or arac!=null: return
	if yarali: kaldir_t-=dt; if kaldir_t<=0: gorev_mi_oldur=true; can=0; olu=false; ol(null,Vector3.ZERO)
	if yarali: return
	poz.nisan_h=0; var v:=Vector3.ZERO
	match mod:
		"sabit": _yakin_bak(dt,u); return
		"bekle": _yakin_bak(dt,u)
		"git":
			v=_yuru(dt)
			if yol.size()==0:
				mod="bekle"
				if varinca.is_valid(): var c:=varinca; varinca=Callable(); c.call()
		"gez": v=_yuru(dt); if yol.size()==0: _sonraki_gez()
		"takip": v=_takip(dt)
		"kac": v=_yuru(dt); kork_t-=dt; if yol.size()==0: velocity=Vector3.ZERO
		"savas": v=_savas(dt)
		"devriye": v=_yuru(dt); if yol.size()==0 and devriye.size()>0: _yol(devriye.pick_random())
	if mod=="kac" and kork_t<=0: duygu=""; mod="gez"; hiz_k=1.25; _sonraki_gez()
	if mod in["devriye","bekle","gez"] and takim in[2,3]: _gozle(dt)
	if uzak_a and mod in["gez","git","kac"]: # ucuz hareket
		global_position+=v*dt; if v.length()>.1: yon_ver(atan2(v.x,v.z),dt)
		velocity=v; if u<95: hareket_klip(v,false)
		return
	velocity.x=lerpf(velocity.x,v.x,1-exp(-8*dt)); velocity.z=lerpf(velocity.z,v.z,1-exp(-8*dt)); yercekimi(dt)
	if mod!="savas" and v.length()>.2: yon_ver(atan2(v.x,v.z),dt,8)
	move_and_slide(); hareket_klip(velocity,mod=="savas" and poz.nisan_h>.5); if v.length()>.5 and u<18: _adim(dt,v.length())
	if global_position.y<-4: global_position=ev_p
func _yuru(dt:float)->Vector3:
	if yi>=yol.size(): yol=[]; return Vector3.ZERO
	var d:=yol[yi]-global_position; d.y=0
	if d.length()<(.45 if hiz_k<2 else .8): yi+=1; if yi>=yol.size(): yol=[]; return Vector3.ZERO
	takili+=dt
	if takili>1.4:
		if son_p.distance_to(global_position)<.25:
			var kp:=Dunya.ben.yakin_kapi(global_position,1.8)
			if kp and not kp.acik and not kp.kilit: kp.ac_kapa(global_position,1)
			elif mod=="takip" and Kamera.uzaklik(global_position)>14: global_position=yol[yi]
			else: global_position+=Vector3(randf_range(-.4,.4),.05,randf_range(-.4,.4))
			_yol(hedef_p)
		son_p=global_position; takili=0
	return d.normalized()*hiz_k*(float(poz.yur[1]) if hiz_k<1.6 and poz.yur.size()>1 else 1.0)
func _sonraki_gez()->void: _yol(Nufus.ben.kaldirim_noktasi(global_position)); hiz_k=randf_range(1.0,1.4)
func _takip(dt:float)->Vector3:
	if hedef_k==null or not is_instance_valid(hedef_k): mod="bekle"; return Vector3.ZERO
	var dus:=_en_yakin_dusman(38.0); if dus: saldir(dus); return Vector3.ZERO
	if hedef_k.arac and hedef_k.arac is Arac:
		var a:=hedef_k.arac as Arac; var k:=a.bos_koltuk()
		if k!="" and a.hiz()<3:
			var kp:=a.kapi_yeri(k); if global_position.distance_to(kp)<1.3: a.bindir(self,k); return Vector3.ZERO
			yol_t-=dt; if yol_t<=0: _yol(kp)
			hiz_k=3.6; if yol.size()==0: return (kp-global_position).normalized()*2
			return _yuru(dt)
	var u:=global_position.distance_to(hedef_k.global_position)
	if u>70 and Kamera.uzaklik(global_position)>30: var g:=NavigationServer3D.map_get_closest_point(get_world_3d().navigation_map,hedef_k.global_position-Kamera.ben.duz()*14); if g.distance_to(hedef_k.global_position)<25: global_position=g
	var no:=get_tree().get_nodes_in_group("ekip").find(self); if u<2.2+no*.8: yol=[]; poz.bak_nokta=hedef_k.bas() if u<5 else null; return Vector3.ZERO
	yol_t-=dt; if yol_t<=0 or yol.size()==0: _yol(hedef_k.global_position+Vector3(cos(no*2.1),0,sin(no*2.1))*1.6)
	hiz_k=1.5 if u<4.5 else (3.4 if u<9 else 5.2); return _yuru(dt)
func _en_yakin_dusman(m:float)->Karakter:
	bas_t-=get_physics_process_delta_time(); if bas_t>0: return null
	bas_t=.4; var en:Karakter=null
	for q in get_tree().get_nodes_in_group("karakter"):
		if q.olu or q.yarali or q==self: continue
		var dusman:bool=(takim==1 and q.takim==2 and q.mod=="savas") or (takim==2 and q.takim==1) or (takim==1 and q.takim==3 and q.mod=="savas" and mod=="savas")
		if dusman: var d:float=q.global_position.distance_to(global_position); if d<m and (d<6 or goruyor(q)): m=d; en=q
	return en
func goruyor(k:Karakter)->bool:
	for s in get_tree().get_nodes_in_group("sis"): if Geometry3D.get_closest_point_to_segment(s.global_position,global_position,k.global_position).distance_to(s.global_position)<3.2: return false
	var q:=PhysicsRayQueryParameters3D.create(bas(),k.bas()-Vector3(0,.15,0),1|4); q.exclude=[get_rid()]+([k.arac.get_rid()] if k.arac else []); return get_world_3d().direct_space_state.intersect_ray(q).is_empty()
func _gozle(_dt:float)->void:
	if takim==3: 
		if Nufus.ben.aranma>0 and global_position.distance_to(Oyuncu.ben.global_position)<55 and Engine.get_physics_frames()%20==get_index()%20 and goruyor(Oyuncu.ben): saldir(Oyuncu.ben)
		return
	if bolge_yc>900 and not gorev_mi: return
	var k:=_en_yakin_dusman(24.0 if Dunya.ben.gece_orani()<.5 else 17.0); if k==null: return
	var a:=ileri().dot((k.global_position-global_position).normalized()); if a>.2 or k.global_position.distance_to(global_position)<4 and k.comel==0: saldir(k); soyle_gunluk("gordum")
func _yakin_bak(dt:float,u:float)->void:
	if u>14 or konusmada: return
	var o:=Oyuncu.ben; var d:=o.global_position.distance_to(global_position); poz.bak_nokta=o.bas() if d<4.5 and takim!=2 and not konusuyor else (ilgi.bas() if ilgi and is_instance_valid(ilgi) else null)
	if mod=="bekle" and d<2.6 and takim!=2 and o.arac==null: var y:=o.global_position-global_position; if absf(wrapf(atan2(y.x,y.z)-yon,-PI,PI))>.9: yon_ver(atan2(y.x,y.z),dt,3)
func _savas(dt:float)->Vector3:
	if Diyalog.ben.aktif and takim>=2: return Vector3.ZERO
	if hedef_k==null or not is_instance_valid(hedef_k) or hedef_k.olu or hedef_k.yarali or (takim==3 and Nufus.ben.aranma==0):
		var y:=_en_yakin_dusman(45)
		if y: hedef_k=y
		elif hedef_k==null or not is_instance_valid(hedef_k) or hedef_k.olu or takim==3 or hedef_k.yarali:
			mod="takip" if takim==1 else ("gez" if takim==3 else "bekle"); if takim==1: hedef_k=Oyuncu.ben; silah_tak("")
			return Vector3.ZERO
	var hp:=hedef_k.global_position; var u:=global_position.distance_to(hp); gorus_t-=dt
	if gorus_t<=0: gorus_t=.25; gordu=goruyor(hedef_k); if gordu: son_gorulen=hp
	var yk=silah_id=="" or Veri.silah[silah_id].tur=="yakin"; var y2:=hp-global_position
	if gordu: yon_ver(atan2(y2.x,y2.z),dt,9); poz.bak_nokta=hedef_k.bas()
	if takim==3 and Nufus.ben.aranma<=2 and hedef_k==Oyuncu.ben and not Oyuncu.ben.nisanli and Oyuncu.ben.ates_t<=-2.0: # önce yakalamayı dene
		poz.nisan_h=1.0 if gordu and u<12 else 0.0
		if gordu and randf()<dt*.12: soyle_gunluk("gordum")
		if u<2.1: Nufus.ben.yakala(dt); return Vector3.ZERO
		yol_t-=dt; if yol_t<=0 or yol.size()==0: _yol(hp)
		hiz_k=4.7; return _yuru(dt)
	if yk:
		if u<1.5: 
			ates_t-=dt; if ates_t<=0 and tek<=0: ates_t=randf_range(.9,1.7); bir_kez("yumruk" if randf()<.7 else "tekme",2.0,.8); get_tree().create_timer(.28).timeout.connect(func(): if not olu and is_instance_valid(self): Silahli.yakin(self,1.7,(9.0 if silah_id=="" else 17.0)*float(Veri.kisi.get(kimlik,{}).get("sv",{}).get("guc",1.0))))
			return Vector3.ZERO
		yol_t-=dt; if yol_t<=0 or yol.size()==0: _yol(hp)
		hiz_k=4.4; return _yuru(dt)
	var v=Veri.silah[silah_id]; poz.nisan_h=1.0 if gordu or uyari>0 else 0.0; var yat:=Vector2(y2.x,y2.z).length(); poz.egim=clampf(atan2(hedef_k.bas().y-.3-(global_position.y+1.35),yat),-.9,.9)
	if dold_t>0: dold_t-=dt; poz.doldur=clampf(dold_t/v.doldur,.001,1); if dold_t<=0: poz.doldur=0; sarj=v.sarjor
	ates_t-=dt
	if gordu and dold_t<=0 and ates_t<=0 and poz.nisan>.8:
		if sarj<=0: dold_t=v.doldur; Ses.efekt("doldur",global_position,-4,"Silah"); siper_p=null
		else:
			sarj-=1; seri+=1; var zor:=float(Veri.kisi.get(kimlik,{}).get("sv",{}).get("nisan",2.6 if takim==2 else 2.4))*_dost_etki()*(1+hedef_k.velocity.length()*.16)*(1.35 if hedef_k.comel>0 else 1.0)+u*.02
			Silahli.ates_et(self,hedef_k.global_position+Vector3(0,(1.1 if hedef_k.comel==0 else .55)*hedef_k.olcek,0),zor); ates_t=60.0/v.rpm; if seri>=(randi_range(3,6) if v.oto else 1): seri=0; ates_t=randf_range(.7,1.7) if v.oto else randf_range(.55,1.3)
	if not gordu:
		yol_t-=dt; if yol_t<=0 or yol.size()==0: _yol(son_gorulen if gordu or randf()<.5 else hp)
		hiz_k=3.0; var vv:=_yuru(dt); if vv.length()>.1: yon_ver(atan2(vv.x,vv.z),dt)
		return vv
	strafe-=dt
	if strafe<=0:
		strafe=randf_range(1.2,3.0); var q:=randf(); comel=0; siper_p=null
		if q<.35: comel=1
		elif q<.75: siper_p=_siper_bul(hp)
		else: var yn:=y2.normalized().rotated(Vector3.UP,PI/2*(1 if randf()<.5 else -1)); siper_p=global_position+yn*3+y2.normalized()*(2 if u>14 else -1)
		if siper_p!=null: _yol(siper_p)
	if siper_p!=null and yol.size()>0: hiz_k=2.6; return _yuru(dt)
	return Vector3.ZERO
func _dost_etki()->float: # yanında yakın dostu olan iyi, arası bozuk olan kötü nişan alır; hasmına karşı bilenir
	if takim!=1: return 1.0
	var c:=1.0
	for e in Nufus.ben.ekip:
		if e!=self and is_instance_valid(e) and not e.olu and e.global_position.distance_to(global_position)<14: var p:=Durum.iliski(kimlik,e.kimlik); if p>=70: c-=.10
		elif e!=self and is_instance_valid(e) and Durum.iliski(kimlik,e.kimlik)<=-15: c+=.12
	if hedef_k and is_instance_valid(hedef_k) and Durum.iliski(kimlik,hedef_k.kimlik)<=-50: c-=.12
	return clampf(c,.65,1.4)
func _siper_bul(teh:Vector3)->Variant:
	var sp:=get_world_3d().direct_space_state
	for i in 8:
		var a:=randf()*TAU; var p:=NavigationServer3D.map_get_closest_point(get_world_3d().navigation_map,global_position+Vector3(cos(a),0,sin(a))*randf_range(3,9)); if absf(p.y-global_position.y)>1.2: continue
		var q:=PhysicsRayQueryParameters3D.create(p+Vector3(0,.6,0),teh+Vector3(0,1.2,0),1|4); if not sp.intersect_ray(q).is_empty(): return p
	return null
