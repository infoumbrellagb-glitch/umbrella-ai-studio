extends Node
## Oyuncunun kalıcı durumu ve kayıt sistemi
signal para_degisti; signal bildirim(m:String,tur:String)
var s:Dictionary; var yuva:=0; var bekleyen_yukle:=false; var serbest:=false
func _init()->void: sifirla()
func sifirla()->void:
	s={"surum":1,"para":750,"banka":2000,"can":100.0,"zirh":0.0,"kask":false,"canta":false,"konum":null,"yon":0.0,"saat":8.0,"gun":1,"hava":"acik","silahlar":{},"yuvalar":["","","",""],"mermi":{},"esya":{"bandaj":1},"ek":{},"gorev":"","adim":0,"biten":[],"basarisiz":0,"karar":{},"sadakat":{"tayfun":60,"kerem":55,"haydar":65,"volkan":50,"poyraz":60},"dostluk":{},"itibar":10,"kiyafet":"baran","kiyafetler":["baran"],"kisi_kiyafet":{},"araclar":[{"tip":"sedan_e39","renk":"Gece Siyahı","jant":2,"film":0.35,"yuk":0.0,"motor":0,"yakit":70.0,"can":100.0,"garaj":-1}],"garajlar":[],"evler":["ev"],"hafiza":{},"soylenen":{},"mesaj":[],"arama":[],"galeri":[],"ekip":[],"sure":0.0,"yer":"Hürriyet Mahallesi","serbest":false,"istatistik":{"oldurme":0,"km":0.0,"gorev":0}}
func para_ekle(x:int,neden:="")->void:
	s.para=maxi(0,s.para+x); para_degisti.emit()
	if neden!="": bildir(("+" if x>=0 else "")+Veri.para(x)+"  "+neden,"para")
func bildir(m:String,tur:="bilgi")->void: bildirim.emit(m,tur)
func esya_ekle(id:String,n:=1)->void: s.esya[id]=maxi(0,int(s.esya.get(id,0))+n)
func mermi_ekle(t:String,n:int)->void: s.mermi[t]=maxi(0,int(s.mermi.get(t,0))+n)
func silah_ekle(id:String)->void:
	var v=Veri.silah[id]
	if v.tur=="bomba": mermi_ekle(v.mermi,1); s.silahlar[id]=1; s.yuvalar[3]=id; return
	if not s.silahlar.has(id): s.silahlar[id]=v.sarjor
	var y:=yuva_no(v.tur); if s.yuvalar[y]=="" or y>0: s.yuvalar[y]=id
	if v.mermi!="": mermi_ekle(v.mermi,v.sarjor*2)
func yuva_no(t:String)->int: return {"tabanca":1,"altipatlar":1,"yakin":2,"bomba":3}.get(t,0)
func sadakat(id:String,d:int)->void: s.sadakat[id]=clampi(int(s.sadakat.get(id,50))+d,0,100)
func itibar(d:int)->void: s.itibar=clampi(int(s.itibar)+d,-100,100)
func hatirla(kim:String,olay:String)->void:
	if not s.hafiza.has(kim): s.hafiza[kim]=[]
	if not olay in s.hafiza[kim]: s.hafiza[kim].append(olay)
func yol(y:int)->String: return "user://kayit_%d.json"%y
func kaydet(y:=-1)->bool:
	if y<0: y=yuva
	s.zaman=Time.get_datetime_string_from_system(false,true); var f:=FileAccess.open(yol(y)+".tmp",FileAccess.WRITE); if f==null: return false
	f.store_string(JSON.stringify(s)); f.close(); DirAccess.rename_absolute(yol(y)+".tmp",yol(y)); return true
func oku(y:int)->Dictionary:
	if not FileAccess.file_exists(yol(y)): return {}
	var j=JSON.parse_string(FileAccess.get_file_as_string(yol(y))); return j if j is Dictionary else {}
func yukle(y:int)->bool:
	var j:=oku(y); if j.is_empty(): return false
	sifirla(); s.merge(j,true); yuva=y; serbest=s.serbest; bekleyen_yukle=true; return true
func sil(y:int)->void: if FileAccess.file_exists(yol(y)): DirAccess.remove_absolute(yol(y))
func son_yuva()->int:
	var e:=-1; var z:=""
	for i in 4:
		var j:=oku(i); if not j.is_empty() and str(j.get("zaman",""))>z: z=j.zaman; e=i
	return e
