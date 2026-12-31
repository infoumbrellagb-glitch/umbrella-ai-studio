class_name Diyalog extends Node
## Konuşma sahnesi: kamera, dönme, bakış, dudak, seçenek. Telefon görüşmelerini de yürütür.
static var ben:Diyalog
signal secildi(i:int); signal gec; var aktif:=false; var oncekiler:=[]; var hizli:=false # hizli: otomatik test
func _init()->void: ben=self
func _kisi(id:String)->Karakter: return Oyuncu.ben if id=="savas" else Nufus.ben.kisi(id)
func baslat(satir:Array,kisiler:Array,telefon:="")->void:
	if aktif: return
	aktif=true; var o:=Oyuncu.ben; o.girdi=Vector2.ZERO; o.ates=false; o.oto_kos=false; var K:=[]
	for id in kisiler:
		var k:=_kisi(id)
		if k and k!=o:
			K.append(k)
			if k is Npc: k.konusmada=true
	if telefon=="":
		o.kontrol=false; Hud.ben.sinema(true)
		if o.arac==null and K.size()>0 and o.otur_yer==null:
			var y:Vector3=K[0].global_position-o.global_position; o.yon=atan2(y.x,y.z); o.rotation.y=o.yon
			if y.length()<1.4: o.move_and_collide(-Vector3(y.x,0,y.z).normalized()*(1.4-y.length()))
	elif o.arac==null: o.eline_al("telefon"); _tel_poz(o)
	await _oynat(satir,K,telefon)
	for k in K:
		if not is_instance_valid(k): continue
		k.bakis(null); k.duygu=""
		if k is Npc: k.konusmada=false
		if k.sabit!="": k.oynat(k.sabit,.3)
		elif k.tek<=0 and not k.olu: k.oynat("dur",.3)
	if telefon=="": o.kontrol=true; Hud.ben.sinema(false); Kamera.ben.sinema_kapat()
	else: o.eline_al(""); o.poz.eller.clear(); Hud.ben.gorusme_bitti()
	Hud.ben.altyazi_sil(); aktif=false
func _tel_poz(o:Karakter)->void: 
	var f:=Vector3(.12,.94,-.2).normalized(); var kf:=o.sk.get_bone_global_rest(o.sk.find_bone("Kafa")).origin; var e=o.poz.el_yapi["R"]; var b:=o.poz.el_taban("R",f,Vector3(-.2,.1,1)); o.poz.eller["R"]=[Transform3D(b,kf+Vector3(-.115,.0,.035)*o.olcek-b*(e.f*.06)),Vector3(-1,-.8,.2)]
func _oynat(satir:Array,K:Array,tel:String)->void:
	for s in satir:
		if not is_inside_tree(): return
		if s.has("sec"):
			var l:=[]
			for q in s.sec: l.append(q.m)
			var i:=0
			if hizli: i=randi()%l.size()
			else: Hud.ben.secenek(l); i=await secildi
			var q=s.sec[i]; _etki(q.get("e",[]))
			if q.get("r","")!="": await _soyle("savas",q.r,"",K,tel)
			await _oynat(q.get("s",[]),K,tel)
		elif s.has("e"): _etki(s.e)
		else: await _soyle(s.k,s.r,s.get("d",""),K,tel)
func _soyle(kim:String,r:String,duygu:String,K:Array,tel:String)->void:
	var k:=_kisi(kim); var o:=Oyuncu.ben; var m:=Veri.metin(r); var u:=0.0; Hud.ben.altyazi(Veri.ad(kim),m,0,k)
	if tel!="" and kim!="savas":
		var s:=Ses.replik(r); if s: Ses.telefonda(s); u=s.get_length()
	elif k and is_instance_valid(k):
		k.duygu=duygu; u=k.konus(r); if k.arac==null and k.sabit=="" and tel=="": k.oynat({"kizgin":["tartis1","tartis2"].pick_random(),"mutlu":"konus2","uzgun":"uzgun"}.get(duygu,["konus1","konus2","konus3"].pick_random()),.35)
		if tel=="": _kamera(k,K)
		for x in K+[o]:
			if x==k: continue
			x.bakis(k.bas())
			if x.arac==null and x.sabit=="" and tel=="": x.oynat("dur",.4)
			if x is Npc and x.arac==null and x.sabit=="" and x.global_position.distance_to(k.global_position)>.6: var y:Vector3=k.global_position-x.global_position; x.create_tween().tween_method(func(a): x.yon=a; x.rotation.y=a,x.yon,x.yon+wrapf(atan2(y.x,y.z)-x.yon,-PI,PI),.4)
		var b:Karakter=o if k!=o else (K[0] if K.size()>0 else null); if b: k.bakis(b.bas())
	else:
		var s:=Ses.replik(r)
		if s: Ses.telefonda(s); u=s.get_length()
	if u<=0: u=1.0+m.length()*.055
	oncekiler.append([kim,m]); if oncekiler.size()>60: oncekiler.pop_front()
	if hizli: u=.05
	var t:=0.0; var atla:=[false]; var f:=func(): atla[0]=true
	gec.connect(f)
	while t<u+.18 and not atla[0]:
		await get_tree().process_frame; t+=get_process_delta_time()
		if k and is_instance_valid(k) and tel=="" and o.arac==null and k!=o: Kamera.ben.sin_hedef=Kamera.ben.sin_hedef
	gec.disconnect(f); if k and is_instance_valid(k): k.sus()
	Ses.telefon_sus()
var _ac:=0
func _kamera(k:Karakter,K:Array)->void:
	var kam:=Kamera.ben
	if k.arac: kam.sinema=false; return
	var b:Karakter=Oyuncu.ben if k!=Oyuncu.ben else (K[0] if K.size()>0 else null); var h:=k.global_position+Vector3(0,(1.56 if k.sabit.begins_with("otur")==false else 1.12)*k.olcek,0); var y:=k.ileri()
	if b and b!=k: y=(b.global_position-k.global_position); y.y=0; y=y.normalized() if y.length()>.1 else k.ileri()
	var sag:=y.cross(Vector3.UP); _ac+=1; var uz:=k.get_world_3d().direct_space_state; var en:Array=[]
	for i in 5: # engelsiz ilk açıyı seç, hepsi kapalıysa en uzağı
		var tr:=(_ac+i)%5; var p:Vector3; var f:=36.0; var ks:=-.10
		if tr==0 and b and b!=k and K.size()<=2: p=b.global_position+Vector3(0,1.70*b.olcek,0)+y*.55+sag*.46; f=36
		elif tr==1 or tr==0: p=h+y*1.15+sag*.45+Vector3(0,.04,0); f=34
		elif tr==2: p=h+y*1.3-sag*.55+Vector3(0,-.05,0); f=37; ks=.10
		elif tr==3: p=h+y*.95+sag*.95+Vector3(0,.02,0); f=38
		else: p=h+y*.9-sag*1.0+Vector3(0,.05,0); f=38; ks=.10
		var q:=PhysicsRayQueryParameters3D.create(h,p,1); var r:=uz.intersect_ray(q); var tam:=r.is_empty(); if r: p=r.position+(h-p).normalized()*.15
		for x in K+[Oyuncu.ben]: # kamera ile konuşan arasına giren varsa geç
			if x==k or not is_instance_valid(x) or (x==b and tr==0): continue
			var xp:Vector3=x.global_position; xp.y=0; if Geometry3D.get_closest_point_to_segment(xp,Vector3(h.x,0,h.z),Vector3(p.x,0,p.z)).distance_to(xp)<.34: tam=false
		var u:=p.distance_to(h); if en.is_empty() or tam or u>float(en[0]): en=[u,p,f,ks]
		if tam: break
	kam.sinema_ac(Transform3D(Basis(),en[1]).looking_at(h+sag*float(en[3]),Vector3.UP),float(en[2]),kam.sinema)
func _etki(e:Array)->void:
	for q in e:
		match q[0]:
			"sadakat": Durum.sadakat(q[1],int(q[2])); Durum.iliski_ekle("savas",q[1],int(q[2])); Durum.hatirla(q[1],"karar_iyi" if int(q[2])>0 else "karar_kotu"); Durum.bildir("%s bunu unutmayacak"%Veri.ad(q[1]))
			"itibar": Durum.itibar(int(q[1]))
			"karar": Durum.s.karar[q[1]]=q[2]
			"para": Durum.para_ekle(int(q[1]),"Para")
			"silah": Durum.silah_ekle(q[1]); Durum.bildir(Veri.silah[q[1]].ad+" aldın")
			"esya": Durum.esya_ekle(q[1],int(q[2]) if q.size()>2 else 1); Durum.bildir(Veri.esya[q[1]][0]+" aldın")
			"ekip": Nufus.ben.ekibe_al(q[1])
			"iliski":
				var y0:=Durum.iliski(q[1],q[2]); var y1:=Durum.iliski_ekle(q[1],q[2],int(q[3])); var bk:String=q[2] if q[1]=="savas" else (q[1] if q[2]=="savas" else "")
				if bk!="": 
					Durum.hatirla(bk,"karar_iyi" if y1>y0 else "karar_kotu")
					if Durum.iliski_adi(y0)!=Durum.iliski_adi(y1): Durum.bildir("%s ile ilişkin: %s"%[Veri.ad(bk),Durum.iliski_adi(y1)])
# ---------------------------------------------------------------- serbest konuşma
func serbest(k:Npc)->void:
	if aktif: return
	aktif=true; var o:=Oyuncu.ben; o.kontrol=false; o.girdi=Vector2.ZERO; Hud.ben.sinema(true); k.konusmada=true; var id:=k.kimlik; var ana:bool=Durum.s.sadakat.has(id); var r:=Sohbet.ruh(id); var y:=k.global_position-o.global_position; o.yon=atan2(y.x,y.z); o.rotation.y=o.yon
	if k.sabit=="" : k.yon=atan2(-y.x,-y.z); k.rotation.y=k.yon
	var ilk:=Sohbet.sec("savas","selam"); if ilk!="": await _soyle("savas",ilk,"",[k],"")
	var h:Array=Durum.s.hafiza.get(id,[]); var a:="selam"; var kus:bool=Durum.iliski("savas",id)<=-25 and Veri.gunluk.get(id,{}).has("dusmanca")
	if kus: a="dusmanca"; r="kizgin"
	elif "kaldirdin" in h and randf()<.5: a="hafiza_kaldir"
	elif "karar_kotu" in h and randf()<.3: a="hafiza_kotu"
	elif Dunya.ben.yagmur>.3 and randf()<.6: a="yagmur"
	elif Dunya.ben.gece_orani()>.7 and randf()<.5: a="gece"
	var s:=Sohbet.sec(id,a); if s=="": s=Sohbet.sec(id,"selam")
	if s!="": await _soyle(id,s,r,[k],"")
	Durum.s.dostluk[id]=int(Durum.s.dostluk.get(id,0))+1
	while aktif and is_instance_valid(k) and not k.olu:
		if kus and Gorev.ben.yan_gorev(id)=="": break # arası bozuk olanla sohbet yürümez
		var l:=["Nasılsın?","Ne var ne yok?"]; var ek:=[]
		if ana: ek=["Beni takip et","Burada bekle"] if Nufus.ben.ekip_uyesi(id) else ["Ekibe çağır"]
		if ana and Nufus.ben.ekip_uyesi(id): ek.append("Eve git")
		var dk:=Ekranlar.dukkan(id); if dk!="": ek.append(dk)
		var g:=Gorev.ben.yan_gorev(id); if g!="": ek.push_front("İş var mı?")
		l+=ek; l.append("Görüşürüz"); Hud.ben.secenek(l); var i:int=await secildi if not hizli else l.size()-1; var c:String=l[i]
		match c:
			"Nasılsın?": await _ikili(k,"hal",r)
			"Ne var ne yok?": await _ikili(k,"sohbet",r)
			"Ekibe çağır":
				var kv:=Nufus.ben.gecimsiz(id)
				if kv!="": Durum.bildir("%s, %s varken gelmez"%[Veri.ad(id),Veri.ad(kv)]); await _soyle(id,_v(id,"red"),"kizgin",[k],"")
				elif int(Durum.s.sadakat[id])<25: await _soyle(id,_v(id,"red"),"kizgin",[k],"")
				else: await _soyle(id,_v(id,"tamam"),"mutlu",[k],""); Nufus.ben.ekibe_al(id); break
			"Beni takip et": await _soyle("savas",_v("savas","takip"),"",[k],""); await _soyle(id,_v(id,"tamam"),"",[k],""); k.takip(o); break
			"Burada bekle": await _soyle("savas",_v("savas","bekle"),"",[k],""); await _soyle(id,_v(id,"tamam"),"",[k],""); k.bekle(); break
			"Eve git": await _soyle(id,_v(id,"veda"),"",[k],""); Nufus.ben.ekipten_cikar(id); break
			"İş var mı?": bitir(k); Gorev.ben.baslat(g); return
			"Görüşürüz":
				var vd:=_v(id,"veda"); if vd!="": await _soyle(id,vd,"",[k],"")
			_: bitir(k); Ekranlar.ben.dukkan_ac(id); return
		if c=="Görüşürüz": break
	bitir(k)
func _v(id:String,t:String)->String: return Sohbet.sec(id,t)
func _ikili(k:Npc,t:String,r:String)->void:
	var b:=_v("savas",t); if b!="": await _soyle("savas",b,"",[k],"")
	var s:=_v(k.kimlik,t); if s=="": s=_v(k.kimlik,"selam")
	if s!="": await _soyle(k.kimlik,s,r,[k],"")
func bitir(k:Npc)->void:
	if is_instance_valid(k):
		k.konusmada=false; k.bakis(null); k.duygu=""
		if k.sabit!="": k.oynat(k.sabit,.3)
	Oyuncu.ben.kontrol=true; Oyuncu.ben.bakis(null); Hud.ben.sinema(false); Kamera.ben.sinema_kapat(); Hud.ben.altyazi_sil(); aktif=false
