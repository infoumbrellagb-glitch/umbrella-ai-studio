extends SceneTree
func _initialize()->void:
	for f in DirAccess.get_files_at("res://varliklar/karakter"):
		if not f.ends_with(".glb"): continue
		var n:Node=load("res://varliklar/karakter/"+f).instantiate()
		var sk=n.find_children("*","Skeleton3D",true,false)
		if sk.size()>0 and sk[0].find_bone("Kafa")<0:
			var l:=[]
			for i in sk[0].get_bone_count(): l.append(sk[0].get_bone_name(i))
			print(f," ",l.slice(3,9))
		n.free()
	quit()
