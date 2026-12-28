extends SceneTree
# Inspect actual village render meshes, both roof surfaces and their collision counterparts.
var issues:=0
func check(ok:bool,msg:String):
	if not ok:
		issues+=1;printerr("FAIL: ",msg)
func _initialize():go.call_deferred()
func go():
	var world=load("res://world.tscn").instantiate();root.add_child(world)
	await physics_frame
	var styles:={};var walls:={};var ridges:=0;var gables:=0;var houses:=0
	var rows:Array=world.data("buildings")
	for row in rows:
		var house=world.layers.Budovy.get_node(row.id.replace(".","_"))
		if row.replacement!="":continue
		houses+=1;var style:Dictionary=house.get_meta("finish")
		var roof:MeshInstance3D=house.get_node("Roof")
		var wall:MeshInstance3D=house.get_node("Walls")
		var cover:ShaderMaterial=roof.mesh.surface_get_material(0)
		check(cover.get_shader_parameter("skin")!=null and cover.get_shader_parameter("relief")!=null,"missing roof maps on "+row.id)
		check(roof.position.distance_to(world.objects.vec(row.anchor))<.002,"displaced roof "+row.id)
		check(roof.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX].size()==row.mesh.roof.size(),"lost roof geometry "+row.id)
		var total:=0
		for i in wall.mesh.get_surface_count():
			total+=wall.mesh.surface_get_arrays(i)[Mesh.ARRAY_VERTEX].size()
		check(total==row.mesh.walls.size(),"lost facade "+row.id)
		var shape:ConcavePolygonShape3D=wall.get_child(0).get_child(0).shape
		check(shape.get_faces().size()==total,"mismatched collision "+row.id)
		if row.roof=="flat":check(style.cover=="zinc" and not roof.has_node("Hreben"),"flat roof "+row.id)
		if styles.has(style.cover):check(cover==styles[style.cover],"cover is not shared")
		styles[style.cover]=cover;walls[style.wall]=true
		gables+=int(wall.mesh.get_surface_count()>1);ridges+=int(roof.has_node("Hreben"))
	check(houses==286 and walls.size()>=6 and styles.size()>=5,"building coverage")
	check(gables>100 and ridges>100,"gable or ridge details missing")
	print("HOUSES ",houses," wall palettes ",walls.size()," roof palettes ",styles.size()," contrasting gables ",gables," ridge caps ",ridges," failures ",issues)
	quit(1 if issues else 0)
