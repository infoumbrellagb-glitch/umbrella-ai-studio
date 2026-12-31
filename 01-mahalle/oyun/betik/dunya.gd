class_name Dunya extends Node3D
## Açık dünya: parça yükleme, kapılar, eşyalar, ışıklar, gökyüzü, hava, saat
const HARITA:Texture2D=preload("res://varliklar/dunya/harita.png")
static var ben:Dunya
var J:Dictionary; var mal:Dictionary={}; var parcalar:Dictionary={}; var istek:Dictionary={}; var odak:Node3D; var odak_konum:=Vector3.ZERO
var gunes:DirectionalLight3D; var env:Environment; var gok:ShaderMaterial; var ortam:WorldEnvironment
var saat:=8.0; var gun:=1; var hiz:=1.0/60.0 # 1 sn = 1 oyun dk
var yagmur:=0.0; var yagmur_hedef:=0.0; var sis:=0.0; var sis_hedef:=0.0; var islak:=0.0; var hava:="acik"; var hava_sayac:=240.0
var lamba_havuz:Array[OmniLight3D]=[]; var kapilar:Array[Kapi]=[]; var yagmur_p:CPUParticles3D; var su:MeshInstance3D; var isik_sayac:=0.0; var gok_sayac:=0.0; var esya_parca:Dictionary={}; var simsek:=0.0; var ic_mekan:Dictionary={}
var _esyalar:Dictionary={}
const DOKU:="res://varliklar/dunya/doku/"
func _init()->void: ben=self
func _ready()->void:
	J=JSON.parse_string(FileAccess.get_file_as_string("res://varliklar/dunya/dunya.json"))
	_malzeme(); _gok(); _kapi_kur(); _isik_kur(); _su(); _yagmur()
	for e in J.esyalar:
		var k:=_pk(Vector3(e[1],0,e[3])); if not esya_parca.has(k): esya_parca[k]=[]
	for e in J.esyalar: esya_parca[_pk(Vector3(e[1],0,e[3]))].append(e)
	guncelle_gok()
func nokta(ad:String)->Vector3:
	var p=J.noktalar.get(ad)
	if p==null:
		push_error("nokta yok: "+ad); return Vector3.ZERO
	return Vector3(p[0],p[1],p[2])
func nokta_yon(ad:String)->float: return J.noktalar[ad][3] if J.noktalar.has(ad) else 0.0
func _pk(p:Vector3)->Vector2i: return Vector2i(floori((p.x+35.0)/70.0),floori((p.z+35.0)/70.0))
static func doku_yukle(n:String)->Texture2D: return load(DOKU+n)
func _malzeme()->void:
	var yz:=preload("res://golge/yuzey.gdshader")
	for a in [["tugla",1.0,0.0,0],["siva",1.0,0.0,0],["badana",1.0,0.0,0],["beton",1.0,0.0,0],["asfalt",1.0,0.0,1],["kilittas",1.0,0.0,1],["kaldirim",1.0,0.0,1],["toprak",1.0,0.0,1],["cimen",1.0,0.0,0],["sac",.75,.5,0],["demir",.8,.3,0],["kiremit",1.0,0.0,0],["karo",.7,0.0,0],["parke",1.0,0.0,0],["deri",1.0,0.0,0],["mozaik",.7,0.0,0]]:
		var m:=ShaderMaterial.new(); m.shader=yz; m.set_shader_parameter("doku",doku_yukle(a[0]+".jpg")); m.set_shader_parameter("normal_d",doku_yukle(a[0]+"_n.jpg")); m.set_shader_parameter("orm",doku_yukle(a[0]+"_r.jpg")); m.set_shader_parameter("kaba",a[1]); m.set_shader_parameter("metal",a[2]); m.set_shader_parameter("yatay_islak",float(a[3])); mal[a[0]]=m
	var dz:=preload("res://golge/duz.gdshader")
	for a in [["duz",.6,0.0,0.0],["plastik",.42,0.0,0.0],["cizgi",.75,0.0,0.0],["isik",.4,0.0,2.2]]:
		var m:=ShaderMaterial.new(); m.shader=dz; m.set_shader_parameter("kaba",a[1]); m.set_shader_parameter("metal",a[2]); m.set_shader_parameter("isima",a[3]); mal[a[0]]=m
	var c:=ShaderMaterial.new(); c.shader=preload("res://golge/cam.gdshader"); mal["cam"]=c
	for a in [["yaprak","yaprak.png",1.0],["grafiti","grafiti.png",0.0]]:
		var m:=ShaderMaterial.new(); m.shader=preload("res://golge/yaprak.gdshader"); m.set_shader_parameter("doku",doku_yukle(a[1])); m.set_shader_parameter("salla",a[2]); mal[a[0]]=m
	for k in mal: (mal[k] as ShaderMaterial).set_shader_parameter("lamba",doku_yukle("lamba.png"))
	var t:=StandardMaterial3D.new(); t.albedo_texture=doku_yukle("tabela.jpg"); t.emission_enabled=true; t.emission_texture=t.albedo_texture; t.emission_energy_multiplier=.0; t.roughness=.5; mal["tabela"]=t
func _gok()->void:
	ortam=WorldEnvironment.new(); env=Environment.new(); env.background_mode=Environment.BG_SKY; env.sky=Sky.new(); env.sky.radiance_size=Sky.RADIANCE_SIZE_128; env.sky.process_mode=Sky.PROCESS_MODE_INCREMENTAL; gok=ShaderMaterial.new(); gok.shader=preload("res://golge/gok.gdshader"); env.sky.sky_material=gok
	env.ambient_light_source=Environment.AMBIENT_SOURCE_SKY; env.tonemap_mode=Environment.TONE_MAPPER_AGX; env.tonemap_white=6.0; env.fog_enabled=true; env.fog_mode=Environment.FOG_MODE_EXPONENTIAL; env.fog_sky_affect=0.15; env.adjustment_enabled=true; env.adjustment_contrast=1.12; env.adjustment_saturation=1.08
	env.glow_enabled=true; env.glow_intensity=.55; env.glow_bloom=.02; env.glow_hdr_threshold=1.1; ortam.environment=env; add_child(ortam)
	gunes=DirectionalLight3D.new(); gunes.shadow_enabled=true; gunes.directional_shadow_mode=DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS; gunes.directional_shadow_max_distance=70.0; gunes.directional_shadow_split_1=.2; gunes.shadow_bias=.04; gunes.shadow_normal_bias=1.2; gunes.directional_shadow_fade_start=.85; add_child(gunes)
static func ka(x:float,anahtar:Array)->Variant:
	for i in anahtar.size()-1:
		if x<=anahtar[i+1][0]: return lerp(anahtar[i][1],anahtar[i+1][1],clampf((x-anahtar[i][0])/(anahtar[i+1][0]-anahtar[i][0]),0,1))
	return anahtar[-1][1]
func gece_orani()->float: return ka(saat,[[0,1.0],[5.2,1.0],[6.8,0.0],[18.0,0.0],[19.6,1.0],[24,1.0]])
func guncelle_gok()->void:
	var g:=gece_orani(); var kap:=maxf(yagmur,sis*.7)
	var ust:Color=ka(saat,[[0,Color(.012,.018,.045)],[5,Color(.02,.03,.07)],[6.4,Color(.22,.3,.5)],[8,Color(.16,.36,.7)],[13,Color(.11,.3,.68)],[17,Color(.17,.33,.62)],[18.8,Color(.2,.2,.4)],[20,Color(.02,.026,.06)],[24,Color(.012,.018,.045)]])
	var ufk:Color=ka(saat,[[0,Color(.04,.045,.075)],[5,Color(.07,.07,.11)],[6.4,Color(.85,.55,.38)],[8,Color(.8,.76,.68)],[13,Color(.7,.79,.88)],[17,Color(.88,.74,.55)],[18.8,Color(.85,.4,.24)],[20,Color(.09,.07,.1)],[24,Color(.04,.045,.075)]])
	var gri:=Color(.42,.45,.48).lerp(Color(.03,.034,.045),g); ust=ust.lerp(gri*.85,kap*.9); ufk=ufk.lerp(gri,kap*.9)
	gok.set_shader_parameter("ust",ust); gok.set_shader_parameter("ufuk",ufk); gok.set_shader_parameter("bulut",clampf(.3+kap*.7,0,1)); gok.set_shader_parameter("gece_o",g); gok.set_shader_parameter("kayma",fmod(saat*.35,100.0))
	var a:float=(saat-6.0)/12.8*PI; var yon:Vector3
	if saat>6.0 and saat<18.8: yon=Vector3(-cos(a)*.85,maxf(sin(a),.09),.42).normalized()
	else: yon=Vector3(-.35,.75,-.4).normalized()
	gunes.look_at_from_position(yon*10,Vector3.ZERO); var gr:Color=ka(saat,[[0,Color(.45,.55,.85)],[5.9,Color(.45,.55,.85)],[6.3,Color(1,.6,.35)],[8,Color(1,.86,.68)],[12,Color(1,.96,.88)],[16.5,Color(1,.86,.66)],[18.6,Color(1,.48,.22)],[19.1,Color(.45,.55,.85)],[24,Color(.45,.55,.85)]])
	gunes.light_color=gr; gunes.light_energy=ka(saat,[[0,.3],[5.6,.3],[6.1,.25],[7.5,1.5],[12,2.1],[17,1.6],[18.5,.4],[19.2,.3],[24,.3]])*(1.0-kap*.8)
	gok.set_shader_parameter("gunrenk",gr*(1.0-kap*.85)*(1.0-g*.75)); gok.set_shader_parameter("gunyon",yon)
	var icm:=iceride(odak_konum); env.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR if g>.55 or icm else Environment.AMBIENT_SOURCE_SKY; env.ambient_light_color=Color(.62,.56,.5) if icm else Color(.3,.36,.55); env.ambient_light_energy=(.8 if icm else .95) if g>.55 or icm else 1.0; env.background_energy_multiplier=1.0; env.fog_light_color=ufk.lerp(ust,.35); env.fog_density=.0012+yagmur*.004+sis*.03; env.fog_light_energy=1.0; env.tonemap_exposure=lerpf(1.05,1.5,g)
	RenderingServer.global_shader_parameter_set("gece",g); (mal["tabela"] as StandardMaterial3D).emission_energy_multiplier=g*.85
func hava_ayarla(h:String,aninda:=false)->void:
	hava=h; yagmur_hedef={"acik":0.0,"bulutlu":.0,"yagmur":.7,"firtina":1.0,"sis":0.0}.get(h,0.0); sis_hedef={"sis":1.0,"bulutlu":.35,"firtina":.2}.get(h,0.0); hava_sayac=randf_range(300,600)
	if aninda: yagmur=yagmur_hedef; sis=sis_hedef; islak=1.0 if yagmur>.3 else 0.0; guncelle_gok()
func _process(d:float)->void:
	saat+=d*hiz; if saat>=24.0: saat-=24.0; gun+=1
	if odak and is_instance_valid(odak): odak_konum=odak.global_position
	yagmur=move_toward(yagmur,yagmur_hedef,d*.05); sis=move_toward(sis,sis_hedef,d*.04); islak=move_toward(islak,1.0 if yagmur>.25 else 0.0,d*(.05 if yagmur>.25 else .012)); RenderingServer.global_shader_parameter_set("islak",islak)
	hava_sayac-=d
	if hava_sayac<0: hava_ayarla(["acik","acik","acik","bulutlu","yagmur","sis","firtina"][randi()%7])
	gok_sayac-=d; if gok_sayac<0: gok_sayac=2.0; guncelle_gok()
	if simsek>0: simsek-=d*3; env.background_energy_multiplier=1.0+maxf(simsek,0)*3
	elif hava=="firtina" and yagmur>.8 and randf()<d*.06: simsek=1.0; Ses.efekt2("gok_gurultusu",-4); 
	yagmur_p.emitting=yagmur>.08 and not iceride(odak_konum); yagmur_p.global_position=odak_konum+Vector3(0,9,0); yagmur_p.visible=yagmur_p.emitting
	isik_sayac-=d; if isik_sayac<0: isik_sayac=.35; _isik_dagit(); _parca_guncelle()
func iceride(p:Vector3)->bool:
	for i in J.icler: if p.x>i[1] and p.x<i[4] and p.z>i[3] and p.z<i[6] and p.y<i[5] and p.y>i[2]-.5: return true
	return false
func bolge_adi(p:Vector3)->String:
	for b in J.bolge: if p.x>b[1] and p.x<b[3] and p.z>b[2] and p.z<b[4]: return b[0]
	return "Adana"
# ---------------------------------------------------------------- parça akışı
func yaricap()->float: return Ayar.gorus()
func _parca_guncelle(bekle:=false)->void:
	var rm:=yaricap(); var c:=_pk(odak_konum); var n:=int(ceil(rm/70.0)); var ist:Array=[]
	for i in range(-n,n+1):
		for j in range(-n,n+1):
			var k:=c+Vector2i(i,j); var ad=J.parcalar.get("%d,%d"%[k.x,k.y]); if ad==null: continue
			var u:=Vector2(maxf(absf(k.x*70.0-odak_konum.x)-35,0),maxf(absf(k.y*70.0-odak_konum.z)-35,0)).length()
			if u<rm: ist.append([u,k,ad])
	ist.sort_custom(func(a,b): return a[0]<b[0]); var tut:={}
	for q in ist:
		tut[q[1]]=1
		if parcalar.has(q[1]): continue
		var yol:="res://varliklar/dunya/parca/%s.glb"%q[2]
		if bekle: _ekle(q[1],load(yol))
		elif not istek.has(q[1]):
			if istek.size()<3: ResourceLoader.load_threaded_request(yol); istek[q[1]]=yol
	for k in istek.keys():
		var s:=ResourceLoader.load_threaded_get_status(istek[k])
		if s==ResourceLoader.THREAD_LOAD_LOADED: var r:=ResourceLoader.load_threaded_get(istek[k]); istek.erase(k); _ekle(k,r); break
		elif s!=ResourceLoader.THREAD_LOAD_IN_PROGRESS: istek.erase(k)
	for k in parcalar.keys():
		if not tut.has(k) and Vector2(k.x*70.0-odak_konum.x,k.y*70.0-odak_konum.z).length()>rm+90: parcalar[k].queue_free(); parcalar.erase(k)
func hazirla(p:Vector3)->void: odak_konum=p; _parca_guncelle(true); _isik_dagit()
func _ekle(k:Vector2i,sahne:PackedScene)->void:
	if parcalar.has(k): return
	var n:=sahne.instantiate() as Node3D; n.position=Vector3(k.x*70.0,0,k.y*70.0); parcalar[k]=n
	for m in n.find_children("*","MeshInstance3D",true,false):
		var mi:=m as MeshInstance3D
		for i in mi.mesh.get_surface_count():
			var q:=mi.mesh.surface_get_material(i); if q and mal.has(q.resource_name): mi.set_surface_override_material(i,mal[q.resource_name])
		if mi.name.begins_with("detay"): mi.visibility_range_end=95.0*Ayar.detay(); mi.visibility_range_end_margin=8.0; mi.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_ON if Ayar.detay()>.9 else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for s in n.find_children("*","StaticBody3D",true,false): s.collision_layer=1; s.collision_mask=0
	for e in esya_parca.get(k,[]):
		var s:=load("res://varliklar/mobilya/%s.glb"%e[0]) as PackedScene; if s==null: continue
		var o:=s.instantiate() as Node3D; n.add_child(o); o.position=Vector3(e[1],e[2],e[3])-n.position; o.rotation.y=e[4]
		for m in o.find_children("*","MeshInstance3D",true,false): m.visibility_range_end=42.0; m.visibility_range_end_margin=4.0; m.gi_mode=0
	var nv:="res://varliklar/dunya/nav/%s.res"%J.parcalar["%d,%d"%[k.x,k.y]]
	if ResourceLoader.exists(nv):
		var r:=NavigationRegion3D.new(); r.navigation_mesh=load(nv); n.add_child(r)
	add_child(n)
# ---------------------------------------------------------------- kapılar
func _kapi_kur()->void:
	for k in J.kapilar: var d:=Kapi.new(); d.kur(k,mal); add_child(d); kapilar.append(d)
func yakin_kapi(p:Vector3,mes:=2.2)->Kapi:
	var en:Kapi=null; var m:=mes
	for k in kapilar:
		var u:=k.merkez().distance_to(p+Vector3(0,1,0)); if u<m: m=u; en=k
	return en
func kapi(ad:String)->Kapi:
	for k in kapilar: if k.ad==ad: return k
	return null
# ---------------------------------------------------------------- ışıklar
var _isiklar:Array=[]
func _isik_kur()->void:
	for l in J.lambalar: _isiklar.append([Vector3(l[0],l[1],l[2]),5.5,17.0,Color(1,.7,.36),true])
	for l in J.isiklar: _isiklar.append([Vector3(l[0],l[1],l[2]),float(l[3])*2.0,float(l[4])*1.25,Color(1,.86,.66) if l[5]=="ic" else Color(1,.75,.45),l[5]!="ic"])
	for i in 16: var o:=OmniLight3D.new(); o.shadow_enabled=false; o.visible=false; o.omni_attenuation=1.3; o.light_specular=.6; add_child(o); lamba_havuz.append(o)
func _isik_dagit()->void:
	var g:=gece_orani(); var l:=[]; var n:=Ayar.isik_sayisi(); var kam:=odak_konum
	for i in _isiklar:
		if i[4] and g<.25: continue
		var u:float=i[0].distance_squared_to(kam); if u<3600: l.append([u*(1.0 if i[4] else 2.0),i])
	l.sort_custom(func(a,b): return a[0]<b[0])
	for i in lamba_havuz.size():
		var o:=lamba_havuz[i]
		if i<mini(n,l.size()): var q=l[i][1]; o.global_position=q[0]; o.light_energy=q[1]*(g if q[4] else lerpf(.75,1.0,g)); o.omni_range=q[2]; o.light_color=q[3]; o.light_cull_mask=2 if q[4] else 3; o.visible=true
		else: o.visible=false
func _su()->void:
	var s=J.nokta_su; su=MeshInstance3D.new(); var p:=PlaneMesh.new(); p.size=Vector2(s[2]-s[0]+4,s[3]-s[1]+4); su.mesh=p; var m:=ShaderMaterial.new(); m.shader=preload("res://golge/su.gdshader"); su.material_override=m; su.position=Vector3((s[0]+s[2])/2,s[4],(s[1]+s[3])/2); add_child(su)
func _yagmur()->void:
	yagmur_p=CPUParticles3D.new(); yagmur_p.amount=420; yagmur_p.lifetime=.75; yagmur_p.emission_shape=CPUParticles3D.EMISSION_SHAPE_BOX; yagmur_p.emission_box_extents=Vector3(13,1,13); yagmur_p.direction=Vector3(.08,-1,0); yagmur_p.spread=2; yagmur_p.initial_velocity_min=15; yagmur_p.initial_velocity_max=18; yagmur_p.gravity=Vector3.ZERO; var b:=BoxMesh.new(); b.size=Vector3(.008,.5,.008); var m:=StandardMaterial3D.new(); m.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED; m.albedo_color=Color(.7,.78,.9,.28); m.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA; b.material=m; yagmur_p.mesh=b; yagmur_p.emitting=false; yagmur_p.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(yagmur_p)
func saat_yazi()->String: return "%02d:%02d"%[int(saat),int(fmod(saat,1.0)*60)]
