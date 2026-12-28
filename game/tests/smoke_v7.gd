extends SceneTree
# Full-project checks. Run after importing resources with Godot 4.3+.
var world
var frame:=0
var checks:=0
var candidate
func _initialize():
	call_deferred("start")
func start():
	world=load("res://world.tscn").instantiate()
	root.add_child(world)
func require(ok:bool,message:String)->bool:
	if not ok:
		printerr("FAIL V7: ",message)
		quit(1)
		return false
	checks+=1
	return true
func _physics_process(_dt:float)->bool:
	if world==null:return false
	frame+=1
	if frame==35:
		if not require(world.loaded and world.player.is_on_floor(),"initial terrain contact"):return true
		if not require(world.cars.size()==36,"36 vehicles"):return true
		if not require(world.terrain.far_tiles.size()==330,"all terrain sectors persist"):return true
		if not require(world.terrain.grass_nodes.size()>150 and world.terrain.crop_nodes.size()>20,"persistent grass and crop meshes"):return true
		if not require(world.fauna.phases.size()==605 and world.fauna.distant.size()==8,"continuous distant wildlife"):return true
		if not require(world.life.groups.size()==2,"birds and butterflies"):return true
		var fences:=0
		for child in world.layers.Ploty.get_children():
			if child is StaticBody3D and child.has_meta("fence_collision"):fences+=1
		if not require(fences==650,"garden barriers"):return true
		for q in range(3):
			world.set_quality(q)
			for batch in world.objects.batches:
				if not require(batch.visibility_range_end==0.0 and batch.multimesh.visible_instance_count==-1,"no distance or density cut of village objects"):return true
		world.set_quality(1)
		candidate=world.cars[0]
		world.terrain.update_at(candidate.position,candidate.position)
	elif frame==40:
		var exit=world.vehicle_exit(candidate)
		if not require(exit!=null,"safe exit point near the first vehicle"):return true
		world.player.position=exit
		world.player.velocity=Vector3.ZERO
	elif frame==44:
		world.toggle_vehicle()
		if not require(world.car==candidate and not world.avatar.visible and world.player.collision_layer==0,"enter and hide avatar"):return true
		world.car.set_lights(true)
		if not require(world.car.headlights[0].visible,"vehicle lights"):return true
	elif frame==52:
		world.toggle_vehicle()
		if not require(world.car==null and world.avatar.visible and world.player.collision_layer==2,"exit and restore avatar"):return true
		print("OK V7 world: ",checks," checks")
		quit(0)
	return false
