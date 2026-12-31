class_name Poz extends SkeletonModifier3D
## Çalışma anı poz düzeltmeleri: parmak kapama, nişan, silah tutma (iki kemik IK), bakış, alt gövde dönüşü
var ix:={}; var kivrim:=[.35,.35]; var kivrim_h:=[.35,.35]
var alt_don:=0.0; var alt_h:=0.0 # yana/çapraz yürürken bacak yönü
var nisan:=0.0; var nisan_h:=0.0; var egim:=0.0 # gövde nişan
var silah:Node3D; var sol_nokta=null; var tur:="" # tabanca|tufek|yakin|
var geri_tep:=0.0; var doldur:=0.0; var salla:=0.0; var eller:={} # eller: {"R":Transform(iskelet),"L":..}
var bak_nokta=null; var bak_g:=0.0; var bak_yon:=Vector2.ZERO; var el_yapi:={}
var kisitli:=false; var cik:Dictionary={}
func kur(sk:Skeleton3D)->void:
	for i in sk.get_bone_count(): ix[sk.get_bone_name(i)]=i
	for s in ["L","R"]:
		var r:=func(n:String)->Vector3: return sk.get_bone_rest(ix[n+s]).origin
		var f:Vector3=((r.call("Isaret1") as Vector3)+(r.call("Parmak1") as Vector3)).normalized(); var k:Vector3=((r.call("Isaret1") as Vector3)-(r.call("Parmak1") as Vector3)); k=(k-f*k.dot(f)).normalized()
		var p:Vector3=f.cross(k).normalized(); if p.y>0: p=-p
		el_yapi[s]={"f":f,"k":k,"p":p,"kav":f.cross(p).normalized()}
func _gr(sk:Skeleton3D,n:String)->Transform3D: return sk.get_bone_global_pose(ix[n])
func _iki(sk:Skeleton3D,s:String,hedef:Transform3D,kutup:Vector3)->void:
	var a:=_gr(sk,"Kol"+s); var b:=_gr(sk,"OnKol"+s); var c:=_gr(sk,"El"+s); var l1:=a.origin.distance_to(b.origin); var l2:=b.origin.distance_to(c.origin); var d:=hedef.origin-a.origin; var u:=clampf(d.length(),.08,(l1+l2)*.998); d=d.normalized()
	var ca:=clampf((l1*l1+u*u-l2*l2)/(2*l1*u),-1,1); var kp:=(kutup-d*kutup.dot(d)).normalized(); var dir:=d*l1*ca+kp*l1*sqrt(1-ca*ca); var yb:=a.origin+dir; var yc:=a.origin+d*u
	var q1:=Quaternion((b.origin-a.origin).normalized(),dir.normalized()); a.basis=Basis(q1)*a.basis; sk.set_bone_global_pose(ix["Kol"+s],a)
	b=_gr(sk,"OnKol"+s); c=_gr(sk,"El"+s); var q2:=Quaternion((c.origin-b.origin).normalized(),(yc-yb).normalized()); b.basis=Basis(q2)*b.basis; sk.set_bone_global_pose(ix["OnKol"+s],b)
	c=_gr(sk,"El"+s); c.basis=hedef.basis; sk.set_bone_global_pose(ix["El"+s],c)
## el kemiği tabanı: parmak yönü=f, başparmak tarafı=k olacak şekilde
func el_taban(s:String,f:Vector3,k:Vector3)->Basis:
	var e=el_yapi[s]; k=(k-f*k.dot(f)).normalized(); var A:=Basis(e.f,e.k,(e.f as Vector3).cross(e.k)); var B:=Basis(f,k,f.cross(k)); return B*A.transposed()
func _process_modification()->void:
	var sk:=get_skeleton(); if sk==null or ix.is_empty(): return
	var dt:=get_process_delta_time(); alt_don=lerp_angle(alt_don,alt_h,1-exp(-9*dt)); nisan=move_toward(nisan,nisan_h,dt*6); geri_tep=move_toward(geri_tep,0,dt*7)
	_yuruyus(sk,dt)
	if absf(alt_don)>.01:
		var k:=_gr(sk,"Kalca"); var r:=Basis(Vector3.UP,alt_don); var kb:=k.basis; k.basis=r*kb; sk.set_bone_global_pose(ix["Kalca"],k)
		var bl:=_gr(sk,"Bel"); bl.basis=Basis(Vector3.UP,-alt_don)*bl.basis; sk.set_bone_global_pose(ix["Bel"],bl)
	if nisan>.01 and tur!="yakin": # gövdeyi hedefe eğ
		for n in ["Bel","Gogus","UstGogus"]:
			var t:=_gr(sk,n); var duz:=Basis(Vector3.UP,(-.10 if tur=="tufek" else 0.0)); t.basis=(Basis(Vector3.RIGHT,-egim*.24)*t.basis).slerp(duz*Basis(Vector3.RIGHT,-egim*.33*(["Bel","Gogus","UstGogus"].find(n)+1)),nisan*.75); sk.set_bone_global_pose(ix[n],t)
	if silah and tur!="": _silah_tut(sk)
	for s in eller: 
		var h=eller[s]; if h: _iki(sk,s,h[0],h[1])
	for i in 2:
		kivrim[i]=lerpf(kivrim[i],kivrim_h[i],1-exp(-10*dt)); var s:String=["L","R"][i]; var e=el_yapi[s]; var a:float=kivrim[i]
		for n in ["Isaret1","Isaret2","Parmak1","Parmak2"]:
			var c:=a*(1.45 if n.ends_with("1") else 1.65)*(1.0 if a>.5 else (.62 if n.begins_with("Isaret") else .85)); if i==1 and nisan>.5 and tur in ["tabanca","tufek"] and n.begins_with("Isaret"): c*=.45
			sk.set_bone_pose_rotation(ix[n+s],Quaternion(e.kav,c))
		sk.set_bone_pose_rotation(ix["Bas1"+s],Quaternion(e.k,(-1.0 if s=="L" else 1.0)*(.35*a if a>.6 else -.75))*Quaternion(e.kav,.35*a+(.0 if a>.6 else .12))); sk.set_bone_pose_rotation(ix["Bas2"+s],Quaternion(e.kav,.7*a))
	_bakis(sk,dt)
## kişiye özel yürüyüş ve duruş: yur=[klip,tempo,omuz,kalça,eğim°,kambur°,kol,açık°,baş°,sekme]
var yur:Array=[]; var yg:=0.0; var yg_h:=1.0
func _don(sk:Skeleton3D,n:String,b:Basis,ote:=Vector3.ZERO)->void: var t:=_gr(sk,n); t.basis=b*t.basis; t.origin+=ote; sk.set_bone_global_pose(ix[n],t)
func _yuruyus(sk:Skeleton3D,dt:float)->void:
	yg=move_toward(yg,yg_h*(1.0-nisan)*(.35 if tur=="tufek" else 1.0),dt*3.5)
	var acik:=0.0; var kol:=1.0
	if yur.size()>=10 and yg>.01:
		var l:=_gr(sk,"AyakL").origin; var r:=_gr(sk,"AyakR").origin; var s:=clampf((l.z-r.z)/.32,-1.2,1.2)*yg; var h:=clampf((l.y-r.y)/.10,-1.2,1.2)*yg
		_don(sk,"Kalca",Basis(Vector3.BACK,h*float(yur[3])*.045)*Basis(Vector3.UP,-s*float(yur[3])*.05),Vector3(-h*.013*float(yur[3]),(absf(s)-.5)*.018*(float(yur[9])-.8),0))
		_don(sk,"Bel",Basis(Vector3.BACK,-h*float(yur[3])*.03)*Basis(Vector3.RIGHT,deg_to_rad(float(yur[4]))*yg)); var kb:=deg_to_rad(float(yur[5]))*yg; _don(sk,"Gogus",Basis(Vector3.RIGHT,kb*.55)); _don(sk,"UstGogus",Basis(Vector3.UP,s*float(yur[2])*.085)*Basis(Vector3.BACK,-s*float(yur[2])*.028)*Basis(Vector3.RIGHT,kb*.6))
		_don(sk,"Boyun",Basis(Vector3.UP,-s*float(yur[2])*.06)*Basis(Vector3.RIGHT,-kb*.8)); _don(sk,"Kafa",Basis(Vector3.RIGHT,deg_to_rad(float(yur[8]))*yg)); acik=deg_to_rad(float(yur[7])-5.0)*yg; kol=lerpf(1.0,float(yur[6]),yg)
	for y in [["L",1.0],["R",-1.0]]: # omuzlar rahat dursun
		if nisan>.3 or eller.get(y[0])!=null: continue
		_don(sk,"Kopru"+y[0],Basis(Vector3.BACK,-.15*y[1])); var k:=_gr(sk,"Kol"+y[0]); var d:Vector3=(_gr(sk,"OnKol"+y[0]).origin-k.origin).normalized(); k.origin.x*=.94
		if d.y<-.5: k.basis=Basis(Vector3.BACK,(.15+acik)*y[1])*Basis(Vector3.RIGHT,-atan2(d.z,-d.y)*(kol-1.0))*k.basis
		else: k.basis=Basis(Vector3.BACK,.15*y[1])*k.basis
		sk.set_bone_global_pose(ix["Kol"+y[0]],k)
func _silah_tut(sk:Skeleton3D)->void:
	var gg:=_gr(sk,"UstGogus"); var om:=_gr(sk,"KolR").origin; var ols:=om.distance_to(_gr(sk,"KolL").origin)/.33
	if tur=="yakin":
		return
	var yon:=Vector3(0,sin(egim),cos(egim)); var ust:=Vector3(0,cos(egim),-sin(egim)); var hz:Vector3; var hf:Vector3; var hk:Vector3
	if tur=="tabanca":
		hz=Vector3(0,om.y,om.z*.5)+yon*.50*ols+Vector3(-.02,.02,0); var az:=om+Vector3(-.07,-.36,.22)*ols
		hz=az.lerp(hz,nisan); hf=Vector3(.1,-.75,.65).normalized().slerp(yon,nisan); hk=Vector3(0,.65,.75).slerp(ust,nisan)
		if nisan<.05 and salla>0: return
	else:
		hz=Vector3(om.x*.62,om.y-.055,om.z)+yon*.27*ols; var az:=gg.origin+Vector3(-.17,-.05,.24)*ols
		hz=az.lerp(hz,nisan); hf=Vector3(.80,-.42,.42).normalized().slerp(yon,nisan); hk=Vector3(.3,.9,.2).slerp(ust,nisan)
	hz-=yon*geri_tep*.05; hf=(hf+ust*geri_tep*.16).normalized(); var by:=(hk-hf*hk.dot(hf)).normalized(); var sb:=Basis(by.cross(hf),by,hf)
	if doldur>0: var q:=sin(doldur*PI); sb=Basis(hf,.5*q)*Basis(sb.x,-.35*q)*sb
	# silah tabanı -> el
	var e=el_yapi["R"]; var eb:=el_taban("R",sb.z,sb.y); var ho=hz-eb*(e.f*.075+e.p*.028); _iki(sk,"R",Transform3D(eb,ho),Vector3(-.65,-1,-.25))
	silah.transform=Transform3D(eb.inverse()*sb,eb.inverse()*(hz-ho)) # silah BoneAttachment çocuğu
	if sol_nokta!=null:
		var sp:Vector3=hz+sb*sol_nokta; var lf:Vector3; var lk:Vector3
		if tur=="tabanca": lf=(sb.z*.9-sb.x*.45).normalized(); lk=sb.y
		else: lf=(sb.z*.55-sb.x*.7+sb.y*.12).normalized(); lk=(sb.x*.8+sb.z*.55).normalized()*1.0
		if doldur>0: # şarjöre uzan, bele in, geri gel
			var t:=1.0-doldur; var bel:=_gr(sk,"Kalca").origin+Vector3(.17,.05,.1); var srj:Vector3=hz+sb*Vector3(0,-.12,.05); sp=(sp.lerp(srj,t/.2) if t<.2 else (srj.lerp(bel,(t-.2)/.25) if t<.45 else (bel.lerp(srj,(t-.45)/.3) if t<.75 else srj.lerp(sp,(t-.75)/.25))))
		if nisan>.05 or tur=="tufek" or doldur>0: 
			var le=el_yapi["L"]; var lb:=el_taban("L",lf,lk); _iki(sk,"L",Transform3D(lb,sp-lb*(le.f*.07+le.p*(.03 if tur=="tabanca" else .02))),Vector3(.7,-1,-.2))
func _bakis(sk:Skeleton3D,dt:float)->void:
	var h:=Vector2.ZERO; var g:=0.0
	if bak_nokta!=null:
		var ka:=_gr(sk,"Kafa"); var y:Vector3=(sk.global_transform.affine_inverse()*(bak_nokta as Vector3)-ka.origin-Vector3(0,.06,0)); h=Vector2(atan2(y.x,y.z),atan2(y.y,Vector2(y.x,y.z).length())); g=1.0 if absf(h.x)<1.7 else 0.0; h.x=clampf(h.x,-1.15,1.15); h.y=clampf(h.y,-.5,.5)
	bak_g=move_toward(bak_g,g,dt*2.5); if g>0: bak_yon=bak_yon.lerp(h,1-exp(-7*dt))
	if bak_g>.01:
		for q in [["Boyun",.4],["Kafa",.9]]:
			var t:=_gr(sk,q[0]); var hb:=Basis(Vector3.UP,bak_yon.x*q[1])*Basis(Vector3.RIGHT,-bak_yon.y*q[1]); t.basis=t.basis.slerp(hb,bak_g*.85); sk.set_bone_global_pose(ix[q[0]],t)
