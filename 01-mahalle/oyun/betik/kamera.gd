class_name Kamera extends Camera3D
## Üçüncü şahıs kamera: omuz, nişan, araç, sinematik konuşma, çarpışma
static var ben:Kamera
var oyuncu:Karakter; var yaw:=0.0; var pitch:=-.12; var omuz:=1.0; var _om:=1.0; var uzak:=3.1; var _u:=3.1; var nisan:=false; var serbest_bak:=false; var sarsinti:=0.0; var sinema:=false; var sin_hedef:Transform3D; var sin_fov:=40.0; var arac_kam:=0; var _merkez:=Vector3.ZERO; var girdi_t:=0.0; var durbun:=false; var tepme:=0.0; var titreme:=0.0
static func uzaklik(p:Vector3)->float: return ben.global_position.distance_to(p) if ben and is_instance_valid(ben) and ben.is_inside_tree() else 9999.0
func _ready()->void: ben=self; current=true; near=.08; far=520; fov=62; process_priority=50
func dondur(dx:float,dy:float)->void:
	var h:float=Ayar.d.hassas*(Ayar.d.nisan_hassas if nisan else 1.0)*(.25 if durbun else 1.0); yaw-=dx*h; pitch=clampf(pitch-dy*h,-1.25,1.15); girdi_t=1.6
func sars(x:float)->void: sarsinti=maxf(sarsinti,x); Hud.titret(int(40*x))
func ileri()->Vector3: return -global_basis.z
func duz()->Vector3: return Vector3(-sin(yaw),0,-cos(yaw))
func sinema_ac(t:Transform3D,f:=38.0,kes:=false)->void:
	sin_hedef=t; sin_fov=f; if kes or not sinema: global_transform=t; fov=f
	sinema=true
func sinema_kapat()->void: sinema=false
func _isin(a:Vector3,b:Vector3,ek:Array)->Vector3:
	var q:=PhysicsRayQueryParameters3D.create(a,b,1|4); q.exclude=ek; var r:=get_world_3d().direct_space_state.intersect_ray(q); return r.position+(a-b).normalized()*.18 if r else b
func _physics_process(d:float)->void:
	sarsinti=move_toward(sarsinti,0,d*1.8); tepme=move_toward(tepme,0,d*5); girdi_t-=d
	var sr:=Vector3(randf()-.5,randf()-.5,0)*sarsinti*.12
	if sinema:
		global_transform=global_transform.interpolate_with(sin_hedef,1-exp(-3.2*d)); fov=lerpf(fov,sin_fov,1-exp(-3*d)); titreme+=d; h_offset=sin(titreme*.7)*.012; v_offset=cos(titreme*.9)*.009; return
	h_offset=0; v_offset=0
	if oyuncu==null or not is_instance_valid(oyuncu): return
	if Ayar.d.jiroskop and (nisan or oyuncu.arac==null): var g:=Input.get_gyroscope(); dondur(-g.x*d*.9 if DisplayServer.screen_get_orientation()!=0 else 0.0,g.y*d*.9) if g.length()>.02 else null
	var hedef_f:=62.0
	if oyuncu.arac:
		var a:=oyuncu.arac as Arac; var h:=a.hiz()
		if girdi_t<0 and h>2 and oyuncu.koltuk=="surucu" or girdi_t<-3: yaw=lerp_angle(yaw,a.global_rotation.y+PI,1-exp(-2.6*d)); pitch=lerpf(pitch,-.13,1-exp(-2*d))
		if arac_kam==1:
			var yb:=a.koltuk_yer(oyuncu.koltuk)+Vector3(0,.72,.08); global_position=a.global_transform*yb; global_basis=a.global_basis*Basis(Vector3.UP,PI+wrapf(yaw-a.global_rotation.y-PI,-PI,PI))*Basis(Vector3.RIGHT,pitch+.08); fov=lerpf(fov,70,.1); return
		var m:=a.global_position+Vector3(0,a.v.H*.85+.35,0); _merkez=m; var yb:=Basis(Vector3.UP,yaw)*Basis(Vector3.RIGHT,pitch); var u:float=a.v.L*1.05+1.3+clampf(h*.03,0,1.2); if arac_kam==2: u*=1.5
		var p:=_isin(m,m+yb.z*u,[a.get_rid()]); global_position=p+sr; global_basis=yb; fov=lerpf(fov,62+clampf(h*.5,0,16),1-exp(-3*d)); return
	var bs:float={0:1.56,1:1.05,2:.55}[oyuncu.comel]*(oyuncu.olcek if oyuncu.comel==0 else 1.0); if oyuncu.yarali: bs=.7
	var c:=oyuncu.global_position+Vector3(0,bs,0); _merkez=c if _merkez.distance_to(c)>3 else _merkez.lerp(c,1-exp(-16*d))
	_om=lerpf(_om,omuz,1-exp(-9*d)); var tu:=1.35 if nisan else uzak; if Dunya.ben and Dunya.ben.iceride(c): tu=minf(tu,2.1)
	_u=lerpf(_u,tu,1-exp(-10*d)); var b:=Basis(Vector3.UP,yaw)*Basis(Vector3.RIGHT,pitch+tepme*.02)
	var om:=_isin(_merkez,_merkez+b.x*_om*(.48 if nisan else .42)+Vector3(0,.08,0),[oyuncu.get_rid()]); var son:=_isin(om,om+b.z*_u,[oyuncu.get_rid()])
	if durbun: son=_merkez+Vector3(0,.12,0)+b.x*_om*.12-b.z*.3; hedef_f=14
	elif nisan: hedef_f=47
	elif Vector2(oyuncu.velocity.x,oyuncu.velocity.z).length()>5: hedef_f=68
	global_position=son+sr; global_basis=b; fov=lerpf(fov,hedef_f,1-exp(-11*d)); oyuncu.model.visible=not durbun and global_position.distance_to(_merkez)>.45
