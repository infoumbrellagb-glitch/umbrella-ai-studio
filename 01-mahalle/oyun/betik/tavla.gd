class_name Tavla extends Control
## Gerçek tavla: kırma, bar, toplama; rakip basit değerlendirmeyle oynar
# t[1..24]: + oyuncu (24'ten 1'e gider), - rakip (1'den 24'e). bar/top: [oyuncu, rakip]
var t:=[]
var bar:=[0,0]
var top:=[0,0]
var zar:=[]
var sira:=0
var sec:=-1
var bahis:=100
var bitti:=true
var m:="Bahis seç, oyuna başla."
var l:Label
var ust:HBoxContainer
func _ready()->void:
	mouse_filter=Control.MOUSE_FILTER_STOP
	ust=UI.hk(10)
	add_child(ust)
	l=UI.etiket(m,24)
	l.custom_minimum_size.x=420
	ust.add_child(l)
	for b in [50,200,1000]: ust.add_child(UI.dugme("Bahis "+Veri.para(b),_basla.bind(b),20))
	resized.connect(queue_redraw)
	kur()
func kur()->void:
	t.resize(26)
	t.fill(0)
	t[24]=2; t[13]=5; t[8]=3; t[6]=5
	t[1]=-2; t[12]=-5; t[17]=-3; t[19]=-5
	bar=[0,0]
	top=[0,0]
	sec=-1
func _basla(b:int)->void:
	if not bitti: return
	if Durum.s.para<b:
		_yaz("Paran yetmiyor.")
		return
	bahis=b
	Durum.para_ekle(-b)
	bitti=false
	kur()
	sira=0
	_at()
func _yaz(x:String)->void:
	m=x
	l.text=x
	queue_redraw()
func _at()->void:
	zar=[randi_range(1,6),randi_range(1,6)]
	if zar[0]==zar[1]: zar=[zar[0],zar[0],zar[0],zar[0]]
	Ses.efekt2("zar",-4)
	if sira==0:
		_yaz("Sıra sende.")
		if hamleler(0).is_empty():
			_yaz("Oynayacak yer yok.")
			await get_tree().create_timer(1.2).timeout
			_gec()
	else:
		_yaz("Rakip oynuyor.")
		_rakip()
func _gec()->void:
	if bitti or not is_inside_tree(): return
	sira=1-sira
	sec=-1
	_at()
static func _evde(tt:Array,b:Array,k:int)->bool:
	if b[k]>0: return false
	for i in range(1,25):
		if k==0 and i>6 and tt[i]>0: return false
		if k==1 and i<19 and tt[i]<0: return false
	return true
func hamleler(k:int)->Array: # [nereden, nereye, zar]  0/25: toplama
	var h:=[]
	var y:=-1 if k==0 else 1
	var s:=1 if k==0 else -1
	var gor:={}
	for z in zar:
		if gor.has(z): continue
		gor[z]=1
		if bar[k]>0:
			var v=25-z if k==0 else z
			if t[v]*s>=-1: h.append([-1,v,z])
			continue
		var ev:=_evde(t,bar,k)
		for i in range(1,25):
			if t[i]*s<=0: continue
			var v:int=i+y*z
			if v>=1 and v<=24:
				if t[v]*s>=-1: h.append([i,v,z])
			elif ev:
				var tamu:bool=(v==0 or v==25)
				if not tamu:
					tamu=true
					for j in range(1,25):
						if t[j]*s>0 and ((k==0 and j>i) or (k==1 and j<i)): tamu=false
				if tamu: h.append([i,0 if k==0 else 25,z])
	return h
func oyna(k:int,h:Array)->void:
	var s:=1 if k==0 else -1
	if h[0]<0: bar[k]-=1
	else: t[h[0]]-=s
	if h[1]==0 or h[1]==25: top[k]+=1
	else:
		if t[h[1]]*s==-1:
			t[h[1]]=0
			bar[1-k]+=1
			Ses.efekt2("pul_kir",-3)
		t[h[1]]+=s
	zar.erase(h[2])
	Ses.efekt2("pul",-6)
	queue_redraw()
	if top[k]>=15:
		bitti=true
		if k==0:
			var kat:=2 if top[1]==0 else 1
			Durum.para_ekle(bahis*(1+kat))
			_yaz("Mars! Kazandın." if kat==2 else "Kazandın.")
		else: _yaz("Kaybettin. Rövanş ister misin?")
func _rakip()->void:
	while not bitti and zar.size()>0:
		await get_tree().create_timer(.75).timeout
		if not is_inside_tree(): return
		var h:=hamleler(1)
		if h.is_empty(): break
		var en=h[0]
		var ep:=-1e9
		for q in h:
			var p:=0.0
			if q[1]==25: p+=6
			else:
				if t[q[1]]==1: p+=7
				if t[q[1]]<0: p+=3
				elif t[q[1]]==0: p-=2.5
				p+=q[1]*.05
			if q[0]>0 and t[q[0]]==-2: p-=2
			if q[0]>0 and t[q[0]]==-1: p+=1.5
			p+=randf()*.8
			if p>ep:
				ep=p
				en=q
		oyna(1,en)
	if not bitti:
		await get_tree().create_timer(.4).timeout
		_gec()
func _xy(i:int)->Vector2: # hane merkezi
	var r:=_alan()
	var w:=r.size.x/14.0
	var c:=(12-i) if i<=12 else (i-13)
	if c>=6: c+=1
	return Vector2(r.position.x+w*(c+.5),r.end.y if i<=12 else r.position.y)
func _alan()->Rect2: return Rect2(0,66,size.x,size.y-70)
func _draw()->void:
	var r:=_alan()
	var w:=r.size.x/14.0
	var pr:=minf(w*.44,r.size.y*.045)
	draw_style_box(UI.kutu(Color(.20,.10,.05),8,0,6,Color(.33,.18,.09)),r)
	draw_rect(Rect2(r.position.x+w*6,r.position.y,w,r.size.y),Color(.14,.07,.035))
	for i in range(1,25):
		var p:=_xy(i)
		var y:=-1 if i<=12 else 1
		draw_colored_polygon(PackedVector2Array([p+Vector2(-w*.46,0),p+Vector2(w*.46,0),p+Vector2(0,y*r.size.y*.41)]),Color(.62,.44,.25) if i%2 else Color(.34,.16,.10))
		var n:=absi(t[i])
		for q in mini(n,6): _pul(p+Vector2(0,y*(pr+q*pr*1.95+3)),pr,t[i]>0,sec==i and q==mini(n,6)-1)
		if n>6: draw_string(UI.yazi("700"),p+Vector2(-20,y*(pr*14)+8),str(n),HORIZONTAL_ALIGNMENT_CENTER,40,20,UI.KIRIK)
	for h in (hamleler(0) if sira==0 and not bitti and (sec>0 or bar[0]>0) else []):
		if h[0]!=(sec if bar[0]==0 else -1): continue
		if h[1]==0: draw_rect(Rect2(r.end.x-w,r.get_center().y,w,r.size.y/2),Color(.93,.64,.22,.35))
		else: draw_circle(_xy(h[1])+Vector2(0,(-1 if h[1]<=12 else 1)*r.size.y*.36),9,UI.KEHRIBAR)
	var bx:=r.position.x+w*6.5
	for q in bar[0]: _pul(Vector2(bx,r.get_center().y+30+q*pr*2),pr,true,false)
	for q in bar[1]: _pul(Vector2(bx,r.get_center().y-30-q*pr*2),pr,false,false)
	for q in top[0]: draw_rect(Rect2(r.end.x-w*.85,r.end.y-10-q*11,w*.7,9),Color(.9,.86,.76))
	for q in top[1]: draw_rect(Rect2(r.end.x-w*.85,r.position.y+3+q*11,w*.7,9),Color(.12,.10,.10))
	for i in zar.size(): _zar(Vector2(r.position.x+w*(9 if sira==0 else 2)+i*56,r.get_center().y),zar[i])
func _pul(p:Vector2,pr:float,b:bool,s:bool)->void:
	draw_circle(p+Vector2(1,3),pr,Color(0,0,0,.4))
	draw_circle(p,pr,Color(.92,.88,.78) if b else Color(.13,.11,.11))
	draw_arc(p,pr*.62,0,TAU,24,Color(0,0,0,.25) if b else Color(1,1,1,.18),2,true)
	if s: draw_arc(p,pr+3,0,TAU,28,UI.KEHRIBAR,3,true)
func _zar(p:Vector2,n:int)->void:
	draw_style_box(UI.kutu(Color(.95,.93,.88),8,0),Rect2(p-Vector2(22,22),Vector2(44,44)))
	var K:={1:[4],2:[0,8],3:[0,4,8],4:[0,2,6,8],5:[0,2,4,6,8],6:[0,2,3,5,6,8]}
	for q in K[n]: draw_circle(p+Vector2((q%3-1)*13,(q/3-1)*13),4.2,Color(.1,.08,.08))
func _gui_input(e:InputEvent)->void:
	if not(e is InputEventMouseButton and e.pressed) or bitti or sira!=0: return
	var r:=_alan()
	var w:=r.size.x/14.0
	var p:Vector2=e.position
	var c:=int((p.x-r.position.x)/w)
	var alt:=p.y>r.get_center().y
	var i:=-1
	if c==13: i=0
	elif c!=6 and c>=0:
		var k:=c if c<6 else c-1
		i=12-k if alt else 13+k
	var H:=hamleler(0)
	var ned:=-1 if bar[0]>0 else sec
	for h in H:
		if h[0]==ned and h[1]==i and (ned>0 or bar[0]>0):
			oyna(0,h)
			sec=-1
			if bitti: return
			if zar.is_empty() or hamleler(0).is_empty():
				await get_tree().create_timer(.5).timeout
				_gec()
			return
	sec=i if i>0 and t[i]>0 and bar[0]==0 else -1
	queue_redraw()
