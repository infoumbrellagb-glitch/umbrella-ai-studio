extends SceneTree
# İlişki sistemi, kayıt dönüşümü, yürüyüş ve ses benzersizliği: -s test/iliski.gd
var kotu:=0
var son:=[]
func de(ad:String,ok:bool,ek:="")->void:
	print(("GECTI  " if ok else "KALDI  ")+ad+("  "+ek if ek!="" else ""))
	if not ok: kotu+=1
func _initialize()->void: _g.call_deferred()
func _g()->void:
	var D=root.get_node("Durum"); var V=root.get_node("Veri"); D.sifirla()
	de("Zahit, Savaş'ın düşmanı",D.iliski("savas","zahit")<=-75,str(D.iliski("savas","zahit")))
	de("Zahit, Azad'ın düşmanı",D.iliski("azad","zahit")<=-50,str(D.iliski("azad","zahit")))
	de("Azad, Savaş'ın dostu",D.iliski("savas","azad")>=40,str(D.iliski("savas","azad")))
	de("Ozi - Cengo düşman",D.iliski("ozi","cengo")<=-50,str(D.iliski("ozi","cengo")))
	de("Ozi - Burak düşman",D.iliski("ozi","burak")<=-50,str(D.iliski("ozi","burak")))
	de("Ozi - Nesih can düşmanı",D.iliski("ozi","nesih")<=-75,str(D.iliski("ozi","nesih")))
	de("Gökhan başta düşman değil",D.iliski("savas","gokhan")>0,str(D.iliski("savas","gokhan")))
	for a in V.kisi: for b in V.kisi[a].iliski: if D.iliski(a,b)!=D.iliski(b,a): de("iki yönlü "+a+"-"+b,false)
	D.iliski_ekle("savas","gokhan",-140); de("İhanetten sonra Gökhan düşman",D.dusman_mi("gokhan"),str(D.iliski("savas","gokhan")))
	de("Sınır -100..100",D.iliski_ekle("savas","cio",500)==100 and D.iliski_ekle("savas","cio",-500)==-100)
	# eski kayıt
	var e:={"surum":1,"sadakat":{"tayfun":71,"kerem":44},"dostluk":{"dursun":9},"hafiza":{"poyraz":["kaldirdin"]},"kiyafet":"baran_2","kiyafetler":["baran","baran_2"],"ekip":["tayfun"],"biten":["g101","g102"],"para":4321,"gorev":"g103","adim":4,"arama":[["tayfun","Giden","09.00"]]}
	D._donustur(e); de("Eski kayıt: sadakat taşındı",e.sadakat.cio==71 and e.sadakat.anafor==44 and e.sadakat.has("ozgur"))
	de("Eski kayıt: para ve görevler korundu",e.para==4321 and e.biten.size()==2); de("Eski kayıt: kıyafet, ekip, hafıza",e.kiyafet=="savas_2" and e.ekip==["cio"] and e.hafiza.has("garip") and e.arama[0][0]=="cio",str(e.kiyafet))
	# benzersizlik
	var y:={}; var s:={}; var bo:={}
	for k in V.kisi: y[str(V.kisi[k].yur)]=k; s[str(V.kisi[k].ses)]=k
	de("Her kişinin yürüyüşü ayrı",y.size()==V.kisi.size(),"%d/%d"%[y.size(),V.kisi.size()]); de("Her kişinin sesi ayrı",s.size()==V.kisi.size(),"%d/%d"%[s.size(),V.kisi.size()])
	var tb:={}; for k in V.kisi: tb[V.kisi[k].ses[0]]=1
	de("Temel ses sayısı 3'ten fazla",tb.size()>3,str(tb.keys()))
	# yürüyüş gerçekten iskelete yansıyor mu: aynı klip anında gövde eğimi / omuz / kol ölçümü
	var P:=[]; var ids:=["savas","cio","cihat","ozi","mecit","tumer","zahit","garip"]
	for k in ids:
		var c=load("res://betik/karakter.gd").new(); root.add_child(c); c.set_physics_process(false); c.kimlik=k; c.model_kur(k); c.ap.play(V.kisi[k].yur[0]); c.poz.yg=1.0; c.poz.yg_h=1.0; var v:=[]
		var ol:=func(): # düzenlenmiş poz yalnız bu sinyal anında okunabilir
			var g:Transform3D=c.sk.get_bone_global_pose(c.sk.find_bone("UstGogus")); var r:Vector3=g.basis.get_euler(); var kf:Vector3=c.sk.get_bone_global_pose(c.sk.find_bone("Kafa")).origin; var ka:Vector3=c.sk.get_bone_global_pose(c.sk.find_bone("Kalca")).origin; var el:Vector3=c.sk.get_bone_global_pose(c.sk.find_bone("ElL")).origin; son=[r.x,r.y,r.z,(kf-ka).z,el.x,el.z]
		c.poz.modification_processed.connect(ol)
		for q in 8:
			c.ap.seek(q*.14,true); await process_frame; await process_frame; v+=son
		P.append(v); c.queue_free()
	var en:=99.0; var kim:=""
	for a in P.size(): for b in range(a+1,P.size()):
		var u:=0.0; for q in P[a].size(): u+=pow(P[a][q]-P[b][q],2)
		u=sqrt(u/P[a].size()); if u<en: en=u; kim=ids[a]+"-"+ids[b]
	de("Yürüyüş pozları ölçülebilir farklı",en>.01,"en yakın çift %s: %.3f"%[kim,en])
	print("ILISKI TESTI kalan hata=%d"%kotu); quit()
