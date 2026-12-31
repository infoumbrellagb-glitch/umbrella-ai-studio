class_name Sohbet
## Günlük replik seçimi: tekrar etmeyen, ruh hâline ve hafızaya göre
static func sec(kim:String,tur:String)->String:
	var h:Dictionary=Veri.gunluk.get(kim,{}); if not h.has(tur): h=Veri.gunluk.get(_genel(kim),{})
	var l:Array=h.get(tur,[]); if l.is_empty(): return ""
	var an:=kim+":"+tur; var g:Array=Durum.s.soylenen.get(an,[]); var b:=l.filter(func(x): return not x in g)
	if b.is_empty(): g=[g[-1]] if g.size()>0 and l.size()>1 else []; b=l.filter(func(x): return not x in g)
	if b.is_empty(): b=l
	var s:String=b.pick_random(); g.append(s); Durum.s.soylenen[an]=g; return s
static func _genel(k:String)->String:
	if k.begins_with("dusman"): return "dusman"
	if Veri.kisi.get(k,{}).get("kadin",false): return "kadin"
	if k in["okan","polis2"]: return "polis"
	return "sivil"
static func ruh(k:String)->String:
	var s:=int(Durum.s.sadakat.get(k,55)); var h:=Dunya.ben.saat; if s<30: return "kizgin"
	var o:=["sakin","mutlu"] if s>60 else ["sakin","supheli"]; if h>23 or h<6: o.append("yorgun")
	return o[(Dunya.ben.gun*7+k.hash())%o.size()]
