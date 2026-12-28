extends SceneTree
const V5=preload("res://assets/v5_art.gd")
const Objects=preload("res://objects.gd")
func _initialize():
	call_deferred("run")
func run():
	var obj:=Objects.new()
	root.add_child(obj)
	var data=JSON.parse_string(FileAccess.get_file_as_string("res://assets/v5/decor.json"))
	if not data is Dictionary:
		printerr("V5: missing decoration data")
		quit(1)
		return
	for key in data.all_counts:
		var mesh:Mesh=obj.primitive(key)
		if mesh==null or mesh.get_surface_count()==0:
			printerr("V5: empty mesh ",key)
			quit(1)
			return
	var rows=JSON.parse_string(FileAccess.get_file_as_string("res://generated/buildings.json"))
	var layer:=Node3D.new()
	root.add_child(layer)
	for row in rows:
		obj.building(row,layer)
	obj.flush(layer)
	if layer.get_child_count()<rows.size():
		printerr("V5: buildings missing")
		quit(1)
		return
	print("V5: ",data.all_counts.size()," decoration kinds and ",rows.size()," buildings built")
	quit(0)
