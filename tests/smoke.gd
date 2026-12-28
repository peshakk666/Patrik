extends SceneTree
var world
var frames:=0
var landing:=false
var tested_house:=false

func _initialize():
	world=load("res://world.tscn").instantiate()
	root.add_child(world)

func fail(message: String):
	printerr(message)
	quit(1)

func _physics_process(_dt):
	frames+=1
	if frames==35:
		if not world.loaded or not world.player.is_on_floor(): fail("Chybí kontakt s terénem po startu"); return true
		var point:Vector3=world.player.position
		var ground:float=world.terrain.elevation(point)
		if absf(point.y-ground-.9)>.45: fail("Výška kolize nesouhlasí s DMR"); return true
		# Compare the first wall collider with its actual triangle, from both sides.
		var wall=world.layers.Budovy.get_child(0).get_node("Walls")
		var arr=wall.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
		var normal:Vector3=(arr[1]-arr[0]).cross(arr[2]-arr[0]).normalized()
		var mid:Vector3=(arr[0]+arr[1]+arr[2])/3
		var ray:=PhysicsRayQueryParameters3D.create(mid+normal*.3,mid-normal*.3)
		var hit=world.get_world_3d().direct_space_state.intersect_ray(ray)
		tested_house=not hit.is_empty() and hit.collider.get_parent()==wall
		world.teleport("50.5461111,15.2658333")
		landing=world.player.position.distance_to(point)>300
	if frames==100:
		if not tested_house or not landing or not world.player.is_on_floor():
			fail("Chyba kolize stěny nebo teleportace")
		else:
			print("OK: terén, stěna, teleport do Sýkořic, kontakt po teleportaci")
			quit()
	return false
