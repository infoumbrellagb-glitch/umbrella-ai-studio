extends Node
## Oyuncunun kalıcı durumu ve kayıt sistemi
signal para_degisti; signal bildirim(m:String,tur:String)
var s:Dictionary; var yuva:=0; var bekleyen_yukle:=false; var serbest:=false
func _init()->void: sifirla()
func sifirla()->void:
	s={"surum":2,"para":750,"banka":2000,"can":100.0,"zirh":0.0,"kask":false,"canta":false,"konum":null,"yon":0.0,"saat":8.0,"gun":1,"hava":"acik","silahlar":{},"yuvalar":["","","",""],"mermi":{},"esya":{"bandaj":1},"ek":{},"gorev":"","adim":0,"biten":[],"basarisiz":0,"karar":{},"sadakat":{"cio":65,"ozgur":65,"cihat":60,"anafor":60,"berto":50,"garip":60,"sero":50},"iliski":{},"mapus":false,"dostluk":{},"itibar":10,"kiyafet":"savas","kiyafetler":["savas"],"kisi_kiyafet":{},"araclar":[{"tip":"sedan_e39","renk":"Gece Siyahı","jant":2,"film":0.35,"yuk":0.0,"motor":0,"yakit":70.0,"can":100.0,"garaj":-1}],"garajlar":[],"evler":["ev"],"hafiza":{},"soylenen":{},"mesaj":[],"arama":[],"galeri":[],"ekip":[],"sure":0.0,"yer":"Hürriyet Mahallesi","serbest":false,"istatistik":{"oldurme":0,"km":0.0,"gorev":0}}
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
# ------------------------------------------------ ilişkiler: -100 düşman … +100 kardeş
signal iliski_degisti(a:String,b:String,puan:int)
func _cift(a:String,b:String)->String: return a+"|"+b if a<b else b+"|"+a
func iliski(a:String,b:String)->int:
	if a==b: return 100
	var k:=_cift(a,b); if s.iliski.has(k): return int(s.iliski[k])
	var t=Veri.kisi.get(a,{}).get("iliski",{}).get(b); return int(t[0]) if t is Array else 0
func iliski_ekle(a:String,b:String,d:int)->int:
	var e:=iliski(a,b); var y:=clampi(e+d,-100,100); s.iliski[_cift(a,b)]=y; iliski_degisti.emit(a,b,y); return y
func dusman_mi(id:String)->bool: return iliski("savas",id)<=-50
static func iliski_adi(p:int)->String: return "Can düşmanı" if p<=-75 else ("Düşman" if p<=-50 else ("Araları bozuk" if p<=-15 else ("Mesafeli" if p<15 else ("Tanıdık" if p<40 else ("Dost" if p<70 else ("Yakın dost" if p<88 else "Kardeş gibi"))))))
const ESKI:={"baran":"savas","tayfun":"cio","kerem":"anafor","haydar":"cihat","volkan":"sero","poyraz":"garip","dursun":"mecit","ercan":"gokhan","ufuk":"kararli","suat":"avukat","halil":"emre","nizam":"sami"}
func _donustur(j:Dictionary)->void: # sürüm 1 kayıtları yeni kadroya taşı, ilerleme kaybolmasın
	if int(j.get("surum",1))>=2: return
	for a in ["sadakat","dostluk","hafiza"]:
		var y:={}
		for k in j.get(a,{}): y[ESKI.get(k,k)]=j[a][k]
		if a=="sadakat": for k in s.sadakat: if not y.has(k): y[k]=s.sadakat[k]
		j[a]=y
	var ky:=func(x)->String: var t:=str(x); return ESKI.get(t.get_slice("_",0),t.get_slice("_",0))+("_"+t.get_slice("_",1) if "_" in t else "")
	j.kiyafet=ky.call(j.get("kiyafet","savas")); if not Veri.kisi.savas.kiyafetler.has(j.kiyafet): j.kiyafet="savas"
	j.kiyafetler=j.get("kiyafetler",["savas"]).map(ky); j.kisi_kiyafet={}; j.soylenen={}
	j.ekip=j.get("ekip",[]).map(func(x): return ESKI.get(x,x)); j.arama=j.get("arama",[]).map(func(x): return [ESKI.get(x[0],x[0])]+x.slice(1))
	if str(j.get("gorev",""))!="": j.adim=0 # yarım kalan görev yeni hikâyeyle baştan açılır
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
	_donustur(j); sifirla(); s.merge(j,true); s.surum=2; yuva=y; serbest=s.serbest; bekleyen_yukle=true; return true
func sil(y:int)->void: if FileAccess.file_exists(yol(y)): DirAccess.remove_absolute(yol(y))
func son_yuva()->int:
	var e:=-1; var z:=""
	for i in 4:
		var j:=oku(i); if not j.is_empty() and str(j.get("zaman",""))>z: z=j.zaman; e=i
	return e
