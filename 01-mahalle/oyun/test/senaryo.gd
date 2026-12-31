extends Node
# oyna.gd tarafından sahneye eklenir; oyun sınıflarına buradan erişilir
var d:SceneTree
var _g:=""
func isinla(n:String)->void: Gorev.ben._isinla(Dunya.ben.nokta(n))
func saat(x:float)->void:
	Dunya.ben.saat=x
	Dunya.ben.guncelle_gok()
func yeni()->void: Durum.sifirla() if Durum.has_method("sifirla") else Durum.yeni()
func gorevler()->Array: return Veri.gorev_sira+Veri.yan_sira
## Hızlı görev denemesi: ışınlanarak her adımı tetikler (sürüş/nişan becerisi sınanmaz)
func gorev(q:String)->bool:
	var G:=Gorev.ben
	Diyalog.ben.hizli=true
	Engine.time_scale=3.0
	Durum.serbest=true
	while Diyalog.ben.aktif or Telefon.ben.mesgul: await d.process_frame
	G.id=""
	G.baslat(q)
	var son:=-9
	var t0:=Time.get_ticks_msec()
	var isl:=0.0
	while G.id==q:
		await d.process_frame
		if G.id!=q: break
		if G.dur:
			print("BASARISIZ ",q," adim ",G.i)
			G.vazgec()
			return false
		if G.i!=son:
			son=G.i
			t0=Time.get_ticks_msec()
			isl=0.0
		if Time.get_ticks_msec()-t0>25000:
			print("TAKILDI ",q," adim ",G.i," ",G.a.t," ",G.a.get("yer","")," isaret=",G.isaret," o=",Oyuncu.ben.global_position," bekliyor=",G.bekliyor)
			G.vazgec()
			return false
		Oyuncu.ben.can=100
		isl-=get_process_delta_time()
		if isl>0 or G.bekliyor or G.i<0 or G.i>=G.g.adim.size(): continue
		isl=1.2
		var o:=Oyuncu.ben
		var a:Dictionary=G.a
		match a.t:
			"git":
				if G.isaret!=null:
					if a.get("arac",0):
						if o.arac==null: _bin(G.isaret)
						else: o.arac.global_position=G.isaret+Vector3(0,.3,0)
					else: G._isinla(G.isaret)
			"bin": _bin(o.global_position+Vector3(3,0,0))
			"konus":
				var n:=Nufus.ben.kisi(a.kim[0])
				if a.kim[0]=="savas" and a.kim.size()>1: n=Nufus.ben.kisi(a.kim[1])
				if n==null: print("KISI YOK ",q," ",G.i," ",a.kim)
				else:
					if o.arac or o.global_position.distance_to(n.global_position)>3: G._isinla(n.global_position+Vector3(1.2,0,0))
					elif not a.get("yakin",0): G.konus_hedefi(n)
			"dusman","dovus":
				if G.isaret!=null and o.global_position.distance_to(G.isaret)>30: G._isinla(G.isaret+Vector3(4,0,4))
				for e in G.dusmanlar: if is_instance_valid(e) and not e.olu:
					e.hasar(60,o)
			"topla":
				for n in d.get_nodes_in_group("etkilesim"): if n.has_meta("gorev"): G.ozel(n)
			"takip":
				if not G.takip_a.is_empty() and is_instance_valid(G.takip_a.a):
					G._isinla(G.takip_a.a.global_position+Vector3(5,0,0))
					G.sayac+=4
			"kac": Nufus.ben.aranma_sifirla()
	print("GECTI ",q)
	return true
func _bin(p:Vector3)->void:
	var c:=Arac.new().kur("sedan_e39")
	Nufus.ben.add_child(c)
	c.global_position=p+Vector3(0,.3,0)
	c.bindir(Oyuncu.ben,"surucu",false)
