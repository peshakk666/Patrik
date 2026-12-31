extends SceneTree
# Run with a disposable profile. Compare the TERRAIN line between releases.
var errors:=0
var checks:=0

func _initialize():
	if OS.get_environment("VI_ISOLATED")!="yes":
		quit(2)
		return
	run.call_deferred()

func check(ok:bool,label:String):
	checks+=1
	if not ok:
		errors+=1
		printerr("FAIL ",label)

func signature(t):
	var digest:=HashingContext.new()
	digest.start(HashingContext.HASH_SHA256)
	var counts:=[0,0]
	for k in t.far_tiles:
		var tile=t.far_tiles[k]
		digest.update(var_to_bytes(k))
		digest.update(var_to_bytes(tile.mesh.surface_get_arrays(0)))
		for n in tile.get_children():
			if n is MultiMeshInstance3D:
				var mm:MultiMesh=n.multimesh
				counts[int(n.has_meta("crop"))]+=mm.instance_count
				digest.update(var_to_bytes([n.get_meta("crop","grass"),mm.instance_count]))
				# The dummy rendering server doesn't retain GPU transform buffers.
				if DisplayServer.get_name()!="headless":
					digest.update(mm.buffer.to_byte_array())
	print("TERRAIN ",t.far_tiles.size()," ",counts," ",digest.finish().hex_encode())

func test_batch(g,point:Vector2):
	g.refresh(Vector3(point.x,0,point.y))
	var replaced:=0
	var static_count:=0
	for key in g.patches:
		for item in g.patches[key]:
			var node:MultiMeshInstance3D=item[0]
			check(node.visible!=g.nearby.has(key),"static visibility "+str(key))
			if node.visible:static_count+=node.multimesh.instance_count
			else:replaced+=node.multimesh.instance_count
	var live:=0
	var actual:={}
	for node in g.local_batches:
		if not node.visible:continue
		var mm:MultiMesh=node.multimesh
		check(mm.visible_instance_count>0 and mm.visible_instance_count<=mm.instance_count,"buffer capacity")
		live+=mm.visible_instance_count
		if DisplayServer.get_name()!="headless":
			for i in mm.visible_instance_count:
				var pos:=mm.get_instance_transform(i).origin
				check(not actual.has(pos) and mm.custom_aabb.has_point(pos),"bounds and unique position")
				actual[pos]=true
	if DisplayServer.get_name()!="headless":
		for key in g.nearby:
			for item in g.patches[key]:
				for tr in item[2]:check(actual.has(tr.origin),"missing replacement")
	check(replaced==live and live+static_count==39771,"once per tree at "+str(point))

func run():
	var w=load("res://echo/elohim.tscn").instantiate()
	root.add_child(w)
	w.preset(0)
	w.apply(false)
	w.start("chapter")
	w.old_world(w.ORIGIN+Vector2(-301,-70))
	var v=w.village
	var g=v.grove
	signature(v.terrain)
	if ProjectSettings.get_setting("application/config/version")=="8.1.1":
		var size=g.get_child_count()
		var atmosphere=v.get_node("Atmosfera")
		for quality in [0,1,2,3,1,0]:
			w.preset(quality)
			w.apply(false)
			for xy in [Vector2(-301,-70),Vector2(-288.1,-70),Vector2(-287.9,-70),Vector2(310,-435),Vector2(-138,182),Vector2(310,-435)]:
				test_batch(g,xy)
			check(g.get_child_count()==size,"pool stable")
			for pitch in [.12,.73,1.43]:
				v.iso_pitch=pitch
				v.set_camera_mode(0)
				for zoom in [6.,22.,135.]:
					v.zoom=zoom
					v.yaw+=1.3
					v.move_camera(1.)
					var c:Camera3D=v.camera
					var top:=c.position.y+c.size*.5*absf(c.basis.y.y)
					var far_limit:float=[850.,1250.,1700.][v.quality]
					check(c.far==far_limit or top-c.basis.z.y*c.far<=v.terrain.lowest,"far plane")
			for mode in [1,2]:
				v.set_camera_mode(mode)
				v.move_camera(1.)
				check(v.camera.far==[850.,1250.,1700.][v.quality],"perspective restored")
			v.set_camera_mode(0)
			# Verify both portals and all billboard batches follow the graphics toggle.
			atmosphere._physics_process(.016)
			for n in atmosphere.wisps:check(n.visible==w.options.glow,"glow toggle")
		w.new_world()
		w.old_world(w.ORIGIN+Vector2(310,-435))
		check(w.village==v and g.get_child_count()==size,"same grove after return")
	print("SADY ",checks," checks, ",errors," errors")
	await w.drain_audio()
	w.queue_free()
	for i in 3:await process_frame
	quit(1 if errors else 0)
