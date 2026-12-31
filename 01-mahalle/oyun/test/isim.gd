extends SceneTree
func _initialize()->void: _g.call_deferred()
func _g()->void:
	var V=root.get_node("Veri"); var kotu:=0
	var r:=RegEx.create_from_string("^(sivil|kadin|dusman|polis)\\d|_")
	for id in V.kisi:
		for q in 30:
			for a in [V.sakin_adi(id),V.ad(id),V.kisi[id].ad]:
				if a=="" or r.search(a.to_lower()): kotu+=1; print("KOTU ",id," ",a)
	print("ISIM kisi=%d kotu=%d"%[V.kisi.size(),kotu]); quit()
