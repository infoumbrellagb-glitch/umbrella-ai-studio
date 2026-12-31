extends SceneTree
# Tüm betikler derleniyor mu?
func _process(_d)->bool:
	var h:=0
	for f in DirAccess.get_files_at("res://betik"):
		if f.ends_with(".gd"):
			var s=load("res://betik/"+f)
			if s==null or not s.can_instantiate(): h+=1; print("HATA ",f)
	print("DERLEME hata=",h); quit(h); return true
