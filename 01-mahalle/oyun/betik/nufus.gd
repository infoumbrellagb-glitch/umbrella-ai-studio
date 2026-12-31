class_name Nufus extends Node3D
## Şehir yaşamı: siviller, trafik, park araçları, polis ve aranma seviyesi, mahalleli rutinleri
static var ben:Nufus
var aranma:=0; var ar_t:=0.0; var son_gor:=Vector3.ZERO; var siviller:Array[Npc]=[]; var trafik:Array=[]; var parklar:={}; var polisler:Array[Npc]=[]; var t:=0.0; var t2:=0.0; var isimli:={}; var kapali_isim:={}; var ekip:Array[Npc]=[]; var RX:Array; var RZ:Array; var polis_t:=0.0; var acik:=true; signal aranma_degisti(n:int)
const SV:=["sivil1","sivil2","sivil3","sivil4","kadin1","kadin2","kadin3"]
# saat aralığı, yer, klip/otur, eşya
var RUT:={
"mecit":[[6,24,"kahve_ocak","dur_bak",""],[0,6,"kahve_ic","otur",""]],"meryem":[[6,22,"ev_salon","dur_bak",""],[22,30,"ev_salon","otur_yer",""]],"elif":[[9,17,"meydan_park","telefon","telefon"],[17,33,"ev_ic","dur",""]],
"huseyin":[[7,23,"bakkal_tezgah","dur_bak",""]],"selo":[[9,21,"berber_tezgah","konus1",""]],"memo":[[10,24,"kebap_tezgah","dur_bak",""]],"nuri":[[8,20,"tamirci_ic","dur_bak",""]],"zeynep":[[8,20,"hastane_danisma","dur",""],[20,32,"hastane_ic","dur_bak",""]],"levent":[[8,24,"hastane_oda","dur_bak",""]],
"riza":[[8,22,"komiser_oda","dur",""]],"okan":[[7,24,"karakol_on","dur_bak",""]],"cemal":[[6,26,"meydan_park","sigara",""]],"sukru":[[9,19,"meydan","konus2",""]],"yusuf":[[10,20,"park","dur_bak",""]],"kararli":[[10,22,"saha","kos_yok",""]],"emre":[[0,24,"cezaevi_on","dur_bak",""]],"battal":[[0,24,"kogus","dur_bak",""]],"selin":[[10,20,"pazar","telefon","telefon"]],"avukat":[[9,19,"karakol_ic","telefon","telefon"]],"metin":[[18,30,"Depo 8_on","sigara",""]],
"cevdet":[[10,26,"rakip_-280_-140_1_salon","dur",""]],"dozer":[[10,26,"rakip_-280_-140_1_kapi","dur_bak",""]],"sami":[[9,24,"villa1_ic","dur",""]],
"tumer":[[9,22,"kahve_masa","dur_bak",""]],"nesih":[[8,20,"mezarlik_on","uzgun",""]],"bengu":[[10,19,"meydan_park","dur_bak",""]],"vedo":[[8,20,"tamirci_arac","dur_bak",""]],"bilo":[[6,16,"meydan","konus1",""]],"cabbar":[[16,24,"kahve_on","dur_bak",""]],"cemo":[[17,26,"kahve_ic","konus2",""]],"salih":[[6,20,"park","otur_yer",""]],"irfo":[[10,24,"saha_on","konus3",""]],"yildirim":[[9,19,"berber_on","dur_bak",""]],"necip":[[0,24,"cezaevi_giris","sigara",""]],"cengo":[[10,24,"park","konus1",""]],"burak":[[10,24,"park","dur_bak",""]],
"cio":[[9,13,"benzinlik","dur_bak",""]],"ozgur":[[10,16,"berber_on","telefon","telefon"]],"cihat":[[14,22,"saha_on","dur_bak",""]],"anafor":[[9,14,"kebap_on","dur_bak",""]],"berto":[[17,25,"pazar","sigara",""]],"garip":[[9,18,"hastane_on","dur",""]],"sero":[[18,28,"insaat","dur_bak",""]],"azad":[[9,24,"kahve_masa","sigara",""]],"gokhan":[[11,24,"galeri_on","telefon","telefon"]]}
func _init()->void: ben=self
func _ready()->void:
	RX=Dunya.ben.J.RX; RZ=Dunya.ben.J.RZ
	for i in Dunya.ben.J.park.size(): parklar[i]=null
static func gurultu(p:Vector3,r:float,kim:Karakter)->void:
	if ben==null: return
	for k in ben.get_tree().get_nodes_in_group("karakter"):
		if k is Npc and not k.olu and k!=kim:
			var u:float=k.global_position.distance_to(p); if u>r: continue
			if k.takim==0 and k.mod!="kac" and not k.gorev_mi: k.kac(kim)
			elif k.takim==2 and kim.takim==1 and k.mod!="savas" and u<r*.6 and k.gorev_mi: k.saldir(kim)
	if kim==Oyuncu.ben and r>30 and not Gorev.catisma(): suc(1 if taniklar(p)<3 else 2,p)
static func taniklar(p:Vector3)->int:
	var n:=0
	for k in ben.get_tree().get_nodes_in_group("karakter"): if k is Npc and not k.olu and k.takim in[0,3] and k.global_position.distance_to(p)<28: n+=1
	return n
static func suc(a:int,p:Vector3)->void:
	if ben==null or not ben.acik: return
	if taniklar(p)==0 and ben.aranma==0: return
	var y:=clampi(maxi(ben.aranma,a) if ben.aranma<a else ben.aranma+(1 if randf()<.35 else 0),0,5); ben.son_gor=p; ben.ar_t=22+y*7; if y!=ben.aranma: ben.aranma=y; ben.aranma_degisti.emit(y); if y>0: Ses.efekt2("telsiz",-10)
func aranma_sifirla()->void:
	aranma=0; aranma_degisti.emit(0)
	for q in polisler: if is_instance_valid(q) and not q.olu: q.mod="gez"; q.silah_tak("")
func kaldirim_noktasi(p:Vector3)->Vector3:
	var B:Array=Dunya.ben.J.yaya_bloklar; var en:=[]
	for b in B:
		var u:=Vector2(b[0]-p.x,b[1]-p.z).length()
		if u<150: en.append(b)
	if en.is_empty(): return p
	var c=en.pick_random(); var h:=63.5; var s:=randf_range(-h,h); return [Vector3(c[0]+s,.15,c[1]-h),Vector3(c[0]+s,.15,c[1]+h),Vector3(c[0]-h,.15,c[1]+s),Vector3(c[0]+h,.15,c[1]+s)].pick_random()
func npc(id:String,p:Vector3,y:=0.0,m:="")->Npc: var n:=Npc.new().kur(id,m); add_child(n); n.yerlestir(p,y); return n
func dusman(p:Vector3,tip:String,silah:String,can:=80.0)->Npc:
	var n:=npc(tip,p,randf()*TAU); n.takim=2; n.esas_silah=silah; n.gorev_mi=true; n.can=can; n.can_max=can; if silah!="": n.sarj=Veri.silah[silah].sarjor
	return n
func ekip_uyesi(id:String)->Npc:
	for e in ekip: if is_instance_valid(e) and e.kimlik==id: return e
	return null
func ekibe_al(id:String,p:=Vector3.INF)->Npc:
	var v:=ekip_uyesi(id); if v: v.takip(Oyuncu.ben); return v
	var n:Npc=isimli.get(id); if n and is_instance_valid(n) and not n.olu: isimli.erase(id)
	else: n=npc(id,p if p!=Vector3.INF else _arkada(18))
	var sv:Dictionary=Veri.kisi.get(id,{}).get("sv",{}); n.takim=1; n.can_max=float(sv.get("can",110)); n.can=n.can_max; n.esas_silah="" if silahsiz else str(sv.get("silah","tabanca_9mm")); n.add_to_group("ekip"); ekip.append(n); n.takip(Oyuncu.ben); if not id in Durum.s.ekip: Durum.s.ekip.append(id)
	return n
var silahsiz:=false
func gecimsiz(id:String)->String: # ekipte arası çok bozuk biri varsa onun kimliği
	for e in ekip: if is_instance_valid(e) and Durum.iliski(id,e.kimlik)<=-40: return e.kimlik
	return ""
func mapus(a:bool,dagit:=true)->void: # cezaevi: ekip dağılır, silahlar emanete, sokak hayatı durur
	if a==silahsiz: return
	silahsiz=a; Durum.s.mapus=a; aranma_sifirla()
	if dagit: for e in ekip.duplicate(): if is_instance_valid(e): ekipten_cikar(e.kimlik)
	var o:=Oyuncu.ben
	if a: o.silah_tak(""); o.poz.nisan_h=0
	Hud.ben.yenile()
func ekipten_cikar(id:String)->void:
	var n:=ekip_uyesi(id)
	if n and n.arac: n.arac.indir(n)
	if n: ekip.erase(n); n.remove_from_group("ekip"); n.takim=0; n.mod="gez"; n.silah_tak(""); n._sonraki_gez(); isimli[id]=n
	Durum.s.ekip.erase(id)
func _arkada(m:float)->Vector3: var o:=Oyuncu.ben.global_position; return NavigationServer3D.map_get_closest_point(get_world_3d().navigation_map,o-Kamera.ben.duz()*m)
func kisi(id:String)->Npc:
	var e:=ekip_uyesi(id)
	if e: return e
	var n=isimli.get(id); return n if n!=null and is_instance_valid(n) else null
func _process(d:float)->void:
	if Oyuncu.ben==null or not acik: return
	t-=d; t2-=d
	if aranma>0: _arama(d)
	if t<=0: t=.5; _park(); _isimliler(); _sivil(); _trafik_say()
	_trafik(d)
# ------------------------------------------------ park
func _park()->void:
	var o:=Oyuncu.ben.global_position; var P:Array=Dunya.ben.J.park; var n:=0
	for i in P.size():
		var p=P[i]; var u:=Vector2(p[0]-o.x,p[2]-o.z).length(); var a=parklar[i]
		if a is int: continue
		if u<minf(Ayar.gorus()*.75,120) and (a==null) and n<2:
			n+=1; var rs:=RandomNumberGenerator.new(); rs.seed=i*7919+13; var tp:String=p[4]; var ti:String={"polis":"polis","ambulans":"ambulans","luks":"sedan_e60","satilik":["sedan_e39","sedan_e60","sedan_e36","suv"][i%4],"hurda":"klasik"}.get(tp,["klasik","klasik","sedan_e36","alman_eski","sedan_e39","klasik","minibus","suv","kamyonet","alman_eski","panelvan","sedan_e60","motosiklet"][rs.randi()%13])
			var r:Color=Veri.renkler.values()[rs.randi()%10]; var c:=Arac.new().kur(ti,r,1+rs.randi()%5); c.position=Vector3(p[0],p[1]+.02,p[2]); c.rotation.y=p[3]; add_child(c); c.park(); parklar[i]=c; c.set_meta("park",i); c.kilitli=rs.randf()<.35 or tp=="satilik"; c.yakit=rs.randf_range(15,70); if tp=="hurda": c.can=30; c.kilitli=true
		elif a!=null and is_instance_valid(a) and a.freeze and u>Ayar.gorus()*.75+30 and a.sahip=="": a.queue_free(); parklar[i]=null
		elif a!=null and not is_instance_valid(a): parklar[i]=1
# ------------------------------------------------ mahalleli
func _isimliler()->void:
	var o:=Oyuncu.ben.global_position; var h:=Dunya.ben.saat
	for id in RUT:
		if kapali_isim.has(id) or (id=="azad" and not Durum.s.sadakat.has(id)): continue # Azad tahliye olana dek mahallede yok
		var r=null
		for q in RUT[id]: if (h>=q[0] and h<q[1]) or (h+24>=q[0] and h+24<q[1]): r=q
		var n=isimli.get(id); if n!=null and not is_instance_valid(n): isimli.erase(id); n=null
		if r==null: 
			if n and not n.gorev_mi and not n.konusmada and Kamera.uzaklik(n.global_position)>40: n.queue_free(); isimli.erase(id)
			continue
		var p:=Dunya.ben.nokta(r[2]); var u:=p.distance_to(o)
		if n==null and u<75 and u>3: n=npc(id,p,Dunya.ben.nokta_yon(r[2])); isimli[id]=n; n.set_meta("r",r[2]); if r[3] in["dur","dur_bak","konus1","konus2","telefon","sigara","otur_yer"]: n.klip_sabit(r[3],r[4])
		elif n and not n.gorev_mi and not n.konusmada and n.mod!="kac" and n.global_position.distance_to(o)>95: n.queue_free(); isimli.erase(id)
		elif n and n.get_meta("r","")!=r[2] and not n.gorev_mi and not n.konusmada: n.set_meta("r",r[2]); var kl=r; n.git(p,1.2,func(): n.klip_sabit(kl[3] if kl[3]!="kos_yok" else "dur",kl[4]))
# ------------------------------------------------ siviller
func _sivil()->void:
	var o:=Oyuncu.ben.global_position; siviller=siviller.filter(func(x): return is_instance_valid(x)); var h:=Dunya.ben.saat; var hd:=int([5,8,12,16][Ayar.seviye()]*(1.0 if h>8 and h<22 else (.5 if h>6 and h<24 else .2))*(.6 if Dunya.ben.yagmur>.3 else 1.0))
	for s in siviller:
		var u:=s.global_position.distance_to(o); if u>85 and not s.konusmada and not s.gorev_mi: s.queue_free()
	if siviller.size()<hd and Dunya.ben.J.oturma.size()>0:
		if randf()<.35: # oturan
			var b:=[]
			for q in Dunya.ben.J.oturma:
				var u:=Vector2(q[0]-o.x,q[2]-o.z).length()
				if u<55 and u>9 and not dolu(q): b.append(q)
			if b.size()>0: var q=b.pick_random(); var n:=npc(SV.pick_random() if q[4]!="kahve" else SV[randi()%4],Vector3(q[0],q[1],q[2]),q[3]); n.otur(q); if q[4].begins_with("kahve") and randf()<.5: n.eline_al("cay")
			if b.size()>0: siviller.append(get_child(get_child_count()-1)); return
		var p:=kaldirim_noktasi(o); var u2:=p.distance_to(o); if u2<75 and u2>(28 if _gorunur(p) else 12): var n:=npc(SV.pick_random(),p,randf()*TAU); n.mod="gez"; n._sonraki_gez(); siviller.append(n)
func dolu(q:Array)->bool:
	for k in get_tree().get_nodes_in_group("karakter"): if Vector2(k.global_position.x-q[0],k.global_position.z-q[2]).length()<.55: return true
	return false
func _gorunur(p:Vector3)->bool: return Kamera.ben.is_position_in_frustum(p+Vector3(0,1,0))
# ------------------------------------------------ trafik (şerit üzerinde kinematik)
func _trafik_say()->void:
	trafik=trafik.filter(func(x): return is_instance_valid(x.a)); var o:=Oyuncu.ben.global_position; var hd:=int([3,5,8,11][Ayar.seviye()]*(1.0 if Dunya.ben.saat>7 and Dunya.ben.saat<23 else .4))
	for x in trafik: if x.a.global_position.distance_to(o)>190: x.a.queue_free()
	if trafik.size()<hd:
		var i:=randi()%6; var j:=randi()%6; var dk:=randi()%4; var b:=[[1,0],[-1,0],[0,1],[0,-1]][dk] as Array; if not _kenar(i,j,i+b[0],j+b[1]): return
		var p:=_serit(i,j,b[0],b[1],randf_range(.2,.6)); var u:=p.distance_to(o); if u<70 or u>165: return
		for x in trafik: if x.a.global_position.distance_to(p)<14: return
		var tp:String=["klasik","taksi","sedan_e36","alman_eski","suv","minibus","sedan_e39","kamyonet","panelvan","taksi","klasik"].pick_random(); trafik_ekle(tp,i,j,b[0],b[1],p)
func trafik_ekle(tp:String,i:int,j:int,di:int,dj:int,p:Vector3,sur:="")->Dictionary:
	var a:=Arac.new().kur(tp); a.position=p; a.rotation.y=atan2(di,dj); add_child(a); a.kinematik_yap(); if Dunya.ben.gece_orani()>.4: a.far(true)
	var s:=npc(sur if sur!="" else SV[randi()%5],p); a.bindir(s,"surucu",false); a.kinematik_yap(); a.motor_ses.stop(); var x:={"a":a,"i":i+di,"j":j+dj,"di":di,"dj":dj,"yol":[_serit(i,j,di,dj,1.0)],"v":0.0,"dur":0.0,"hd":null,"vm":randf_range(8,12.5)}; trafik.append(x); return x
func _kenar(i:int,j:int,k:int,l:int)->bool: return k>=0 and l>=0 and k<6 and l<6
func _serit(i:int,j:int,di:int,dj:int,o:float)->Vector3: # sağ şerit
	var a:=Vector3(RX[i],.05,RZ[j]); var b:=Vector3(RX[i+di],.05,RZ[j+dj]); var d:=(b-a).normalized(); var sag:=Vector3(-d.z,0,d.x)*2.4; var L:=a.distance_to(b); return a+d*lerpf(6.5,L-6.5,o)+sag
func _trafik(d:float)->void:
	for x in trafik:
		if not is_instance_valid(x.a) or x.a.patlak or not x.a.kinematik: continue
		var a:Arac=x.a; var s:=a.surucu(); if s==null or s.olu: a.uyandir(); continue
		if x.yol.size()<2: _yol_uzat(x)
		var h:Vector3=x.yol[0]-a.global_position; h.y=0; var il:=a.global_basis.z; var eng:=_engel(a,il,x); var vm:float=x.vm
		if x.yol.size()>1: var n:Vector3=x.yol[1]-x.yol[0]; n.y=0; if absf(il.angle_to(n))>.4 and h.length()<14: vm=5.0
		if eng<16: vm=clampf((eng-5.0)*.9,0,vm)
		x.v=move_toward(x.v,vm,d*(9.0 if vm<x.v else 3.2)); if x.hd==null and vm<.2 and x.v<.3: x.dur+=d; if x.dur>5: a.korna(true); if x.dur>5.7: a.korna(false); x.dur=-randf_range(3,9)
		if h.length()<maxf(1.2,x.v*.12): x.yol.pop_front(); if x.yol.size()==0: continue
		var y:=atan2(h.x,h.z); var f:=wrapf(y-a.rotation.y,-PI,PI); a.rotation.y+=clampf(f,-1,1)*d*minf(x.v*.55,3.2); a.yon_g=clampf(f*2,-1,1); a.global_position+=Vector3(sin(a.rotation.y),0,cos(a.rotation.y))*x.v*d; a.global_position.y=lerpf(a.global_position.y,.03,.2); a.kin_hiz=x.v; a.fren=1.0 if vm<x.v-1 else 0.0; a.gaz=.4 if vm>x.v+.5 else .1
func _engel(a:Arac,il:Vector3,x:Dictionary)->float:
	var m:=99.0
	for q in get_tree().get_nodes_in_group("arac"):
		if q==a: continue
		var r:Vector3=q.global_position-a.global_position; var b:=r.dot(il); if b>0 and b<20 and absf(r.dot(il.cross(Vector3.UP)))<1.9: m=minf(m,b-q.v.L*.4)
	for k in get_tree().get_nodes_in_group("karakter"):
		if k.arac or k.olu or (x.hd!=null and k==Oyuncu.ben): continue
		var r:Vector3=k.global_position-a.global_position; var b:=r.dot(il); if b>0 and b<13 and absf(r.dot(il.cross(Vector3.UP)))<1.5 and absf(r.y)<2: m=minf(m,b)
	return m
func _yol_uzat(x:Dictionary)->void:
	var s:=[]
	for b in [[1,0],[-1,0],[0,1],[0,-1]]: if _kenar(x.i,x.j,x.i+b[0],x.j+b[1]) and not(b[0]==-x.di and b[1]==-x.dj): s.append(b)
	if s.is_empty(): s=[[-x.di,-x.dj]]
	var b=s.pick_random()
	if x.hd!=null:
		var en:=INF
		for q in s:
			var u:=Vector2(RX[x.i+q[0]]-x.hd.x,RZ[x.j+q[1]]-x.hd.z).length()
			if u<en: en=u; b=q
	var p0:Vector3=x.yol[-1] if x.yol.size()>0 else x.a.global_position; var p2:=_serit(x.i,x.j,b[0],b[1],0.0); var d0:=Vector3(x.di,0,x.dj); var d2:=Vector3(b[0],0,b[1])
	if absf(d0.dot(d2))<.5:
		var or_:=p0+d0*absf((p2-p0).dot(d0))
		for i in range(1,6):
			var tt:=i/6.0; x.yol.append(p0.lerp(or_,tt).lerp(or_.lerp(p2,tt),tt))
	x.yol.append(p2); x.yol.append(_serit(x.i,x.j,b[0],b[1],1.0)); x.i+=b[0]; x.j+=b[1]; x.di=b[0]; x.dj=b[1]
func trafikten_al(a:Arac)->void:
	for x in trafik:
		if x.a==a: trafik.erase(x); break
	a.uyandir()
# ------------------------------------------------ polis
var yaka_t:=0.0
func yakala(d:float)->void:
	var o:=Oyuncu.ben; if o.olu or o.arac or Gorev.ben.dur: return
	yaka_t+=d; if yaka_t>1.6: yaka_t=0.0; Oyun.ben.tutuklandi()
func _arama(d:float)->void:
	if Diyalog.ben.aktif: return
	yaka_t=maxf(0,yaka_t-d*.3)
	var o:=Oyuncu.ben; polisler=polisler.filter(func(x): return is_instance_valid(x)); var gor:=false
	for q in polisler: if not q.olu and q.global_position.distance_to(o.global_position)<45 and q.mod=="savas" and q.gordu: gor=true
	if gor: ar_t=maxf(ar_t,14.0+aranma*5); son_gor=o.global_position
	else: ar_t-=d
	if ar_t<=0: aranma_sifirla(); Durum.bildir("Polis izini kaybetti."); return
	polis_t-=d; var canli:=polisler.filter(func(x): return not x.olu).size()
	if polis_t<=0 and canli<aranma*2:
		polis_t=9.0; var en:=[]
		for i in 6:
			for j in 6:
				var u:=Vector2(RX[i]-o.global_position.x,RZ[j]-o.global_position.z).length()
				if u>60: en.append([u,i,j])
		en.sort(); var c=en[0]
		for b in [[1,0],[-1,0],[0,1],[0,-1]]:
			if not _kenar(c[1],c[2],c[1]+b[0],c[2]+b[1]): continue
			var x:=trafik_ekle("polis",c[1],c[2],b[0],b[1],_serit(c[1],c[2],b[0],b[1],.0),"okan" if randf()<.5 else "polis2"); x.vm=17.0; x.hd=son_gor; x.a.siren_yak(true); x.a.sahip="polis"; x.a.set_meta("cikacak",2); break
	for x in trafik:
		if is_instance_valid(x.a) and x.a.tip=="polis" and x.a.sahip=="polis":
			x.hd=son_gor; var u:float=x.a.global_position.distance_to(son_gor)
			if (u<34 or x.v<.2 and u<90) and x.a.has_meta("cikacak"):
				x.a.remove_meta("cikacak"); x.vm=0.0; var s:Karakter=x.a.surucu()
				for i in 2: var n:=(s as Npc) if i==0 and s else npc("polis2",x.a.kapi_yeri("yolcu")); if n.arac: n.arac.indir(n)
				for n in get_children().slice(-6): if n is Npc and n.kimlik in["okan","polis2"] and not n in polisler and n.arac==null and n.global_position.distance_to(x.a.global_position)<8: n.takim=3; n.esas_silah="tabanca_9mm" if aranma<4 else "tufek_556"; polisler.append(n); n.saldir(o)
				x.a.uyandir(); x.a.motor_ses.stop()
func temizle()->void:
	for x in trafik: if is_instance_valid(x.a): x.a.queue_free()
	trafik.clear()
func korna(p:Vector3)->void: # korna: yaya kenara çekilir, ekip dönüp bakar
	for k in get_tree().get_nodes_in_group("karakter"):
		if k is Npc and k.takim==0 and k.mod=="gez" and k.global_position.distance_to(p)<9:
			k.hiz_k=3.2
