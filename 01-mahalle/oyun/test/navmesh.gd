extends SceneTree
# Parça başına yol ağı üretir: res://varliklar/dunya/nav/<parça>.res
# kullanım: -s test/navmesh.gd -- <dilim> <toplam>
func _process(_d)->bool:
	var a:=OS.get_cmdline_user_args()
	var di:=int(a[0]) if a.size()>0 else 0
	var tp:=int(a[1]) if a.size()>1 else 1
	var J:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://varliklar/dunya/dunya.json"))
	DirAccess.make_dir_recursive_absolute("res://varliklar/dunya/nav")
	var bel:={}
	var i:=0
	var tpol:=0
	for k in J.parcalar:
		i+=1
		if i%tp!=di: continue
		var q:PackedStringArray=k.split(",")
		var kx:=int(q[0]); var kz:=int(q[1])
		var g:=NavigationMeshSourceGeometryData3D.new()
		for dx in range(-1,2):
			for dz in range(-1,2):
				var kk:="%d,%d"%[kx+dx,kz+dz]
				if not J.parcalar.has(kk): continue
				if not bel.has(kk):
					var n=(load("res://varliklar/dunya/parca/%s.glb"%J.parcalar[kk]) as PackedScene).instantiate()
					var y:=PackedVector3Array()
					for c in n.find_children("*","CollisionShape3D",true,false):
						if c.shape is ConcavePolygonShape3D: y.append_array(c.shape.get_faces())
					n.free(); bel[kk]=y
				g.add_faces(bel[kk],Transform3D(Basis(),Vector3(dx*70.0,0,dz*70.0)))
		var m:=NavigationMesh.new()
		m.cell_size=.25; m.cell_height=.1; m.agent_radius=.25; m.agent_height=1.7; m.agent_max_climb=.3; m.agent_max_slope=48; m.border_size=2.0; m.region_min_size=6; m.edge_max_error=1.0
		m.filter_baking_aabb=AABB(Vector3(-37,-1.5,-37),Vector3(74,22,74))
		NavigationServer3D.bake_from_source_geometry_data(m,g)
		tpol+=m.get_polygon_count()
		ResourceSaver.save(m,"res://varliklar/dunya/nav/%s.res"%J.parcalar[k],ResourceSaver.FLAG_COMPRESS)
	print("nav dilim ",di," çokgen ",tpol); quit(); return true
