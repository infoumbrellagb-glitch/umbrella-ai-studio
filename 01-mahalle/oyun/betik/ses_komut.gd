class_name SesKomut extends Node
## Bas-konuş sesli komut: tamamen cihaz üzerinde (MFCC + DTW). Mikrofon yalnızca düğme basılıyken açılır.
static var ben:SesKomut
const N:=256
const ATLA:=128
const ORN:=8000.0
const KOMUT:={"gel":"Gel","bekle":"Bekle","arabaya_bin":"Arabaya bin","arabadan_in":"Arabadan in","takip":"Beni takip et","burada_kal":"Burada kal","yanima_gel":"Yanıma gel","eve":"Eve gidelim","kahveye":"Kahveye gidelim","yardim":"Yardım et"}
var mik:AudioStreamPlayer
var yakala:AudioEffectCapture
var acik:=false
var ornek:PackedFloat32Array=[]
var sablon:={}
var kendi:={}
var ogret:="" # öğretme kipi
var mel:=[]
var pencere:PackedFloat32Array=[]
var _gorev_id:=-1
signal sonuc(k:String,uz:float)
func _init()->void: ben=self
func _ready()->void:
	process_mode=Node.PROCESS_MODE_ALWAYS
	var b:=AudioServer.get_bus_index("Kayit")
	for i in AudioServer.get_bus_effect_count(b):
		if AudioServer.get_bus_effect(b,i) is AudioEffectCapture: yakala=AudioServer.get_bus_effect(b,i)
	if yakala==null:
		yakala=AudioEffectCapture.new()
		yakala.buffer_length=4.0
		AudioServer.add_bus_effect(b,yakala)
	var j=JSON.parse_string(FileAccess.get_file_as_string("res://varliklar/veri/komutlar.json")) if FileAccess.file_exists("res://varliklar/veri/komutlar.json") else {}
	sablon=j if j is Dictionary else {}
	var k=JSON.parse_string(FileAccess.get_file_as_string("user://komutlar.json")) if FileAccess.file_exists("user://komutlar.json") else {}
	kendi=k if k is Dictionary else {}
	_hazirla()
	sonuc.connect(_uygula)
func _hazirla()->void:
	pencere.resize(N)
	for i in N: pencere[i]=.54-.46*cos(TAU*i/(N-1))
	var m:=func(f:float)->float: return 2595.0*log(1+f/700.0)/log(10.0)
	var tm:=func(x:float)->float: return 700.0*(pow(10,x/2595.0)-1)
	var u:=[]
	for i in 22: u.append(tm.call(lerpf(m.call(100.0),m.call(3800.0),i/21.0))*N/ORN)
	for i in 20:
		var w:=[]
		for q in N/2:
			var a:=0.0
			if q>u[i] and q<=u[i+1]: a=(q-u[i])/(u[i+1]-u[i])
			elif q>u[i+1] and q<u[i+2]: a=(u[i+2]-q)/(u[i+2]-u[i+1])
			if a>0: w.append([q,a])
		mel.append(w)
static func bas()->void: if ben: ben._ac()
static func birak()->void: if ben and ben.acik: ben._kapat()
func _ac()->void:
	if not Ayar.d.mikrofon or acik: return
	if OS.has_feature("mobile"): OS.request_permission("RECORD_AUDIO")
	if mik==null:
		mik=AudioStreamPlayer.new()
		mik.bus="Kayit"
		mik.stream=AudioStreamMicrophone.new()
		add_child(mik)
	ornek.clear()
	yakala.clear_buffer()
	mik.play()
	acik=true
	if Hud.ben: Hud.ben.uyar("Dinliyorum…")
func _process(_d:float)->void:
	if acik:
		_topla()
		if ornek.size()>ORN*3.5: _kapat()
func _topla()->void:
	var n:=yakala.get_frames_available()
	if n<=0: return
	var b:=yakala.get_buffer(n)
	var o:=AudioServer.get_mix_rate()/ORN
	var adet:=int(n/o)
	for i in adet:
		var t:=0.0
		var a:=int(i*o)
		var e:=mini(n,int((i+1)*o))
		for q in range(a,e): t+=b[q].x
		ornek.append(t/maxi(1,e-a)*Ayar.d.ses_mikrofon)
func _kapat()->void:
	_topla()
	acik=false
	mik.stop()
	mik.stream=null # mikrofonu bırak
	mik.queue_free()
	mik=null
	var o:=ornek.duplicate()
	_gorev_id=WorkerThreadPool.add_task(func(): _tani(o))
func _tani(o:PackedFloat32Array)->void:
	var z:=mfcc(o)
	if z.size()<8:
		_bitir.call_deferred("",9.0)
		return
	if ogret!="":
		var k:=ogret
		_ogren.call_deferred(k,z)
		return
	var en:=""
	var m:=1e9
	for t in [sablon,kendi]:
		for k in t:
			for s in t[k]:
				var u:=dtw(z,s)*(.85 if t==kendi else 1.0)
				if u<m:
					m=u
					en=k
	_bitir.call_deferred(en,m)
func _ogren(k:String,z:Array)->void:
	if not kendi.has(k): kendi[k]=[]
	kendi[k].append(z)
	if kendi[k].size()>4: kendi[k].pop_front()
	var f:=FileAccess.open("user://komutlar.json",FileAccess.WRITE)
	f.store_string(JSON.stringify(kendi))
	f.close()
	ogret=""
	sonuc.emit("ogrenildi",0.0)
func _bitir(k:String,u:float)->void:
	WorkerThreadPool.wait_for_task_completion(_gorev_id)
	sonuc.emit(k if u<ESIK else "",u)
const ESIK:=4.6
func mfcc(o:PackedFloat32Array)->Array:
	var kare:=(o.size()-N)/ATLA
	if kare<8: return []
	var en:=[]
	var top:=0.0
	for k in kare:
		var e:=0.0
		for i in range(0,N,2): e+=o[k*ATLA+i]*o[k*ATLA+i]
		en.append(e)
		top=maxf(top,e)
	if top<1e-4: return []
	var a:=0
	var b:int=kare-1
	while a<b and en[a]<top*.02: a+=1
	while b>a and en[b]<top*.02: b-=1
	var c:=[]
	for k in range(a,b+1): c.append(_kare(o,k*ATLA))
	var ort:=[]
	ort.resize(12)
	ort.fill(0.0)
	for r in c:
		for i in 12: ort[i]+=r[i]/c.size()
	for r in c:
		for i in 12: r[i]-=ort[i]
	return c
func _kare(o:PackedFloat32Array,bas_i:int)->Array:
	var re:=PackedFloat32Array()
	var im:=PackedFloat32Array()
	re.resize(N)
	im.resize(N)
	var j:=0
	for i in N:
		re[j]=(o[bas_i+i]-(.95*o[bas_i+i-1] if bas_i+i>0 else 0.0))*pencere[i]
		var m:=N>>1
		while m>=1 and j&m:
			j^=m
			m>>=1
		j|=m
	var l:=2
	while l<=N:
		var h:=l>>1
		for q in h:
			var wr:=cos(-TAU*q/l)
			var wi:=sin(-TAU*q/l)
			for i in range(q,N,l):
				var tr:=re[i+h]*wr-im[i+h]*wi
				var ti:=re[i+h]*wi+im[i+h]*wr
				re[i+h]=re[i]-tr
				im[i+h]=im[i]-ti
				re[i]+=tr
				im[i]+=ti
		l<<=1
	var lm:=[]
	for w in mel:
		var t:=1e-7
		for q in w: t+=q[1]*(re[q[0]]*re[q[0]]+im[q[0]]*im[q[0]])
		lm.append(log(t))
	var c:=[]
	for i in range(1,13):
		var t:=0.0
		for q in 20: t+=lm[q]*cos(PI*i*(q+.5)/20.0)
		c.append(t*.3162*(1+.6*sin(PI*i/12.0)))
	return c
static func dtw(a:Array,b:Array)->float:
	var n:=a.size()
	var m:=b.size()
	if n>m*2.2 or m>n*2.2: return 1e9
	var on:=PackedFloat32Array()
	on.resize(m+1)
	on.fill(1e9)
	on[0]=0
	for i in n:
		var y:=PackedFloat32Array()
		y.resize(m+1)
		y.fill(1e9)
		var x:Array=a[i]
		for j in range(maxi(0,int(i*float(m)/n)-12),mini(m,int(i*float(m)/n)+13)):
			var z:Array=b[j]
			var u:=0.0
			for k in 12: u+=(x[k]-z[k])*(x[k]-z[k])
			y[j+1]=sqrt(u)+minf(on[j],minf(on[j+1],y[j]))
		on=y
	return on[m]/(n+m)*2.0
func _uygula(k:String,_u:float)->void:
	if k=="ogrenildi" or Nufus.ben==null: return
	if k=="":
		Hud.ben.uyar("Komut anlaşılamadı")
		return
	Hud.ben.uyar(KOMUT[k])
	var o:=Oyuncu.ben
	var E:=Nufus.ben.ekip.filter(func(x): return is_instance_valid(x) and not x.olu and not x.yarali)
	if E.is_empty():
		Durum.bildir("Yanında ekipten kimse yok.")
		return
	for e in E:
		match k:
			"gel","takip","yanima_gel": e.takip(o)
			"bekle","burada_kal": if e.arac==null: e.bekle()
			"arabaya_bin":
				e.takip(o)
				if o.arac==null and o.yakin_arac()==null: Hud.ben.uyar("Yakında araç yok")
			"arabadan_in": if e.arac: e.arac.indir(e); e.bekle()
			"yardim":
				var d:Karakter=e._en_yakin_dusman(45)
				if d: e.saldir(d)
				else: e.takip(o)
			"eve","kahveye": e.takip(o)
	if k in["eve","kahveye"]: Ekranlar.isaret=Dunya.ben.nokta("ev_arac" if k=="eve" else "kahve_on")
	E[0].soyle_gunluk("tamam")
