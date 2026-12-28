extends SceneTree
const Objects=preload("res://objects.gd")
const Fauna=preload("res://fauna.gd")
const V6=preload("res://assets/v6_art.gd")
func _initialize():
	call_deferred("run")
func run():
	var obj:=Objects.new();root.add_child(obj)
	var f:=Fauna.new();root.add_child(f)
	var data=JSON.parse_string(FileAccess.get_file_as_string("res://assets/v6/world.json"))
	if not data is Dictionary:quit(1);return
	for key in data.counts:
		var mesh:Mesh=obj.primitive(key)
		if mesh==null or mesh.get_surface_count()==0:printerr("Empty model ",key);quit(1);return
	for kind in data.animal_counts:
		var model:Dictionary=f.model(kind)
		if not is_instance_valid(model.node) or model.legs.is_empty():printerr("Invalid animal ",kind);quit(1);return
	for kind in ["wheat","corn"]:
		if V6.crop(kind).get_surface_count()==0:quit(1);return
	var fence:=Node3D.new();root.add_child(fence);obj.garden_fences(data.fences,fence)
	if fence.get_child_count()==0:quit(1);return
	print("V6: ",data.counts.size()," new-placement types; ",data.animal_counts.size()," animal models; crops; fence batches")
	quit(0)
