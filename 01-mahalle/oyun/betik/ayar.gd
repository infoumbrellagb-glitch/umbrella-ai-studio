extends Node
## Ayarlar (kalıcı): grafik, ses, kontrol
const YOL:="user://ayarlar.cfg"
const ON:=["Otomatik","Düşük","Orta","Yüksek","Ultra"]
var d:={"grafik":0,"fps":60,"hassas":1.0,"nisan_hassas":.55,"jiroskop":false,"titresim":true,"altyazi":1.0,"altyazi_goster":true,"nisan_yardim":true,"mikrofon":true,"tuslar":{},
"ses_genel":1.0,"ses_karakter":1.0,"ses_ortam":.8,"ses_arac":.8,"ses_silah":.9,"ses_muzik":.6,"ses_telefon":1.0,"ses_mikrofon":1.0}
var _oto:=2; var _olc:=0.0; var _say:=0; signal degisti
func _ready()->void:
	process_mode=Node.PROCESS_MODE_ALWAYS; var c:=ConfigFile.new()
	if c.load(YOL)==OK: for k in d.keys(): d[k]=c.get_value("a",k,d[k])
	uygula()
func kaydet()->void:
	var c:=ConfigFile.new()
	for k in d: c.set_value("a",k,d[k])
	c.save(YOL)
func ayarla(k:String,v:Variant)->void: d[k]=v; uygula(); kaydet(); degisti.emit()
func seviye()->int: return _oto if d.grafik==0 else int(d.grafik)-1
func gorus()->float: return [90.0,130.0,180.0,240.0][seviye()]
func detay()->float: return [.35,.65,1.0,1.4][seviye()]
func isik_sayisi()->int: return [5,8,12,16][seviye()]
func uygula()->void:
	Engine.max_fps=int(d.fps); var s:=seviye(); var v:=get_viewport(); if v==null: return
	v.scaling_3d_scale=[.6,.75,.9,1.0][s]; v.msaa_3d=[Viewport.MSAA_DISABLED,Viewport.MSAA_2X,Viewport.MSAA_2X,Viewport.MSAA_4X][s]; v.mesh_lod_threshold=[4.0,2.0,1.0,1.0][s]
	RenderingServer.directional_shadow_atlas_set_size([1024,1536,2048,4096][s],true); RenderingServer.directional_soft_shadow_filter_set_quality([0,1,2,3][s] as RenderingServer.ShadowQuality)
	if Dunya.ben and is_instance_valid(Dunya.ben) and Dunya.ben.gunes: Dunya.ben.gunes.directional_shadow_max_distance=[35.0,50.0,70.0,110.0][s]; Dunya.ben.env.glow_enabled=s>0
	for q in [["Master","genel"],["Karakter","karakter"],["Ortam","ortam"],["Arac","arac"],["Silah","silah"],["Muzik","muzik"],["Telefon","telefon"]]:
		var i:=AudioServer.get_bus_index(q[0]); if i>=0: AudioServer.set_bus_volume_db(i,linear_to_db(maxf(d["ses_"+q[1]],.0001))); AudioServer.set_bus_mute(i,d["ses_"+q[1]]<.01)
func _process(dt:float)->void: # otomatik kalite: ölçülen kare süresine göre
	if d.grafik!=0 or not OS.has_feature("mobile"): return
	_olc+=dt; _say+=1
	if _olc>6.0: var f:=_say/_olc; _olc=0; _say=0; var h:=float(d.fps); if f<h*.8 and _oto>0: _oto-=1; uygula()
