extends SceneTree
## Engine integration test; run after Godot imports all textures and sounds.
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
		printerr("FAIL V8: ",message)
		quit(1)
		return false
	checks+=1
	return true
func _physics_process(dt:float)->bool:
	if world==null:return false
	frame+=1
	if frame==35:
		if not require(world.loaded and world.player.is_on_floor(),"initial terrain contact"):return true
		var roof_count:=0
		for house in world.layers.Budovy.get_children():
			var roof:=house.get_node_or_null("Roof") as MeshInstance3D
			if roof==null:continue
			roof_count+=1
			if not require(roof.mesh.get_surface_count()==2,"roof cover and closed underside/fascia"):return true
			if not require(roof.mesh.surface_get_material(0)!=null and roof.mesh.surface_get_material(1)!=null,"roof materials"):return true
			var normals:PackedVector3Array=roof.mesh.surface_get_arrays(0)[Mesh.ARRAY_NORMAL]
			for n in normals:
				if not require(n.y>0.0,"roof top faces up"):return true
		if not require(roof_count==286,"all original roofs present"):return true
		var before:float=world.iso_pitch
		var motion:=InputEventMouseMotion.new();motion.button_mask=MOUSE_BUTTON_MASK_MIDDLE;motion.relative=Vector2(20,80)
		world._unhandled_input(motion)
		if not require(world.iso_pitch>before,"middle mouse vertical orbit"):return true
		world.set_camera_mode(2)
		world.orbit_camera(Vector2(0,-350));world.move_camera(dt)
		if not require(not world.avatar.visible and -world.camera.global_transform.basis.z.y>.4,"first person can look up"):return true
		if not require(world.weather.sky_material is ShaderMaterial,"custom sky"):return true
		var cover:float=world.weather.sky_material.get_shader_parameter("cloud_cover")
		world.weather.next_weather()
		if not require(world.weather.sky_material.get_shader_parameter("cloud_cover")!=cover,"cloud cover follows weather"):return true
		world.set_camera_mode(0)
		candidate=world.cars[0]
		world.terrain.update_at(candidate.position,candidate.position)
	elif frame==40:
		var exit=world.vehicle_exit(candidate)
		if not require(exit!=null,"entry point exists"):return true
		world.player.position=exit;world.player.velocity=Vector3.ZERO
	elif frame==44:
		world.toggle_vehicle()
		if not require(world.car==candidate and world.camera_mode==1 and not world.avatar.visible,"automatic rear chase view on entry"):return true
		if not require(candidate.engine.stream!=null and candidate.rev_engine.stream!=null and candidate.road_audio.stream!=null and candidate.gravel_audio.stream!=null,"vehicle audio layers"):return true
		world.move_camera(dt)
		var to_camera:Vector3=world.camera.position-candidate.position
		if not require(to_camera.dot(candidate.global_transform.basis.z)>0.0,"camera is behind vehicle"):return true
		candidate.honk()
		if not require(candidate.horn_audio.stream!=null,"horn audio loaded"):return true
		world.set_camera_mode(2);world.move_camera(dt)
		if not require(world.camera.position.y>candidate.position.y+candidate.height_m,"hood view"):return true
	elif frame==52:
		world.toggle_vehicle()
		if not require(world.car==null and world.avatar.visible and world.camera_mode==0,"restored walk camera after exit"):return true
		if not require(not candidate.engine.playing and not candidate.rev_engine.playing,"audio stops on exit"):return true
		print("OK V8: ",checks," runtime checks")
		quit(0)
	return false
